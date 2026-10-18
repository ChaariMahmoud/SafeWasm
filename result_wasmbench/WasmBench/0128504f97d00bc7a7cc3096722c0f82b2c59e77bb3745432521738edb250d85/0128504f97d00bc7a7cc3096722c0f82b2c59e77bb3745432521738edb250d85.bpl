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
function to_f32(x: real) returns (r: real);
function to_f64(x: real) returns (r: real);
function is_f32(x: real) returns (r: bool);
function is_f64(x: real) returns (r: bool);

axiom(forall  x:real ::  (is_f32(to_f32(x))));

axiom(forall  x:real ::  (is_f64(to_f64(x))));

axiom(forall  x:real ::  ((is_f32(x)) ==> ((to_f32(x)) == (x))));

axiom(forall  x:real ::  ((is_f64(x)) ==> ((to_f64(x)) == (x))));

axiom(forall  x:real ::  ((is_f32(x)) ==> (is_f64(x))));

axiom(forall  x:real ::  ((to_f32(x)) == (x)));

axiom(forall  x:real ::  ((to_f64(x)) == (x)));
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
implementation mem_read_u8(a: int) returns (result: int)
{
    result := bv8_to_int($mem[a]);
}

procedure {:inline 1} mem_read_s8(a: int) returns (result: int);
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
implementation mem_read_u32(a: int) returns (result: int)
{
    result := bv32_to_int(bv24_concat_bv8(bv16_concat_bv8(bv8_concat_bv8($mem[(a) + (3)], $mem[(a) + (2)]), $mem[(a) + (1)]), $mem[a]));
}

procedure {:inline 1} mem_read_s32(a: int) returns (result: int);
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
implementation mem_read_u64(a: int) returns (result: int)
{
    result := bv64_to_int(bv32_concat_bv32(bv24_concat_bv8(bv16_concat_bv8(bv8_concat_bv8($mem[(a) + (7)], $mem[(a) + (6)]), $mem[(a) + (5)]), $mem[(a) + (4)]), bv24_concat_bv8(bv16_concat_bv8(bv8_concat_bv8($mem[(a) + (3)], $mem[(a) + (2)]), $mem[(a) + (1)]), $mem[a])));
}

procedure {:inline 1} mem_read_s64(a: int) returns (result: int);
implementation mem_read_s64(a: int) returns (result: int)
{
    var u: int;
    call u := mem_read_u64(a);
    result := u;
}

procedure {:inline 1} mem_write_u8(a: int, v: int);
modifies $mem;
implementation mem_write_u8(a: int, v: int)
{
    $mem[a] := int_to_bv8(v);
}

procedure {:inline 1} mem_write_u16(a: int, v: int);
modifies $mem;
implementation mem_write_u16(a: int, v: int)
{
    $mem[a] := bv32_byte0(int_to_bv32(v));
    $mem[(a) + (1)] := bv32_byte1(int_to_bv32(v));
}

procedure {:inline 1} mem_write_u32(a: int, v: int);
modifies $mem;
implementation mem_write_u32(a: int, v: int)
{
    $mem[a] := bv32_byte0(int_to_bv32(v));
    $mem[(a) + (1)] := bv32_byte1(int_to_bv32(v));
    $mem[(a) + (2)] := bv32_byte2(int_to_bv32(v));
    $mem[(a) + (3)] := bv32_byte3(int_to_bv32(v));
}

procedure {:inline 1} mem_write_u64(a: int, v: int);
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
implementation memory_size() returns (result: int)
{
    result := $mem_pages;
}

procedure {:inline 1} memory_grow(delta: int) returns (oldSize: int);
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
function nd_i32() returns (result: int);
function nd_i64() returns (result: int);
function nd_f32() returns (result: real);
function nd_f64() returns (result: real);
function bool_to_real(b: bool) : real
{
    if b then (1.0) else (0.0)
}
function real_to_bool(r: real) : bool
{
    if (r) == (0.0) then (false) else (true)
}

