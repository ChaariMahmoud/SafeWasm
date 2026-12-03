var global_0: WasmValue;

const global_1: WasmValue;

axiom((global_1) == (I32(to_u32(1062))));

const global_2: WasmValue;

axiom((global_2) == (I32(to_u32(1024))));

const global_3: WasmValue;

axiom((global_3) == (I32(to_u32(66608))));

const global_4: WasmValue;

axiom((global_4) == (I32(to_u32(1024))));

procedure  initGlobals();
modifies $mem;
modifies $mem_pages;
modifies $table;
modifies $table_size;
modifies $table_max;
modifies global_0;
ensures(($mem[1024]) == (int_to_bv8(34)));
ensures(($mem[1025]) == (int_to_bv8(65)));
ensures(($mem[1026]) == (int_to_bv8(99)));
ensures(($mem[1027]) == (int_to_bv8(99)));
ensures(($mem[1028]) == (int_to_bv8(101)));
ensures(($mem[1029]) == (int_to_bv8(112)));
ensures(($mem[1030]) == (int_to_bv8(116)));
ensures(($mem[1031]) == (int_to_bv8(46)));
ensures(($mem[1032]) == (int_to_bv8(99)));
ensures(($mem[1033]) == (int_to_bv8(58)));
ensures(($mem[1034]) == (int_to_bv8(32)));
ensures(($mem[1035]) == (int_to_bv8(67)));
ensures(($mem[1036]) == (int_to_bv8(97)));
ensures(($mem[1037]) == (int_to_bv8(108)));
ensures(($mem[1038]) == (int_to_bv8(108)));
ensures(($mem[1039]) == (int_to_bv8(101)));
ensures(($mem[1040]) == (int_to_bv8(100)));
ensures(($mem[1041]) == (int_to_bv8(46)));
ensures(($mem[1042]) == (int_to_bv8(34)));
ensures(($mem[1043]) == (int_to_bv8(0)));
ensures(($mem[1044]) == (int_to_bv8(65)));
ensures(($mem[1045]) == (int_to_bv8(99)));
ensures(($mem[1046]) == (int_to_bv8(99)));
ensures(($mem[1047]) == (int_to_bv8(101)));
ensures(($mem[1048]) == (int_to_bv8(112)));
ensures(($mem[1049]) == (int_to_bv8(116)));
ensures(($mem[1050]) == (int_to_bv8(46)));
ensures(($mem[1051]) == (int_to_bv8(99)));
ensures(($mem[1052]) == (int_to_bv8(58)));
ensures(($mem[1053]) == (int_to_bv8(32)));
ensures(($mem[1054]) == (int_to_bv8(67)));
ensures(($mem[1055]) == (int_to_bv8(97)));
ensures(($mem[1056]) == (int_to_bv8(108)));
ensures(($mem[1057]) == (int_to_bv8(108)));
ensures(($mem[1058]) == (int_to_bv8(101)));
ensures(($mem[1059]) == (int_to_bv8(100)));
ensures(($mem[1060]) == (int_to_bv8(46)));
ensures(($mem[1061]) == (int_to_bv8(0)));
ensures(forall  data_init_address:int :: {$mem[data_init_address]} (((((0) <= (data_init_address)) && ((data_init_address) < (131072))) && (((data_init_address) < (1024)) || ((data_init_address) >= (1062)))) ==> (($mem[data_init_address]) == (int_to_bv8(0)))));
ensures(($mem_pages) == (2));
ensures(($table_size) == (1));
ensures(($table_max) == (1));
ensures(forall  table_remaining_i:int :: {$table[table_remaining_i]} ((((0) <= (table_remaining_i)) && ((table_remaining_i) < (1))) ==> (($table[table_remaining_i]) == (NullFuncRef()))));
ensures((global_0) == (I32(to_u32(66608))));

