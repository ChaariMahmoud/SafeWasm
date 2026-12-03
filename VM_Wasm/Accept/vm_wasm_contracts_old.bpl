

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

procedure mem_read_u8(a: int) returns (result: int);
ensures result == SW_read_u8($mem, a);

procedure mem_read_s8(a: int) returns (result: int);
ensures result == SW_read_s8($mem, a);

procedure mem_read_u16(a: int) returns (result: int);
ensures result == SW_read_u16($mem, a);

procedure mem_read_s16(a: int) returns (result: int);
ensures result == SW_read_s16($mem, a);

procedure mem_read_u32(a: int) returns (result: int);
ensures result == SW_read_u32($mem, a);

procedure mem_read_s32(a: int) returns (result: int);
ensures result == SW_read_s32($mem, a);

procedure mem_read_u64(a: int) returns (result: int);
ensures result == SW_read_u64($mem, a);

procedure mem_read_s64(a: int) returns (result: int);
ensures result == SW_read_s64($mem, a);

procedure mem_write_u8(a: int, v: int);
ensures $mem == SW_write_u8(old($mem), a, v);
modifies $mem;

procedure mem_write_u16(a: int, v: int);
ensures $mem == SW_write_u16(old($mem), a, v);
modifies $mem;

procedure mem_write_u32(a: int, v: int);
ensures $mem == SW_write_u32(old($mem), a, v);
modifies $mem;

procedure mem_write_u64(a: int, v: int);
ensures $mem == SW_write_u64(old($mem), a, v);
modifies $mem;

procedure memory_size() returns (result: int);
ensures result == $mem_pages;

procedure memory_grow(delta: int) returns (oldSize: int);
ensures oldSize == old($mem_pages);
ensures $mem_pages == old($mem_pages) + delta;
modifies $mem_pages;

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

procedure InitRuntime();
ensures $tmp1 == Undef() && $tmp2 == Undef() && $tmp3 == Undef();
modifies $sp;
modifies $tmp1;
modifies $tmp2;
modifies $tmp3;
ensures(($sp) == (0));
ensures((0) <= ($sp));

procedure push(val: WasmValue);
modifies $sp;
modifies $stack;
requires((0) <= ($sp));
ensures(($sp) == ((old($sp)) + (1)));
ensures $stack == old($stack)[old($sp) := val];

ensures((0) <= ($sp));

procedure popToTmp1();
modifies $sp;
modifies $tmp1;
requires(($sp) > (0));
ensures(($sp) == ((old($sp)) - (1)));

ensures(($tmp1) == (old($stack)[(old($sp)) - (1)]));
ensures((0) <= ($sp));

procedure popToTmp2();
modifies $sp;
modifies $tmp2;
requires(($sp) > (0));
ensures(($sp) == ((old($sp)) - (1)));

ensures(($tmp2) == (old($stack)[(old($sp)) - (1)]));
ensures((0) <= ($sp));

procedure popToTmp3();
modifies $sp;
modifies $tmp3;
requires(($sp) > (0));
ensures(($sp) == ((old($sp)) - (1)));

ensures(($tmp3) == (old($stack)[(old($sp)) - (1)]));
ensures((0) <= ($sp));

procedure pop();
modifies $sp;
requires(($sp) > (0));
ensures(($sp) == ((old($sp)) - (1)));
ensures((0) <= ($sp));

var $table: [int]WasmValue;

var $table_size: int;

var $table_max: int;

procedure table_get(idx: int) returns (result: WasmValue);
requires((idx) >= (0));
requires((idx) < ($table_size));
ensures((result) == ($table[idx]));
ensures(((result is NullFuncRef) || (result is FuncRef)) || ((result is NullExternRef) || (result is ExternRef)));

procedure table_set(idx: int, value: WasmValue);
ensures $table == old($table)[idx := value];
modifies $table;
requires(((value is NullFuncRef) || (value is FuncRef)) || ((value is NullExternRef) || (value is ExternRef)));
requires((idx) >= (0));
requires((idx) < ($table_size));

procedure table_size() returns (result: int);
ensures result == $table_size;

procedure table_grow(value: WasmValue, delta: int) returns (oldSize: int);
modifies $table;
modifies $table_size;
requires(((value is NullFuncRef) || (value is FuncRef)) || ((value is NullExternRef) || (value is ExternRef)));
requires((delta) >= (0));
ensures(((($table_max) == (-1)) || (((old($table_size)) + (delta)) <= ($table_max))) ==> ((oldSize) == (old($table_size))));
ensures(((($table_max) == (-1)) || (((old($table_size)) + (delta)) <= ($table_max))) ==> (($table_size) == ((old($table_size)) + (delta))));
ensures((!((($table_max) == (-1)) || (((old($table_size)) + (delta)) <= ($table_max)))) ==> ((oldSize) == (-1)));
ensures((!((($table_max) == (-1)) || (((old($table_size)) + (delta)) <= ($table_max)))) ==> (($table_size) == (old($table_size))));

procedure popDiscard3();
modifies $sp;
requires(($sp) >= (3));
ensures(($sp) == ((old($sp)) - (3)));
ensures((0) <= ($sp));