axiom(forall  b:bool :: {bool_to_real(b)} (((bool_to_real(b)) == (0.0)) || ((bool_to_real(b)) == (1.0))));

axiom(forall  b:bool :: {real_to_bool(bool_to_real(b))} ((real_to_bool(bool_to_real(b))) == (b)));

axiom(forall  r:real :: {real_to_bool(r)} (((real_to_bool(r)) == (false)) <==> ((r) == (0.0))));
function real_to_int(r: real) returns (result: int);
function int_to_real(i: int) returns (result: real);
function bits32_to_real(i: int) returns (result: real);
function bits64_to_real(i: int) returns (result: real);
function f32_bits_to_real(bits: int) returns (result: real);
function f32_real_to_bits(value: real) returns (result: int);

axiom(forall  bits:int :: {f32_real_to_bits(f32_bits_to_real(bits))} ((is_u32(bits)) ==> ((f32_real_to_bits(f32_bits_to_real(bits))) == (bits))));

axiom(forall  value:real :: {f32_real_to_bits(value)} (is_u32(f32_real_to_bits(value))));

axiom(forall  bits:int :: {f32_bits_to_real(bits)} ((is_u32(bits)) ==> (is_f32(f32_bits_to_real(bits)))));
function f64_bits_to_real(bits: int) returns (result: real);
function f64_real_to_bits(value: real) returns (result: int);

axiom(forall  bits:int :: {f64_real_to_bits(f64_bits_to_real(bits))} ((is_u64(bits)) ==> ((f64_real_to_bits(f64_bits_to_real(bits))) == (bits))));

axiom(forall  value:real :: {f64_real_to_bits(value)} (is_u64(f64_real_to_bits(value))));

axiom(forall  bits:int :: {f64_bits_to_real(bits)} ((is_u64(bits)) ==> (is_f64(f64_bits_to_real(bits)))));
function min_real(x: real, y: real) : real
{
    if (x) <= (y) then (x) else (y)
}
function max_real(x: real, y: real) : real
{
    if (x) >= (y) then (x) else (y)
}
function abs_real(x: real) : real
{
    if (x) >= (0.0) then (x) else (-(x))
}
function sqrt_real(r: real) returns (result: real);

axiom(forall  r:real :: {sqrt_real(r)} (((r) >= (0.0)) ==> ((sqrt_real(r)) >= (0.0))));

axiom(forall  r:real :: {sqrt_real(r)} (((r) >= (0.0)) ==> (((sqrt_real(r)) * (sqrt_real(r))) == (r))));
function nearest_real(r: real) returns (result: real);

axiom(forall  r:real :: {nearest_real(r)} ((((nearest_real(r)) - (0.5)) <= (r)) && ((r) <= ((nearest_real(r)) + (0.5)))));

axiom(forall  r:real :: {nearest_real(r)} ((nearest_real(nearest_real(r))) == (nearest_real(r))));
function floor_real(r: real) returns (result: real);

axiom(forall  r:real ::  ((floor_real(r)) <= (r)));

axiom(forall  r:real ::  ((r) < ((floor_real(r)) + (1.0))));
function ceil_real(x: real) returns (result: real);
function trunc_real(x: real) returns (result: real);
function copysign_real(x: real, y: real) : real
{
    if (y) < (0.0) then (-(abs_real(x))) else (abs_real(x))
}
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
ensures(($stack[old($sp)]) == (val));
ensures(forall  i:int ::  (((i) != (old($sp))) ==> (($stack[i]) == (old($stack)[i]))));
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
ensures(forall  i:int ::  (($stack[i]) == (old($stack)[i])));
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
ensures(forall  i:int ::  (($stack[i]) == (old($stack)[i])));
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
ensures(forall  i:int ::  (($stack[i]) == (old($stack)[i])));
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
modifies $table;
requires(((value is NullFuncRef) || (value is FuncRef)) || ((value is NullExternRef) || (value is ExternRef)));
requires((idx) >= (0));
requires((idx) < ($table_size));
implementation table_set(idx: int, value: WasmValue)
{
    $table[idx] := value;
}

