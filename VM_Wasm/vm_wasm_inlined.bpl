const TWO32: int;
const TWO31: int;
const TWO64: int;
const TWO63: int;

axiom((TWO32) == (4294967296));

axiom((TWO31) == (2147483648));

axiom((TWO64) == (18446744073709551616));

axiom((TWO63) == (9223372036854775808));
function to_u32(x: int) returns (r: int);
function to_u64(x: int) returns (r: int);
function is_u32(x: int) returns (r: bool);
function is_u64(x: int) returns (r: bool);
function i32_signed(x: int) returns (r: int);
function i64_signed(x: int) returns (r: int);

axiom(forall  x:int ::  ((to_u32(x)) == ((x) mod (TWO32))));

axiom(forall  x:int ::  ((to_u64(x)) == ((x) mod (TWO64))));

axiom(forall  x:int ::  (((0) <= (to_u32(x))) && ((to_u32(x)) < (TWO32))));

axiom(forall  x:int ::  (((0) <= (to_u64(x))) && ((to_u64(x)) < (TWO64))));

axiom(forall  x:int ::  ((is_u32(x)) == (((0) <= (x)) && ((x) < (TWO32)))));

axiom(forall  x:int ::  ((is_u64(x)) == (((0) <= (x)) && ((x) < (TWO64)))));

axiom(forall  x:int ::  ((is_u32(x)) ==> ((to_u32(x)) == (x))));

axiom(forall  x:int ::  ((is_u64(x)) ==> ((to_u64(x)) == (x))));

axiom(forall  x:int ::  ((is_u32(x)) ==> ((i32_signed(x)) == (if (x) < (TWO31) then (x) else ((x) - (TWO32))))));

axiom(forall  x:int ::  ((is_u64(x)) ==> ((i64_signed(x)) == (if (x) < (TWO63) then (x) else ((x) - (TWO64))))));
function u32_lt(x: int, y: int) returns (r: bool);
function u64_lt(x: int, y: int) returns (r: bool);
function u32_le(x: int, y: int) returns (r: bool);
function u64_le(x: int, y: int) returns (r: bool);
function u32_gt(x: int, y: int) returns (r: bool);
function u64_gt(x: int, y: int) returns (r: bool);
function u32_ge(x: int, y: int) returns (r: bool);
function u64_ge(x: int, y: int) returns (r: bool);

axiom(forall  x:int, y:int ::  (((is_u32(x)) && (is_u32(y))) ==> ((u32_lt(x, y)) == ((x) < (y)))));

axiom(forall  x:int, y:int ::  (((is_u32(x)) && (is_u32(y))) ==> ((u32_le(x, y)) == ((x) <= (y)))));

axiom(forall  x:int, y:int ::  (((is_u32(x)) && (is_u32(y))) ==> ((u32_gt(x, y)) == ((x) > (y)))));

axiom(forall  x:int, y:int ::  (((is_u32(x)) && (is_u32(y))) ==> ((u32_ge(x, y)) == ((x) >= (y)))));

axiom(forall  x:int, y:int ::  (((is_u64(x)) && (is_u64(y))) ==> ((u64_lt(x, y)) == ((x) < (y)))));

axiom(forall  x:int, y:int ::  (((is_u64(x)) && (is_u64(y))) ==> ((u64_le(x, y)) == ((x) <= (y)))));

axiom(forall  x:int, y:int ::  (((is_u64(x)) && (is_u64(y))) ==> ((u64_gt(x, y)) == ((x) > (y)))));

axiom(forall  x:int, y:int ::  (((is_u64(x)) && (is_u64(y))) ==> ((u64_ge(x, y)) == ((x) >= (y)))));
function int_div_u(x: int, y: int) returns (q: int);

axiom(forall  x:int, y:int ::  ((((x) >= (0)) && ((y) > (0))) ==> (((int_div_u(x, y)) >= (0)) && ((((int_div_u(x, y)) * (y)) <= (x)) && ((x) < (((int_div_u(x, y)) + (1)) * (y)))))));
function int_rem_u(x: int, y: int) : int
{
    (x) - ((int_div_u(x, y)) * (y))
}
function int_div_s(x: int, y: int) : int
{
    if (((x) < (0)) && ((y) >= (0))) || (((x) >= (0)) && ((y) < (0))) then (-(int_div_u(if (x) >= (0) then (x) else (-(x)), if (y) >= (0) then (y) else (-(y))))) else (int_div_u(if (x) >= (0) then (x) else (-(x)), if (y) >= (0) then (y) else (-(y))))
}
function int_rem_s(x: int, y: int) : int
{
    (x) - ((int_div_s(x, y)) * (y))
}
datatype WasmValue {
    Undef(),
    I32(value_i32: int),
    I64(value_i64: int),
    F32(value_f32: real),
    F64(value_f64: real),
    NullFuncRef(),
    NullExternRef(),
    FuncRef(function_index: int),
    ExternRef(reference_id: int)
}

var $stack: [int]WasmValue;
var $sp: int;
var $tmp1: WasmValue;
var $tmp2: WasmValue;
var $tmp3: WasmValue;
var $mem: [int]bv8;
var $mem_pages: int;
procedure {:inline 1} mem_read_u8(a: int) returns (result: int);
ensures result == SW_read_u8($mem, a);
implementation mem_read_u8(a: int) returns (result: int)
{
    result := bv8_to_int($mem[a]);
}

procedure {:inline 1} mem_read_s8(a: int) returns (result: int);
ensures result == SW_read_s8($mem, a);
implementation mem_read_s8(a: int) returns (result: int)
{
    var u: int;
    call u := mem_read_u8(a);
    if ((u) >= (128)) {
        result := (u) - (256);
    } else {
        result := u;
    }
}

procedure {:inline 1} mem_read_u16(a: int) returns (result: int);
ensures result == SW_read_u16($mem, a);
implementation mem_read_u16(a: int) returns (result: int)
{
    var b0: int;
    var b1: int;
    call b0 := mem_read_u8(a);
    call b1 := mem_read_u8((a) + (1));
    result := (b0) + ((256) * (b1));
    assume (((0) <= (result)) && ((result) < (65536)));
}

procedure {:inline 1} mem_read_s16(a: int) returns (result: int);
ensures result == SW_read_s16($mem, a);
implementation mem_read_s16(a: int) returns (result: int)
{
    var u: int;
    call u := mem_read_u16(a);
    if ((u) >= (32768)) {
        result := (u) - (65536);
    } else {
        result := u;
    }
}

procedure {:inline 1} mem_read_u32(a: int) returns (result: int);
ensures result == SW_read_u32($mem, a);
implementation mem_read_u32(a: int) returns (result: int)
{
    result := bv32_to_int(bv24_concat_bv8(bv16_concat_bv8(bv8_concat_bv8($mem[(a) + (3)], $mem[(a) + (2)]), $mem[(a) + (1)]), $mem[a]));
}

procedure {:inline 1} mem_read_s32(a: int) returns (result: int);
ensures result == SW_read_s32($mem, a);
implementation mem_read_s32(a: int) returns (result: int)
{
    var u: int;
    call u := mem_read_u32(a);
    if ((u) >= (2147483648)) {
        result := (u) - (4294967296);
    } else {
        result := u;
    }
}

procedure {:inline 1} mem_read_u64(a: int) returns (result: int);
ensures result == SW_read_u64($mem, a);
implementation mem_read_u64(a: int) returns (result: int)
{
    result := bv64_to_int(bv32_concat_bv32(bv24_concat_bv8(bv16_concat_bv8(bv8_concat_bv8($mem[(a) + (7)], $mem[(a) + (6)]), $mem[(a) + (5)]), $mem[(a) + (4)]), bv24_concat_bv8(bv16_concat_bv8(bv8_concat_bv8($mem[(a) + (3)], $mem[(a) + (2)]), $mem[(a) + (1)]), $mem[a])));
}

procedure {:inline 1} mem_read_s64(a: int) returns (result: int);
ensures result == SW_read_s64($mem, a);
implementation mem_read_s64(a: int) returns (result: int)
{
    var u: int;
    call u := mem_read_u64(a);
    result := u;
}

procedure {:inline 1} mem_write_u8(a: int, v: int);
ensures $mem == SW_write_u8(old($mem), a, v);
modifies $mem;
implementation mem_write_u8(a: int, v: int)
{
    $mem[a] := int_to_bv8(v);
}

procedure {:inline 1} mem_write_u16(a: int, v: int);
ensures $mem == SW_write_u16(old($mem), a, v);
modifies $mem;
implementation mem_write_u16(a: int, v: int)
{
    $mem[a] := bv32_byte0(int_to_bv32(v));
    $mem[(a) + (1)] := bv32_byte1(int_to_bv32(v));
}

procedure {:inline 1} mem_write_u32(a: int, v: int);
ensures $mem == SW_write_u32(old($mem), a, v);
modifies $mem;
implementation mem_write_u32(a: int, v: int)
{
    $mem[a] := bv32_byte0(int_to_bv32(v));
    $mem[(a) + (1)] := bv32_byte1(int_to_bv32(v));
    $mem[(a) + (2)] := bv32_byte2(int_to_bv32(v));
    $mem[(a) + (3)] := bv32_byte3(int_to_bv32(v));
}

procedure {:inline 1} mem_write_u64(a: int, v: int);
ensures $mem == SW_write_u64(old($mem), a, v);
modifies $mem;
implementation mem_write_u64(a: int, v: int)
{
    $mem[a] := bv64_byte0(int_to_bv64(v));
    $mem[(a) + (1)] := bv64_byte1(int_to_bv64(v));
    $mem[(a) + (2)] := bv64_byte2(int_to_bv64(v));
    $mem[(a) + (3)] := bv64_byte3(int_to_bv64(v));
    $mem[(a) + (4)] := bv64_byte4(int_to_bv64(v));
    $mem[(a) + (5)] := bv64_byte5(int_to_bv64(v));
    $mem[(a) + (6)] := bv64_byte6(int_to_bv64(v));
    $mem[(a) + (7)] := bv64_byte7(int_to_bv64(v));
}

procedure {:inline 1} memory_size() returns (result: int);
ensures result == $mem_pages;
implementation memory_size() returns (result: int)
{
    result := $mem_pages;
}

procedure {:inline 1} memory_grow(delta: int) returns (oldSize: int);
ensures oldSize == old($mem_pages);
ensures $mem_pages == old($mem_pages) + delta;
modifies $mem_pages;
implementation memory_grow(delta: int) returns (oldSize: int)
{
    oldSize := $mem_pages;
    $mem_pages := ($mem_pages) + (delta);
}

