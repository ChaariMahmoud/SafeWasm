using System.Diagnostics;
using System.Globalization;
using System.Text;
using System.Text.Json;
using System.Text.RegularExpressions;

record RunResult(int ExitCode, bool TimedOut, double Seconds);

record Result(
    string Dataset,
    string WatFile,
    string Status,
    string Phase,
    double TranslationSeconds,
    double? VerificationSeconds,
    int? ThresholdSeconds,
    string Reason,
    string ResultDirectory
);

class Program
{
    static readonly int[] Thresholds = { 1000, 3600, 5400 };
    static readonly JsonSerializerOptions JsonOptions = new() { WriteIndented = true };
    static readonly CultureInfo Invariant = CultureInfo.InvariantCulture;
    static readonly CancellationTokenSource Stop = new();

    static async Task<int> Main(string[] args)
    {
        Console.CancelKeyPress += (_, e) =>
        {
            e.Cancel = true;
            Stop.Cancel();
        };
        try
        {
            return await Benchmark(args);
        }
        catch (OperationCanceledException)
        {
            Console.Error.WriteLine(
                "Interruption : processus actif arrêté, résultats terminés conservés."
            );
            return 130;
        }
        catch (Exception ex)
        {
            Console.Error.WriteLine(ex);
            return 1;
        }
    }

    static string? Option(string[] args, string key) => Values(args, key).SingleOrDefault();

    static IEnumerable<string> Values(string[] args, string key)
    {
        for (int i = 0; i < args.Length; i++)
            if (args[i] == key)
            {
                if (i + 1 == args.Length || args[i + 1].StartsWith("--"))
                    throw new ArgumentException($"Valeur manquante : {key}");
                yield return args[++i];
            }
    }

    static string Absolute(string root, string path) => Path.GetFullPath(path, root);

    static KeyValuePair<string, string> Pair(string value)
    {
        var p = value.Split('=', 2);
        if (p.Length != 2 || string.IsNullOrWhiteSpace(p[0]) || string.IsNullOrWhiteSpace(p[1]))
            throw new ArgumentException($"Attendu : NOM=VALEUR ; reçu : {value}");
        return new(p[0], p[1]);
    }

    static void CheckName(string name)
    {
        if (
            name is "." or ".."
            || name.IndexOfAny(Path.GetInvalidFileNameChars()) >= 0
            || name.Contains('\\')
        )
            throw new ArgumentException($"Nom de dataset invalide : {name}");
    }

