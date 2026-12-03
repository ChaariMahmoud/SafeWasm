// 1. Référence : deux XOR directement sur des bitvectors.
procedure Test_BV_01_Pure(x: bv32, mask: bv32)
{
  var first: bv32;
  var second: bv32;

  first := bv32_xor(x, mask);
  second := bv32_xor(first, mask);

  assert second == x;
}

// 2. Même calcul, avec retour en int entre les deux XOR.
procedure Test_BV_02_IntRoundTrip(x: int, mask: int)
  requires is_u32(x);
  requires is_u32(mask);
{
  var first: int;
  var second: int;

  first := bv32_to_int(bv32_xor(int_to_bv32(x), int_to_bv32(mask)));
  second := bv32_to_int(bv32_xor(int_to_bv32(first), int_to_bv32(mask)));

  assert second == x;
}

// 3. Même calcul via les contrats des instructions et la pile Wasm.
procedure Test_BV_03_StackXor(x: int, mask: int)
  requires $sp == 0;
  requires is_u32(x);
  requires is_u32(mask);
  modifies $sp, $stack, $tmp1, $tmp2;
{
  var result: WasmValue;

  call push(I32(x));
  call push(I32(mask));
  call SW_i32_xor();

  call push(I32(mask));
  call SW_i32_xor();

  call result := popArgs1();
  assert $sp == 0;
  assert result == I32(x);
}

// 4. Même séquence, avec un aller-retour numérique i32 -> f64 -> i32
//    appliqué au résultat symbolique du premier XOR.
procedure Test_BV_04_StackXorReal(x: int, mask: int)
  requires $sp == 0;
  requires is_u32(x);
  requires is_u32(mask);
  modifies $sp, $stack, $tmp1, $tmp2;
{
  var result: WasmValue;

  call push(I32(x));
  call push(I32(mask));
  call SW_i32_xor();

  call SW_f64_convert_i32_u();
  call SW_i32_trunc_f64_u();

  call push(I32(mask));
  call SW_i32_xor();

  call result := popArgs1();
  assert $sp == 0;
  assert result == I32(x);
}


// Un seul aller-retour, sans XOR.
procedure Test_BV_05_CastOnly(x: int)
  requires is_u32(x);
{
  assert bv32_to_int(int_to_bv32(x)) == x;
}

// Mêmes entrées et même assertion finale que le test 02.
// Le résultat intermédiaire reste en bv32 entre les deux XOR.
procedure Test_BV_06_KeepBV(x: int, mask: int)
  requires is_u32(x);
  requires is_u32(mask);
{
  var first: bv32;
  var second: int;

  first := bv32_xor(int_to_bv32(x), int_to_bv32(mask));
  second := bv32_to_int(bv32_xor(first, int_to_bv32(mask)));

  assert second == x;
}


procedure Test_BV_07_KeepBV_Cut(x: int, mask: int)
  requires is_u32(x);
  requires is_u32(mask);
{
  var first: bv32;
  var restored: bv32;
  var second: int;

  first := bv32_xor(int_to_bv32(x), int_to_bv32(mask));
  restored := bv32_xor(first, int_to_bv32(mask));

  assert restored == int_to_bv32(x);

  second := bv32_to_int(restored);
  assert second == x;
}



procedure Test_BV_08_LemmaRoundTrip(x: int)
  requires is_u32(x);
  ensures bv32_to_int(int_to_bv32(x)) == x;
{
}

procedure Test_BV_08_KeepBV_WithLemma(x: int, mask: int)
  requires is_u32(x);
  requires is_u32(mask);
{
  var first: bv32;
  var restored: bv32;
  var second: int;

  first := bv32_xor(int_to_bv32(x), int_to_bv32(mask));
  restored := bv32_xor(first, int_to_bv32(mask));
  assert restored == int_to_bv32(x);

  second := bv32_to_int(restored);
  call Test_BV_08_LemmaRoundTrip(x);
  assert second == x;
}

//utilisation des lemmes avec le passage int/bv (piste) 


// A. Extrait de blacklist : calculer flag & 1 à travers le runtime.
procedure BL_FlagAnd_01_SansLemme(flag: int)
  requires 0 <= flag && flag <= 1;
  requires $sp == 0;
  modifies $sp, $stack, $tmp1, $tmp2;
{
  var result: WasmValue;

  call push(I32(flag));
  call push(I32(1));
  call SW_i32_and();
  call result := popArgs1();

  assert result == I32(flag);
}

// B. Fait numérique utilisé dans la seconde version.
// Boogie doit vérifier ce lemme pour toute valeur autorisée de flag.
procedure BL_FlagAnd_02_Lemme(flag: int)
  requires 0 <= flag && flag <= 1;
  ensures bv32_to_int(bv32_and(int_to_bv32(flag), int_to_bv32(1))) == flag;
{
  // Les deux cas possibles rendent explicite la preuve du lemme.
  if (flag == 0) {
    assert flag == 0;
  } else {
    assert flag == 1;
  }
}

// C. Même extrait de blacklist, avec le fait numérique disponible
//    au moment où Boogie doit établir la valeur finale.
procedure BL_FlagAnd_03_AvecLemme(flag: int)
  requires 0 <= flag && flag <= 1;
  requires $sp == 0;
  modifies $sp, $stack, $tmp1, $tmp2;
{
  var result: WasmValue;

  call push(I32(flag));
  call push(I32(1));
  call SW_i32_and();
  call result := popArgs1();

  call BL_FlagAnd_02_Lemme(flag);
  assert result == I32(flag);
}