procedure memory_fill(dst: int, value: int, len: int);
modifies $mem;
requires((len) >= (0));
ensures(forall  a:int :: {$mem[a]} ((((a) >= (dst)) && ((a) < ((dst) + (len)))) ==> (($mem[a]) == (int_to_bv8(value)))));
ensures(forall  a:int :: {$mem[a]} ((((a) < (dst)) || ((a) >= ((dst) + (len)))) ==> (($mem[a]) == (old($mem[a])))));
procedure memory_copy(dst: int, src: int, len: int);
modifies $mem;
requires((len) >= (0));
ensures(forall  a:int :: {$mem[a]} ((((a) >= (dst)) && ((a) < ((dst) + (len)))) ==> (($mem[a]) == (old($mem[(src) + ((a) - (dst))])))));
ensures(forall  a:int :: {$mem[a]} ((((a) < (dst)) || ((a) >= ((dst) + (len)))) ==> (($mem[a]) == (old($mem[a])))));
function {:bvbuiltin "concat"} bv8_concat_bv8(x0: bv8, x1: bv8) returns (result: bv16);
function {:bvbuiltin "concat"} bv16_concat_bv8(x0: bv16, x1: bv8) returns (result: bv24);
function {:bvbuiltin "concat"} bv24_concat_bv8(x0: bv24, x1: bv8) returns (result: bv32);
function {:bvbuiltin "concat"} bv32_concat_bv32(x0: bv32, x1: bv32) returns (result: bv64);
function {:bvbuiltin "(_ int2bv 8)"} int_to_bv8(x0: int) returns (result: bv8);
function {:bvbuiltin "bv2int"} bv8_to_int(x0: bv8) returns (result: int);
function {:bvbuiltin "(_ int2bv 32)"} int_to_bv32(x0: int) returns (result: bv32);
function {:bvbuiltin "bv2int"} bv32_to_int(x0: bv32) returns (result: int);
function {:bvbuiltin "(_ extract 7 0)"} bv32_byte0(x0: bv32) returns (result: bv8);
function {:bvbuiltin "(_ extract 15 8)"} bv32_byte1(x0: bv32) returns (result: bv8);
function {:bvbuiltin "(_ extract 23 16)"} bv32_byte2(x0: bv32) returns (result: bv8);
function {:bvbuiltin "(_ extract 31 24)"} bv32_byte3(x0: bv32) returns (result: bv8);
function {:bvbuiltin "(_ int2bv 64)"} int_to_bv64(x0: int) returns (result: bv64);
function {:bvbuiltin "bv2int"} bv64_to_int(x0: bv64) returns (result: int);
function {:bvbuiltin "(_ extract 7 0)"} bv64_byte0(x0: bv64) returns (result: bv8);
function {:bvbuiltin "(_ extract 15 8)"} bv64_byte1(x0: bv64) returns (result: bv8);
function {:bvbuiltin "(_ extract 23 16)"} bv64_byte2(x0: bv64) returns (result: bv8);
function {:bvbuiltin "(_ extract 31 24)"} bv64_byte3(x0: bv64) returns (result: bv8);
function {:bvbuiltin "(_ extract 39 32)"} bv64_byte4(x0: bv64) returns (result: bv8);
function {:bvbuiltin "(_ extract 47 40)"} bv64_byte5(x0: bv64) returns (result: bv8);
function {:bvbuiltin "(_ extract 55 48)"} bv64_byte6(x0: bv64) returns (result: bv8);
function {:bvbuiltin "(_ extract 63 56)"} bv64_byte7(x0: bv64) returns (result: bv8);
function {:bvbuiltin "bvand"} bv32_and(x0: bv32, x1: bv32) returns (result: bv32);
function {:bvbuiltin "bvor"} bv32_or(x0: bv32, x1: bv32) returns (result: bv32);
function {:bvbuiltin "bvxor"} bv32_xor(x0: bv32, x1: bv32) returns (result: bv32);
function {:bvbuiltin "bvand"} bv64_and(x0: bv64, x1: bv64) returns (result: bv64);
function {:bvbuiltin "bvor"} bv64_or(x0: bv64, x1: bv64) returns (result: bv64);
function {:bvbuiltin "bvxor"} bv64_xor(x0: bv64, x1: bv64) returns (result: bv64);
function {:bvbuiltin "bvshl"} bv32_shl(x0: bv32, x1: bv32) returns (result: bv32);
function {:bvbuiltin "bvlshr"} bv32_shr_u(x0: bv32, x1: bv32) returns (result: bv32);
function {:bvbuiltin "bvashr"} bv32_shr_s(x0: bv32, x1: bv32) returns (result: bv32);
function {:bvbuiltin "bvshl"} bv64_shl(x0: bv64, x1: bv64) returns (result: bv64);
function {:bvbuiltin "bvlshr"} bv64_shr_u(x0: bv64, x1: bv64) returns (result: bv64);
function {:bvbuiltin "bvashr"} bv64_shr_s(x0: bv64, x1: bv64) returns (result: bv64);
procedure {:inline 1} InitRuntime();
ensures $tmp1 == Undef() && $tmp2 == Undef() && $tmp3 == Undef();
modifies $sp;
modifies $tmp1;
modifies $tmp2;
modifies $tmp3;
ensures(($sp) == (0));
ensures((0) <= ($sp));
implementation InitRuntime()
{
    $sp := 0;
    $tmp1 := Undef();
    $tmp2 := Undef();
    $tmp3 := Undef();
}

procedure {:inline 1} push(val: WasmValue);
modifies $sp;
modifies $stack;
requires((0) <= ($sp));
ensures(($sp) == ((old($sp)) + (1)));
ensures $stack == old($stack)[old($sp) := val];

ensures((0) <= ($sp));
implementation push(val: WasmValue)
{
    $stack[$sp] := val;
    $sp := ($sp) + (1);
}

procedure {:inline 1} popToTmp1();
modifies $sp;
modifies $tmp1;
requires(($sp) > (0));
ensures(($sp) == ((old($sp)) - (1)));

ensures(($tmp1) == (old($stack)[(old($sp)) - (1)]));
ensures((0) <= ($sp));
implementation popToTmp1()
{
    $sp := ($sp) - (1);
    $tmp1 := $stack[$sp];
}

procedure {:inline 1} popToTmp2();
modifies $sp;
modifies $tmp2;
requires(($sp) > (0));
ensures(($sp) == ((old($sp)) - (1)));

ensures(($tmp2) == (old($stack)[(old($sp)) - (1)]));
ensures((0) <= ($sp));
implementation popToTmp2()
{
    $sp := ($sp) - (1);
    $tmp2 := $stack[$sp];
}

procedure {:inline 1} popToTmp3();
modifies $sp;
modifies $tmp3;
requires(($sp) > (0));
ensures(($sp) == ((old($sp)) - (1)));

ensures(($tmp3) == (old($stack)[(old($sp)) - (1)]));
ensures((0) <= ($sp));
implementation popToTmp3()
{
    $sp := ($sp) - (1);
    $tmp3 := $stack[$sp];
}

procedure {:inline 1} pop();
modifies $sp;
requires(($sp) > (0));
ensures(($sp) == ((old($sp)) - (1)));
ensures((0) <= ($sp));
implementation pop()
{
    $sp := ($sp) - (1);
}

var $table: [int]WasmValue;
var $table_size: int;
var $table_max: int;
procedure table_get(idx: int) returns (result: WasmValue);
requires((idx) >= (0));
requires((idx) < ($table_size));
ensures((result) == ($table[idx]));
ensures(((result is NullFuncRef) || (result is FuncRef)) || ((result is NullExternRef) || (result is ExternRef)));
procedure {:inline 1} table_set(idx: int, value: WasmValue);
ensures $table == old($table)[idx := value];
modifies $table;
requires(((value is NullFuncRef) || (value is FuncRef)) || ((value is NullExternRef) || (value is ExternRef)));
requires((idx) >= (0));
requires((idx) < ($table_size));
implementation table_set(idx: int, value: WasmValue)
{
    $table[idx] := value;
}

procedure {:inline 1} table_size() returns (result: int);
ensures result == $table_size;
implementation table_size() returns (result: int)
{
    result := $table_size;
}

procedure table_grow(value: WasmValue, delta: int) returns (oldSize: int);
modifies $table;
modifies $table_size;
requires(((value is NullFuncRef) || (value is FuncRef)) || ((value is NullExternRef) || (value is ExternRef)));
requires((delta) >= (0));
ensures(((($table_max) == (-1)) || (((old($table_size)) + (delta)) <= ($table_max))) ==> ((oldSize) == (old($table_size))));
ensures(((($table_max) == (-1)) || (((old($table_size)) + (delta)) <= ($table_max))) ==> (($table_size) == ((old($table_size)) + (delta))));
ensures((!((($table_max) == (-1)) || (((old($table_size)) + (delta)) <= ($table_max)))) ==> ((oldSize) == (-1)));
ensures((!((($table_max) == (-1)) || (((old($table_size)) + (delta)) <= ($table_max)))) ==> (($table_size) == (old($table_size))));




procedure {:inline 1} popDiscard3();
modifies $sp;
requires(($sp) >= (3));
ensures(($sp) == ((old($sp)) - (3)));
ensures((0) <= ($sp));
implementation popDiscard3()
{
    $sp := ($sp) - (3);
}


procedure {:inline 1} popDiscard2();
modifies $sp;
requires(($sp) >= (2));
ensures(($sp) == ((old($sp)) - (2)));
ensures((0) <= ($sp));
implementation popDiscard2()
{
    $sp := ($sp) - (2);
}


procedure {:inline 1} popDiscard5();
modifies $sp;
requires(($sp) >= (5));
ensures(($sp) == ((old($sp)) - (5)));
ensures((0) <= ($sp));
implementation popDiscard5()
{
    $sp := ($sp) - (5);
}


procedure {:inline 1} popDiscard6();
modifies $sp;
requires(($sp) >= (6));
ensures(($sp) == ((old($sp)) - (6)));
ensures((0) <= ($sp));
implementation popDiscard6()
{
    $sp := ($sp) - (6);
}


procedure {:inline 1} popDiscard4();
modifies $sp;
requires(($sp) >= (4));
ensures(($sp) == ((old($sp)) - (4)));
ensures((0) <= ($sp));
implementation popDiscard4()
{
    $sp := ($sp) - (4);
}


procedure {:inline 1} popArgs1() returns (a1: WasmValue);
modifies $sp;
requires(($sp) >= (1));
ensures(($sp) == ((old($sp)) - (1)));
ensures((0) <= ($sp));
ensures((a1) == (old($stack)[(old($sp)) - (1)]));
implementation popArgs1() returns (a1: WasmValue)
{
    $sp := ($sp) - (1);
    a1 := $stack[$sp];
}



function {:inline} SW_read_u8(m: [int]bv8, a: int): int { bv8_to_int(m[a]) }
function {:inline} SW_read_s8(m: [int]bv8, a: int): int { (if SW_read_u8(m, a) >= 128 then SW_read_u8(m, a) - 256 else SW_read_u8(m, a)) }
function {:inline} SW_write_u8(m: [int]bv8, a: int, v: int): [int]bv8 { m[a := int_to_bv8(v)] }
function {:inline} SW_read_u16(m: [int]bv8, a: int): int { SW_read_u8(m, a) + 256 * SW_read_u8(m, a + 1) }
function {:inline} SW_read_s16(m: [int]bv8, a: int): int { (if SW_read_u16(m, a) >= 32768 then SW_read_u16(m, a) - 65536 else SW_read_u16(m, a)) }
function {:inline} SW_write_u16(m: [int]bv8, a: int, v: int): [int]bv8 { m[a := bv32_byte0(int_to_bv32(v))][(a) + (1) := bv32_byte1(int_to_bv32(v))] }
function {:inline} SW_read_u32(m: [int]bv8, a: int): int { bv32_to_int(bv24_concat_bv8(bv16_concat_bv8(bv8_concat_bv8(m[(a) + (3)], m[(a) + (2)]), m[(a) + (1)]), m[a])) }
function {:inline} SW_read_s32(m: [int]bv8, a: int): int { (if SW_read_u32(m, a) >= 2147483648 then SW_read_u32(m, a) - 4294967296 else SW_read_u32(m, a)) }
function {:inline} SW_write_u32(m: [int]bv8, a: int, v: int): [int]bv8 { m[a := bv32_byte0(int_to_bv32(v))][(a) + (1) := bv32_byte1(int_to_bv32(v))][(a) + (2) := bv32_byte2(int_to_bv32(v))][(a) + (3) := bv32_byte3(int_to_bv32(v))] }
function {:inline} SW_read_u64(m: [int]bv8, a: int): int { bv64_to_int(bv32_concat_bv32(bv24_concat_bv8(bv16_concat_bv8(bv8_concat_bv8(m[(a) + (7)], m[(a) + (6)]), m[(a) + (5)]), m[(a) + (4)]), bv24_concat_bv8(bv16_concat_bv8(bv8_concat_bv8(m[(a) + (3)], m[(a) + (2)]), m[(a) + (1)]), m[a]))) }
function {:inline} SW_read_s64(m: [int]bv8, a: int): int { SW_read_u64(m, a) }
function {:inline} SW_write_u64(m: [int]bv8, a: int, v: int): [int]bv8 { m[a := bv64_byte0(int_to_bv64(v))][(a) + (1) := bv64_byte1(int_to_bv64(v))][(a) + (2) := bv64_byte2(int_to_bv64(v))][(a) + (3) := bv64_byte3(int_to_bv64(v))][(a) + (4) := bv64_byte4(int_to_bv64(v))][(a) + (5) := bv64_byte5(int_to_bv64(v))][(a) + (6) := bv64_byte6(int_to_bv64(v))][(a) + (7) := bv64_byte7(int_to_bv64(v))] }

procedure {:inline 1} SW_i32_sub();
modifies $sp, $tmp1, $tmp2, $stack;
requires $sp >= 2;
requires (($stack[$sp - 1]) is I32);
requires (($stack[$sp - 2]) is I32);
requires (is_u32(($stack[$sp - 2])->value_i32));
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) + (-1));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $tmp2 == (old($stack)[old($sp) - 2]);
ensures $stack == (old($stack)[old($sp) - 2 := I32(to_u32(((old($stack)[old($sp) - 2])->value_i32) - ((old($stack)[old($sp) - 1])->value_i32)))]);
implementation SW_i32_sub()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(to_u32(($tmp2->value_i32) - ($tmp1->value_i32))));
}

procedure {:inline 1} SW_i64_store(offset: int) returns (idx: int, store_i: int);
modifies $sp, $tmp2, $tmp1, $mem;
requires $sp >= 2;
requires (($stack[$sp - 2]) is I32);
requires (is_u32(($stack[$sp - 2])->value_i32));
requires (($stack[$sp - 1]) is I64);
requires (is_u64(($stack[$sp - 1])->value_i64));
ensures $sp == (old($sp) - 2);
ensures $tmp2 == (old($stack)[old($sp) - 1]);
ensures $tmp1 == (old($stack)[old($sp) - 2]);
ensures idx == (((old($stack)[old($sp) - 2])->value_i32) + (offset));
ensures store_i == ((old($stack)[old($sp) - 1])->value_i64);
ensures $mem == (SW_write_u64(old($mem), ((old($stack)[old($sp) - 2])->value_i32) + (offset), (old($stack)[old($sp) - 1])->value_i64));
implementation SW_i64_store(offset: int) returns (idx: int, store_i: int)
{
    call popToTmp2();
    call popToTmp1();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
    idx := ($tmp1->value_i32) + (offset);
    assert ($tmp2 is I64);
    assert (is_u64($tmp2->value_i64));
    store_i := $tmp2->value_i64;
    call mem_write_u64(idx, store_i);
}

