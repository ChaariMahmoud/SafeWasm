// Run all BM_* procedures, including the two lemma bodies.
procedure BM_LemmaFlag(f: int)
  requires 0 <= f && f <= 1;
  ensures bv32_to_int(bv32_and(int_to_bv32(f), int_to_bv32(1))) == f;
{
  if (f != 0) { assert f == 1; }
}

procedure BM_LemmaMem(m: [int]bv8, a: int, v: int)
  requires is_u32(v);
  ensures to_u32(SW_read_s32(SW_write_u32(m,a,v),a)) == v;
{
}

procedure BM_EqAnd_Sans(x: int, y: int)
  requires $sp == 0;
  requires is_u32(x) && is_u32(y);
  modifies $sp, $stack, $tmp1, $tmp2;
{
  var result: WasmValue;
  var flag: int;
  flag := (if x == y then 1 else 0);
  call push(I32(x));
  call push(I32(y));
  call SW_i32_eq();
  call push(I32(1));
  call SW_i32_and();
  call result := popArgs1();
  assert $sp == 0;
  assert result == I32(flag);
}

procedure BM_EqAnd_Avec(x: int, y: int)
  requires $sp == 0;
  requires is_u32(x) && is_u32(y);
  modifies $sp, $stack, $tmp1, $tmp2;
{
  var result: WasmValue;
  var flag: int;
  flag := (if x == y then 1 else 0);
  call push(I32(x));
  call push(I32(y));
  call SW_i32_eq();
  call push(I32(1));
  call SW_i32_and();
  call result := popArgs1();
  call BM_LemmaFlag(flag);
  assert $sp == 0;
  assert result == I32(flag);
}

procedure BM_Memory_Sans(v: int, base: int)
  requires $sp == 0;
  requires is_u32(v);
  requires $mem_pages >= 1 && 0 <= base && base <= 65452;
  modifies $sp, $stack, $tmp1, $tmp2, $mem;
{
  var result: WasmValue;
  var before: [int]bv8;
  var idx, value: int;
  before := $mem;
  call push(I32(base));
  call push(I32(v));
  call idx, value := SW_i32_store(80);
  call push(I32(base));
  call idx, value := SW_i32_load(80);
  call result := popArgs1();
  assert $sp == 0;
  assert result == I32(v);
}

procedure BM_Memory_Avec(v: int, base: int)
  requires $sp == 0;
  requires is_u32(v);
  requires $mem_pages >= 1 && 0 <= base && base <= 65452;
  modifies $sp, $stack, $tmp1, $tmp2, $mem;
{
  var result: WasmValue;
  var before: [int]bv8;
  var idx, value: int;
  before := $mem;
  call push(I32(base));
  call push(I32(v));
  call idx, value := SW_i32_store(80);
  call push(I32(base));
  call idx, value := SW_i32_load(80);
  call result := popArgs1();
  call BM_LemmaMem(before, base + 80, v);
  assert $sp == 0;
  assert result == I32(v);
}

procedure BM_EqAndMemory_Sans(x: int, y: int, base: int)
  requires $sp == 0;
  requires is_u32(x) && is_u32(y);
  requires $mem_pages >= 1 && 0 <= base && base <= 65452;
  modifies $sp, $stack, $tmp1, $tmp2, $mem;
{
  var result: WasmValue;
  var before: [int]bv8;
  var idx, value: int;
  var flag: int;
  flag := (if x == y then 1 else 0);
  call push(I32(x));
  call push(I32(y));
  call SW_i32_eq();
  call push(I32(1));
  call SW_i32_and();
  call result := popArgs1();
  before := $mem;
  call push(I32(base));
  call push(result);
  call idx, value := SW_i32_store(80);
  call push(I32(base));
  call idx, value := SW_i32_load(80);
  call result := popArgs1();
  assert $sp == 0;
  assert result == I32(flag);
}