procedure {:inline 1} table_size() returns (result: int);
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
ensures(forall  table_grow_i:int :: {$table[table_grow_i]} ((((($table_max) == (-1)) || (((old($table_size)) + (delta)) <= ($table_max))) && (((old($table_size)) <= (table_grow_i)) && ((table_grow_i) < ((old($table_size)) + (delta))))) ==> (($table[table_grow_i]) == (value))));
ensures(forall  table_frame_i:int :: {$table[table_frame_i]} ((((($table_max) == (-1)) || (((old($table_size)) + (delta)) <= ($table_max))) && (((table_frame_i) < (old($table_size))) || ((table_frame_i) >= ((old($table_size)) + (delta))))) ==> (($table[table_frame_i]) == (old($table[table_frame_i])))));
ensures(forall  table_failure_i:int :: {$table[table_failure_i]} ((!((($table_max) == (-1)) || (((old($table_size)) + (delta)) <= ($table_max)))) ==> (($table[table_failure_i]) == (old($table[table_failure_i])))));
var global_0: WasmValue;
const global_1: WasmValue;

axiom((global_1) == (I32(to_u32(1119))));
const global_2: WasmValue;

axiom((global_2) == (I32(to_u32(1024))));
const global_3: WasmValue;

axiom((global_3) == (I32(to_u32(66656))));
const global_4: WasmValue;