implementation initGlobals()
{
    havoc $mem;
    assume (forall  data_init_address:int :: {$mem[data_init_address]} ((((0) <= (data_init_address)) && ((data_init_address) < (131072))) ==> (($mem[data_init_address]) == (int_to_bv8(0)))));
    $mem[1024] := int_to_bv8(34);
    $mem[1025] := int_to_bv8(65);
    $mem[1026] := int_to_bv8(99);
    $mem[1027] := int_to_bv8(99);
    $mem[1028] := int_to_bv8(101);
    $mem[1029] := int_to_bv8(112);
    $mem[1030] := int_to_bv8(116);
    $mem[1031] := int_to_bv8(46);
    $mem[1032] := int_to_bv8(99);
    $mem[1033] := int_to_bv8(58);
    $mem[1034] := int_to_bv8(32);
    $mem[1035] := int_to_bv8(67);
    $mem[1036] := int_to_bv8(97);
    $mem[1037] := int_to_bv8(108);
    $mem[1038] := int_to_bv8(108);
    $mem[1039] := int_to_bv8(101);
    $mem[1040] := int_to_bv8(100);
    $mem[1041] := int_to_bv8(46);
    $mem[1042] := int_to_bv8(34);
    $mem[1043] := int_to_bv8(0);
    $mem[1044] := int_to_bv8(65);
    $mem[1045] := int_to_bv8(99);
    $mem[1046] := int_to_bv8(99);
    $mem[1047] := int_to_bv8(101);
    $mem[1048] := int_to_bv8(112);
    $mem[1049] := int_to_bv8(116);
    $mem[1050] := int_to_bv8(46);
    $mem[1051] := int_to_bv8(99);
    $mem[1052] := int_to_bv8(58);
    $mem[1053] := int_to_bv8(32);
    $mem[1054] := int_to_bv8(67);
    $mem[1055] := int_to_bv8(97);
    $mem[1056] := int_to_bv8(108);
    $mem[1057] := int_to_bv8(108);
    $mem[1058] := int_to_bv8(101);
    $mem[1059] := int_to_bv8(100);
    $mem[1060] := int_to_bv8(46);
    $mem[1061] := int_to_bv8(0);
    $mem_pages := 2;
    $table_size := 1;
    $table_max := 1;
    havoc $table;
    assume (forall  table_init_i:int :: {$table[table_init_i]} ((((0) <= (table_init_i)) && ((table_init_i) < (1))) ==> (($table[table_init_i]) == (NullFuncRef()))));
    global_0 := I32(to_u32(66608));
}

procedure {:inline 1} trace();
modifies $tmp1;
modifies $tmp2;
modifies $tmp3;
modifies $sp;
modifies $stack;
modifies $table;
modifies $table_size;
modifies $table_max;
modifies $mem;
modifies $mem_pages;
modifies global_0;

implementation trace()
{
    call popDiscard5();
    call push(I64(to_u64(nd_i64())));
}

procedure {:inline 1} accept();
modifies $tmp1;
modifies $tmp2;
modifies $tmp3;
modifies $sp;
modifies $stack;
modifies $table;
modifies $table_size;
modifies $table_max;
modifies $mem;
modifies $mem_pages;
modifies global_0;

implementation accept()
{
    call popDiscard3();
    call push(I64(to_u64(nd_i64())));
}

procedure {:inline 1} _g();
modifies $tmp1;
modifies $tmp2;
modifies $tmp3;
modifies $sp;
modifies $stack;
modifies $table;
modifies $table_size;
modifies $table_max;
modifies $mem;
modifies $mem_pages;
modifies global_0;

implementation _g()
{
    call popDiscard2();
    call push(I32(to_u32(nd_i32())));
}

procedure {:inline 1} __wasm_call_ctors();
modifies $tmp1;
modifies $tmp2;
modifies $tmp3;
modifies $sp;
modifies $stack;
modifies $table;
modifies $table_size;
modifies $table_max;
modifies $mem;
modifies $mem_pages;
modifies global_0;

implementation __wasm_call_ctors()
{
    var entry_sp: int;
    var idx: int;
    var load_i: int;
    var store_i: int;
    entry_sp := $sp;
}

procedure {:inline 1} cbak();
modifies $tmp1;
modifies $tmp2;
modifies $tmp3;
modifies $sp;
modifies $stack;
modifies $table;
modifies $table_size;
modifies $table_max;
modifies $mem;
modifies $mem_pages;
modifies global_0;

implementation cbak()
{
    var arg1: WasmValue;
    var loc1: WasmValue;
    var loc2: WasmValue;
    var loc3: WasmValue;
    var loc4: WasmValue;
    var entry_sp: int;
    var idx: int;
    var load_i: int;
    var store_i: int;
    entry_sp := $sp;
    call arg1 := popArgs1();
    loc1 := I32(to_u32(0));
    loc2 := I32(to_u32(0));
    loc3 := I32(to_u32(0));
    loc4 := I64(to_u64(0));
    call push(global_0);
    call loc1 := popArgs1();
    call push(I32(16));
    call loc2 := popArgs1();
    call push(loc1);
    call push(loc2);
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(to_u32(($tmp2->value_i32) - ($tmp1->value_i32))));
    call loc3 := popArgs1();
    call push(I64(0));
    call loc4 := popArgs1();
    call push(loc3);
    call push(arg1);
    call popToTmp2();
    call popToTmp1();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
    idx := ($tmp1->value_i32) + (8);
    assert ($tmp2 is I64);
    assert (is_u64($tmp2->value_i64));
    store_i := $tmp2->value_i64;
    call mem_write_u64(idx, store_i);
    call push(loc4);
    goto func_exit_1;
