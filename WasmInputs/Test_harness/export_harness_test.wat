(module
  (func $func42 (param i32) (result i32)
    local.get 0
  )

  (func $other (result i32)
    i32.const 7
  )

  (export "apply" (func $func42))
)