axiom((global_4) == (I32(to_u32(1024))));
procedure {:inline 1} initGlobals();
modifies $mem_pages;
modifies $table;
modifies $table_size;
modifies $table_max;
modifies global_0;
ensures(($mem_pages) == (2));
ensures(($table_size) == (1));
ensures(($table_max) == (1));
ensures(forall  table_remaining_i:int :: {$table[table_remaining_i]} ((((0) <= (table_remaining_i)) && ((table_remaining_i) < (1))) ==> (($table[table_remaining_i]) == (NullFuncRef()))));
ensures((global_0) == (I32(to_u32(66656))));
implementation initGlobals()
{
    $mem_pages := 2;
    $table_size := 1;
    $table_max := 1;
    havoc $table;
    assume (forall  table_init_i:int :: {$table[table_init_i]} ((((0) <= (table_init_i)) && ((table_init_i) < (1))) ==> (($table[table_init_i]) == (NullFuncRef()))));
    global_0 := I32(to_u32(66656));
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

procedure {:inline 1} printf();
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
implementation printf()
{
    call popDiscard2();
    call push(I32(to_u32(nd_i32())));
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

procedure {:inline 1} malloc();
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
implementation malloc()
{
    call popDiscard1();
    call push(I32(to_u32(nd_i32())));
}

procedure {:inline 1} strlen();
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
implementation strlen()
{
    call popDiscard1();
    call push(I32(to_u32(nd_i32())));
}

procedure {:inline 1} popDiscard3();
modifies $sp;
requires(($sp) >= (3));
ensures(($sp) == ((old($sp)) - (3)));
ensures((0) <= ($sp));
implementation popDiscard3()
{
    $sp := ($sp) - (3);
}

procedure {:inline 1} strncpy();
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
implementation strncpy()
{
    call popDiscard3();
    call push(I32(to_u32(nd_i32())));
}

procedure {:inline 1} atof();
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
implementation atof()
{
    call popDiscard1();
    call push(F64(to_f64(nd_f64())));
}

procedure {:inline 1} wfree();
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
implementation wfree()
{
    call popDiscard1();
}

procedure {:inline 1} setlocale();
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
implementation setlocale()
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

procedure {:inline 1} popArgs2() returns (a1: WasmValue, a2: WasmValue);
modifies $sp;
modifies $stack;
requires(($sp) >= (2));
ensures(($sp) == ((old($sp)) - (2)));
ensures((0) <= ($sp));
ensures(forall  i:int ::  (($stack[i]) == (old($stack)[i])));
ensures((a1) == (old($stack)[(old($sp)) - (2)]));
ensures((a2) == (old($stack)[(old($sp)) - (1)]));
implementation popArgs2() returns (a1: WasmValue, a2: WasmValue)
{
    $sp := ($sp) - (1);
    a2 := $stack[$sp];
    $sp := ($sp) - (1);
    a1 := $stack[$sp];
}

procedure {:inline 1} popArgs1() returns (a1: WasmValue);
modifies $sp;
modifies $stack;
requires(($sp) >= (1));
ensures(($sp) == ((old($sp)) - (1)));
ensures((0) <= ($sp));
ensures(forall  i:int ::  (($stack[i]) == (old($stack)[i])));
ensures((a1) == (old($stack)[(old($sp)) - (1)]));
implementation popArgs1() returns (a1: WasmValue)
{
    $sp := ($sp) - (1);
    a1 := $stack[$sp];
}

procedure {:inline 1} main();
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
implementation main()
{
    var arg1: WasmValue;
    var arg2: WasmValue;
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
    assume (($sp) >= (2));
    call arg1, arg2 := popArgs2();
    loc1 := I32(to_u32(0));
    loc2 := I32(to_u32(0));
    loc3 := I32(to_u32(0));
    loc4 := I32(to_u32(0));
    loc5 := I32(to_u32(0));
    loc6 := I32(to_u32(0));
    loc7 := I32(to_u32(0));
    loc8 := I32(to_u32(0));
    loc9 := I32(to_u32(0));
    loc10 := F64(to_f64(0.0));
    loc11 := F64(to_f64(0.0));
    loc12 := F64(to_f64(0.0));
    call push(global_0);
    call push(I32(64));
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(to_u32(($tmp2->value_i32) - ($tmp1->value_i32))));
    call loc1 := popArgs1();
    call push(loc1);
    call global_0 := popArgs1();
    call push(arg1);
    call push(I32(1));
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(to_u32(if ($tmp2->value_i32) != ($tmp1->value_i32) then (1) else (0))));
    call popToTmp1();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
    if (($tmp1->value_i32) != (0)) {
        goto label$2_end_2;
    }
    call push(loc1);
    call push(arg2);
    call popToTmp1();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
    idx := ($tmp1->value_i32) + (0);
    call load_i := mem_read_s32(idx);
    call push(I32(to_u32(load_i)));
    call popToTmp2();
    call popToTmp1();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
    idx := ($tmp1->value_i32) + (0);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    store_i := $tmp2->value_i32;
    call mem_write_u32(idx, store_i);
    call push(I32(1024));
    call push(loc1);
    call printf();
    call pop();
    goto label$1_end_1;
label$2_end_2:
    call push(arg1);
    call push(I32(3));
    call popToTmp1();
    call popToTmp2();
    assert ($tmp2 is I32);
    assert ($tmp1 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(bv32_to_int(bv32_shl(int_to_bv32($tmp2->value_i32), int_to_bv32(($tmp1->value_i32) mod (32))))));
    call push(I32(4294967288));
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(to_u32(($tmp2->value_i32) + ($tmp1->value_i32))));
    call malloc();
    call loc2 := popArgs1();
    call push(arg1);
    call push(I32(2));
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(to_u32(if (i32_signed($tmp2->value_i32)) < (i32_signed($tmp1->value_i32)) then (1) else (0))));
    call loc3 := popArgs1();
    call push(loc3);
    call popToTmp1();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
    if (($tmp1->value_i32) != (0)) {
        goto label$3_end_3;
    }
    call push(arg2);
    call push(I32(4));
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(to_u32(($tmp2->value_i32) + ($tmp1->value_i32))));
    call arg2 := popArgs1();
    call push(arg1);
    call push(I32(4294967295));
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(to_u32(($tmp2->value_i32) + ($tmp1->value_i32))));
    call loc4 := popArgs1();
    call push(I32(0));
    call loc5 := popArgs1();
    call push(loc2);
    call loc6 := popArgs1();