procedure {:inline 1} SW_i32_add();
modifies $sp, $tmp1, $tmp2, $stack;
requires $sp >= 2;
requires (($stack[$sp - 1]) is I32);
requires (($stack[$sp - 2]) is I32);
requires (is_u32(($stack[$sp - 2])->value_i32));
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) + (-1));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $tmp2 == (old($stack)[old($sp) - 2]);
ensures $stack == (old($stack)[old($sp) - 2 := I32(to_u32(((old($stack)[old($sp) - 2])->value_i32) + ((old($stack)[old($sp) - 1])->value_i32)))]);
implementation SW_i32_add()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(to_u32(($tmp2->value_i32) + ($tmp1->value_i32))));
}

procedure {:inline 1} SW_i32_store(offset: int) returns (idx: int, store_i: int);
modifies $sp, $tmp2, $tmp1, $mem;
requires $sp >= 2;
requires (($stack[$sp - 2]) is I32);
requires (is_u32(($stack[$sp - 2])->value_i32));
requires (($stack[$sp - 1]) is I32);
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) - 2);
ensures $tmp2 == (old($stack)[old($sp) - 1]);
ensures $tmp1 == (old($stack)[old($sp) - 2]);
ensures idx == (((old($stack)[old($sp) - 2])->value_i32) + (offset));
ensures store_i == ((old($stack)[old($sp) - 1])->value_i32);
ensures $mem == (SW_write_u32(old($mem), ((old($stack)[old($sp) - 2])->value_i32) + (offset), (old($stack)[old($sp) - 1])->value_i32));
implementation SW_i32_store(offset: int) returns (idx: int, store_i: int)
{
    call popToTmp2();
    call popToTmp1();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
    idx := ($tmp1->value_i32) + (offset);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    store_i := $tmp2->value_i32;
    call mem_write_u32(idx, store_i);
}

procedure {:inline 1} SW_i64_load(offset: int) returns (idx: int, load_i: int);
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires (($stack[$sp - 1]) is I32);
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) + (0));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures idx == (((old($stack)[old($sp) - 1])->value_i32) + (offset));
ensures load_i == SW_read_s64($mem, idx);
ensures $stack == old($stack)[old($sp) - 1 := I64(to_u64(load_i))];
implementation SW_i64_load(offset: int) returns (idx: int, load_i: int)
{
    call popToTmp1();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
    idx := ($tmp1->value_i32) + (offset);
    call load_i := mem_read_s64(idx);
    call push(I64(to_u64(load_i)));
}

procedure {:inline 1} SW_i64_le_s();
modifies $sp, $tmp1, $tmp2, $stack;
requires $sp >= 2;
requires (($stack[$sp - 1]) is I64);
requires (($stack[$sp - 2]) is I64);
requires (is_u64(($stack[$sp - 2])->value_i64));
requires (is_u64(($stack[$sp - 1])->value_i64));
ensures $sp == (old($sp) + (-1));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $tmp2 == (old($stack)[old($sp) - 2]);
ensures $stack == (old($stack)[old($sp) - 2 := I32(to_u32(if (i64_signed((old($stack)[old($sp) - 2])->value_i64)) <= (i64_signed((old($stack)[old($sp) - 1])->value_i64)) then (1) else (0)))]);
implementation SW_i64_le_s()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I64);
    assert ($tmp2 is I64);
    assert (is_u64($tmp2->value_i64));
    assert (is_u64($tmp1->value_i64));
    call push(I32(to_u32(if (i64_signed($tmp2->value_i64)) <= (i64_signed($tmp1->value_i64)) then (1) else (0))));
}

procedure {:inline 1} SW_i32_and();
modifies $sp, $tmp1, $tmp2, $stack;
requires $sp >= 2;
requires (($stack[$sp - 2]) is I32);
requires (($stack[$sp - 1]) is I32);
requires (is_u32(($stack[$sp - 2])->value_i32));
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) + (-1));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $tmp2 == (old($stack)[old($sp) - 2]);
ensures $stack == (old($stack)[old($sp) - 2 := I32(bv32_to_int(bv32_and(int_to_bv32((old($stack)[old($sp) - 2])->value_i32), int_to_bv32((old($stack)[old($sp) - 1])->value_i32))))]);
implementation SW_i32_and()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp2 is I32);
    assert ($tmp1 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(bv32_to_int(bv32_and(int_to_bv32($tmp2->value_i32), int_to_bv32($tmp1->value_i32)))));
}

procedure {:inline 1} SW_i32_eqz();
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires (($stack[$sp - 1]) is I32);
ensures $sp == (old($sp) + (0));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $stack == (old($stack)[old($sp) - 1 := I32(to_u32(if ((old($stack)[old($sp) - 1])->value_i32) == (0) then (1) else (0)))]);
implementation SW_i32_eqz()
{
    call popToTmp1();
    assert ($tmp1 is I32);
    call push(I32(to_u32(if ($tmp1->value_i32) == (0) then (1) else (0))));
}

procedure {:inline 1} SW_branch_test_i32();
modifies $sp, $tmp1;
requires $sp >= 1;
requires (($stack[$sp - 1]) is I32);
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) - 1);
ensures $tmp1 == (old($stack)[old($sp) - 1]);
implementation SW_branch_test_i32()
{
    call popToTmp1();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
}

procedure {:inline 1} SW_i32_load(offset: int) returns (idx: int, load_i: int);
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires (($stack[$sp - 1]) is I32);
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) + (0));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures idx == (((old($stack)[old($sp) - 1])->value_i32) + (offset));
ensures load_i == SW_read_s32($mem, idx);
ensures $stack == old($stack)[old($sp) - 1 := I32(to_u32(load_i))];
implementation SW_i32_load(offset: int) returns (idx: int, load_i: int)
{
    call popToTmp1();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
    idx := ($tmp1->value_i32) + (offset);
    call load_i := mem_read_s32(idx);
    call push(I32(to_u32(load_i)));
}

procedure {:inline 1} SW_i32_lt_s();
modifies $sp, $tmp1, $tmp2, $stack;
requires $sp >= 2;
requires (($stack[$sp - 1]) is I32);
requires (($stack[$sp - 2]) is I32);
requires (is_u32(($stack[$sp - 2])->value_i32));
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) + (-1));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $tmp2 == (old($stack)[old($sp) - 2]);
ensures $stack == (old($stack)[old($sp) - 2 := I32(to_u32(if (i32_signed((old($stack)[old($sp) - 2])->value_i32)) < (i32_signed((old($stack)[old($sp) - 1])->value_i32)) then (1) else (0)))]);
implementation SW_i32_lt_s()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(to_u32(if (i32_signed($tmp2->value_i32)) < (i32_signed($tmp1->value_i32)) then (1) else (0))));
}

procedure {:inline 1} SW_i32_wrap_i64();
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires (($stack[$sp - 1]) is I64);
requires (is_u64(($stack[$sp - 1])->value_i64));
ensures $sp == (old($sp) + (0));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $stack == (old($stack)[old($sp) - 1 := I32(to_u32((old($stack)[old($sp) - 1])->value_i64))]);
implementation SW_i32_wrap_i64()
{
    call popToTmp1();
    assert ($tmp1 is I64);
    assert (is_u64($tmp1->value_i64));
    call push(I32(to_u32($tmp1->value_i64)));
}

procedure {:inline 1} SW_i64_lt_s();
modifies $sp, $tmp1, $tmp2, $stack;
requires $sp >= 2;
requires (($stack[$sp - 1]) is I64);
requires (($stack[$sp - 2]) is I64);
requires (is_u64(($stack[$sp - 2])->value_i64));
requires (is_u64(($stack[$sp - 1])->value_i64));
ensures $sp == (old($sp) + (-1));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $tmp2 == (old($stack)[old($sp) - 2]);
ensures $stack == (old($stack)[old($sp) - 2 := I32(to_u32(if (i64_signed((old($stack)[old($sp) - 2])->value_i64)) < (i64_signed((old($stack)[old($sp) - 1])->value_i64)) then (1) else (0)))]);
implementation SW_i64_lt_s()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I64);
    assert ($tmp2 is I64);
    assert (is_u64($tmp2->value_i64));
    assert (is_u64($tmp1->value_i64));
    call push(I32(to_u32(if (i64_signed($tmp2->value_i64)) < (i64_signed($tmp1->value_i64)) then (1) else (0))));
}

procedure {:inline 1} SW_i64_shr_s();
modifies $sp, $tmp1, $tmp2, $stack;
requires $sp >= 2;
requires (($stack[$sp - 2]) is I64);
requires (($stack[$sp - 1]) is I64);
requires (is_u64(($stack[$sp - 2])->value_i64));
requires (is_u64(($stack[$sp - 1])->value_i64));
ensures $sp == (old($sp) + (-1));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $tmp2 == (old($stack)[old($sp) - 2]);
ensures $stack == (old($stack)[old($sp) - 2 := I64(bv64_to_int(bv64_shr_s(int_to_bv64((old($stack)[old($sp) - 2])->value_i64), int_to_bv64(((old($stack)[old($sp) - 1])->value_i64) mod (64)))))]);
implementation SW_i64_shr_s()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp2 is I64);
    assert ($tmp1 is I64);
    assert (is_u64($tmp2->value_i64));
    assert (is_u64($tmp1->value_i64));
    call push(I64(bv64_to_int(bv64_shr_s(int_to_bv64($tmp2->value_i64), int_to_bv64(($tmp1->value_i64) mod (64))))));
}

procedure {:inline 1} SW_i64_and();
modifies $sp, $tmp1, $tmp2, $stack;
requires $sp >= 2;
requires (($stack[$sp - 2]) is I64);
requires (($stack[$sp - 1]) is I64);
requires (is_u64(($stack[$sp - 2])->value_i64));
requires (is_u64(($stack[$sp - 1])->value_i64));
ensures $sp == (old($sp) + (-1));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $tmp2 == (old($stack)[old($sp) - 2]);
ensures $stack == (old($stack)[old($sp) - 2 := I64(bv64_to_int(bv64_and(int_to_bv64((old($stack)[old($sp) - 2])->value_i64), int_to_bv64((old($stack)[old($sp) - 1])->value_i64))))]);
implementation SW_i64_and()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp2 is I64);
    assert ($tmp1 is I64);
    assert (is_u64($tmp2->value_i64));
    assert (is_u64($tmp1->value_i64));
    call push(I64(bv64_to_int(bv64_and(int_to_bv64($tmp2->value_i64), int_to_bv64($tmp1->value_i64)))));
}

procedure {:inline 1} SW_i32_eq();
modifies $sp, $tmp1, $tmp2, $stack;
requires $sp >= 2;
requires (($stack[$sp - 1]) is I32);
requires (($stack[$sp - 2]) is I32);
requires (is_u32(($stack[$sp - 2])->value_i32));
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) + (-1));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $tmp2 == (old($stack)[old($sp) - 2]);
ensures $stack == (old($stack)[old($sp) - 2 := I32(to_u32(if ((old($stack)[old($sp) - 2])->value_i32) == ((old($stack)[old($sp) - 1])->value_i32) then (1) else (0)))]);
implementation SW_i32_eq()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(to_u32(if ($tmp2->value_i32) == ($tmp1->value_i32) then (1) else (0))));
}

procedure {:inline 1} SW_select_operands();
modifies $sp, $tmp1, $tmp2, $tmp3;
requires $sp >= 3;
requires (($stack[$sp - 1]) is I32);
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) - 3);
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $tmp2 == (old($stack)[old($sp) - 2]);
ensures $tmp3 == (old($stack)[old($sp) - 3]);
implementation SW_select_operands()
{
    call popToTmp1();
    call popToTmp2();
    call popToTmp3();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
}

procedure {:inline 1} SW_i32_lt_u();
modifies $sp, $tmp1, $tmp2, $stack;
requires $sp >= 2;
requires (($stack[$sp - 1]) is I32);
requires (($stack[$sp - 2]) is I32);
requires (is_u32(($stack[$sp - 2])->value_i32));
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) + (-1));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $tmp2 == (old($stack)[old($sp) - 2]);
ensures $stack == (old($stack)[old($sp) - 2 := I32(to_u32(if u32_lt((old($stack)[old($sp) - 2])->value_i32, (old($stack)[old($sp) - 1])->value_i32) then (1) else (0)))]);
implementation SW_i32_lt_u()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(to_u32(if u32_lt($tmp2->value_i32, $tmp1->value_i32) then (1) else (0))));
}

procedure {:inline 1} SW_i32_load8_u(offset: int) returns (idx: int, load_i: int);
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires (($stack[$sp - 1]) is I32);
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) + (0));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures idx == (((old($stack)[old($sp) - 1])->value_i32) + (offset));
ensures load_i == SW_read_u8($mem, idx);
ensures $stack == old($stack)[old($sp) - 1 := I32(to_u32(load_i))];
implementation SW_i32_load8_u(offset: int) returns (idx: int, load_i: int)
{
    call popToTmp1();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
    idx := ($tmp1->value_i32) + (offset);
    call load_i := mem_read_u8(idx);
    call push(I32(load_i));
}

