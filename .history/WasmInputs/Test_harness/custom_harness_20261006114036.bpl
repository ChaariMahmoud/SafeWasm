procedure CustomHarness_Identity()
  modifies $stack;
    $sp;
    $tmp1;
    $tmp2;
    $tmp3;

implementation CustomHarness_Identity()
{
  call initGlobals();
  call InitRuntime();

  assert $sp == 0;
  call push(I32(to_u32(42)));

  call identity();
  assert $sp == 1;
  assert $stack[$sp - 1] == I32(to_u32(42));

  call popToTmp1();

  assert $tmp1 == I32(to_u32(42));
  assert $sp == 0;
}