label$4_start_4:
    call push(arg2);
    call popToTmp1();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
    idx := ($tmp1->value_i32) + (0);
    call load_i := mem_read_s32(idx);
    call push(I32(to_u32(load_i)));
    call loc7 := popArgs1();
    call push(loc7);
    call push(loc7);
    call strlen();
    call loc8 := popArgs1();
    call push(loc8);
    call push(I32(4294967295));
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(to_u32(($tmp2->value_i32) + ($tmp1->value_i32))));
    call loc9 := popArgs1();
    call push(loc9);
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(to_u32(($tmp2->value_i32) + ($tmp1->value_i32))));
    call popToTmp1();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
    idx := ($tmp1->value_i32) + (0);
    call load_i := mem_read_u8(idx);
    call push(I32(load_i));
    call push(I32(44));
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(to_u32(if ($tmp2->value_i32) != ($tmp1->value_i32) then (1) else (0))));
    call popToTmp1();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
    if (($tmp1->value_i32) != (0)) {
        goto label$6_end_7;
    }
    call push(loc6);
    call push(loc8);
    call malloc();
    call push(loc7);
    call push(loc9);
    call strncpy();
    call loc7 := popArgs1();
    call push(loc7);
    call atof();
    call loc10 := popArgs1();
    call push(loc10);
    call popToTmp2();
    call popToTmp1();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
    idx := ($tmp1->value_i32) + (0);
    assert ($tmp2 is F64);
    assert (is_f64($tmp2->value_f64));
    assert (is_u64(f64_real_to_bits($tmp2->value_f64)));
    store_i := f64_real_to_bits($tmp2->value_f64);
    call mem_write_u64(idx, store_i);
    call push(loc7);
    call wfree();
    goto label$5_end_6;
label$6_end_7:
    call push(loc6);
    call push(loc7);
    call atof();
    call loc10 := popArgs1();
    call push(loc10);
    call popToTmp2();
    call popToTmp1();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
    idx := ($tmp1->value_i32) + (0);
    assert ($tmp2 is F64);
    assert (is_f64($tmp2->value_f64));
    assert (is_u64(f64_real_to_bits($tmp2->value_f64)));
    store_i := f64_real_to_bits($tmp2->value_f64);
    call mem_write_u64(idx, store_i);
label$5_end_6:
    call push(loc5);
    call popToTmp1();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
    if (($tmp1->value_i32) != (0)) {
        goto label$8_end_9;
    }
    call push(loc2);
    call popToTmp1();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
    idx := ($tmp1->value_i32) + (0);
    call load_i := mem_read_u64(idx);
    assert (is_f64(f64_bits_to_real(load_i)));
    call push(F64(f64_bits_to_real(load_i)));
    call loc11 := popArgs1();
    call push(loc11);
    call loc12 := popArgs1();
    goto label$7_end_8;
label$8_end_9:
    call push(loc11);
    call push(loc10);
    call push(loc11);
    call push(loc10);
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F64);
    assert ($tmp2 is F64);
    assert (is_f64($tmp2->value_f64));
    assert (is_f64($tmp1->value_f64));
    call push(I32(to_u32(if ($tmp2->value_f64) > ($tmp1->value_f64) then (1) else (0))));
    call popToTmp1();
    call popToTmp2();
    call popToTmp3();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
    if (($tmp1->value_i32) != (0)) {
        call push($tmp3);
    } else {
        call push($tmp2);
    }
    call loc11 := popArgs1();
    call push(loc12);
    call push(loc10);
    call push(loc12);
    call push(loc10);
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F64);
    assert ($tmp2 is F64);
    assert (is_f64($tmp2->value_f64));
    assert (is_f64($tmp1->value_f64));
    call push(I32(to_u32(if ($tmp2->value_f64) < ($tmp1->value_f64) then (1) else (0))));
    call popToTmp1();
    call popToTmp2();
    call popToTmp3();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
    if (($tmp1->value_i32) != (0)) {
        call push($tmp3);
    } else {
        call push($tmp2);
    }
    call loc12 := popArgs1();
