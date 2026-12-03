// Append to the generated init_active.bpl; verify only this procedure.
procedure CheckDataInitialization();
modifies $mem, $mem_pages;
implementation CheckDataInitialization()
{
    var value: int;
    call initGlobals();
    assert $mem_pages == 1;
    assert $mem[0] == int_to_bv8(0);
    assert $mem[1023] == int_to_bv8(0);
    assert $mem[1024] == int_to_bv8(65);
    assert $mem[1025] == int_to_bv8(90);
    assert $mem[1026] == int_to_bv8(40);
    assert $mem[1027] == int_to_bv8(66);
    assert $mem[1028] == int_to_bv8(41);
    assert $mem[1029] == int_to_bv8(59);
    assert $mem[1030] == int_to_bv8(59);
    assert $mem[1031] == int_to_bv8(0);
    assert $mem[1032] == int_to_bv8(255);
    assert $mem[1033] == int_to_bv8(0);
    call value := mem_read_u32(1864);
    assert value == 1063;
    call value := mem_read_u32(1868);
    assert value == 0;
    assert $mem[65535] == int_to_bv8(0);
    // Initial contents must remain mutable, not permanent axioms.
    call mem_write_u8(1024, 88);
    call value := mem_read_u8(1024);
    assert value == 88;
    assert $mem[1025] == int_to_bv8(90);
}