procedure {:inline 1} SW_i32_shl();
modifies $sp, $tmp1, $tmp2, $stack;
requires $sp >= 2;
requires (($stack[$sp - 2]) is I32);
requires (($stack[$sp - 1]) is I32);
requires (is_u32(($stack[$sp - 2])->value_i32));
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) + (-1));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $tmp2 == (old($stack)[old($sp) - 2]);
ensures $stack == (old($stack)[old($sp) - 2 := I32(bv32_to_int(bv32_shl(int_to_bv32((old($stack)[old($sp) - 2])->value_i32), int_to_bv32(((old($stack)[old($sp) - 1])->value_i32) mod (32)))))]);
implementation SW_i32_shl()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp2 is I32);
    assert ($tmp1 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(bv32_to_int(bv32_shl(int_to_bv32($tmp2->value_i32), int_to_bv32(($tmp1->value_i32) mod (32))))));
}

procedure {:inline 1} SW_i32_shr_s();
modifies $sp, $tmp1, $tmp2, $stack;
requires $sp >= 2;
requires (($stack[$sp - 2]) is I32);
requires (($stack[$sp - 1]) is I32);
requires (is_u32(($stack[$sp - 2])->value_i32));
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) + (-1));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $tmp2 == (old($stack)[old($sp) - 2]);
ensures $stack == (old($stack)[old($sp) - 2 := I32(bv32_to_int(bv32_shr_s(int_to_bv32((old($stack)[old($sp) - 2])->value_i32), int_to_bv32(((old($stack)[old($sp) - 1])->value_i32) mod (32)))))]);
implementation SW_i32_shr_s()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp2 is I32);
    assert ($tmp1 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(bv32_to_int(bv32_shr_s(int_to_bv32($tmp2->value_i32), int_to_bv32(($tmp1->value_i32) mod (32))))));
}

procedure {:inline 1} SW_i32_ne();
modifies $sp, $tmp1, $tmp2, $stack;
requires $sp >= 2;
requires (($stack[$sp - 1]) is I32);
requires (($stack[$sp - 2]) is I32);
requires (is_u32(($stack[$sp - 2])->value_i32));
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) + (-1));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $tmp2 == (old($stack)[old($sp) - 2]);
ensures $stack == (old($stack)[old($sp) - 2 := I32(to_u32(if ((old($stack)[old($sp) - 2])->value_i32) != ((old($stack)[old($sp) - 1])->value_i32) then (1) else (0)))]);
implementation SW_i32_ne()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(to_u32(if ($tmp2->value_i32) != ($tmp1->value_i32) then (1) else (0))));
}

procedure {:inline 1} SW_i32_store8(offset: int) returns (idx: int, store_i: int);
modifies $sp, $tmp2, $tmp1, $mem;
requires $sp >= 2;
requires (($stack[$sp - 2]) is I32);
requires (is_u32(($stack[$sp - 2])->value_i32));
requires (($stack[$sp - 1]) is I32);
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) - 2);
ensures $tmp2 == (old($stack)[old($sp) - 1]);
ensures $tmp1 == (old($stack)[old($sp) - 2]);
ensures idx == (((old($stack)[old($sp) - 2])->value_i32) + (offset));
ensures store_i == ((old($stack)[old($sp) - 1])->value_i32);
ensures $mem == (SW_write_u8(old($mem), ((old($stack)[old($sp) - 2])->value_i32) + (offset), (old($stack)[old($sp) - 1])->value_i32));
implementation SW_i32_store8(offset: int) returns (idx: int, store_i: int)
{
    call popToTmp2();
    call popToTmp1();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
    idx := ($tmp1->value_i32) + (offset);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    store_i := $tmp2->value_i32;
    call mem_write_u8(idx, store_i);
}

procedure {:inline 1} SW_i64_ne();
modifies $sp, $tmp1, $tmp2, $stack;
requires $sp >= 2;
requires (($stack[$sp - 1]) is I64);
requires (($stack[$sp - 2]) is I64);
requires (is_u64(($stack[$sp - 2])->value_i64));
requires (is_u64(($stack[$sp - 1])->value_i64));
ensures $sp == (old($sp) + (-1));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $tmp2 == (old($stack)[old($sp) - 2]);
ensures $stack == (old($stack)[old($sp) - 2 := I32(to_u32(if ((old($stack)[old($sp) - 2])->value_i64) != ((old($stack)[old($sp) - 1])->value_i64) then (1) else (0)))]);
implementation SW_i64_ne()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I64);
    assert ($tmp2 is I64);
    assert (is_u64($tmp2->value_i64));
    assert (is_u64($tmp1->value_i64));
    call push(I32(to_u32(if ($tmp2->value_i64) != ($tmp1->value_i64) then (1) else (0))));
}

procedure {:inline 1} SW_i64_extend_i32_u();
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires (($stack[$sp - 1]) is I32);
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) + (0));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $stack == (old($stack)[old($sp) - 1 := I64((old($stack)[old($sp) - 1])->value_i32)]);
implementation SW_i64_extend_i32_u()
{
    call popToTmp1();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
    call push(I64($tmp1->value_i32));
}

procedure {:inline 1} SW_i64_shl();
modifies $sp, $tmp1, $tmp2, $stack;
requires $sp >= 2;
requires (($stack[$sp - 2]) is I64);
requires (($stack[$sp - 1]) is I64);
requires (is_u64(($stack[$sp - 2])->value_i64));
requires (is_u64(($stack[$sp - 1])->value_i64));
ensures $sp == (old($sp) + (-1));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $tmp2 == (old($stack)[old($sp) - 2]);
ensures $stack == (old($stack)[old($sp) - 2 := I64(bv64_to_int(bv64_shl(int_to_bv64((old($stack)[old($sp) - 2])->value_i64), int_to_bv64(((old($stack)[old($sp) - 1])->value_i64) mod (64)))))]);
implementation SW_i64_shl()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp2 is I64);
    assert ($tmp1 is I64);
    assert (is_u64($tmp2->value_i64));
    assert (is_u64($tmp1->value_i64));
    call push(I64(bv64_to_int(bv64_shl(int_to_bv64($tmp2->value_i64), int_to_bv64(($tmp1->value_i64) mod (64))))));
}

procedure {:inline 1} SW_i64_add();
modifies $sp, $tmp1, $tmp2, $stack;
requires $sp >= 2;
requires (($stack[$sp - 1]) is I64);
requires (($stack[$sp - 2]) is I64);
requires (is_u64(($stack[$sp - 2])->value_i64));
requires (is_u64(($stack[$sp - 1])->value_i64));
ensures $sp == (old($sp) + (-1));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $tmp2 == (old($stack)[old($sp) - 2]);
ensures $stack == (old($stack)[old($sp) - 2 := I64(to_u64(((old($stack)[old($sp) - 2])->value_i64) + ((old($stack)[old($sp) - 1])->value_i64)))]);
implementation SW_i64_add()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I64);
    assert ($tmp2 is I64);
    assert (is_u64($tmp2->value_i64));
    assert (is_u64($tmp1->value_i64));
    call push(I64(to_u64(($tmp2->value_i64) + ($tmp1->value_i64))));
}

procedure {:inline 1} SW_i64_le_u();
modifies $sp, $tmp1, $tmp2, $stack;
requires $sp >= 2;
requires (($stack[$sp - 1]) is I64);
requires (($stack[$sp - 2]) is I64);
requires (is_u64(($stack[$sp - 2])->value_i64));
requires (is_u64(($stack[$sp - 1])->value_i64));
ensures $sp == (old($sp) + (-1));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $tmp2 == (old($stack)[old($sp) - 2]);
ensures $stack == (old($stack)[old($sp) - 2 := I32(to_u32(if u64_le((old($stack)[old($sp) - 2])->value_i64, (old($stack)[old($sp) - 1])->value_i64) then (1) else (0)))]);
implementation SW_i64_le_u()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I64);
    assert ($tmp2 is I64);
    assert (is_u64($tmp2->value_i64));
    assert (is_u64($tmp1->value_i64));
    call push(I32(to_u32(if u64_le($tmp2->value_i64, $tmp1->value_i64) then (1) else (0))));
}

procedure {:inline 1} SW_i64_shr_u();
modifies $sp, $tmp1, $tmp2, $stack;
requires $sp >= 2;
requires (($stack[$sp - 2]) is I64);
requires (($stack[$sp - 1]) is I64);
requires (is_u64(($stack[$sp - 2])->value_i64));
requires (is_u64(($stack[$sp - 1])->value_i64));
ensures $sp == (old($sp) + (-1));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $tmp2 == (old($stack)[old($sp) - 2]);
ensures $stack == (old($stack)[old($sp) - 2 := I64(bv64_to_int(bv64_shr_u(int_to_bv64((old($stack)[old($sp) - 2])->value_i64), int_to_bv64(((old($stack)[old($sp) - 1])->value_i64) mod (64)))))]);
implementation SW_i64_shr_u()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp2 is I64);
    assert ($tmp1 is I64);
    assert (is_u64($tmp2->value_i64));
    assert (is_u64($tmp1->value_i64));
    call push(I64(bv64_to_int(bv64_shr_u(int_to_bv64($tmp2->value_i64), int_to_bv64(($tmp1->value_i64) mod (64))))));
}

procedure {:inline 1} SW_i64_eq();
modifies $sp, $tmp1, $tmp2, $stack;
requires $sp >= 2;
requires (($stack[$sp - 1]) is I64);
requires (($stack[$sp - 2]) is I64);
requires (is_u64(($stack[$sp - 2])->value_i64));
requires (is_u64(($stack[$sp - 1])->value_i64));
ensures $sp == (old($sp) + (-1));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $tmp2 == (old($stack)[old($sp) - 2]);
ensures $stack == (old($stack)[old($sp) - 2 := I32(to_u32(if ((old($stack)[old($sp) - 2])->value_i64) == ((old($stack)[old($sp) - 1])->value_i64) then (1) else (0)))]);
implementation SW_i64_eq()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I64);
    assert ($tmp2 is I64);
    assert (is_u64($tmp2->value_i64));
    assert (is_u64($tmp1->value_i64));
    call push(I32(to_u32(if ($tmp2->value_i64) == ($tmp1->value_i64) then (1) else (0))));
}

procedure {:inline 1} SW_i32_mul();
modifies $sp, $tmp1, $tmp2, $stack;
requires $sp >= 2;
requires (($stack[$sp - 1]) is I32);
requires (($stack[$sp - 2]) is I32);
requires (is_u32(($stack[$sp - 2])->value_i32));
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) + (-1));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $tmp2 == (old($stack)[old($sp) - 2]);
ensures $stack == (old($stack)[old($sp) - 2 := I32(to_u32(((old($stack)[old($sp) - 2])->value_i32) * ((old($stack)[old($sp) - 1])->value_i32)))]);
implementation SW_i32_mul()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(to_u32(($tmp2->value_i32) * ($tmp1->value_i32))));
}

procedure {:inline 1} SW_i64_extend_i32_s();
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires (($stack[$sp - 1]) is I32);
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) + (0));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $stack == (old($stack)[old($sp) - 1 := I64(to_u64(i32_signed((old($stack)[old($sp) - 1])->value_i32)))]);
implementation SW_i64_extend_i32_s()
{
    call popToTmp1();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
    call push(I64(to_u64(i32_signed($tmp1->value_i32))));
}

procedure {:inline 1} SW_i64_gt_u();
modifies $sp, $tmp1, $tmp2, $stack;
requires $sp >= 2;
requires (($stack[$sp - 1]) is I64);
requires (($stack[$sp - 2]) is I64);
requires (is_u64(($stack[$sp - 2])->value_i64));
requires (is_u64(($stack[$sp - 1])->value_i64));
ensures $sp == (old($sp) + (-1));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $tmp2 == (old($stack)[old($sp) - 2]);
ensures $stack == (old($stack)[old($sp) - 2 := I32(to_u32(if u64_gt((old($stack)[old($sp) - 2])->value_i64, (old($stack)[old($sp) - 1])->value_i64) then (1) else (0)))]);
implementation SW_i64_gt_u()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I64);
    assert ($tmp2 is I64);
    assert (is_u64($tmp2->value_i64));
    assert (is_u64($tmp1->value_i64));
    call push(I32(to_u32(if u64_gt($tmp2->value_i64, $tmp1->value_i64) then (1) else (0))));
}

procedure {:inline 1} SW_i64_div_u();
modifies $sp, $tmp1, $tmp2, $stack;
requires $sp >= 2;
requires (($stack[$sp - 1]) is I64);
requires (($stack[$sp - 2]) is I64);
requires (is_u64(($stack[$sp - 2])->value_i64));
requires (is_u64(($stack[$sp - 1])->value_i64));
requires ((($stack[$sp - 1])->value_i64) != (0));
ensures $sp == (old($sp) + (-1));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $tmp2 == (old($stack)[old($sp) - 2]);
ensures $stack == (old($stack)[old($sp) - 2 := I64(to_u64(int_div_u((old($stack)[old($sp) - 2])->value_i64, (old($stack)[old($sp) - 1])->value_i64)))]);
implementation SW_i64_div_u()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I64);
    assert ($tmp2 is I64);
    assert (is_u64($tmp2->value_i64));
    assert (is_u64($tmp1->value_i64));
    assert (($tmp1->value_i64) != (0));
    call push(I64(to_u64(int_div_u($tmp2->value_i64, $tmp1->value_i64))));
}