label$7_end_8:
    call push(arg2);
    call push(I32(4));
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(to_u32(($tmp2->value_i32) + ($tmp1->value_i32))));
    call arg2 := popArgs1();
    call push(loc6);
    call push(I32(8));
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(to_u32(($tmp2->value_i32) + ($tmp1->value_i32))));
    call loc6 := popArgs1();
    call push(loc4);
    call push(loc5);
    call push(I32(1));
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(to_u32(($tmp2->value_i32) + ($tmp1->value_i32))));
    call loc5 := popArgs1();
    call push(loc5);
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(to_u32(if ($tmp2->value_i32) != ($tmp1->value_i32) then (1) else (0))));
    call popToTmp1();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
    if (($tmp1->value_i32) != (0)) {
        goto label$4_start_4;
    }
label$3_end_3:
    call push(loc1);
    call push(loc11);
    call popToTmp2();
    call popToTmp1();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
    idx := ($tmp1->value_i32) + (32);
    assert ($tmp2 is F64);
    assert (is_f64($tmp2->value_f64));
    assert (is_u64(f64_real_to_bits($tmp2->value_f64)));
    store_i := f64_real_to_bits($tmp2->value_f64);
    call mem_write_u64(idx, store_i);
    call push(loc1);
    call push(loc12);
    call popToTmp2();
    call popToTmp1();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
    idx := ($tmp1->value_i32) + (40);
    assert ($tmp2 is F64);
    assert (is_f64($tmp2->value_f64));
    assert (is_u64(f64_real_to_bits($tmp2->value_f64)));
    store_i := f64_real_to_bits($tmp2->value_f64);
    call mem_write_u64(idx, store_i);
    call push(loc1);
    call push(I32(48));
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(to_u32(($tmp2->value_i32) + ($tmp1->value_i32))));
    call push(loc11);
    call push(loc12);
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F64);
    assert ($tmp2 is F64);
    assert (is_f64($tmp2->value_f64));
    assert (is_f64($tmp1->value_f64));
    call push(F64(to_f64(($tmp2->value_f64) - ($tmp1->value_f64))));
    call loc11 := popArgs1();
    call push(loc11);
    call popToTmp2();
    call popToTmp1();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
    idx := ($tmp1->value_i32) + (0);
    assert ($tmp2 is F64);
    assert (is_f64($tmp2->value_f64));
    assert (is_u64(f64_real_to_bits($tmp2->value_f64)));
    store_i := f64_real_to_bits($tmp2->value_f64);
    call mem_write_u64(idx, store_i);
    call push(I32(1079));
    call push(loc1);
    call push(I32(32));
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(to_u32(($tmp2->value_i32) + ($tmp1->value_i32))));
    call printf();
    call pop();
    call push(I32(6));
    call push(I32(1114));
    call setlocale();
    call pop();
    call push(loc3);
    call popToTmp1();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
    if (($tmp1->value_i32) != (0)) {
        goto label$1_end_1;
    }
    call push(arg1);
    call push(I32(4294967295));
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(to_u32(($tmp2->value_i32) + ($tmp1->value_i32))));
    call arg2 := popArgs1();
