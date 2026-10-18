(module
  (func $identity (param $x i32) (result i32)
    local.get $x
  )

  (export "identity" (func $identity))
)