procedure popDiscard2();
modifies $sp;
requires(($sp) >= (2));
ensures(($sp) == ((old($sp)) - (2)));
ensures((0) <= ($sp));

procedure popDiscard5();
modifies $sp;
requires(($sp) >= (5));
ensures(($sp) == ((old($sp)) - (5)));
ensures((0) <= ($sp));

procedure popDiscard6();
modifies $sp;
requires(($sp) >= (6));
ensures(($sp) == ((old($sp)) - (6)));
ensures((0) <= ($sp));

procedure popDiscard4();
modifies $sp;
requires(($sp) >= (4));
ensures(($sp) == ((old($sp)) - (4)));
ensures((0) <= ($sp));

procedure popArgs1() returns (a1: WasmValue);
modifies $sp;
requires(($sp) >= (1));
ensures(($sp) == ((old($sp)) - (1)));
ensures((0) <= ($sp));
ensures((a1) == (old($stack)[(old($sp)) - (1)]));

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

procedure SW_i32_sub();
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

procedure SW_i64_store(offset: int) returns (idx: int, store_i: int);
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

procedure SW_i32_add();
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

procedure SW_i32_store(offset: int) returns (idx: int, store_i: int);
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

procedure SW_i64_load(offset: int) returns (idx: int, load_i: int);
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires (($stack[$sp - 1]) is I32);
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) + (0));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures idx == (((old($stack)[old($sp) - 1])->value_i32) + (offset));
ensures load_i == SW_read_s64($mem, idx);
ensures $stack == old($stack)[old($sp) - 1 := I64(to_u64(load_i))];

procedure SW_i64_le_s();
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

procedure SW_i32_and();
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

procedure SW_i32_eqz();
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires (($stack[$sp - 1]) is I32);
ensures $sp == (old($sp) + (0));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $stack == (old($stack)[old($sp) - 1 := I32(to_u32(if ((old($stack)[old($sp) - 1])->value_i32) == (0) then (1) else (0)))]);

procedure SW_branch_test_i32();
modifies $sp, $tmp1;
requires $sp >= 1;
requires (($stack[$sp - 1]) is I32);
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) - 1);
ensures $tmp1 == (old($stack)[old($sp) - 1]);

procedure SW_i32_load(offset: int) returns (idx: int, load_i: int);
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires (($stack[$sp - 1]) is I32);
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) + (0));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures idx == (((old($stack)[old($sp) - 1])->value_i32) + (offset));
ensures load_i == SW_read_s32($mem, idx);
ensures $stack == old($stack)[old($sp) - 1 := I32(to_u32(load_i))];

procedure SW_i32_lt_s();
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

procedure SW_i32_wrap_i64();
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires (($stack[$sp - 1]) is I64);
requires (is_u64(($stack[$sp - 1])->value_i64));
ensures $sp == (old($sp) + (0));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $stack == (old($stack)[old($sp) - 1 := I32(to_u32((old($stack)[old($sp) - 1])->value_i64))]);

procedure SW_i64_lt_s();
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

procedure SW_i64_shr_s();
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

procedure SW_i64_and();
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

procedure SW_i32_eq();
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

procedure SW_select_operands();
modifies $sp, $tmp1, $tmp2, $tmp3;
requires $sp >= 3;
requires (($stack[$sp - 1]) is I32);
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) - 3);
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $tmp2 == (old($stack)[old($sp) - 2]);
ensures $tmp3 == (old($stack)[old($sp) - 3]);

procedure SW_i32_lt_u();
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

procedure SW_i32_load8_u(offset: int) returns (idx: int, load_i: int);
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires (($stack[$sp - 1]) is I32);
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) + (0));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures idx == (((old($stack)[old($sp) - 1])->value_i32) + (offset));
ensures load_i == SW_read_u8($mem, idx);
ensures $stack == old($stack)[old($sp) - 1 := I32(to_u32(load_i))];

procedure SW_i32_shl();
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

procedure SW_i32_shr_s();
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

procedure SW_i32_ne();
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

procedure SW_i32_store8(offset: int) returns (idx: int, store_i: int);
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

procedure SW_i64_ne();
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

procedure SW_i64_extend_i32_u();
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires (($stack[$sp - 1]) is I32);
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) + (0));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $stack == (old($stack)[old($sp) - 1 := I64((old($stack)[old($sp) - 1])->value_i32)]);

procedure SW_i64_shl();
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

procedure SW_i64_add();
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

procedure SW_i64_le_u();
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

procedure SW_i64_shr_u();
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

procedure SW_i64_eq();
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

procedure SW_i32_mul();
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

procedure SW_i64_extend_i32_s();
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires (($stack[$sp - 1]) is I32);
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) + (0));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $stack == (old($stack)[old($sp) - 1 := I64(to_u64(i32_signed((old($stack)[old($sp) - 1])->value_i32)))]);

procedure SW_i64_gt_u();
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

procedure SW_i64_div_u();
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

procedure SW_i64_rem_u();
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

procedure SW_select();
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

procedure popDiscard1();
modifies $sp;
requires(($sp) >= (1));
ensures(($sp) == ((old($sp)) - (1)));
ensures((0) <= ($sp));