    static async Task<int> Benchmark(string[] args)
    {
        if (args.Contains("--help"))
        {
            Console.WriteLine(
                """
SafeWasmBenchmark (.NET 9), à lancer depuis la racine SafeWasm.
  --root CHEMIN                   Racine SafeWasm (défaut : dossier courant)
  --tool CHEMIN                   DLL (défaut : bin/Debug/SafeWasm.dll)
  --boogie CHEMIN                 Exécutable (défaut : boogie, cherché dans PATH)
  --datasets-root CHEMIN          Défaut : benchmarks ; sous-dossiers détectés
  --dataset NOM=CHEMIN            Répétable ; remplace la détection automatique
  --entry NOM=EXPORT              Répétable ; sinon harness générique du traducteur
  --boogie-out CHEMIN             Défaut : BoogieOutputs
  --out CHEMIN                    Défaut : result ; doit être vide ou absent
  --translation-timeout SECONDES  Défaut : 600
  --boogie-arg ARG                Option Boogie supplémentaire, répétable
Les paliers 1000/3600/5400 s concernent une seule exécution de Boogie.
Ctrl+C arrête le processus actif et ses enfants. Pas de reprise automatique.
"""
            );
            return 0;
        }
        string root = Path.GetFullPath(Option(args, "--root") ?? ".");
        string tool = Absolute(root, Option(args, "--tool") ?? "bin/Debug/SafeWasm.dll");
        string boogie = Option(args, "--boogie") ?? "boogie";
        if (boogie.Contains('/') || boogie.Contains('\\'))
            boogie = Absolute(root, boogie);
        string boogieOut = Absolute(root, Option(args, "--boogie-out") ?? "BoogieOutputs");
        string output = Absolute(root, Option(args, "--out") ?? "result");
        int translationLimit = int.Parse(Option(args, "--translation-timeout") ?? "600", Invariant);
        if (translationLimit <= 0)
            throw new ArgumentException("Timeout de traduction invalide.");
        if (!File.Exists(tool))
            throw new FileNotFoundException("DLL SafeWasm introuvable", tool);
        if (Directory.Exists(output) && Directory.EnumerateFileSystemEntries(output).Any())
            throw new IOException(
                "Le dossier de résultats existe et n'est pas vide. Choisir un nouveau --out."
            );
        var entries = Values(args, "--entry").Select(Pair).ToDictionary(x => x.Key, x => x.Value);
        var datasets = Values(args, "--dataset")
            .Select(Pair)
            .ToDictionary(x => x.Key, x => Absolute(root, x.Value));
        if (datasets.Count == 0)
        {
            string parent = Absolute(root, Option(args, "--datasets-root") ?? "benchmarks");
            foreach (
                string d in Directory.GetDirectories(parent).OrderBy(x => x, StringComparer.Ordinal)
            )
                if (WatFiles(d).Any())
                    datasets.Add(
                        Path.GetFileName(d),
                        Directory.Exists(Path.Combine(d, "wat")) ? Path.Combine(d, "wat") : d
                    );
        }
        if (datasets.Count == 0)
            throw new ArgumentException("Aucun dataset avec des fichiers WAT.");
        foreach (var name in entries.Keys)
            if (!datasets.ContainsKey(name))
                throw new ArgumentException($"Dataset inconnu pour --entry : {name}");
        var inventory = new Dictionary<string, string[]>();
        foreach (var (dataset, directory) in datasets)
        {
            CheckName(dataset);
            if (!Directory.Exists(directory))
                throw new DirectoryNotFoundException(directory);
            var files = WatFiles(directory).ToArray();
            if (files.Length == 0)
                throw new ArgumentException($"Aucun WAT : {directory}");
            inventory.Add(dataset, files);
            Console.WriteLine(
                $"{dataset}: {files.Length} WAT ; entrée = {entries.GetValueOrDefault(dataset, "générique")}"
            );
        }
        Directory.CreateDirectory(output);
        Directory.CreateDirectory(boogieOut);
        // Empêche deux instances de ce pilote d'utiliser le même BoogieOutputs.
        using var runLock = new FileStream(
            Path.Combine(boogieOut, ".benchmark.lock"),
            FileMode.OpenOrCreate,
            FileAccess.ReadWrite,
            FileShare.None
        );
        await File.WriteAllTextAsync(
            Path.Combine(output, "configuration.json"),
            JsonSerializer.Serialize(
                new
                {
                    root,
                    tool,
                    boogie,
                    boogieOut,
                    translationLimit,
                    Thresholds,
                    datasets,
                    entries,
                    arguments = args,
                    startedUtc = DateTimeOffset.UtcNow,
                },
                JsonOptions
            )
        );
        var results = new List<Result>();
        foreach (var (dataset, files) in inventory)
        {
            foreach (string wat in files)
            {
                Stop.Token.ThrowIfCancellationRequested();
                // Conserve les sous-dossiers : deux fichiers homonymes ne s'écrasent pas.
                string relative = Path.GetRelativePath(datasets[dataset], wat);
                string dir = Path.Combine(output, dataset, Path.ChangeExtension(relative, null)!);
                Directory.CreateDirectory(dir);
                Console.WriteLine($"[{dataset}] {relative}");
                string phase = "translation";
                double translationSeconds = 0;
                Result result;
                try
                {
                    string name = Path.GetFileNameWithoutExtension(wat);
                    string generated = Path.Combine(boogieOut, name + ".bpl");
                    string saved = Path.Combine(dir, name + ".bpl");
                    string backup = generated + ".benchmark-backup-" + Guid.NewGuid().ToString("N");
                    bool hadOldFile = File.Exists(generated);
                    if (hadOldFile)
                        File.Move(generated, backup);
                    RunResult tr;
                    try
                    {
                        var translationArgs = new List<string>
                        {
                            tool,
                            "--wasm",
                            wat,
                            "--no-verify",
                        };
                        if (entries.TryGetValue(dataset, out var entry))
                            translationArgs.AddRange(new[] { "--entry-point", entry });
                        tr = await Run(
                            "dotnet",
                            translationArgs,
                            root,
                            dir,
                            "translation",
                            new[] { translationLimit }
                        );
                        translationSeconds = tr.Seconds;
                        if (File.Exists(generated))
                            File.Copy(generated, saved, overwrite: false);
                    }
                    finally
                    {
                        // Restore l'ancien fichier, même en cas d'interruption.
                        if (hadOldFile)
                        {
                            if (File.Exists(generated))
                                File.Delete(generated);
                            File.Move(backup, generated);
                        }
                    }
                    if (tr.TimedOut)
                        result = new(
                            dataset,
                            relative,
                            "TIMEOUT",
                            phase,
                            tr.Seconds,
                            null,
                            null,
                            "translation_timeout",
                            dir
                        );
                    else if (
                        tr.ExitCode != 0
                        || !File.Exists(saved)
                        || new FileInfo(saved).Length == 0
                    )
                        result = new(
                            dataset,
                            relative,
                            "FAILURE",
                            phase,
                            tr.Seconds,
                            null,
                            null,
                            tr.ExitCode != 0
                                ? $"translation_exit_{tr.ExitCode}"
                                : "missing_or_empty_bpl",
                            dir
                        );
                    else
                    {
                        phase = "verification";
                        // Aucune limite à 1000 ou 3600 : le même processus poursuit son travail.
                        var verifyArgs = new List<string>
                        {
                            "/proc:BoogieEntry_*",
                            "/timeLimit:5400",
                            "/trace",
                            "/traceTimes",
                            "/tracePOs",
                            "/vcsSplitOnEveryAssert",
                        };
                        foreach (string extra in Values(args, "--boogie-arg"))
                        {
                            if (extra.StartsWith("/timeLimit", StringComparison.OrdinalIgnoreCase))
                                throw new ArgumentException(
                                    "Ne pas remplacer /timeLimit : le pilote gère les paliers."
                                );
                            verifyArgs.Add(extra);
                        }
                        verifyArgs.Add(saved);
                        var vr = await Run(boogie, verifyArgs, root, dir, "boogie", Thresholds);
                        var (status, reason) = Classify(vr, Path.Combine(dir, "boogie.txt"));
                        int threshold = Thresholds.FirstOrDefault(
                            t => vr.Seconds <= t,
                            Thresholds[^1]
                        );
                        result = new(
                            dataset,
                            relative,
                            status,
                            phase,
                            tr.Seconds,
                            vr.Seconds,
                            threshold,
                            reason,
                            dir
                        );
                    }
                }
                catch (OperationCanceledException)
                {
                    throw;
                }
                catch (Exception ex) when (ex is not CleanupException)
                {
                    await File.WriteAllTextAsync(
                        Path.Combine(dir, "runner_error.txt"),
                        ex.ToString()
                    );
                    result = new(
                        dataset,
                        relative,
                        "FAILURE",
                        phase,
                        translationSeconds,
                        null,
                        null,
                        "runner_error: " + ex.Message,
                        dir
                    );
                }
                results.Add(result);
                WriteAtomic(
                    Path.Combine(dir, "result.json"),
                    JsonSerializer.Serialize(result, JsonOptions)
                );
                SaveCsv(Path.Combine(output, "all_results.csv"), results);
                SaveCsv(
                    Path.Combine(output, dataset, "results.csv"),
                    results.Where(r => r.Dataset == dataset)
                );
                Console.WriteLine(
                    $"  {result.Status} | {result.Phase} | Boogie={result.VerificationSeconds?.ToString("F3", Invariant)} s | palier={result.ThresholdSeconds} | {result.Reason}"
                );
            }
        }
        var summary = string.Join(
            Environment.NewLine,
            results
                .GroupBy(r => (r.Dataset, r.Status))
                .Select(g => $"{g.Key.Dataset}: {g.Key.Status} = {g.Count()}")
        );
        WriteAtomic(Path.Combine(output, "summary.txt"), summary);
        Console.WriteLine(summary);
        return 0;
    }

