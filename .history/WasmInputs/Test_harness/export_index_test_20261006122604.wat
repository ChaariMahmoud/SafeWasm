(module
  ;; L'import occupe l'indice de fonction 0.
  (import "env" "unused" (func $unused))

  ;; La fonction définie occupe l'indice 1.
  (func $func42 (param i32) (result i32)
    local.get 0
  )

  (export "apply" (func 1))
)