procedure {:inline 1} SW_i64_rem_u();
modifies $sp, $tmp1, $tmp2, $stack;
requires $sp >= 2;
requires (($stack[$sp - 1]) is I64);
requires (($stack[$sp - 2]) is I64);
requires (is_u64(($stack[$sp - 2])->value_i64));
requires (is_u64(($stack[$sp - 1])->value_i64));
requires ((($stack[$sp - 1])->value_i64) != (0));
ensures $sp == (old($sp) + (-1));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $tmp2 == (old($stack)[old($sp) - 2]);
ensures $stack == (old($stack)[old($sp) - 2 := I64(to_u64(int_rem_u((old($stack)[old($sp) - 2])->value_i64, (old($stack)[old($sp) - 1])->value_i64)))]);
implementation SW_i64_rem_u()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I64);
    assert ($tmp2 is I64);
    assert (is_u64($tmp2->value_i64));
    assert (is_u64($tmp1->value_i64));
    assert (($tmp1->value_i64) != (0));
    call push(I64(to_u64(int_rem_u($tmp2->value_i64, $tmp1->value_i64))));
}

procedure {:inline 1} SW_select();
modifies $sp, $stack, $tmp1, $tmp2, $tmp3;
requires $sp >= 3;
requires $stack[$sp - 1] is I32;
requires is_u32($stack[$sp - 1]->value_i32);
ensures $sp == old($sp) - 2;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $tmp3 == old($stack)[old($sp) - 3];
ensures $stack == old($stack)[old($sp) - 3 :=
    (if old($stack)[old($sp) - 1]->value_i32 != 0
     then old($stack)[old($sp) - 3] else old($stack)[old($sp) - 2])];
implementation SW_select()
{
    call SW_select_operands();
    if (($tmp1->value_i32) != (0)) {
        call push($tmp3);
    } else {
        call push($tmp2);
    }
}