    static IEnumerable<string> WatFiles(string dir) =>
        Directory
            .EnumerateFiles(dir, "*", SearchOption.AllDirectories)
            .Where(f => Path.GetExtension(f).Equals(".wat", StringComparison.OrdinalIgnoreCase))
            .OrderBy(f => f, StringComparer.Ordinal);

    sealed class CleanupException(string message, Exception inner) : Exception(message, inner) { }

    static async Task<RunResult> Run(
        string executable,
        List<string> args,
        string cwd,
        string directory,
        string label,
        int[] thresholds
    )
    {
        await File.AppendAllTextAsync(
            Path.Combine(directory, "command.txt"),
            $"[{label}] cwd={cwd}\n"
                + JsonSerializer.Serialize(new { executable, arguments = args }, JsonOptions)
                + "\n"
        );
        var psi = new ProcessStartInfo(executable)
        {
            WorkingDirectory = cwd,
            UseShellExecute = false,
            RedirectStandardOutput = true,
            RedirectStandardError = true,
        };
        foreach (string arg in args)
            psi.ArgumentList.Add(arg);
        using var p = new Process { StartInfo = psi };
        using var log = new StreamWriter(
            Path.Combine(directory, label + ".txt"),
            false,
            new UTF8Encoding(false)
        )
        {
            AutoFlush = true,
        };
        using var events = new StreamWriter(Path.Combine(directory, label + "_events.txt"), false)
        {
            AutoFlush = true,
        };
        var gate = new SemaphoreSlim(1, 1);
        async Task Pump(StreamReader reader)
        {
            char[] buffer = new char[4096];
            int count;
            while ((count = await reader.ReadAsync(buffer.AsMemory())) != 0)
            {
                await gate.WaitAsync();
                try
                {
                    await log.WriteAsync(buffer.AsMemory(0, count));
                }
                finally
                {
                    gate.Release();
                }
            }
        }
        var watch = Stopwatch.StartNew();
        if (!p.Start())
            throw new IOException("Impossible de démarrer " + executable);
        var stdout = Pump(p.StandardOutput);
        var stderr = Pump(p.StandardError);
        var exit = p.WaitForExitAsync();
        // Capture le temps à la fin du processus, sans compter la vidange des logs.
        var measuredExit = MeasureExit();
        async Task<double> MeasureExit()
        {
            await exit;
            return watch.Elapsed.TotalSeconds;
        }
        bool timedOut = false;
        double seconds = 0;
        try
        {
            foreach (int threshold in thresholds)
            {
                double remaining = threshold - watch.Elapsed.TotalSeconds;
                if (remaining > 0)
                {
                    using var timer = CancellationTokenSource.CreateLinkedTokenSource(Stop.Token);
                    var delay = Task.Delay(TimeSpan.FromSeconds(remaining), timer.Token);
                    await Task.WhenAny(exit, delay);
                    timer.Cancel();
                }
                Stop.Token.ThrowIfCancellationRequested();
                if (p.HasExited)
                    break;
                await events.WriteLineAsync(
                    $"{watch.Elapsed.TotalSeconds.ToString("F3", Invariant)} s : palier {threshold}, PID {p.Id} toujours actif."
                );
                Console.WriteLine($"  {label}: palier {threshold} s, PID {p.Id}");
                if (threshold == thresholds[^1])
                {
                    timedOut = true;
                    seconds = watch.Elapsed.TotalSeconds;
                }
            }
        }
        finally
        {
            if (!p.HasExited)
            {
                try
                {
                    p.Kill(entireProcessTree: true);
                }
                catch (Exception ex) when (!p.HasExited)
                {
                    throw new CleanupException(
                        "Impossible d'arrêter le processus actif : benchmark interrompu.",
                        ex
                    );
                }
                catch (InvalidOperationException)
                { /* Le processus vient de terminer. */
                }
            }
            await exit;
            await Task.WhenAll(stdout, stderr);
            gate.Dispose();
        }
        if (!timedOut)
            seconds = await measuredExit;
        await events.WriteLineAsync(
            $"exit_code={p.ExitCode}; timed_out={timedOut}; seconds={seconds.ToString("F6", Invariant)}"
        );
        return new(p.ExitCode, timedOut, seconds);
    }