label$9_start_10:
    call push(loc2);
    call popToTmp1();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
    idx := ($tmp1->value_i32) + (0);
    call load_i := mem_read_u64(idx);
    assert (is_f64(f64_bits_to_real(load_i)));
    call push(F64(f64_bits_to_real(load_i)));
    call push(loc12);
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F64);
    assert ($tmp2 is F64);
    assert (is_f64($tmp2->value_f64));
    assert (is_f64($tmp1->value_f64));
    call push(F64(to_f64(($tmp2->value_f64) - ($tmp1->value_f64))));
    call push(loc11);
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F64);
    assert ($tmp2 is F64);
    assert (is_f64($tmp2->value_f64));
    assert (is_f64($tmp1->value_f64));
    call push(F64(to_f64(($tmp2->value_f64) / ($tmp1->value_f64))));
    call push(F64(to_f64(7.0)));
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F64);
    assert ($tmp2 is F64);
    assert (is_f64($tmp2->value_f64));
    assert (is_f64($tmp1->value_f64));
    call push(F64(to_f64(($tmp2->value_f64) * ($tmp1->value_f64))));
    call popToTmp1();
    assert ($tmp1 is F64);
    assert (is_f64($tmp1->value_f64));
    call push(F64(to_f64(ceil_real($tmp1->value_f64))));
    call loc10 := popArgs1();
    call push(loc10);
    call popToTmp1();
    assert ($tmp1 is F64);
    call push(F64(to_f64(abs_real($tmp1->value_f64))));
    call push(F64(to_f64(2147483648.0)));
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F64);
    assert ($tmp2 is F64);
    assert (is_f64($tmp2->value_f64));
    assert (is_f64($tmp1->value_f64));
    call push(I32(to_u32(if ($tmp2->value_f64) < ($tmp1->value_f64) then (1) else (0))));
    call popToTmp1();
    assert ($tmp1 is I32);
    call push(I32(to_u32(if ($tmp1->value_i32) == (0) then (1) else (0))));
    call popToTmp1();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
    if (($tmp1->value_i32) != (0)) {
        goto label$11_end_13;
    }
    call push(loc10);
    call popToTmp1();
    assert ($tmp1 is F64);
    assert (is_f64($tmp1->value_f64));
    assert (((if ($tmp1->value_f64) >= (0.0) then (int($tmp1->value_f64)) else (-(int(-($tmp1->value_f64))))) >= (-(TWO31))) && ((if ($tmp1->value_f64) >= (0.0) then (int($tmp1->value_f64)) else (-(int(-($tmp1->value_f64))))) < (TWO31)));
    call push(I32(to_u32(if ($tmp1->value_f64) >= (0.0) then (int($tmp1->value_f64)) else (-(int(-($tmp1->value_f64)))))));
    call loc5 := popArgs1();
    goto label$10_end_12;
label$11_end_13:
    call push(I32(2147483648));
    call loc5 := popArgs1();
label$10_end_12:
    call push(loc1);
    call push(loc5);
    call push(I32(9601));
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(to_u32(($tmp2->value_i32) + ($tmp1->value_i32))));
    call popToTmp2();
    call popToTmp1();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
    idx := ($tmp1->value_i32) + (16);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    store_i := $tmp2->value_i32;
    call mem_write_u32(idx, store_i);
    call push(I32(1115));
    call push(loc1);
    call push(I32(16));
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(to_u32(($tmp2->value_i32) + ($tmp1->value_i32))));
    call printf();
    call pop();
    call push(loc2);
    call push(I32(8));
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(to_u32(($tmp2->value_i32) + ($tmp1->value_i32))));
    call loc2 := popArgs1();
    call push(arg2);
    call push(I32(4294967295));
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(to_u32(($tmp2->value_i32) + ($tmp1->value_i32))));
    call arg2 := popArgs1();
    call push(arg2);
    call popToTmp1();
    assert ($tmp1 is I32);
    assert (is_u32($tmp1->value_i32));
    if (($tmp1->value_i32) != (0)) {
        goto label$9_start_10;
    }
label$1_end_1:
    call push(loc1);
    call push(I32(64));
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert ($tmp2 is I32);
    assert (is_u32($tmp2->value_i32));
    assert (is_u32($tmp1->value_i32));
    call push(I32(to_u32(($tmp2->value_i32) + ($tmp1->value_i32))));
    call global_0 := popArgs1();
    call push(I32(0));
}

procedure BoogieEntry__0128504f97d00bc7a7cc3096722c0f82b2c59e77bb3745432521738edb250d85();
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
implementation BoogieEntry__0128504f97d00bc7a7cc3096722c0f82b2c59e77bb3745432521738edb250d85()
{
    var c: int;
    call initGlobals();
    call InitRuntime();
    while (true)
    invariant (0) == ($sp);
    {
        havoc c;
        assume (((0) <= (c)) && ((c) < (2)));
        if ((c) == (0)) {
            call __wasm_call_ctors();
        } else if ((c) == (1)) {
            call push(I32(to_u32(nd_i32())));
            call push(I32(to_u32(nd_i32())));
            call main();
            call popDiscard1();
        }
    }
}