procedure {:inline 1} popDiscard1();
modifies $sp;
requires(($sp) >= (1));
ensures(($sp) == ((old($sp)) - (1)));
ensures((0) <= ($sp));
implementation popDiscard1()
{
    $sp := ($sp) - (1);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_mem_read_u8();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_mem_read_u8()
{
    var arg_a: int;
    var arg_result: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max, arg_a;
    call arg_result := mem_read_u8(arg_a);
    assert arg_result == SW_read_u8($mem, arg_a);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_mem_read_s8();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_mem_read_s8()
{
    var arg_a: int;
    var arg_result: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max, arg_a;
    call arg_result := mem_read_s8(arg_a);
    assert arg_result == SW_read_s8($mem, arg_a);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_mem_read_u16();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_mem_read_u16()
{
    var arg_a: int;
    var arg_result: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max, arg_a;
    call arg_result := mem_read_u16(arg_a);
    assert arg_result == SW_read_u16($mem, arg_a);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_mem_read_s16();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_mem_read_s16()
{
    var arg_a: int;
    var arg_result: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max, arg_a;
    call arg_result := mem_read_s16(arg_a);
    assert arg_result == SW_read_s16($mem, arg_a);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_mem_read_u32();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_mem_read_u32()
{
    var arg_a: int;
    var arg_result: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max, arg_a;
    call arg_result := mem_read_u32(arg_a);
    assert arg_result == SW_read_u32($mem, arg_a);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_mem_read_s32();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_mem_read_s32()
{
    var arg_a: int;
    var arg_result: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max, arg_a;
    call arg_result := mem_read_s32(arg_a);
    assert arg_result == SW_read_s32($mem, arg_a);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_mem_read_u64();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_mem_read_u64()
{
    var arg_a: int;
    var arg_result: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max, arg_a;
    call arg_result := mem_read_u64(arg_a);
    assert arg_result == SW_read_u64($mem, arg_a);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_mem_read_s64();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_mem_read_s64()
{
    var arg_a: int;
    var arg_result: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max, arg_a;
    call arg_result := mem_read_s64(arg_a);
    assert arg_result == SW_read_s64($mem, arg_a);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_mem_write_u8();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_mem_write_u8()
{
    var arg_a: int;
    var arg_v: int;
    var before_mem: [int]bv8;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max, arg_a, arg_v;
    before_mem := $mem;
    call mem_write_u8(arg_a, arg_v);
    assert $mem == SW_write_u8((before_mem), arg_a, arg_v);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_mem_write_u16();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_mem_write_u16()
{
    var arg_a: int;
    var arg_v: int;
    var before_mem: [int]bv8;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max, arg_a, arg_v;
    before_mem := $mem;
    call mem_write_u16(arg_a, arg_v);
    assert $mem == SW_write_u16((before_mem), arg_a, arg_v);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_mem_write_u32();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_mem_write_u32()
{
    var arg_a: int;
    var arg_v: int;
    var before_mem: [int]bv8;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max, arg_a, arg_v;
    before_mem := $mem;
    call mem_write_u32(arg_a, arg_v);
    assert $mem == SW_write_u32((before_mem), arg_a, arg_v);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_mem_write_u64();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_mem_write_u64()
{
    var arg_a: int;
    var arg_v: int;
    var before_mem: [int]bv8;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max, arg_a, arg_v;
    before_mem := $mem;
    call mem_write_u64(arg_a, arg_v);
    assert $mem == SW_write_u64((before_mem), arg_a, arg_v);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_memory_size();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_memory_size()
{
    var arg_result: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    call arg_result := memory_size();
    assert arg_result == $mem_pages;
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_memory_grow();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_memory_grow()
{
    var arg_delta: int;
    var arg_oldSize: int;
    var before_mem_pages: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max, arg_delta;
    before_mem_pages := $mem_pages;
    call arg_oldSize := memory_grow(arg_delta);
    assert arg_oldSize == (before_mem_pages);
    assert $mem_pages == (before_mem_pages) + arg_delta;
}

// TRUSTED ABSTRACT SPECIFICATION: checks contract use only; no implementation proof.
procedure VM_Assumption_memory_fill();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Assumption_memory_fill()
{
    var arg_dst: int;
    var arg_value: int;
    var arg_len: int;
    var before_mem: [int]bv8;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max, arg_dst, arg_value, arg_len;
    assume ((arg_len) >= (0));
    before_mem := $mem;
    call memory_fill(arg_dst, arg_value, arg_len);
    assert (forall  a:int :: {$mem[a]} ((((a) >= (arg_dst)) && ((a) < ((arg_dst) + (arg_len)))) ==> (($mem[a]) == (int_to_bv8(arg_value)))));
    assert (forall  a:int :: {$mem[a]} ((((a) < (arg_dst)) || ((a) >= ((arg_dst) + (arg_len)))) ==> (($mem[a]) == ((before_mem[a])))));
}

// TRUSTED ABSTRACT SPECIFICATION: checks contract use only; no implementation proof.
procedure VM_Assumption_memory_copy();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Assumption_memory_copy()
{
    var arg_dst: int;
    var arg_src: int;
    var arg_len: int;
    var before_mem: [int]bv8;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max, arg_dst, arg_src, arg_len;
    assume ((arg_len) >= (0));
    before_mem := $mem;
    call memory_copy(arg_dst, arg_src, arg_len);
    assert (forall  a:int :: {$mem[a]} ((((a) >= (arg_dst)) && ((a) < ((arg_dst) + (arg_len)))) ==> (($mem[a]) == ((before_mem[(arg_src) + ((a) - (arg_dst))])))));
    assert (forall  a:int :: {$mem[a]} ((((a) < (arg_dst)) || ((a) >= ((arg_dst) + (arg_len)))) ==> (($mem[a]) == ((before_mem[a])))));
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_InitRuntime();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_InitRuntime()
{
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    call InitRuntime();
    assert $tmp1 == Undef() && $tmp2 == Undef() && $tmp3 == Undef();
    assert (($sp) == (0));
    assert ((0) <= ($sp));
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_push();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_push()
{
    var arg_val: WasmValue;
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max, arg_val;
    assume ((0) <= ($sp));
    before_stack := $stack;
    before_sp := $sp;
    call push(arg_val);
    assert (($sp) == (((before_sp)) + (1)));
    assert $stack == (before_stack)[(before_sp) := arg_val];
    assert ((0) <= ($sp));
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_popToTmp1();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_popToTmp1()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume (($sp) > (0));
    before_stack := $stack;
    before_sp := $sp;
    call popToTmp1();
    assert (($sp) == (((before_sp)) - (1)));
    assert (($tmp1) == ((before_stack)[((before_sp)) - (1)]));
    assert ((0) <= ($sp));
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_popToTmp2();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_popToTmp2()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume (($sp) > (0));
    before_stack := $stack;
    before_sp := $sp;
    call popToTmp2();
    assert (($sp) == (((before_sp)) - (1)));
    assert (($tmp2) == ((before_stack)[((before_sp)) - (1)]));
    assert ((0) <= ($sp));
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_popToTmp3();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_popToTmp3()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume (($sp) > (0));
    before_stack := $stack;
    before_sp := $sp;
    call popToTmp3();
    assert (($sp) == (((before_sp)) - (1)));
    assert (($tmp3) == ((before_stack)[((before_sp)) - (1)]));
    assert ((0) <= ($sp));
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_pop();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_pop()
{
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume (($sp) > (0));
    before_sp := $sp;
    call pop();
    assert (($sp) == (((before_sp)) - (1)));
    assert ((0) <= ($sp));
}

// TRUSTED ABSTRACT SPECIFICATION: checks contract use only; no implementation proof.
procedure VM_Assumption_table_get();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Assumption_table_get()
{
    var arg_idx: int;
    var arg_result: WasmValue;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max, arg_idx;
    assume ((arg_idx) >= (0));
    assume ((arg_idx) < ($table_size));
    call arg_result := table_get(arg_idx);
    assert ((arg_result) == ($table[arg_idx]));
    assert (((arg_result is NullFuncRef) || (arg_result is FuncRef)) || ((arg_result is NullExternRef) || (arg_result is ExternRef)));
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_table_set();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_table_set()
{
    var arg_idx: int;
    var arg_value: WasmValue;
    var before_table: [int]WasmValue;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max, arg_idx, arg_value;
    assume (((arg_value is NullFuncRef) || (arg_value is FuncRef)) || ((arg_value is NullExternRef) || (arg_value is ExternRef)));
    assume ((arg_idx) >= (0));
    assume ((arg_idx) < ($table_size));
    before_table := $table;
    call table_set(arg_idx, arg_value);
    assert $table == (before_table)[arg_idx := arg_value];
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_table_size();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_table_size()
{
    var arg_result: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    call arg_result := table_size();
    assert arg_result == $table_size;
}

// TRUSTED ABSTRACT SPECIFICATION: checks contract use only; no implementation proof.
procedure VM_Assumption_table_grow();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Assumption_table_grow()
{
    var arg_value: WasmValue;
    var arg_delta: int;
    var arg_oldSize: int;
    var before_table_size: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max, arg_value, arg_delta;
    assume (((arg_value is NullFuncRef) || (arg_value is FuncRef)) || ((arg_value is NullExternRef) || (arg_value is ExternRef)));
    assume ((arg_delta) >= (0));
    before_table_size := $table_size;
    call arg_oldSize := table_grow(arg_value, arg_delta);
    assert (((($table_max) == (-1)) || ((((before_table_size)) + (arg_delta)) <= ($table_max))) ==> ((arg_oldSize) == ((before_table_size))));
    assert (((($table_max) == (-1)) || ((((before_table_size)) + (arg_delta)) <= ($table_max))) ==> (($table_size) == (((before_table_size)) + (arg_delta))));
    assert ((!((($table_max) == (-1)) || ((((before_table_size)) + (arg_delta)) <= ($table_max)))) ==> ((arg_oldSize) == (-1)));
    assert ((!((($table_max) == (-1)) || ((((before_table_size)) + (arg_delta)) <= ($table_max)))) ==> (($table_size) == ((before_table_size))));
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_popDiscard3();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_popDiscard3()
{
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume (($sp) >= (3));
    before_sp := $sp;
    call popDiscard3();
    assert (($sp) == (((before_sp)) - (3)));
    assert ((0) <= ($sp));
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_popDiscard2();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_popDiscard2()
{
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume (($sp) >= (2));
    before_sp := $sp;
    call popDiscard2();
    assert (($sp) == (((before_sp)) - (2)));
    assert ((0) <= ($sp));
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_popDiscard5();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_popDiscard5()
{
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume (($sp) >= (5));
    before_sp := $sp;
    call popDiscard5();
    assert (($sp) == (((before_sp)) - (5)));
    assert ((0) <= ($sp));
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_popDiscard6();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_popDiscard6()
{
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume (($sp) >= (6));
    before_sp := $sp;
    call popDiscard6();
    assert (($sp) == (((before_sp)) - (6)));
    assert ((0) <= ($sp));
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_popDiscard4();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_popDiscard4()
{
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume (($sp) >= (4));
    before_sp := $sp;
    call popDiscard4();
    assert (($sp) == (((before_sp)) - (4)));
    assert ((0) <= ($sp));
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_popArgs1();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_popArgs1()
{
    var arg_a1: WasmValue;
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume (($sp) >= (1));
    before_stack := $stack;
    before_sp := $sp;
    call arg_a1 := popArgs1();
    assert (($sp) == (((before_sp)) - (1)));
    assert ((0) <= ($sp));
    assert ((arg_a1) == ((before_stack)[((before_sp)) - (1)]));
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i32_sub();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i32_sub()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume $sp >= 2;
    assume (($stack[$sp - 1]) is I32);
    assume (($stack[$sp - 2]) is I32);
    assume (is_u32(($stack[$sp - 2])->value_i32));
    assume (is_u32(($stack[$sp - 1])->value_i32));
    before_stack := $stack;
    before_sp := $sp;
    call SW_i32_sub();
    assert $sp == ((before_sp) + (-1));
    assert $tmp1 == ((before_stack)[(before_sp) - 1]);
    assert $tmp2 == ((before_stack)[(before_sp) - 2]);
    assert $stack == ((before_stack)[(before_sp) - 2 := I32(to_u32((((before_stack)[(before_sp) - 2])->value_i32) - (((before_stack)[(before_sp) - 1])->value_i32)))]);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i64_store();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i64_store()
{
    var arg_offset: int;
    var arg_idx: int;
    var arg_store_i: int;
    var before_stack: [int]WasmValue;
    var before_sp: int;
    var before_mem: [int]bv8;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max, arg_offset;
    assume $sp >= 2;
    assume (($stack[$sp - 2]) is I32);
    assume (is_u32(($stack[$sp - 2])->value_i32));
    assume (($stack[$sp - 1]) is I64);
    assume (is_u64(($stack[$sp - 1])->value_i64));
    before_stack := $stack;
    before_sp := $sp;
    before_mem := $mem;
    call arg_idx, arg_store_i := SW_i64_store(arg_offset);
    assert $sp == ((before_sp) - 2);
    assert $tmp2 == ((before_stack)[(before_sp) - 1]);
    assert $tmp1 == ((before_stack)[(before_sp) - 2]);
    assert arg_idx == ((((before_stack)[(before_sp) - 2])->value_i32) + (arg_offset));
    assert arg_store_i == (((before_stack)[(before_sp) - 1])->value_i64);
    assert $mem == (SW_write_u64((before_mem), (((before_stack)[(before_sp) - 2])->value_i32) + (arg_offset), ((before_stack)[(before_sp) - 1])->value_i64));
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i32_add();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i32_add()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume $sp >= 2;
    assume (($stack[$sp - 1]) is I32);
    assume (($stack[$sp - 2]) is I32);
    assume (is_u32(($stack[$sp - 2])->value_i32));
    assume (is_u32(($stack[$sp - 1])->value_i32));
    before_stack := $stack;
    before_sp := $sp;
    call SW_i32_add();
    assert $sp == ((before_sp) + (-1));
    assert $tmp1 == ((before_stack)[(before_sp) - 1]);
    assert $tmp2 == ((before_stack)[(before_sp) - 2]);
    assert $stack == ((before_stack)[(before_sp) - 2 := I32(to_u32((((before_stack)[(before_sp) - 2])->value_i32) + (((before_stack)[(before_sp) - 1])->value_i32)))]);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i32_store();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i32_store()
{
    var arg_offset: int;
    var arg_idx: int;
    var arg_store_i: int;
    var before_stack: [int]WasmValue;
    var before_sp: int;
    var before_mem: [int]bv8;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max, arg_offset;
    assume $sp >= 2;
    assume (($stack[$sp - 2]) is I32);
    assume (is_u32(($stack[$sp - 2])->value_i32));
    assume (($stack[$sp - 1]) is I32);
    assume (is_u32(($stack[$sp - 1])->value_i32));
    before_stack := $stack;
    before_sp := $sp;
    before_mem := $mem;
    call arg_idx, arg_store_i := SW_i32_store(arg_offset);
    assert $sp == ((before_sp) - 2);
    assert $tmp2 == ((before_stack)[(before_sp) - 1]);
    assert $tmp1 == ((before_stack)[(before_sp) - 2]);
    assert arg_idx == ((((before_stack)[(before_sp) - 2])->value_i32) + (arg_offset));
    assert arg_store_i == (((before_stack)[(before_sp) - 1])->value_i32);
    assert $mem == (SW_write_u32((before_mem), (((before_stack)[(before_sp) - 2])->value_i32) + (arg_offset), ((before_stack)[(before_sp) - 1])->value_i32));
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i64_load();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i64_load()
{
    var arg_offset: int;
    var arg_idx: int;
    var arg_load_i: int;
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max, arg_offset;
    assume $sp >= 1;
    assume (($stack[$sp - 1]) is I32);
    assume (is_u32(($stack[$sp - 1])->value_i32));
    before_stack := $stack;
    before_sp := $sp;
    call arg_idx, arg_load_i := SW_i64_load(arg_offset);
    assert $sp == ((before_sp) + (0));
    assert $tmp1 == ((before_stack)[(before_sp) - 1]);
    assert arg_idx == ((((before_stack)[(before_sp) - 1])->value_i32) + (arg_offset));
    assert arg_load_i == SW_read_s64($mem, arg_idx);
    assert $stack == (before_stack)[(before_sp) - 1 := I64(to_u64(arg_load_i))];
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i64_le_s();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i64_le_s()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume $sp >= 2;
    assume (($stack[$sp - 1]) is I64);
    assume (($stack[$sp - 2]) is I64);
    assume (is_u64(($stack[$sp - 2])->value_i64));
    assume (is_u64(($stack[$sp - 1])->value_i64));
    before_stack := $stack;
    before_sp := $sp;
    call SW_i64_le_s();
    assert $sp == ((before_sp) + (-1));
    assert $tmp1 == ((before_stack)[(before_sp) - 1]);
    assert $tmp2 == ((before_stack)[(before_sp) - 2]);
    assert $stack == ((before_stack)[(before_sp) - 2 := I32(to_u32(if (i64_signed(((before_stack)[(before_sp) - 2])->value_i64)) <= (i64_signed(((before_stack)[(before_sp) - 1])->value_i64)) then (1) else (0)))]);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i32_and();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i32_and()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume $sp >= 2;
    assume (($stack[$sp - 2]) is I32);
    assume (($stack[$sp - 1]) is I32);
    assume (is_u32(($stack[$sp - 2])->value_i32));
    assume (is_u32(($stack[$sp - 1])->value_i32));
    before_stack := $stack;
    before_sp := $sp;
    call SW_i32_and();
    assert $sp == ((before_sp) + (-1));
    assert $tmp1 == ((before_stack)[(before_sp) - 1]);
    assert $tmp2 == ((before_stack)[(before_sp) - 2]);
    assert $stack == ((before_stack)[(before_sp) - 2 := I32(bv32_to_int(bv32_and(int_to_bv32(((before_stack)[(before_sp) - 2])->value_i32), int_to_bv32(((before_stack)[(before_sp) - 1])->value_i32))))]);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i32_eqz();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i32_eqz()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume $sp >= 1;
    assume (($stack[$sp - 1]) is I32);
    before_stack := $stack;
    before_sp := $sp;
    call SW_i32_eqz();
    assert $sp == ((before_sp) + (0));
    assert $tmp1 == ((before_stack)[(before_sp) - 1]);
    assert $stack == ((before_stack)[(before_sp) - 1 := I32(to_u32(if (((before_stack)[(before_sp) - 1])->value_i32) == (0) then (1) else (0)))]);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_branch_test_i32();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_branch_test_i32()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume $sp >= 1;
    assume (($stack[$sp - 1]) is I32);
    assume (is_u32(($stack[$sp - 1])->value_i32));
    before_stack := $stack;
    before_sp := $sp;
    call SW_branch_test_i32();
    assert $sp == ((before_sp) - 1);
    assert $tmp1 == ((before_stack)[(before_sp) - 1]);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i32_load();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i32_load()
{
    var arg_offset: int;
    var arg_idx: int;
    var arg_load_i: int;
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max, arg_offset;
    assume $sp >= 1;
    assume (($stack[$sp - 1]) is I32);
    assume (is_u32(($stack[$sp - 1])->value_i32));
    before_stack := $stack;
    before_sp := $sp;
    call arg_idx, arg_load_i := SW_i32_load(arg_offset);
    assert $sp == ((before_sp) + (0));
    assert $tmp1 == ((before_stack)[(before_sp) - 1]);
    assert arg_idx == ((((before_stack)[(before_sp) - 1])->value_i32) + (arg_offset));
    assert arg_load_i == SW_read_s32($mem, arg_idx);
    assert $stack == (before_stack)[(before_sp) - 1 := I32(to_u32(arg_load_i))];
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i32_lt_s();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i32_lt_s()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume $sp >= 2;
    assume (($stack[$sp - 1]) is I32);
    assume (($stack[$sp - 2]) is I32);
    assume (is_u32(($stack[$sp - 2])->value_i32));
    assume (is_u32(($stack[$sp - 1])->value_i32));
    before_stack := $stack;
    before_sp := $sp;
    call SW_i32_lt_s();
    assert $sp == ((before_sp) + (-1));
    assert $tmp1 == ((before_stack)[(before_sp) - 1]);
    assert $tmp2 == ((before_stack)[(before_sp) - 2]);
    assert $stack == ((before_stack)[(before_sp) - 2 := I32(to_u32(if (i32_signed(((before_stack)[(before_sp) - 2])->value_i32)) < (i32_signed(((before_stack)[(before_sp) - 1])->value_i32)) then (1) else (0)))]);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i32_wrap_i64();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i32_wrap_i64()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume $sp >= 1;
    assume (($stack[$sp - 1]) is I64);
    assume (is_u64(($stack[$sp - 1])->value_i64));
    before_stack := $stack;
    before_sp := $sp;
    call SW_i32_wrap_i64();
    assert $sp == ((before_sp) + (0));
    assert $tmp1 == ((before_stack)[(before_sp) - 1]);
    assert $stack == ((before_stack)[(before_sp) - 1 := I32(to_u32(((before_stack)[(before_sp) - 1])->value_i64))]);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i64_lt_s();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i64_lt_s()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume $sp >= 2;
    assume (($stack[$sp - 1]) is I64);
    assume (($stack[$sp - 2]) is I64);
    assume (is_u64(($stack[$sp - 2])->value_i64));
    assume (is_u64(($stack[$sp - 1])->value_i64));
    before_stack := $stack;
    before_sp := $sp;
    call SW_i64_lt_s();
    assert $sp == ((before_sp) + (-1));
    assert $tmp1 == ((before_stack)[(before_sp) - 1]);
    assert $tmp2 == ((before_stack)[(before_sp) - 2]);
    assert $stack == ((before_stack)[(before_sp) - 2 := I32(to_u32(if (i64_signed(((before_stack)[(before_sp) - 2])->value_i64)) < (i64_signed(((before_stack)[(before_sp) - 1])->value_i64)) then (1) else (0)))]);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i64_shr_s();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i64_shr_s()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume $sp >= 2;
    assume (($stack[$sp - 2]) is I64);
    assume (($stack[$sp - 1]) is I64);
    assume (is_u64(($stack[$sp - 2])->value_i64));
    assume (is_u64(($stack[$sp - 1])->value_i64));
    before_stack := $stack;
    before_sp := $sp;
    call SW_i64_shr_s();
    assert $sp == ((before_sp) + (-1));
    assert $tmp1 == ((before_stack)[(before_sp) - 1]);
    assert $tmp2 == ((before_stack)[(before_sp) - 2]);
    assert $stack == ((before_stack)[(before_sp) - 2 := I64(bv64_to_int(bv64_shr_s(int_to_bv64(((before_stack)[(before_sp) - 2])->value_i64), int_to_bv64((((before_stack)[(before_sp) - 1])->value_i64) mod (64)))))]);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i64_and();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i64_and()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume $sp >= 2;
    assume (($stack[$sp - 2]) is I64);
    assume (($stack[$sp - 1]) is I64);
    assume (is_u64(($stack[$sp - 2])->value_i64));
    assume (is_u64(($stack[$sp - 1])->value_i64));
    before_stack := $stack;
    before_sp := $sp;
    call SW_i64_and();
    assert $sp == ((before_sp) + (-1));
    assert $tmp1 == ((before_stack)[(before_sp) - 1]);
    assert $tmp2 == ((before_stack)[(before_sp) - 2]);
    assert $stack == ((before_stack)[(before_sp) - 2 := I64(bv64_to_int(bv64_and(int_to_bv64(((before_stack)[(before_sp) - 2])->value_i64), int_to_bv64(((before_stack)[(before_sp) - 1])->value_i64))))]);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i32_eq();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i32_eq()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume $sp >= 2;
    assume (($stack[$sp - 1]) is I32);
    assume (($stack[$sp - 2]) is I32);
    assume (is_u32(($stack[$sp - 2])->value_i32));
    assume (is_u32(($stack[$sp - 1])->value_i32));
    before_stack := $stack;
    before_sp := $sp;
    call SW_i32_eq();
    assert $sp == ((before_sp) + (-1));
    assert $tmp1 == ((before_stack)[(before_sp) - 1]);
    assert $tmp2 == ((before_stack)[(before_sp) - 2]);
    assert $stack == ((before_stack)[(before_sp) - 2 := I32(to_u32(if (((before_stack)[(before_sp) - 2])->value_i32) == (((before_stack)[(before_sp) - 1])->value_i32) then (1) else (0)))]);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_select_operands();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_select_operands()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume $sp >= 3;
    assume (($stack[$sp - 1]) is I32);
    assume (is_u32(($stack[$sp - 1])->value_i32));
    before_stack := $stack;
    before_sp := $sp;
    call SW_select_operands();
    assert $sp == ((before_sp) - 3);
    assert $tmp1 == ((before_stack)[(before_sp) - 1]);
    assert $tmp2 == ((before_stack)[(before_sp) - 2]);
    assert $tmp3 == ((before_stack)[(before_sp) - 3]);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i32_lt_u();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i32_lt_u()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume $sp >= 2;
    assume (($stack[$sp - 1]) is I32);
    assume (($stack[$sp - 2]) is I32);
    assume (is_u32(($stack[$sp - 2])->value_i32));
    assume (is_u32(($stack[$sp - 1])->value_i32));
    before_stack := $stack;
    before_sp := $sp;
    call SW_i32_lt_u();
    assert $sp == ((before_sp) + (-1));
    assert $tmp1 == ((before_stack)[(before_sp) - 1]);
    assert $tmp2 == ((before_stack)[(before_sp) - 2]);
    assert $stack == ((before_stack)[(before_sp) - 2 := I32(to_u32(if u32_lt(((before_stack)[(before_sp) - 2])->value_i32, ((before_stack)[(before_sp) - 1])->value_i32) then (1) else (0)))]);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i32_load8_u();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i32_load8_u()
{
    var arg_offset: int;
    var arg_idx: int;
    var arg_load_i: int;
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max, arg_offset;
    assume $sp >= 1;
    assume (($stack[$sp - 1]) is I32);
    assume (is_u32(($stack[$sp - 1])->value_i32));
    before_stack := $stack;
    before_sp := $sp;
    call arg_idx, arg_load_i := SW_i32_load8_u(arg_offset);
    assert $sp == ((before_sp) + (0));
    assert $tmp1 == ((before_stack)[(before_sp) - 1]);
    assert arg_idx == ((((before_stack)[(before_sp) - 1])->value_i32) + (arg_offset));
    assert arg_load_i == SW_read_u8($mem, arg_idx);
    assert $stack == (before_stack)[(before_sp) - 1 := I32(to_u32(arg_load_i))];
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i32_shl();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i32_shl()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume $sp >= 2;
    assume (($stack[$sp - 2]) is I32);
    assume (($stack[$sp - 1]) is I32);
    assume (is_u32(($stack[$sp - 2])->value_i32));
    assume (is_u32(($stack[$sp - 1])->value_i32));
    before_stack := $stack;
    before_sp := $sp;
    call SW_i32_shl();
    assert $sp == ((before_sp) + (-1));
    assert $tmp1 == ((before_stack)[(before_sp) - 1]);
    assert $tmp2 == ((before_stack)[(before_sp) - 2]);
    assert $stack == ((before_stack)[(before_sp) - 2 := I32(bv32_to_int(bv32_shl(int_to_bv32(((before_stack)[(before_sp) - 2])->value_i32), int_to_bv32((((before_stack)[(before_sp) - 1])->value_i32) mod (32)))))]);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i32_shr_s();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i32_shr_s()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume $sp >= 2;
    assume (($stack[$sp - 2]) is I32);
    assume (($stack[$sp - 1]) is I32);
    assume (is_u32(($stack[$sp - 2])->value_i32));
    assume (is_u32(($stack[$sp - 1])->value_i32));
    before_stack := $stack;
    before_sp := $sp;
    call SW_i32_shr_s();
    assert $sp == ((before_sp) + (-1));
    assert $tmp1 == ((before_stack)[(before_sp) - 1]);
    assert $tmp2 == ((before_stack)[(before_sp) - 2]);
    assert $stack == ((before_stack)[(before_sp) - 2 := I32(bv32_to_int(bv32_shr_s(int_to_bv32(((before_stack)[(before_sp) - 2])->value_i32), int_to_bv32((((before_stack)[(before_sp) - 1])->value_i32) mod (32)))))]);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i32_ne();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i32_ne()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume $sp >= 2;
    assume (($stack[$sp - 1]) is I32);
    assume (($stack[$sp - 2]) is I32);
    assume (is_u32(($stack[$sp - 2])->value_i32));
    assume (is_u32(($stack[$sp - 1])->value_i32));
    before_stack := $stack;
    before_sp := $sp;
    call SW_i32_ne();
    assert $sp == ((before_sp) + (-1));
    assert $tmp1 == ((before_stack)[(before_sp) - 1]);
    assert $tmp2 == ((before_stack)[(before_sp) - 2]);
    assert $stack == ((before_stack)[(before_sp) - 2 := I32(to_u32(if (((before_stack)[(before_sp) - 2])->value_i32) != (((before_stack)[(before_sp) - 1])->value_i32) then (1) else (0)))]);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i32_store8();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i32_store8()
{
    var arg_offset: int;
    var arg_idx: int;
    var arg_store_i: int;
    var before_stack: [int]WasmValue;
    var before_sp: int;
    var before_mem: [int]bv8;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max, arg_offset;
    assume $sp >= 2;
    assume (($stack[$sp - 2]) is I32);
    assume (is_u32(($stack[$sp - 2])->value_i32));
    assume (($stack[$sp - 1]) is I32);
    assume (is_u32(($stack[$sp - 1])->value_i32));
    before_stack := $stack;
    before_sp := $sp;
    before_mem := $mem;
    call arg_idx, arg_store_i := SW_i32_store8(arg_offset);
    assert $sp == ((before_sp) - 2);
    assert $tmp2 == ((before_stack)[(before_sp) - 1]);
    assert $tmp1 == ((before_stack)[(before_sp) - 2]);
    assert arg_idx == ((((before_stack)[(before_sp) - 2])->value_i32) + (arg_offset));
    assert arg_store_i == (((before_stack)[(before_sp) - 1])->value_i32);
    assert $mem == (SW_write_u8((before_mem), (((before_stack)[(before_sp) - 2])->value_i32) + (arg_offset), ((before_stack)[(before_sp) - 1])->value_i32));
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i64_ne();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i64_ne()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume $sp >= 2;
    assume (($stack[$sp - 1]) is I64);
    assume (($stack[$sp - 2]) is I64);
    assume (is_u64(($stack[$sp - 2])->value_i64));
    assume (is_u64(($stack[$sp - 1])->value_i64));
    before_stack := $stack;
    before_sp := $sp;
    call SW_i64_ne();
    assert $sp == ((before_sp) + (-1));
    assert $tmp1 == ((before_stack)[(before_sp) - 1]);
    assert $tmp2 == ((before_stack)[(before_sp) - 2]);
    assert $stack == ((before_stack)[(before_sp) - 2 := I32(to_u32(if (((before_stack)[(before_sp) - 2])->value_i64) != (((before_stack)[(before_sp) - 1])->value_i64) then (1) else (0)))]);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i64_extend_i32_u();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i64_extend_i32_u()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume $sp >= 1;
    assume (($stack[$sp - 1]) is I32);
    assume (is_u32(($stack[$sp - 1])->value_i32));
    before_stack := $stack;
    before_sp := $sp;
    call SW_i64_extend_i32_u();
    assert $sp == ((before_sp) + (0));
    assert $tmp1 == ((before_stack)[(before_sp) - 1]);
    assert $stack == ((before_stack)[(before_sp) - 1 := I64(((before_stack)[(before_sp) - 1])->value_i32)]);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i64_shl();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i64_shl()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume $sp >= 2;
    assume (($stack[$sp - 2]) is I64);
    assume (($stack[$sp - 1]) is I64);
    assume (is_u64(($stack[$sp - 2])->value_i64));
    assume (is_u64(($stack[$sp - 1])->value_i64));
    before_stack := $stack;
    before_sp := $sp;
    call SW_i64_shl();
    assert $sp == ((before_sp) + (-1));
    assert $tmp1 == ((before_stack)[(before_sp) - 1]);
    assert $tmp2 == ((before_stack)[(before_sp) - 2]);
    assert $stack == ((before_stack)[(before_sp) - 2 := I64(bv64_to_int(bv64_shl(int_to_bv64(((before_stack)[(before_sp) - 2])->value_i64), int_to_bv64((((before_stack)[(before_sp) - 1])->value_i64) mod (64)))))]);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i64_add();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i64_add()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume $sp >= 2;
    assume (($stack[$sp - 1]) is I64);
    assume (($stack[$sp - 2]) is I64);
    assume (is_u64(($stack[$sp - 2])->value_i64));
    assume (is_u64(($stack[$sp - 1])->value_i64));
    before_stack := $stack;
    before_sp := $sp;
    call SW_i64_add();
    assert $sp == ((before_sp) + (-1));
    assert $tmp1 == ((before_stack)[(before_sp) - 1]);
    assert $tmp2 == ((before_stack)[(before_sp) - 2]);
    assert $stack == ((before_stack)[(before_sp) - 2 := I64(to_u64((((before_stack)[(before_sp) - 2])->value_i64) + (((before_stack)[(before_sp) - 1])->value_i64)))]);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i64_le_u();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i64_le_u()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume $sp >= 2;
    assume (($stack[$sp - 1]) is I64);
    assume (($stack[$sp - 2]) is I64);
    assume (is_u64(($stack[$sp - 2])->value_i64));
    assume (is_u64(($stack[$sp - 1])->value_i64));
    before_stack := $stack;
    before_sp := $sp;
    call SW_i64_le_u();
    assert $sp == ((before_sp) + (-1));
    assert $tmp1 == ((before_stack)[(before_sp) - 1]);
    assert $tmp2 == ((before_stack)[(before_sp) - 2]);
    assert $stack == ((before_stack)[(before_sp) - 2 := I32(to_u32(if u64_le(((before_stack)[(before_sp) - 2])->value_i64, ((before_stack)[(before_sp) - 1])->value_i64) then (1) else (0)))]);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i64_shr_u();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i64_shr_u()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume $sp >= 2;
    assume (($stack[$sp - 2]) is I64);
    assume (($stack[$sp - 1]) is I64);
    assume (is_u64(($stack[$sp - 2])->value_i64));
    assume (is_u64(($stack[$sp - 1])->value_i64));
    before_stack := $stack;
    before_sp := $sp;
    call SW_i64_shr_u();
    assert $sp == ((before_sp) + (-1));
    assert $tmp1 == ((before_stack)[(before_sp) - 1]);
    assert $tmp2 == ((before_stack)[(before_sp) - 2]);
    assert $stack == ((before_stack)[(before_sp) - 2 := I64(bv64_to_int(bv64_shr_u(int_to_bv64(((before_stack)[(before_sp) - 2])->value_i64), int_to_bv64((((before_stack)[(before_sp) - 1])->value_i64) mod (64)))))]);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i64_eq();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i64_eq()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume $sp >= 2;
    assume (($stack[$sp - 1]) is I64);
    assume (($stack[$sp - 2]) is I64);
    assume (is_u64(($stack[$sp - 2])->value_i64));
    assume (is_u64(($stack[$sp - 1])->value_i64));
    before_stack := $stack;
    before_sp := $sp;
    call SW_i64_eq();
    assert $sp == ((before_sp) + (-1));
    assert $tmp1 == ((before_stack)[(before_sp) - 1]);
    assert $tmp2 == ((before_stack)[(before_sp) - 2]);
    assert $stack == ((before_stack)[(before_sp) - 2 := I32(to_u32(if (((before_stack)[(before_sp) - 2])->value_i64) == (((before_stack)[(before_sp) - 1])->value_i64) then (1) else (0)))]);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i32_mul();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i32_mul()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume $sp >= 2;
    assume (($stack[$sp - 1]) is I32);
    assume (($stack[$sp - 2]) is I32);
    assume (is_u32(($stack[$sp - 2])->value_i32));
    assume (is_u32(($stack[$sp - 1])->value_i32));
    before_stack := $stack;
    before_sp := $sp;
    call SW_i32_mul();
    assert $sp == ((before_sp) + (-1));
    assert $tmp1 == ((before_stack)[(before_sp) - 1]);
    assert $tmp2 == ((before_stack)[(before_sp) - 2]);
    assert $stack == ((before_stack)[(before_sp) - 2 := I32(to_u32((((before_stack)[(before_sp) - 2])->value_i32) * (((before_stack)[(before_sp) - 1])->value_i32)))]);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i64_extend_i32_s();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i64_extend_i32_s()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume $sp >= 1;
    assume (($stack[$sp - 1]) is I32);
    assume (is_u32(($stack[$sp - 1])->value_i32));
    before_stack := $stack;
    before_sp := $sp;
    call SW_i64_extend_i32_s();
    assert $sp == ((before_sp) + (0));
    assert $tmp1 == ((before_stack)[(before_sp) - 1]);
    assert $stack == ((before_stack)[(before_sp) - 1 := I64(to_u64(i32_signed(((before_stack)[(before_sp) - 1])->value_i32)))]);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i64_gt_u();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i64_gt_u()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume $sp >= 2;
    assume (($stack[$sp - 1]) is I64);
    assume (($stack[$sp - 2]) is I64);
    assume (is_u64(($stack[$sp - 2])->value_i64));
    assume (is_u64(($stack[$sp - 1])->value_i64));
    before_stack := $stack;
    before_sp := $sp;
    call SW_i64_gt_u();
    assert $sp == ((before_sp) + (-1));
    assert $tmp1 == ((before_stack)[(before_sp) - 1]);
    assert $tmp2 == ((before_stack)[(before_sp) - 2]);
    assert $stack == ((before_stack)[(before_sp) - 2 := I32(to_u32(if u64_gt(((before_stack)[(before_sp) - 2])->value_i64, ((before_stack)[(before_sp) - 1])->value_i64) then (1) else (0)))]);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i64_div_u();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i64_div_u()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume $sp >= 2;
    assume (($stack[$sp - 1]) is I64);
    assume (($stack[$sp - 2]) is I64);
    assume (is_u64(($stack[$sp - 2])->value_i64));
    assume (is_u64(($stack[$sp - 1])->value_i64));
    assume ((($stack[$sp - 1])->value_i64) != (0));
    before_stack := $stack;
    before_sp := $sp;
    call SW_i64_div_u();
    assert $sp == ((before_sp) + (-1));
    assert $tmp1 == ((before_stack)[(before_sp) - 1]);
    assert $tmp2 == ((before_stack)[(before_sp) - 2]);
    assert $stack == ((before_stack)[(before_sp) - 2 := I64(to_u64(int_div_u(((before_stack)[(before_sp) - 2])->value_i64, ((before_stack)[(before_sp) - 1])->value_i64)))]);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_i64_rem_u();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_i64_rem_u()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume $sp >= 2;
    assume (($stack[$sp - 1]) is I64);
    assume (($stack[$sp - 2]) is I64);
    assume (is_u64(($stack[$sp - 2])->value_i64));
    assume (is_u64(($stack[$sp - 1])->value_i64));
    assume ((($stack[$sp - 1])->value_i64) != (0));
    before_stack := $stack;
    before_sp := $sp;
    call SW_i64_rem_u();
    assert $sp == ((before_sp) + (-1));
    assert $tmp1 == ((before_stack)[(before_sp) - 1]);
    assert $tmp2 == ((before_stack)[(before_sp) - 2]);
    assert $stack == ((before_stack)[(before_sp) - 2 := I64(to_u64(int_rem_u(((before_stack)[(before_sp) - 2])->value_i64, ((before_stack)[(before_sp) - 1])->value_i64)))]);
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_SW_select();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_SW_select()
{
    var before_stack: [int]WasmValue;
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume $sp >= 3;
    assume $stack[$sp - 1] is I32;
    assume is_u32($stack[$sp - 1]->value_i32);
    before_stack := $stack;
    before_sp := $sp;
    call SW_select();
    assert $sp == (before_sp) - 2;
    assert $tmp1 == (before_stack)[(before_sp) - 1];
    assert $tmp2 == (before_stack)[(before_sp) - 2];
    assert $tmp3 == (before_stack)[(before_sp) - 3];
    assert $stack == (before_stack)[(before_sp) - 3 :=
    (if (before_stack)[(before_sp) - 1]->value_i32 != 0
     then (before_stack)[(before_sp) - 3] else (before_stack)[(before_sp) - 2])];
}

// Concrete-body proof under arbitrary admissible inputs.
procedure VM_Check_popDiscard1();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Check_popDiscard1()
{
    var before_sp: int;
    havoc $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
    assume (($sp) >= (1));
    before_sp := $sp;
    call popDiscard1();
    assert (($sp) == (((before_sp)) - (1)));
    assert ((0) <= ($sp));
}

// Dispatcher only. Verify ALL VM_Check_* harnesses, not this dispatcher alone.
procedure VM_Wasm_Harness();
modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Wasm_Harness()
{
    goto case_VM_Check_mem_read_u8, case_VM_Check_mem_read_s8, case_VM_Check_mem_read_u16, case_VM_Check_mem_read_s16, case_VM_Check_mem_read_u32, case_VM_Check_mem_read_s32, case_VM_Check_mem_read_u64, case_VM_Check_mem_read_s64, case_VM_Check_mem_write_u8, case_VM_Check_mem_write_u16, case_VM_Check_mem_write_u32, case_VM_Check_mem_write_u64, case_VM_Check_memory_size, case_VM_Check_memory_grow, case_VM_Assumption_memory_fill, case_VM_Assumption_memory_copy, case_VM_Check_InitRuntime, case_VM_Check_push, case_VM_Check_popToTmp1, case_VM_Check_popToTmp2, case_VM_Check_popToTmp3, case_VM_Check_pop, case_VM_Assumption_table_get, case_VM_Check_table_set, case_VM_Check_table_size, case_VM_Assumption_table_grow, case_VM_Check_popDiscard3, case_VM_Check_popDiscard2, case_VM_Check_popDiscard5, case_VM_Check_popDiscard6, case_VM_Check_popDiscard4, case_VM_Check_popArgs1, case_VM_Check_SW_i32_sub, case_VM_Check_SW_i64_store, case_VM_Check_SW_i32_add, case_VM_Check_SW_i32_store, case_VM_Check_SW_i64_load, case_VM_Check_SW_i64_le_s, case_VM_Check_SW_i32_and, case_VM_Check_SW_i32_eqz, case_VM_Check_SW_branch_test_i32, case_VM_Check_SW_i32_load, case_VM_Check_SW_i32_lt_s, case_VM_Check_SW_i32_wrap_i64, case_VM_Check_SW_i64_lt_s, case_VM_Check_SW_i64_shr_s, case_VM_Check_SW_i64_and, case_VM_Check_SW_i32_eq, case_VM_Check_SW_select_operands, case_VM_Check_SW_i32_lt_u, case_VM_Check_SW_i32_load8_u, case_VM_Check_SW_i32_shl, case_VM_Check_SW_i32_shr_s, case_VM_Check_SW_i32_ne, case_VM_Check_SW_i32_store8, case_VM_Check_SW_i64_ne, case_VM_Check_SW_i64_extend_i32_u, case_VM_Check_SW_i64_shl, case_VM_Check_SW_i64_add, case_VM_Check_SW_i64_le_u, case_VM_Check_SW_i64_shr_u, case_VM_Check_SW_i64_eq, case_VM_Check_SW_i32_mul, case_VM_Check_SW_i64_extend_i32_s, case_VM_Check_SW_i64_gt_u, case_VM_Check_SW_i64_div_u, case_VM_Check_SW_i64_rem_u, case_VM_Check_SW_select, case_VM_Check_popDiscard1;
case_VM_Check_mem_read_u8:
    call VM_Check_mem_read_u8();
    return;
case_VM_Check_mem_read_s8:
    call VM_Check_mem_read_s8();
    return;
case_VM_Check_mem_read_u16:
    call VM_Check_mem_read_u16();
    return;
case_VM_Check_mem_read_s16:
    call VM_Check_mem_read_s16();
    return;
case_VM_Check_mem_read_u32:
    call VM_Check_mem_read_u32();
    return;
case_VM_Check_mem_read_s32:
    call VM_Check_mem_read_s32();
    return;
case_VM_Check_mem_read_u64:
    call VM_Check_mem_read_u64();
    return;
case_VM_Check_mem_read_s64:
    call VM_Check_mem_read_s64();
    return;
case_VM_Check_mem_write_u8:
    call VM_Check_mem_write_u8();
    return;
case_VM_Check_mem_write_u16:
    call VM_Check_mem_write_u16();
    return;
case_VM_Check_mem_write_u32:
    call VM_Check_mem_write_u32();
    return;
case_VM_Check_mem_write_u64:
    call VM_Check_mem_write_u64();
    return;
case_VM_Check_memory_size:
    call VM_Check_memory_size();
    return;
case_VM_Check_memory_grow:
    call VM_Check_memory_grow();
    return;
case_VM_Assumption_memory_fill:
    call VM_Assumption_memory_fill();
    return;
case_VM_Assumption_memory_copy:
    call VM_Assumption_memory_copy();
    return;
case_VM_Check_InitRuntime:
    call VM_Check_InitRuntime();
    return;
case_VM_Check_push:
    call VM_Check_push();
    return;
case_VM_Check_popToTmp1:
    call VM_Check_popToTmp1();
    return;
case_VM_Check_popToTmp2:
    call VM_Check_popToTmp2();
    return;
case_VM_Check_popToTmp3:
    call VM_Check_popToTmp3();
    return;
case_VM_Check_pop:
    call VM_Check_pop();
    return;
case_VM_Assumption_table_get:
    call VM_Assumption_table_get();
    return;
case_VM_Check_table_set:
    call VM_Check_table_set();
    return;
case_VM_Check_table_size:
    call VM_Check_table_size();
    return;
case_VM_Assumption_table_grow:
    call VM_Assumption_table_grow();
    return;
case_VM_Check_popDiscard3:
    call VM_Check_popDiscard3();
    return;
case_VM_Check_popDiscard2:
    call VM_Check_popDiscard2();
    return;
case_VM_Check_popDiscard5:
    call VM_Check_popDiscard5();
    return;
case_VM_Check_popDiscard6:
    call VM_Check_popDiscard6();
    return;
case_VM_Check_popDiscard4:
    call VM_Check_popDiscard4();
    return;
case_VM_Check_popArgs1:
    call VM_Check_popArgs1();
    return;
case_VM_Check_SW_i32_sub:
    call VM_Check_SW_i32_sub();
    return;
case_VM_Check_SW_i64_store:
    call VM_Check_SW_i64_store();
    return;
case_VM_Check_SW_i32_add:
    call VM_Check_SW_i32_add();
    return;
case_VM_Check_SW_i32_store:
    call VM_Check_SW_i32_store();
    return;
case_VM_Check_SW_i64_load:
    call VM_Check_SW_i64_load();
    return;
case_VM_Check_SW_i64_le_s:
    call VM_Check_SW_i64_le_s();
    return;
case_VM_Check_SW_i32_and:
    call VM_Check_SW_i32_and();
    return;
case_VM_Check_SW_i32_eqz:
    call VM_Check_SW_i32_eqz();
    return;
case_VM_Check_SW_branch_test_i32:
    call VM_Check_SW_branch_test_i32();
    return;
case_VM_Check_SW_i32_load:
    call VM_Check_SW_i32_load();
    return;
case_VM_Check_SW_i32_lt_s:
    call VM_Check_SW_i32_lt_s();
    return;
case_VM_Check_SW_i32_wrap_i64:
    call VM_Check_SW_i32_wrap_i64();
    return;
case_VM_Check_SW_i64_lt_s:
    call VM_Check_SW_i64_lt_s();
    return;
case_VM_Check_SW_i64_shr_s:
    call VM_Check_SW_i64_shr_s();
    return;
case_VM_Check_SW_i64_and:
    call VM_Check_SW_i64_and();
    return;
case_VM_Check_SW_i32_eq:
    call VM_Check_SW_i32_eq();
    return;
case_VM_Check_SW_select_operands:
    call VM_Check_SW_select_operands();
    return;
case_VM_Check_SW_i32_lt_u:
    call VM_Check_SW_i32_lt_u();
    return;
case_VM_Check_SW_i32_load8_u:
    call VM_Check_SW_i32_load8_u();
    return;
case_VM_Check_SW_i32_shl:
    call VM_Check_SW_i32_shl();
    return;
case_VM_Check_SW_i32_shr_s:
    call VM_Check_SW_i32_shr_s();
    return;
case_VM_Check_SW_i32_ne:
    call VM_Check_SW_i32_ne();
    return;
case_VM_Check_SW_i32_store8:
    call VM_Check_SW_i32_store8();
    return;
case_VM_Check_SW_i64_ne:
    call VM_Check_SW_i64_ne();
    return;
case_VM_Check_SW_i64_extend_i32_u:
    call VM_Check_SW_i64_extend_i32_u();
    return;
case_VM_Check_SW_i64_shl:
    call VM_Check_SW_i64_shl();
    return;
case_VM_Check_SW_i64_add:
    call VM_Check_SW_i64_add();
    return;
case_VM_Check_SW_i64_le_u:
    call VM_Check_SW_i64_le_u();
    return;
case_VM_Check_SW_i64_shr_u:
    call VM_Check_SW_i64_shr_u();
    return;
case_VM_Check_SW_i64_eq:
    call VM_Check_SW_i64_eq();
    return;
case_VM_Check_SW_i32_mul:
    call VM_Check_SW_i32_mul();
    return;
case_VM_Check_SW_i64_extend_i32_s:
    call VM_Check_SW_i64_extend_i32_s();
    return;
case_VM_Check_SW_i64_gt_u:
    call VM_Check_SW_i64_gt_u();
    return;
case_VM_Check_SW_i64_div_u:
    call VM_Check_SW_i64_div_u();
    return;
case_VM_Check_SW_i64_rem_u:
    call VM_Check_SW_i64_rem_u();
    return;
case_VM_Check_SW_select:
    call VM_Check_SW_select();
    return;
case_VM_Check_popDiscard1:
    call VM_Check_popDiscard1();
    return;
}