    static (string Status, string Reason) Classify(RunResult run, string log)
    {
        // Ne garde pas l'intégralité du log en RAM.
        string? summary = null;
        bool unknown = false;
        foreach (string line in File.ReadLines(log))
        {
            if (
                line.Contains(
                    "Boogie program verifier finished",
                    StringComparison.OrdinalIgnoreCase
                )
            )
                summary = line;
            if (
                Regex.IsMatch(
                    line,
                    @"\b(out of memory|out of resource|inconclusive|undetermined|unknown)\b",
                    RegexOptions.IgnoreCase
                )
            )
                unknown = true;
        }
        if (run.TimedOut)
            return ("TIMEOUT", "wall_clock_timeout");
        if (summary != null)
        {
            var m = Regex.Match(
                summary,
                @"(\d+) verified,\s*(\d+) errors?",
                RegexOptions.IgnoreCase
            );
            if (m.Success)
            {
                int verified = int.Parse(m.Groups[1].Value, Invariant);
                int errors = int.Parse(m.Groups[2].Value, Invariant);
                if (errors > 0)
                    return ("FAILURE", "verification_errors: " + summary.Trim());
                if (
                    Regex.IsMatch(
                        summary,
                        @"[1-9]\d*\s+time(?:d\s+out|outs?)",
                        RegexOptions.IgnoreCase
                    )
                )
                    return ("TIMEOUT", "boogie_internal_timeout: " + summary.Trim());
                if (
                    unknown
                    || Regex.IsMatch(
                        summary,
                        @"[1-9]\d*\s+(inconclusive|out of|resource)",
                        RegexOptions.IgnoreCase
                    )
                )
                    return ("FAILURE", "inconclusive: " + summary.Trim());
                if (verified > 0 && run.ExitCode == 0)
                    return ("SUCCESS", summary.Trim());
                return (
                    "FAILURE",
                    verified == 0 ? "no_procedure_verified" : $"boogie_exit_{run.ExitCode}"
                );
            }
        }
        return ("FAILURE", $"no_valid_verification_summary; exit_code={run.ExitCode}");
    }

    static string Csv(string value) => "\"" + value.Replace("\"", "\"\"") + "\"";

    static void WriteAtomic(string path, string contents)
    {
        File.WriteAllText(path + ".tmp", contents, new UTF8Encoding(false));
        File.Move(path + ".tmp", path, overwrite: true);
    }

    static void SaveCsv(string path, IEnumerable<Result> results)
    {
        var sb = new StringBuilder(
            "dataset,wat_file,status,phase,translation_seconds,verification_seconds,threshold_seconds,reason,result_directory\n"
        );
        foreach (var r in results)
            sb.AppendLine(
                string.Join(
                    ",",
                    new[]
                    {
                        Csv(r.Dataset),
                        Csv(r.WatFile),
                        r.Status,
                        r.Phase,
                        r.TranslationSeconds.ToString("F6", Invariant),
                        r.VerificationSeconds?.ToString("F6", Invariant) ?? "",
                        r.ThresholdSeconds?.ToString(Invariant) ?? "",
                        Csv(r.Reason),
                        Csv(r.ResultDirectory),
                    }
                )
            );
        WriteAtomic(path, sb.ToString());
    }
}
