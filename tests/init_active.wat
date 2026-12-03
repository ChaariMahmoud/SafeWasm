(module
  (memory (export "memory") 1)
  ;; Parentheses, spaces and comment markers inside a string must stay intact.
  (data (i32.const 1024) "A (B);;\00\ff")
  ;; Overlap: replace the first space by Z.
  (data (i32.const 1025) "Z")
  (data (i32.const 1864) "'\04\00\00")
  (data (i32.const 1868) "\00\00\00\00")
  ;; Empty segment at exactly the memory end is valid.
  (data (i32.const 65536) "")
  (func (export "read_byte") (param i32) (result i32)
    local.get 0
    i32.load8_u))