func_exit_1:
}

procedure {:inline 1} hook();
modifies $tmp1;
modifies $tmp2;
modifies $tmp3;
modifies $sp;
modifies $stack;
modifies $table;
modifies $table_size;
modifies $table_max;
modifies $mem;
modifies $mem_pages;
modifies global_0;

implementation hook()
{
    var arg1: WasmValue;
    var loc1: WasmValue;
    var loc2: WasmValue;
    var loc3: WasmValue;
    var loc4: WasmValue;
    var loc5: WasmValue;
    var loc6: WasmValue;
    var loc7: WasmValue;
    var loc8: WasmValue;
    var loc9: WasmValue;
    var loc10: WasmValue;
    var loc11: WasmValue;
    var loc12: WasmValue;
    var entry_sp: int;
    var idx: int;
    var load_i: int;
    var store_i: int;
    entry_sp := $sp;
    call arg1 := popArgs1();
    loc1 := I32(to_u32(0));
    loc2 := I32(to_u32(0));
    loc3 := I32(to_u32(0));
    loc4 := I64(to_u64(0));
    loc5 := I32(to_u32(0));
    loc6 := I32(to_u32(0));
    loc7 := I32(to_u32(0));
    loc8 := I32(to_u32(0));
    loc9 := I32(to_u32(0));
    loc10 := I32(to_u32(0));
    loc11 := I32(to_u32(0));
    loc12 := I32(to_u32(0));
    call push(global_0);
    call loc1 := popArgs1();
    call push(I32(16));
    call loc2 := popArgs1();
    call push(loc1);
    call push(loc2);
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(to_u32(($tmp2->value_i32) - ($tmp1->value_i32))));
    call loc3 := popArgs1();
    call push(loc3);
    call global_0 := popArgs1();
    call push(I64(0));
    call loc4 := popArgs1();
    call push(I32(1));
    call loc5 := popArgs1();
    call push(I32(0));
    call loc6 := popArgs1();
    call push(I32(1024));
    call loc7 := popArgs1();
    call push(I32(20));
    call loc8 := popArgs1();
    call push(I32(1044));
    call loc9 := popArgs1();
    call push(I32(18));
    call loc10 := popArgs1();
    call push(loc3);
    call push(arg1);
    call popToTmp2();
    call popToTmp1();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
    idx := ($tmp1->value_i32) + (8);
    assert ($tmp2 is I64);
    assert (is_u64($tmp2->value_i64));
    store_i := $tmp2->value_i64;
    call mem_write_u64(idx, store_i);
    call push(loc7);
    call push(loc8);
    call push(loc9);
    call push(loc10);
    call push(loc6);
    call trace();
    call pop();
    call push(loc6);
    call push(loc6);
    call push(loc4);
    call accept();
    call pop();
    call push(loc5);
    call push(loc5);
    call _g();
    call pop();
    call push(I32(16));
    call loc11 := popArgs1();
    call push(loc3);
    call push(loc11);
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(to_u32(($tmp2->value_i32) + ($tmp1->value_i32))));
    call loc12 := popArgs1();
    call push(loc12);
    call global_0 := popArgs1();
    call push(loc4);
    goto func_exit_2;
func_exit_2:
}

procedure BoogieEntry_accept();
modifies $tmp1;
modifies $tmp2;
modifies $tmp3;
modifies $sp;
modifies $stack;
modifies $table;
modifies $table_size;
modifies $table_max;
modifies $mem;
modifies $mem_pages;
modifies global_0;

implementation BoogieEntry_accept()
{
    var c: int;
    call initGlobals();
    call InitRuntime();
    while (true)
    invariant ($sp) == (0);
    invariant global_0 is I32;
    invariant is_u32(global_0->value_i32);
 
    {
        havoc c;
        assume (((0) <= (c)) && ((c) < (3)));
        if ((c) == (0)) {
            call __wasm_call_ctors();
        } else if ((c) == (1)) {
            call push(I64(to_u64(nd_i64())));
            call cbak();
            call popDiscard1();
        } else if ((c) == (2)) {
            call push(I64(to_u64(nd_i64())));
            call hook();
            call popDiscard1();
        }
    }
}