procedure BM_EqAndMemory_Avec(x: int, y: int, base: int)
  requires $sp == 0;
  requires is_u32(x) && is_u32(y);
  requires $mem_pages >= 1 && 0 <= base && base <= 65452;
  modifies $sp, $stack, $tmp1, $tmp2, $mem;
{
  var result: WasmValue;
  var before: [int]bv8;
  var idx, value: int;
  var flag: int;
  flag := (if x == y then 1 else 0);
  call push(I32(x));
  call push(I32(y));
  call SW_i32_eq();
  call push(I32(1));
  call SW_i32_and();
  call result := popArgs1();
  call BM_LemmaFlag(flag);
  before := $mem;
  call push(I32(base));
  call push(result);
  call idx, value := SW_i32_store(80);
  call push(I32(base));
  call idx, value := SW_i32_load(80);
  call result := popArgs1();
  call BM_LemmaMem(before, base + 80, flag);
  assert $sp == 0;
  assert result == I32(flag);
}


// Test 1 : écrire un u32, puis reconstruire sa valeur non signée.
procedure MemDiag_01_WriteReadUnsigned(m: [int]bv8, a: int, v: int)
  requires is_u32(v);
{
  var after: [int]bv8;
  var got: int;

  after := SW_write_u32(m, a, v);
  got := SW_read_u32(after, a);

  assert got == v;
}

// Test 2 : lire les mêmes quatre octets de deux façons.
// La lecture signée, normalisée en u32, doit égaler la lecture non signée.
procedure MemDiag_02_SignedNormalize(m: [int]bv8, a: int)
{
  var signedValue: int;
  var unsignedValue: int;

  signedValue := SW_read_s32(m, a);
  unsignedValue := SW_read_u32(m, a);

  assert to_u32(signedValue) == unsignedValue;
}


function {:inline} MemStep_ReadBits(n: [int]bv8, a: int): bv32
{
  bv24_concat_bv8(
    bv16_concat_bv8(bv8_concat_bv8(n[a+3], n[a+2]), n[a+1]),
    n[a])
}

procedure MemStep_01_Bytes(m: [int]bv8, a: int, v: int)
  ensures MemStep_ReadBits(SW_write_u32(m, a, v), a) == int_to_bv32(v);
{
}

procedure MemStep_02_IntRoundTrip(v: int)
  requires is_u32(v);
  ensures bv32_to_int(int_to_bv32(v)) == v;
{
}

procedure MemStep_03_WriteReadUnsigned(m: [int]bv8, a: int, v: int)
  requires is_u32(v);
{
  call MemStep_01_Bytes(m, a, v);
  call MemStep_02_IntRoundTrip(v);

  assert SW_read_u32(SW_write_u32(m, a, v), a) == v;
}

procedure MemStep_04_ExplicitChain(m: [int]bv8, a: int, v: int)
  requires is_u32(v);
{
  var written: [int]bv8;
  var bits: bv32;
  var got: int;

  written := SW_write_u32(m, a, v);
  bits := MemStep_ReadBits(written, a);
  got := SW_read_u32(written, a);

  call MemStep_01_Bytes(m, a, v);
  call MemStep_02_IntRoundTrip(v);

  assert bits == int_to_bv32(v);                // A. Les bits reconstruits
  assert got == bv32_to_int(bits);              // B. Le résultat de SW_read_u32
  assert bv32_to_int(bits) == v;                // C. Le retour à l'entier
  assert got == v;                              // D. La propriété initiale
}

// Test 05 : prouver le lien entre SW_read_u32 et les bits
// reconstruits à partir d'une mémoire arbitraire.
procedure MemStep_05_ReadBridge(m: [int]bv8, a: int)
  ensures SW_read_u32(m, a) == bv32_to_int(MemStep_ReadBits(m, a));
{
}

// Test 06 : reprendre le test 04 et appeler le lemme 05
// juste avant l'assertion B qui avait atteint le timeout.
procedure MemStep_06_ExplicitChainBridge(m: [int]bv8, a: int, v: int)
  requires is_u32(v);
{
  var written: [int]bv8;
  var bits: bv32;
  var got: int;

  written := SW_write_u32(m, a, v);
  bits := MemStep_ReadBits(written, a);
  got := SW_read_u32(written, a);

  call MemStep_01_Bytes(m, a, v);
  call MemStep_02_IntRoundTrip(v);

  assert bits == int_to_bv32(v);              // A

  call MemStep_05_ReadBridge(written, a);     // Ajout par rapport au test 04
  assert got == bv32_to_int(bits);            // B : ancien timeout

  assert bv32_to_int(bits) == v;              // C
  assert got == v;                            // D : valeur relue == valeur écrite
}