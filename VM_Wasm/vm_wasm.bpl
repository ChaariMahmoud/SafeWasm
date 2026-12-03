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

var $table: [int]WasmValue;

var $table_size: int;

var $table_max: int;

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

function i32_clz(x: int) returns (result: int);

function i64_clz(x: int) returns (result: int);

function i32_ctz(x: int) returns (result: int);

function i64_ctz(x: int) returns (result: int);

function i32_popcnt(x: int) returns (result: int);

function i64_popcnt(x: int) returns (result: int);

axiom((i32_clz(0)) == (32));

axiom((i64_clz(0)) == (64));

axiom((i32_ctz(0)) == (32));

axiom((i64_ctz(0)) == (64));

axiom((i32_popcnt(0)) == (0));

axiom((i64_popcnt(0)) == (0));

axiom(forall  x:int ::  ((is_u32(x)) ==> (((i32_clz(x)) >= (0)) && ((i32_clz(x)) <= (32)))));

axiom(forall  x:int ::  ((is_u64(x)) ==> (((i64_clz(x)) >= (0)) && ((i64_clz(x)) <= (64)))));

axiom(forall  x:int ::  ((is_u32(x)) ==> (((i32_ctz(x)) >= (0)) && ((i32_ctz(x)) <= (32)))));

axiom(forall  x:int ::  ((is_u64(x)) ==> (((i64_ctz(x)) >= (0)) && ((i64_ctz(x)) <= (64)))));

axiom(forall  x:int ::  ((is_u32(x)) ==> (((i32_popcnt(x)) >= (0)) && ((i32_popcnt(x)) <= (32)))));

axiom(forall  x:int ::  ((is_u64(x)) ==> (((i64_popcnt(x)) >= (0)) && ((i64_popcnt(x)) <= (64)))));

axiom(forall  x:int ::  (((is_u32(x)) && ((x) > (0))) ==> ((i32_popcnt(x)) == ((i32_popcnt((x) div (2))) + ((x) mod (2))))));

axiom(forall  x:int ::  (((is_u64(x)) && ((x) > (0))) ==> ((i64_popcnt(x)) == ((i64_popcnt((x) div (2))) + ((x) mod (2))))));

axiom(forall  x:int ::  (((is_u32(x)) && ((x) > (0))) ==> ((i32_ctz(x)) == (if ((x) mod (2)) == (1) then (0) else ((1) + (i32_ctz((x) div (2))))))));

axiom(forall  x:int ::  (((is_u64(x)) && ((x) > (0))) ==> ((i64_ctz(x)) == (if ((x) mod (2)) == (1) then (0) else ((1) + (i64_ctz((x) div (2))))))));

axiom(forall  x:int ::  (((is_u32(x)) && ((x) > (0))) ==> ((i32_clz(x)) == (if (x) < (TWO31) then ((1) + (i32_clz((x) * (2)))) else (0)))));

axiom(forall  x:int ::  (((is_u64(x)) && ((x) > (0))) ==> ((i64_clz(x)) == (if (x) < (TWO63) then ((1) + (i64_clz((x) * (2)))) else (0)))));

function {:inline} SW_copy(m: [int]bv8, dst: int, src: int, len: int): [int]bv8 { (lambda a: int :: (if dst <= a && a < dst + len then m[src + (a - dst)] else m[a])) }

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
    assert (((0) <= (result)) && ((result) < (65536)));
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

procedure {:inline 1} memory_fill(dst: int, value: int, len: int);
modifies $mem;
requires((len) >= (0));
ensures(forall  a:int :: {$mem[a]} ((((a) >= (dst)) && ((a) < ((dst) + (len)))) ==> (($mem[a]) == (int_to_bv8(value)))));
ensures(forall  a:int :: {$mem[a]} ((((a) < (dst)) || ((a) >= ((dst) + (len)))) ==> (($mem[a]) == (old($mem[a])))));
implementation memory_fill(dst: int, value: int, len: int)
{
    var before: [int]bv8;
    before := $mem;
    $mem := (lambda a: int :: (if dst <= a && a < dst + len then int_to_bv8(value) else before[a]));
}

procedure {:inline 1} memory_copy(dst: int, src: int, len: int);
modifies $mem;
requires len >= 0;
ensures $mem == SW_copy(old($mem), dst, src, len);

implementation memory_copy(dst: int, src: int, len: int)
{
    var before: [int]bv8;
    before := $mem;
    $mem := (lambda a: int :: (if dst <= a && a < dst + len then before[src + (a - dst)] else before[a]));
}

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

procedure  push(val: WasmValue);
modifies $sp;
modifies $stack;
requires((0) <= ($sp));
ensures(($sp) == ((old($sp)) + (1)));
ensures $stack == old($stack)[old($sp) := val];
ensures((0) <= ($sp));
implementation {:inline 1} push(val: WasmValue)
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

procedure {:inline 1} table_get(idx: int) returns (result: WasmValue);
requires((idx) >= (0));
requires((idx) < ($table_size));
ensures((result) == ($table[idx]));
ensures(((result is NullFuncRef) || (result is FuncRef)) || ((result is NullExternRef) || (result is ExternRef)));
requires (($table[idx] is NullFuncRef) || ($table[idx] is FuncRef) || ($table[idx] is NullExternRef) || ($table[idx] is ExternRef));

implementation table_get(idx: int) returns (result: WasmValue)
{
    result := $table[idx];
}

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

procedure {:inline 1} table_grow(value: WasmValue, delta: int) returns (oldSize: int);
modifies $table;
modifies $table_size;
requires(((value is NullFuncRef) || (value is FuncRef)) || ((value is NullExternRef) || (value is ExternRef)));
requires((delta) >= (0));
ensures(((($table_max) == (-1)) || (((old($table_size)) + (delta)) <= ($table_max))) ==> ((oldSize) == (old($table_size))));
ensures(((($table_max) == (-1)) || (((old($table_size)) + (delta)) <= ($table_max))) ==> (($table_size) == ((old($table_size)) + (delta))));
ensures((!((($table_max) == (-1)) || (((old($table_size)) + (delta)) <= ($table_max)))) ==> ((oldSize) == (-1)));
ensures((!((($table_max) == (-1)) || (((old($table_size)) + (delta)) <= ($table_max)))) ==> (($table_size) == (old($table_size))));
ensures (forall i: int :: oldSize != -1 && old($table_size) <= i && i < $table_size ==> $table[i] == value);
ensures (forall i: int :: oldSize != -1 && (i < old($table_size) || i >= $table_size) ==> $table[i] == old($table)[i]);
ensures oldSize == -1 ==> $table == old($table);
requires $table_size >= 0;

implementation table_grow(value: WasmValue, delta: int) returns (oldSize: int)
{
    var before: [int]WasmValue;
    var start: int;
    var finish: int;
    before := $table;
    start := $table_size;
    finish := start + delta;
    if ($table_max == -1 || finish <= $table_max) {
        oldSize := start;
        $table_size := finish;
        $table := (lambda i: int :: (if start <= i && i < finish then value else before[i]));
    } else {
        oldSize := -1;
    }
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

procedure {:inline 1} SW_i32_or();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(bv32_to_int(bv32_or(int_to_bv32((old($stack)[old($sp) - 2])->value_i32), int_to_bv32((old($stack)[old($sp) - 1])->value_i32))))];

implementation SW_i32_or()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert is_u32(($tmp1)->value_i32);
    assert ($tmp2 is I32);
    assert is_u32(($tmp2)->value_i32);
    call push(I32(bv32_to_int(bv32_or(int_to_bv32(($tmp2)->value_i32), int_to_bv32(($tmp1)->value_i32)))));
}

procedure {:inline 1} SW_i32_xor();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(bv32_to_int(bv32_xor(int_to_bv32((old($stack)[old($sp) - 2])->value_i32), int_to_bv32((old($stack)[old($sp) - 1])->value_i32))))];

implementation SW_i32_xor()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert is_u32(($tmp1)->value_i32);
    assert ($tmp2 is I32);
    assert is_u32(($tmp2)->value_i32);
    call push(I32(bv32_to_int(bv32_xor(int_to_bv32(($tmp2)->value_i32), int_to_bv32(($tmp1)->value_i32)))));
}

procedure {:inline 1} SW_i32_shr_u();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(bv32_to_int(bv32_shr_u(int_to_bv32((old($stack)[old($sp) - 2])->value_i32), int_to_bv32(((old($stack)[old($sp) - 1])->value_i32) mod 32))))];

implementation SW_i32_shr_u()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert is_u32(($tmp1)->value_i32);
    assert ($tmp2 is I32);
    assert is_u32(($tmp2)->value_i32);
    call push(I32(bv32_to_int(bv32_shr_u(int_to_bv32(($tmp2)->value_i32), int_to_bv32((($tmp1)->value_i32) mod 32)))));
}

procedure {:inline 1} SW_i32_rotl();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(bv32_to_int(bv32_or(bv32_shl(int_to_bv32((old($stack)[old($sp) - 2])->value_i32), int_to_bv32(((old($stack)[old($sp) - 1])->value_i32) mod 32)), bv32_shr_u(int_to_bv32((old($stack)[old($sp) - 2])->value_i32), int_to_bv32((32 - (((old($stack)[old($sp) - 1])->value_i32) mod 32)) mod 32)))))];

implementation SW_i32_rotl()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert is_u32(($tmp1)->value_i32);
    assert ($tmp2 is I32);
    assert is_u32(($tmp2)->value_i32);
    call push(I32(bv32_to_int(bv32_or(bv32_shl(int_to_bv32(($tmp2)->value_i32), int_to_bv32((($tmp1)->value_i32) mod 32)), bv32_shr_u(int_to_bv32(($tmp2)->value_i32), int_to_bv32((32 - ((($tmp1)->value_i32) mod 32)) mod 32))))));
}

procedure {:inline 1} SW_i32_rotr();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(bv32_to_int(bv32_or(bv32_shr_u(int_to_bv32((old($stack)[old($sp) - 2])->value_i32), int_to_bv32(((old($stack)[old($sp) - 1])->value_i32) mod 32)), bv32_shl(int_to_bv32((old($stack)[old($sp) - 2])->value_i32), int_to_bv32((32 - (((old($stack)[old($sp) - 1])->value_i32) mod 32)) mod 32)))))];

implementation SW_i32_rotr()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert is_u32(($tmp1)->value_i32);
    assert ($tmp2 is I32);
    assert is_u32(($tmp2)->value_i32);
    call push(I32(bv32_to_int(bv32_or(bv32_shr_u(int_to_bv32(($tmp2)->value_i32), int_to_bv32((($tmp1)->value_i32) mod 32)), bv32_shl(int_to_bv32(($tmp2)->value_i32), int_to_bv32((32 - ((($tmp1)->value_i32) mod 32)) mod 32))))));
}

procedure {:inline 1} SW_i32_le_s();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if i32_signed((old($stack)[old($sp) - 2])->value_i32) <= i32_signed((old($stack)[old($sp) - 1])->value_i32) then 1 else 0))];

implementation SW_i32_le_s()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert is_u32(($tmp1)->value_i32);
    assert ($tmp2 is I32);
    assert is_u32(($tmp2)->value_i32);
    call push(I32(to_u32(if i32_signed(($tmp2)->value_i32) <= i32_signed(($tmp1)->value_i32) then 1 else 0)));
}

procedure {:inline 1} SW_i32_le_u();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_i32 <= (old($stack)[old($sp) - 1])->value_i32 then 1 else 0))];

implementation SW_i32_le_u()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert is_u32(($tmp1)->value_i32);
    assert ($tmp2 is I32);
    assert is_u32(($tmp2)->value_i32);
    call push(I32(to_u32(if ($tmp2)->value_i32 <= ($tmp1)->value_i32 then 1 else 0)));
}

procedure {:inline 1} SW_i32_gt_s();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if i32_signed((old($stack)[old($sp) - 2])->value_i32) > i32_signed((old($stack)[old($sp) - 1])->value_i32) then 1 else 0))];

implementation SW_i32_gt_s()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert is_u32(($tmp1)->value_i32);
    assert ($tmp2 is I32);
    assert is_u32(($tmp2)->value_i32);
    call push(I32(to_u32(if i32_signed(($tmp2)->value_i32) > i32_signed(($tmp1)->value_i32) then 1 else 0)));
}

procedure {:inline 1} SW_i32_gt_u();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_i32 > (old($stack)[old($sp) - 1])->value_i32 then 1 else 0))];

implementation SW_i32_gt_u()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert is_u32(($tmp1)->value_i32);
    assert ($tmp2 is I32);
    assert is_u32(($tmp2)->value_i32);
    call push(I32(to_u32(if ($tmp2)->value_i32 > ($tmp1)->value_i32 then 1 else 0)));
}

procedure {:inline 1} SW_i32_ge_s();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if i32_signed((old($stack)[old($sp) - 2])->value_i32) >= i32_signed((old($stack)[old($sp) - 1])->value_i32) then 1 else 0))];

implementation SW_i32_ge_s()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert is_u32(($tmp1)->value_i32);
    assert ($tmp2 is I32);
    assert is_u32(($tmp2)->value_i32);
    call push(I32(to_u32(if i32_signed(($tmp2)->value_i32) >= i32_signed(($tmp1)->value_i32) then 1 else 0)));
}

procedure {:inline 1} SW_i32_ge_u();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_i32 >= (old($stack)[old($sp) - 1])->value_i32 then 1 else 0))];

implementation SW_i32_ge_u()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert is_u32(($tmp1)->value_i32);
    assert ($tmp2 is I32);
    assert is_u32(($tmp2)->value_i32);
    call push(I32(to_u32(if ($tmp2)->value_i32 >= ($tmp1)->value_i32 then 1 else 0)));
}

procedure {:inline 1} SW_i32_clz();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I32(i32_clz((old($stack)[old($sp) - 1])->value_i32))];

implementation SW_i32_clz()
{
    call popToTmp1();
    assert ($tmp1 is I32);
    assert is_u32(($tmp1)->value_i32);
    call push(I32(i32_clz(($tmp1)->value_i32)));
}

procedure {:inline 1} SW_i32_ctz();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I32(i32_ctz((old($stack)[old($sp) - 1])->value_i32))];

implementation SW_i32_ctz()
{
    call popToTmp1();
    assert ($tmp1 is I32);
    assert is_u32(($tmp1)->value_i32);
    call push(I32(i32_ctz(($tmp1)->value_i32)));
}

procedure {:inline 1} SW_i32_popcnt();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I32(i32_popcnt((old($stack)[old($sp) - 1])->value_i32))];

implementation SW_i32_popcnt()
{
    call popToTmp1();
    assert ($tmp1 is I32);
    assert is_u32(($tmp1)->value_i32);
    call push(I32(i32_popcnt(($tmp1)->value_i32)));
}

procedure {:inline 1} SW_i32_div_s();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
requires ($stack[$sp - 1])->value_i32 != 0;
requires i32_signed(($stack[$sp - 1])->value_i32) != 0;
requires !(i32_signed(($stack[$sp - 2])->value_i32) == -2147483648 && i32_signed(($stack[$sp - 1])->value_i32) == -1);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(int_div_s(i32_signed((old($stack)[old($sp) - 2])->value_i32), i32_signed((old($stack)[old($sp) - 1])->value_i32))))];

implementation SW_i32_div_s()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert is_u32(($tmp1)->value_i32);
    assert ($tmp2 is I32);
    assert is_u32(($tmp2)->value_i32);
    assert ($tmp1)->value_i32 != 0;
    assert i32_signed(($tmp1)->value_i32) != 0;
    assert !(i32_signed(($tmp2)->value_i32) == -2147483648 && i32_signed(($tmp1)->value_i32) == -1);
    call push(I32(to_u32(int_div_s(i32_signed(($tmp2)->value_i32), i32_signed(($tmp1)->value_i32)))));
}

procedure {:inline 1} SW_i32_div_u();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
requires ($stack[$sp - 1])->value_i32 != 0;
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(int_div_u((old($stack)[old($sp) - 2])->value_i32, (old($stack)[old($sp) - 1])->value_i32)))];

implementation SW_i32_div_u()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert is_u32(($tmp1)->value_i32);
    assert ($tmp2 is I32);
    assert is_u32(($tmp2)->value_i32);
    assert ($tmp1)->value_i32 != 0;
    call push(I32(to_u32(int_div_u(($tmp2)->value_i32, ($tmp1)->value_i32))));
}

procedure {:inline 1} SW_i32_rem_s();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
requires ($stack[$sp - 1])->value_i32 != 0;
requires i32_signed(($stack[$sp - 1])->value_i32) != 0;
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(int_rem_s(i32_signed((old($stack)[old($sp) - 2])->value_i32), i32_signed((old($stack)[old($sp) - 1])->value_i32))))];

implementation SW_i32_rem_s()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert is_u32(($tmp1)->value_i32);
    assert ($tmp2 is I32);
    assert is_u32(($tmp2)->value_i32);
    assert ($tmp1)->value_i32 != 0;
    assert i32_signed(($tmp1)->value_i32) != 0;
    call push(I32(to_u32(int_rem_s(i32_signed(($tmp2)->value_i32), i32_signed(($tmp1)->value_i32)))));
}

procedure {:inline 1} SW_i32_rem_u();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
requires ($stack[$sp - 1])->value_i32 != 0;
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(int_rem_u((old($stack)[old($sp) - 2])->value_i32, (old($stack)[old($sp) - 1])->value_i32)))];

implementation SW_i32_rem_u()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert is_u32(($tmp1)->value_i32);
    assert ($tmp2 is I32);
    assert is_u32(($tmp2)->value_i32);
    assert ($tmp1)->value_i32 != 0;
    call push(I32(to_u32(int_rem_u(($tmp2)->value_i32, ($tmp1)->value_i32))));
}

procedure {:inline 1} SW_i32_extend8_s();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I32(to_u32(if (((old($stack)[old($sp) - 1])->value_i32) mod 256) < 128 then (((old($stack)[old($sp) - 1])->value_i32) mod 256) else (((old($stack)[old($sp) - 1])->value_i32) mod 256) - 256))];

implementation SW_i32_extend8_s()
{
    call popToTmp1();
    assert ($tmp1 is I32);
    assert is_u32(($tmp1)->value_i32);
    call push(I32(to_u32(if ((($tmp1)->value_i32) mod 256) < 128 then ((($tmp1)->value_i32) mod 256) else ((($tmp1)->value_i32) mod 256) - 256)));
}

procedure {:inline 1} SW_i32_extend16_s();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I32(to_u32(if (((old($stack)[old($sp) - 1])->value_i32) mod 65536) < 32768 then (((old($stack)[old($sp) - 1])->value_i32) mod 65536) else (((old($stack)[old($sp) - 1])->value_i32) mod 65536) - 65536))];

implementation SW_i32_extend16_s()
{
    call popToTmp1();
    assert ($tmp1 is I32);
    assert is_u32(($tmp1)->value_i32);
    call push(I32(to_u32(if ((($tmp1)->value_i32) mod 65536) < 32768 then ((($tmp1)->value_i32) mod 65536) else ((($tmp1)->value_i32) mod 65536) - 65536)));
}

procedure {:inline 1} SW_i64_sub();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
requires ($stack[$sp - 2] is I64);
requires is_u64(($stack[$sp - 2])->value_i64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I64(to_u64((old($stack)[old($sp) - 2])->value_i64 - (old($stack)[old($sp) - 1])->value_i64))];

implementation SW_i64_sub()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I64);
    assert is_u64(($tmp1)->value_i64);
    assert ($tmp2 is I64);
    assert is_u64(($tmp2)->value_i64);
    call push(I64(to_u64(($tmp2)->value_i64 - ($tmp1)->value_i64)));
}

procedure {:inline 1} SW_i64_mul();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
requires ($stack[$sp - 2] is I64);
requires is_u64(($stack[$sp - 2])->value_i64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I64(to_u64((old($stack)[old($sp) - 2])->value_i64 * (old($stack)[old($sp) - 1])->value_i64))];

implementation SW_i64_mul()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I64);
    assert is_u64(($tmp1)->value_i64);
    assert ($tmp2 is I64);
    assert is_u64(($tmp2)->value_i64);
    call push(I64(to_u64(($tmp2)->value_i64 * ($tmp1)->value_i64)));
}

procedure {:inline 1} SW_i64_or();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
requires ($stack[$sp - 2] is I64);
requires is_u64(($stack[$sp - 2])->value_i64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I64(bv64_to_int(bv64_or(int_to_bv64((old($stack)[old($sp) - 2])->value_i64), int_to_bv64((old($stack)[old($sp) - 1])->value_i64))))];

implementation SW_i64_or()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I64);
    assert is_u64(($tmp1)->value_i64);
    assert ($tmp2 is I64);
    assert is_u64(($tmp2)->value_i64);
    call push(I64(bv64_to_int(bv64_or(int_to_bv64(($tmp2)->value_i64), int_to_bv64(($tmp1)->value_i64)))));
}

procedure {:inline 1} SW_i64_xor();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
requires ($stack[$sp - 2] is I64);
requires is_u64(($stack[$sp - 2])->value_i64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I64(bv64_to_int(bv64_xor(int_to_bv64((old($stack)[old($sp) - 2])->value_i64), int_to_bv64((old($stack)[old($sp) - 1])->value_i64))))];

implementation SW_i64_xor()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I64);
    assert is_u64(($tmp1)->value_i64);
    assert ($tmp2 is I64);
    assert is_u64(($tmp2)->value_i64);
    call push(I64(bv64_to_int(bv64_xor(int_to_bv64(($tmp2)->value_i64), int_to_bv64(($tmp1)->value_i64)))));
}

procedure {:inline 1} SW_i64_rotl();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
requires ($stack[$sp - 2] is I64);
requires is_u64(($stack[$sp - 2])->value_i64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I64(bv64_to_int(bv64_or(bv64_shl(int_to_bv64((old($stack)[old($sp) - 2])->value_i64), int_to_bv64(((old($stack)[old($sp) - 1])->value_i64) mod 64)), bv64_shr_u(int_to_bv64((old($stack)[old($sp) - 2])->value_i64), int_to_bv64((64 - (((old($stack)[old($sp) - 1])->value_i64) mod 64)) mod 64)))))];

implementation SW_i64_rotl()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I64);
    assert is_u64(($tmp1)->value_i64);
    assert ($tmp2 is I64);
    assert is_u64(($tmp2)->value_i64);
    call push(I64(bv64_to_int(bv64_or(bv64_shl(int_to_bv64(($tmp2)->value_i64), int_to_bv64((($tmp1)->value_i64) mod 64)), bv64_shr_u(int_to_bv64(($tmp2)->value_i64), int_to_bv64((64 - ((($tmp1)->value_i64) mod 64)) mod 64))))));
}

procedure {:inline 1} SW_i64_rotr();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
requires ($stack[$sp - 2] is I64);
requires is_u64(($stack[$sp - 2])->value_i64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I64(bv64_to_int(bv64_or(bv64_shr_u(int_to_bv64((old($stack)[old($sp) - 2])->value_i64), int_to_bv64(((old($stack)[old($sp) - 1])->value_i64) mod 64)), bv64_shl(int_to_bv64((old($stack)[old($sp) - 2])->value_i64), int_to_bv64((64 - (((old($stack)[old($sp) - 1])->value_i64) mod 64)) mod 64)))))];

implementation SW_i64_rotr()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I64);
    assert is_u64(($tmp1)->value_i64);
    assert ($tmp2 is I64);
    assert is_u64(($tmp2)->value_i64);
    call push(I64(bv64_to_int(bv64_or(bv64_shr_u(int_to_bv64(($tmp2)->value_i64), int_to_bv64((($tmp1)->value_i64) mod 64)), bv64_shl(int_to_bv64(($tmp2)->value_i64), int_to_bv64((64 - ((($tmp1)->value_i64) mod 64)) mod 64))))));
}

procedure {:inline 1} SW_i64_lt_u();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
requires ($stack[$sp - 2] is I64);
requires is_u64(($stack[$sp - 2])->value_i64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_i64 < (old($stack)[old($sp) - 1])->value_i64 then 1 else 0))];

implementation SW_i64_lt_u()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I64);
    assert is_u64(($tmp1)->value_i64);
    assert ($tmp2 is I64);
    assert is_u64(($tmp2)->value_i64);
    call push(I32(to_u32(if ($tmp2)->value_i64 < ($tmp1)->value_i64 then 1 else 0)));
}

procedure {:inline 1} SW_i64_gt_s();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
requires ($stack[$sp - 2] is I64);
requires is_u64(($stack[$sp - 2])->value_i64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if i64_signed((old($stack)[old($sp) - 2])->value_i64) > i64_signed((old($stack)[old($sp) - 1])->value_i64) then 1 else 0))];

implementation SW_i64_gt_s()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I64);
    assert is_u64(($tmp1)->value_i64);
    assert ($tmp2 is I64);
    assert is_u64(($tmp2)->value_i64);
    call push(I32(to_u32(if i64_signed(($tmp2)->value_i64) > i64_signed(($tmp1)->value_i64) then 1 else 0)));
}

procedure {:inline 1} SW_i64_ge_s();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
requires ($stack[$sp - 2] is I64);
requires is_u64(($stack[$sp - 2])->value_i64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if i64_signed((old($stack)[old($sp) - 2])->value_i64) >= i64_signed((old($stack)[old($sp) - 1])->value_i64) then 1 else 0))];

implementation SW_i64_ge_s()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I64);
    assert is_u64(($tmp1)->value_i64);
    assert ($tmp2 is I64);
    assert is_u64(($tmp2)->value_i64);
    call push(I32(to_u32(if i64_signed(($tmp2)->value_i64) >= i64_signed(($tmp1)->value_i64) then 1 else 0)));
}

procedure {:inline 1} SW_i64_ge_u();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
requires ($stack[$sp - 2] is I64);
requires is_u64(($stack[$sp - 2])->value_i64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_i64 >= (old($stack)[old($sp) - 1])->value_i64 then 1 else 0))];

implementation SW_i64_ge_u()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I64);
    assert is_u64(($tmp1)->value_i64);
    assert ($tmp2 is I64);
    assert is_u64(($tmp2)->value_i64);
    call push(I32(to_u32(if ($tmp2)->value_i64 >= ($tmp1)->value_i64 then 1 else 0)));
}

procedure {:inline 1} SW_i64_eqz();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I32(to_u32(if (old($stack)[old($sp) - 1])->value_i64 == 0 then 1 else 0))];

implementation SW_i64_eqz()
{
    call popToTmp1();
    assert ($tmp1 is I64);
    assert is_u64(($tmp1)->value_i64);
    call push(I32(to_u32(if ($tmp1)->value_i64 == 0 then 1 else 0)));
}

procedure {:inline 1} SW_i64_clz();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I64(i64_clz((old($stack)[old($sp) - 1])->value_i64))];

implementation SW_i64_clz()
{
    call popToTmp1();
    assert ($tmp1 is I64);
    assert is_u64(($tmp1)->value_i64);
    call push(I64(i64_clz(($tmp1)->value_i64)));
}

procedure {:inline 1} SW_i64_ctz();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I64(i64_ctz((old($stack)[old($sp) - 1])->value_i64))];

implementation SW_i64_ctz()
{
    call popToTmp1();
    assert ($tmp1 is I64);
    assert is_u64(($tmp1)->value_i64);
    call push(I64(i64_ctz(($tmp1)->value_i64)));
}

procedure {:inline 1} SW_i64_popcnt();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I64(i64_popcnt((old($stack)[old($sp) - 1])->value_i64))];

implementation SW_i64_popcnt()
{
    call popToTmp1();
    assert ($tmp1 is I64);
    assert is_u64(($tmp1)->value_i64);
    call push(I64(i64_popcnt(($tmp1)->value_i64)));
}

procedure {:inline 1} SW_i64_div_s();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
requires ($stack[$sp - 2] is I64);
requires is_u64(($stack[$sp - 2])->value_i64);
requires ($stack[$sp - 1])->value_i64 != 0;
requires i64_signed(($stack[$sp - 1])->value_i64) != 0;
requires !(i64_signed(($stack[$sp - 2])->value_i64) == -9223372036854775808 && i64_signed(($stack[$sp - 1])->value_i64) == -1);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I64(to_u64(int_div_s(i64_signed((old($stack)[old($sp) - 2])->value_i64), i64_signed((old($stack)[old($sp) - 1])->value_i64))))];

implementation SW_i64_div_s()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I64);
    assert is_u64(($tmp1)->value_i64);
    assert ($tmp2 is I64);
    assert is_u64(($tmp2)->value_i64);
    assert ($tmp1)->value_i64 != 0;
    assert i64_signed(($tmp1)->value_i64) != 0;
    assert !(i64_signed(($tmp2)->value_i64) == -9223372036854775808 && i64_signed(($tmp1)->value_i64) == -1);
    call push(I64(to_u64(int_div_s(i64_signed(($tmp2)->value_i64), i64_signed(($tmp1)->value_i64)))));
}

procedure {:inline 1} SW_i64_rem_s();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
requires ($stack[$sp - 2] is I64);
requires is_u64(($stack[$sp - 2])->value_i64);
requires ($stack[$sp - 1])->value_i64 != 0;
requires i64_signed(($stack[$sp - 1])->value_i64) != 0;
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I64(to_u64(int_rem_s(i64_signed((old($stack)[old($sp) - 2])->value_i64), i64_signed((old($stack)[old($sp) - 1])->value_i64))))];

implementation SW_i64_rem_s()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I64);
    assert is_u64(($tmp1)->value_i64);
    assert ($tmp2 is I64);
    assert is_u64(($tmp2)->value_i64);
    assert ($tmp1)->value_i64 != 0;
    assert i64_signed(($tmp1)->value_i64) != 0;
    call push(I64(to_u64(int_rem_s(i64_signed(($tmp2)->value_i64), i64_signed(($tmp1)->value_i64)))));
}

procedure {:inline 1} SW_i64_extend8_s();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I64(to_u64(if (((old($stack)[old($sp) - 1])->value_i64) mod 256) < 128 then (((old($stack)[old($sp) - 1])->value_i64) mod 256) else (((old($stack)[old($sp) - 1])->value_i64) mod 256) - 256))];

implementation SW_i64_extend8_s()
{
    call popToTmp1();
    assert ($tmp1 is I64);
    assert is_u64(($tmp1)->value_i64);
    call push(I64(to_u64(if ((($tmp1)->value_i64) mod 256) < 128 then ((($tmp1)->value_i64) mod 256) else ((($tmp1)->value_i64) mod 256) - 256)));
}

procedure {:inline 1} SW_i64_extend16_s();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I64(to_u64(if (((old($stack)[old($sp) - 1])->value_i64) mod 65536) < 32768 then (((old($stack)[old($sp) - 1])->value_i64) mod 65536) else (((old($stack)[old($sp) - 1])->value_i64) mod 65536) - 65536))];

implementation SW_i64_extend16_s()
{
    call popToTmp1();
    assert ($tmp1 is I64);
    assert is_u64(($tmp1)->value_i64);
    call push(I64(to_u64(if ((($tmp1)->value_i64) mod 65536) < 32768 then ((($tmp1)->value_i64) mod 65536) else ((($tmp1)->value_i64) mod 65536) - 65536)));
}

procedure {:inline 1} SW_i64_extend32_s();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I64(to_u64(if (((old($stack)[old($sp) - 1])->value_i64) mod 4294967296) < 2147483648 then (((old($stack)[old($sp) - 1])->value_i64) mod 4294967296) else (((old($stack)[old($sp) - 1])->value_i64) mod 4294967296) - 4294967296))];

implementation SW_i64_extend32_s()
{
    call popToTmp1();
    assert ($tmp1 is I64);
    assert is_u64(($tmp1)->value_i64);
    call push(I64(to_u64(if ((($tmp1)->value_i64) mod 4294967296) < 2147483648 then ((($tmp1)->value_i64) mod 4294967296) else ((($tmp1)->value_i64) mod 4294967296) - 4294967296)));
}

procedure {:inline 1} SW_f32_add();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires ($stack[$sp - 2] is F32);
requires is_f32(($stack[$sp - 2])->value_f32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := F32(to_f32((old($stack)[old($sp) - 2])->value_f32 + (old($stack)[old($sp) - 1])->value_f32))];

implementation SW_f32_add()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F32);
    assert is_f32(($tmp1)->value_f32);
    assert ($tmp2 is F32);
    assert is_f32(($tmp2)->value_f32);
    call push(F32(to_f32(($tmp2)->value_f32 + ($tmp1)->value_f32)));
}

procedure {:inline 1} SW_f32_sub();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires ($stack[$sp - 2] is F32);
requires is_f32(($stack[$sp - 2])->value_f32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := F32(to_f32((old($stack)[old($sp) - 2])->value_f32 - (old($stack)[old($sp) - 1])->value_f32))];

implementation SW_f32_sub()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F32);
    assert is_f32(($tmp1)->value_f32);
    assert ($tmp2 is F32);
    assert is_f32(($tmp2)->value_f32);
    call push(F32(to_f32(($tmp2)->value_f32 - ($tmp1)->value_f32)));
}

procedure {:inline 1} SW_f32_mul();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires ($stack[$sp - 2] is F32);
requires is_f32(($stack[$sp - 2])->value_f32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := F32(to_f32((old($stack)[old($sp) - 2])->value_f32 * (old($stack)[old($sp) - 1])->value_f32))];

implementation SW_f32_mul()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F32);
    assert is_f32(($tmp1)->value_f32);
    assert ($tmp2 is F32);
    assert is_f32(($tmp2)->value_f32);
    call push(F32(to_f32(($tmp2)->value_f32 * ($tmp1)->value_f32)));
}

procedure {:inline 1} SW_f32_div();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires ($stack[$sp - 2] is F32);
requires is_f32(($stack[$sp - 2])->value_f32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := F32(to_f32((old($stack)[old($sp) - 2])->value_f32 / (old($stack)[old($sp) - 1])->value_f32))];

implementation SW_f32_div()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F32);
    assert is_f32(($tmp1)->value_f32);
    assert ($tmp2 is F32);
    assert is_f32(($tmp2)->value_f32);
    call push(F32(to_f32(($tmp2)->value_f32 / ($tmp1)->value_f32)));
}

procedure {:inline 1} SW_f32_min();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires ($stack[$sp - 2] is F32);
requires is_f32(($stack[$sp - 2])->value_f32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := F32(to_f32(min_real((old($stack)[old($sp) - 2])->value_f32, (old($stack)[old($sp) - 1])->value_f32)))];

implementation SW_f32_min()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F32);
    assert is_f32(($tmp1)->value_f32);
    assert ($tmp2 is F32);
    assert is_f32(($tmp2)->value_f32);
    call push(F32(to_f32(min_real(($tmp2)->value_f32, ($tmp1)->value_f32))));
}

procedure {:inline 1} SW_f32_max();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires ($stack[$sp - 2] is F32);
requires is_f32(($stack[$sp - 2])->value_f32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := F32(to_f32(max_real((old($stack)[old($sp) - 2])->value_f32, (old($stack)[old($sp) - 1])->value_f32)))];

implementation SW_f32_max()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F32);
    assert is_f32(($tmp1)->value_f32);
    assert ($tmp2 is F32);
    assert is_f32(($tmp2)->value_f32);
    call push(F32(to_f32(max_real(($tmp2)->value_f32, ($tmp1)->value_f32))));
}

procedure {:inline 1} SW_f32_copysign();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires ($stack[$sp - 2] is F32);
requires is_f32(($stack[$sp - 2])->value_f32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := F32(to_f32(copysign_real((old($stack)[old($sp) - 2])->value_f32, (old($stack)[old($sp) - 1])->value_f32)))];

implementation SW_f32_copysign()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F32);
    assert is_f32(($tmp1)->value_f32);
    assert ($tmp2 is F32);
    assert is_f32(($tmp2)->value_f32);
    call push(F32(to_f32(copysign_real(($tmp2)->value_f32, ($tmp1)->value_f32))));
}

procedure {:inline 1} SW_f32_abs();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F32(to_f32(abs_real((old($stack)[old($sp) - 1])->value_f32)))];

implementation SW_f32_abs()
{
    call popToTmp1();
    assert ($tmp1 is F32);
    assert is_f32(($tmp1)->value_f32);
    call push(F32(to_f32(abs_real(($tmp1)->value_f32))));
}

procedure {:inline 1} SW_f32_neg();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F32(to_f32(-((old($stack)[old($sp) - 1])->value_f32)))];

implementation SW_f32_neg()
{
    call popToTmp1();
    assert ($tmp1 is F32);
    assert is_f32(($tmp1)->value_f32);
    call push(F32(to_f32(-(($tmp1)->value_f32))));
}

procedure {:inline 1} SW_f32_sqrt();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F32(to_f32(sqrt_real((old($stack)[old($sp) - 1])->value_f32)))];

implementation SW_f32_sqrt()
{
    call popToTmp1();
    assert ($tmp1 is F32);
    assert is_f32(($tmp1)->value_f32);
    call push(F32(to_f32(sqrt_real(($tmp1)->value_f32))));
}

procedure {:inline 1} SW_f32_floor();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F32(to_f32(floor_real((old($stack)[old($sp) - 1])->value_f32)))];

implementation SW_f32_floor()
{
    call popToTmp1();
    assert ($tmp1 is F32);
    assert is_f32(($tmp1)->value_f32);
    call push(F32(to_f32(floor_real(($tmp1)->value_f32))));
}

procedure {:inline 1} SW_f32_nearest();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F32(to_f32(nearest_real((old($stack)[old($sp) - 1])->value_f32)))];

implementation SW_f32_nearest()
{
    call popToTmp1();
    assert ($tmp1 is F32);
    assert is_f32(($tmp1)->value_f32);
    call push(F32(to_f32(nearest_real(($tmp1)->value_f32))));
}

procedure {:inline 1} SW_f32_ceil();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F32(to_f32(ceil_real((old($stack)[old($sp) - 1])->value_f32)))];

implementation SW_f32_ceil()
{
    call popToTmp1();
    assert ($tmp1 is F32);
    assert is_f32(($tmp1)->value_f32);
    call push(F32(to_f32(ceil_real(($tmp1)->value_f32))));
}

procedure {:inline 1} SW_f32_trunc();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F32(to_f32(trunc_real((old($stack)[old($sp) - 1])->value_f32)))];

implementation SW_f32_trunc()
{
    call popToTmp1();
    assert ($tmp1 is F32);
    assert is_f32(($tmp1)->value_f32);
    call push(F32(to_f32(trunc_real(($tmp1)->value_f32))));
}

procedure {:inline 1} SW_f32_eq();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires ($stack[$sp - 2] is F32);
requires is_f32(($stack[$sp - 2])->value_f32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_f32 == (old($stack)[old($sp) - 1])->value_f32 then 1 else 0))];

implementation SW_f32_eq()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F32);
    assert is_f32(($tmp1)->value_f32);
    assert ($tmp2 is F32);
    assert is_f32(($tmp2)->value_f32);
    call push(I32(to_u32(if ($tmp2)->value_f32 == ($tmp1)->value_f32 then 1 else 0)));
}

procedure {:inline 1} SW_f32_ne();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires ($stack[$sp - 2] is F32);
requires is_f32(($stack[$sp - 2])->value_f32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_f32 != (old($stack)[old($sp) - 1])->value_f32 then 1 else 0))];

implementation SW_f32_ne()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F32);
    assert is_f32(($tmp1)->value_f32);
    assert ($tmp2 is F32);
    assert is_f32(($tmp2)->value_f32);
    call push(I32(to_u32(if ($tmp2)->value_f32 != ($tmp1)->value_f32 then 1 else 0)));
}

procedure {:inline 1} SW_f32_lt();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires ($stack[$sp - 2] is F32);
requires is_f32(($stack[$sp - 2])->value_f32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_f32 < (old($stack)[old($sp) - 1])->value_f32 then 1 else 0))];

implementation SW_f32_lt()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F32);
    assert is_f32(($tmp1)->value_f32);
    assert ($tmp2 is F32);
    assert is_f32(($tmp2)->value_f32);
    call push(I32(to_u32(if ($tmp2)->value_f32 < ($tmp1)->value_f32 then 1 else 0)));
}

procedure {:inline 1} SW_f32_le();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires ($stack[$sp - 2] is F32);
requires is_f32(($stack[$sp - 2])->value_f32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_f32 <= (old($stack)[old($sp) - 1])->value_f32 then 1 else 0))];

implementation SW_f32_le()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F32);
    assert is_f32(($tmp1)->value_f32);
    assert ($tmp2 is F32);
    assert is_f32(($tmp2)->value_f32);
    call push(I32(to_u32(if ($tmp2)->value_f32 <= ($tmp1)->value_f32 then 1 else 0)));
}

procedure {:inline 1} SW_f32_gt();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires ($stack[$sp - 2] is F32);
requires is_f32(($stack[$sp - 2])->value_f32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_f32 > (old($stack)[old($sp) - 1])->value_f32 then 1 else 0))];

implementation SW_f32_gt()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F32);
    assert is_f32(($tmp1)->value_f32);
    assert ($tmp2 is F32);
    assert is_f32(($tmp2)->value_f32);
    call push(I32(to_u32(if ($tmp2)->value_f32 > ($tmp1)->value_f32 then 1 else 0)));
}

procedure {:inline 1} SW_f32_ge();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires ($stack[$sp - 2] is F32);
requires is_f32(($stack[$sp - 2])->value_f32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_f32 >= (old($stack)[old($sp) - 1])->value_f32 then 1 else 0))];

implementation SW_f32_ge()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F32);
    assert is_f32(($tmp1)->value_f32);
    assert ($tmp2 is F32);
    assert is_f32(($tmp2)->value_f32);
    call push(I32(to_u32(if ($tmp2)->value_f32 >= ($tmp1)->value_f32 then 1 else 0)));
}

procedure {:inline 1} SW_f32_convert_i32_s();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F32(to_f32(real(i32_signed((old($stack)[old($sp) - 1])->value_i32))))];

implementation SW_f32_convert_i32_s()
{
    call popToTmp1();
    assert ($tmp1 is I32);
    assert is_u32(($tmp1)->value_i32);
    call push(F32(to_f32(real(i32_signed(($tmp1)->value_i32)))));
}

procedure {:inline 1} SW_f32_convert_i32_u();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F32(to_f32(real((old($stack)[old($sp) - 1])->value_i32)))];

implementation SW_f32_convert_i32_u()
{
    call popToTmp1();
    assert ($tmp1 is I32);
    assert is_u32(($tmp1)->value_i32);
    call push(F32(to_f32(real(($tmp1)->value_i32))));
}

procedure {:inline 1} SW_i32_trunc_f32_s();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires -2147483648 <= (if ($stack[$sp - 1])->value_f32 >= 0.0 then int(($stack[$sp - 1])->value_f32) else -int(-(($stack[$sp - 1])->value_f32))) && (if ($stack[$sp - 1])->value_f32 >= 0.0 then int(($stack[$sp - 1])->value_f32) else -int(-(($stack[$sp - 1])->value_f32))) < 2147483648;
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I32(to_u32((if (old($stack)[old($sp) - 1])->value_f32 >= 0.0 then int((old($stack)[old($sp) - 1])->value_f32) else -int(-((old($stack)[old($sp) - 1])->value_f32)))))];

implementation SW_i32_trunc_f32_s()
{
    call popToTmp1();
    assert ($tmp1 is F32);
    assert is_f32(($tmp1)->value_f32);
    assert -2147483648 <= (if ($tmp1)->value_f32 >= 0.0 then int(($tmp1)->value_f32) else -int(-(($tmp1)->value_f32))) && (if ($tmp1)->value_f32 >= 0.0 then int(($tmp1)->value_f32) else -int(-(($tmp1)->value_f32))) < 2147483648;
    call push(I32(to_u32((if ($tmp1)->value_f32 >= 0.0 then int(($tmp1)->value_f32) else -int(-(($tmp1)->value_f32))))));
}

procedure {:inline 1} SW_i32_trunc_f32_u();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires 0 <= (if ($stack[$sp - 1])->value_f32 >= 0.0 then int(($stack[$sp - 1])->value_f32) else -int(-(($stack[$sp - 1])->value_f32))) && (if ($stack[$sp - 1])->value_f32 >= 0.0 then int(($stack[$sp - 1])->value_f32) else -int(-(($stack[$sp - 1])->value_f32))) < 4294967296;
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I32((if (old($stack)[old($sp) - 1])->value_f32 >= 0.0 then int((old($stack)[old($sp) - 1])->value_f32) else -int(-((old($stack)[old($sp) - 1])->value_f32))))];

implementation SW_i32_trunc_f32_u()
{
    call popToTmp1();
    assert ($tmp1 is F32);
    assert is_f32(($tmp1)->value_f32);
    assert 0 <= (if ($tmp1)->value_f32 >= 0.0 then int(($tmp1)->value_f32) else -int(-(($tmp1)->value_f32))) && (if ($tmp1)->value_f32 >= 0.0 then int(($tmp1)->value_f32) else -int(-(($tmp1)->value_f32))) < 4294967296;
    call push(I32((if ($tmp1)->value_f32 >= 0.0 then int(($tmp1)->value_f32) else -int(-(($tmp1)->value_f32)))));
}

procedure {:inline 1} SW_f32_convert_i64_s();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F32(to_f32(real(i64_signed((old($stack)[old($sp) - 1])->value_i64))))];

implementation SW_f32_convert_i64_s()
{
    call popToTmp1();
    assert ($tmp1 is I64);
    assert is_u64(($tmp1)->value_i64);
    call push(F32(to_f32(real(i64_signed(($tmp1)->value_i64)))));
}

procedure {:inline 1} SW_f32_convert_i64_u();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F32(to_f32(real((old($stack)[old($sp) - 1])->value_i64)))];

implementation SW_f32_convert_i64_u()
{
    call popToTmp1();
    assert ($tmp1 is I64);
    assert is_u64(($tmp1)->value_i64);
    call push(F32(to_f32(real(($tmp1)->value_i64))));
}

procedure {:inline 1} SW_i64_trunc_f32_s();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires -9223372036854775808 <= (if ($stack[$sp - 1])->value_f32 >= 0.0 then int(($stack[$sp - 1])->value_f32) else -int(-(($stack[$sp - 1])->value_f32))) && (if ($stack[$sp - 1])->value_f32 >= 0.0 then int(($stack[$sp - 1])->value_f32) else -int(-(($stack[$sp - 1])->value_f32))) < 9223372036854775808;
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I64(to_u64((if (old($stack)[old($sp) - 1])->value_f32 >= 0.0 then int((old($stack)[old($sp) - 1])->value_f32) else -int(-((old($stack)[old($sp) - 1])->value_f32)))))];

implementation SW_i64_trunc_f32_s()
{
    call popToTmp1();
    assert ($tmp1 is F32);
    assert is_f32(($tmp1)->value_f32);
    assert -9223372036854775808 <= (if ($tmp1)->value_f32 >= 0.0 then int(($tmp1)->value_f32) else -int(-(($tmp1)->value_f32))) && (if ($tmp1)->value_f32 >= 0.0 then int(($tmp1)->value_f32) else -int(-(($tmp1)->value_f32))) < 9223372036854775808;
    call push(I64(to_u64((if ($tmp1)->value_f32 >= 0.0 then int(($tmp1)->value_f32) else -int(-(($tmp1)->value_f32))))));
}

procedure {:inline 1} SW_i64_trunc_f32_u();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires 0 <= (if ($stack[$sp - 1])->value_f32 >= 0.0 then int(($stack[$sp - 1])->value_f32) else -int(-(($stack[$sp - 1])->value_f32))) && (if ($stack[$sp - 1])->value_f32 >= 0.0 then int(($stack[$sp - 1])->value_f32) else -int(-(($stack[$sp - 1])->value_f32))) < 18446744073709551616;
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I64((if (old($stack)[old($sp) - 1])->value_f32 >= 0.0 then int((old($stack)[old($sp) - 1])->value_f32) else -int(-((old($stack)[old($sp) - 1])->value_f32))))];

implementation SW_i64_trunc_f32_u()
{
    call popToTmp1();
    assert ($tmp1 is F32);
    assert is_f32(($tmp1)->value_f32);
    assert 0 <= (if ($tmp1)->value_f32 >= 0.0 then int(($tmp1)->value_f32) else -int(-(($tmp1)->value_f32))) && (if ($tmp1)->value_f32 >= 0.0 then int(($tmp1)->value_f32) else -int(-(($tmp1)->value_f32))) < 18446744073709551616;
    call push(I64((if ($tmp1)->value_f32 >= 0.0 then int(($tmp1)->value_f32) else -int(-(($tmp1)->value_f32)))));
}

procedure {:inline 1} SW_f32_reinterpret_i32();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F32(f32_bits_to_real((old($stack)[old($sp) - 1])->value_i32))];

implementation SW_f32_reinterpret_i32()
{
    call popToTmp1();
    assert ($tmp1 is I32);
    assert is_u32(($tmp1)->value_i32);
    call push(F32(f32_bits_to_real(($tmp1)->value_i32)));
}

procedure {:inline 1} SW_i32_reinterpret_f32();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I32(f32_real_to_bits((old($stack)[old($sp) - 1])->value_f32))];

implementation SW_i32_reinterpret_f32()
{
    call popToTmp1();
    assert ($tmp1 is F32);
    assert is_f32(($tmp1)->value_f32);
    call push(I32(f32_real_to_bits(($tmp1)->value_f32)));
}

procedure {:inline 1} SW_f64_add();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires ($stack[$sp - 2] is F64);
requires is_f64(($stack[$sp - 2])->value_f64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := F64(to_f64((old($stack)[old($sp) - 2])->value_f64 + (old($stack)[old($sp) - 1])->value_f64))];

implementation SW_f64_add()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F64);
    assert is_f64(($tmp1)->value_f64);
    assert ($tmp2 is F64);
    assert is_f64(($tmp2)->value_f64);
    call push(F64(to_f64(($tmp2)->value_f64 + ($tmp1)->value_f64)));
}

procedure {:inline 1} SW_f64_sub();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires ($stack[$sp - 2] is F64);
requires is_f64(($stack[$sp - 2])->value_f64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := F64(to_f64((old($stack)[old($sp) - 2])->value_f64 - (old($stack)[old($sp) - 1])->value_f64))];

implementation SW_f64_sub()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F64);
    assert is_f64(($tmp1)->value_f64);
    assert ($tmp2 is F64);
    assert is_f64(($tmp2)->value_f64);
    call push(F64(to_f64(($tmp2)->value_f64 - ($tmp1)->value_f64)));
}

procedure {:inline 1} SW_f64_mul();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires ($stack[$sp - 2] is F64);
requires is_f64(($stack[$sp - 2])->value_f64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := F64(to_f64((old($stack)[old($sp) - 2])->value_f64 * (old($stack)[old($sp) - 1])->value_f64))];

implementation SW_f64_mul()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F64);
    assert is_f64(($tmp1)->value_f64);
    assert ($tmp2 is F64);
    assert is_f64(($tmp2)->value_f64);
    call push(F64(to_f64(($tmp2)->value_f64 * ($tmp1)->value_f64)));
}

procedure {:inline 1} SW_f64_div();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires ($stack[$sp - 2] is F64);
requires is_f64(($stack[$sp - 2])->value_f64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := F64(to_f64((old($stack)[old($sp) - 2])->value_f64 / (old($stack)[old($sp) - 1])->value_f64))];

implementation SW_f64_div()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F64);
    assert is_f64(($tmp1)->value_f64);
    assert ($tmp2 is F64);
    assert is_f64(($tmp2)->value_f64);
    call push(F64(to_f64(($tmp2)->value_f64 / ($tmp1)->value_f64)));
}

procedure {:inline 1} SW_f64_min();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires ($stack[$sp - 2] is F64);
requires is_f64(($stack[$sp - 2])->value_f64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := F64(to_f64(min_real((old($stack)[old($sp) - 2])->value_f64, (old($stack)[old($sp) - 1])->value_f64)))];

implementation SW_f64_min()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F64);
    assert is_f64(($tmp1)->value_f64);
    assert ($tmp2 is F64);
    assert is_f64(($tmp2)->value_f64);
    call push(F64(to_f64(min_real(($tmp2)->value_f64, ($tmp1)->value_f64))));
}

procedure {:inline 1} SW_f64_max();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires ($stack[$sp - 2] is F64);
requires is_f64(($stack[$sp - 2])->value_f64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := F64(to_f64(max_real((old($stack)[old($sp) - 2])->value_f64, (old($stack)[old($sp) - 1])->value_f64)))];

implementation SW_f64_max()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F64);
    assert is_f64(($tmp1)->value_f64);
    assert ($tmp2 is F64);
    assert is_f64(($tmp2)->value_f64);
    call push(F64(to_f64(max_real(($tmp2)->value_f64, ($tmp1)->value_f64))));
}

procedure {:inline 1} SW_f64_copysign();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires ($stack[$sp - 2] is F64);
requires is_f64(($stack[$sp - 2])->value_f64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := F64(to_f64(copysign_real((old($stack)[old($sp) - 2])->value_f64, (old($stack)[old($sp) - 1])->value_f64)))];

implementation SW_f64_copysign()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F64);
    assert is_f64(($tmp1)->value_f64);
    assert ($tmp2 is F64);
    assert is_f64(($tmp2)->value_f64);
    call push(F64(to_f64(copysign_real(($tmp2)->value_f64, ($tmp1)->value_f64))));
}

procedure {:inline 1} SW_f64_abs();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F64(to_f64(abs_real((old($stack)[old($sp) - 1])->value_f64)))];

implementation SW_f64_abs()
{
    call popToTmp1();
    assert ($tmp1 is F64);
    assert is_f64(($tmp1)->value_f64);
    call push(F64(to_f64(abs_real(($tmp1)->value_f64))));
}

procedure {:inline 1} SW_f64_neg();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F64(to_f64(-((old($stack)[old($sp) - 1])->value_f64)))];

implementation SW_f64_neg()
{
    call popToTmp1();
    assert ($tmp1 is F64);
    assert is_f64(($tmp1)->value_f64);
    call push(F64(to_f64(-(($tmp1)->value_f64))));
}

procedure {:inline 1} SW_f64_sqrt();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F64(to_f64(sqrt_real((old($stack)[old($sp) - 1])->value_f64)))];

implementation SW_f64_sqrt()
{
    call popToTmp1();
    assert ($tmp1 is F64);
    assert is_f64(($tmp1)->value_f64);
    call push(F64(to_f64(sqrt_real(($tmp1)->value_f64))));
}

procedure {:inline 1} SW_f64_floor();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F64(to_f64(floor_real((old($stack)[old($sp) - 1])->value_f64)))];

implementation SW_f64_floor()
{
    call popToTmp1();
    assert ($tmp1 is F64);
    assert is_f64(($tmp1)->value_f64);
    call push(F64(to_f64(floor_real(($tmp1)->value_f64))));
}

procedure {:inline 1} SW_f64_nearest();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F64(to_f64(nearest_real((old($stack)[old($sp) - 1])->value_f64)))];

implementation SW_f64_nearest()
{
    call popToTmp1();
    assert ($tmp1 is F64);
    assert is_f64(($tmp1)->value_f64);
    call push(F64(to_f64(nearest_real(($tmp1)->value_f64))));
}

procedure {:inline 1} SW_f64_ceil();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F64(to_f64(ceil_real((old($stack)[old($sp) - 1])->value_f64)))];

implementation SW_f64_ceil()
{
    call popToTmp1();
    assert ($tmp1 is F64);
    assert is_f64(($tmp1)->value_f64);
    call push(F64(to_f64(ceil_real(($tmp1)->value_f64))));
}

procedure {:inline 1} SW_f64_trunc();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F64(to_f64(trunc_real((old($stack)[old($sp) - 1])->value_f64)))];

implementation SW_f64_trunc()
{
    call popToTmp1();
    assert ($tmp1 is F64);
    assert is_f64(($tmp1)->value_f64);
    call push(F64(to_f64(trunc_real(($tmp1)->value_f64))));
}

procedure {:inline 1} SW_f64_eq();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires ($stack[$sp - 2] is F64);
requires is_f64(($stack[$sp - 2])->value_f64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_f64 == (old($stack)[old($sp) - 1])->value_f64 then 1 else 0))];

implementation SW_f64_eq()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F64);
    assert is_f64(($tmp1)->value_f64);
    assert ($tmp2 is F64);
    assert is_f64(($tmp2)->value_f64);
    call push(I32(to_u32(if ($tmp2)->value_f64 == ($tmp1)->value_f64 then 1 else 0)));
}

procedure {:inline 1} SW_f64_ne();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires ($stack[$sp - 2] is F64);
requires is_f64(($stack[$sp - 2])->value_f64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_f64 != (old($stack)[old($sp) - 1])->value_f64 then 1 else 0))];

implementation SW_f64_ne()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F64);
    assert is_f64(($tmp1)->value_f64);
    assert ($tmp2 is F64);
    assert is_f64(($tmp2)->value_f64);
    call push(I32(to_u32(if ($tmp2)->value_f64 != ($tmp1)->value_f64 then 1 else 0)));
}

procedure {:inline 1} SW_f64_lt();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires ($stack[$sp - 2] is F64);
requires is_f64(($stack[$sp - 2])->value_f64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_f64 < (old($stack)[old($sp) - 1])->value_f64 then 1 else 0))];

implementation SW_f64_lt()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F64);
    assert is_f64(($tmp1)->value_f64);
    assert ($tmp2 is F64);
    assert is_f64(($tmp2)->value_f64);
    call push(I32(to_u32(if ($tmp2)->value_f64 < ($tmp1)->value_f64 then 1 else 0)));
}

procedure {:inline 1} SW_f64_le();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires ($stack[$sp - 2] is F64);
requires is_f64(($stack[$sp - 2])->value_f64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_f64 <= (old($stack)[old($sp) - 1])->value_f64 then 1 else 0))];

implementation SW_f64_le()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F64);
    assert is_f64(($tmp1)->value_f64);
    assert ($tmp2 is F64);
    assert is_f64(($tmp2)->value_f64);
    call push(I32(to_u32(if ($tmp2)->value_f64 <= ($tmp1)->value_f64 then 1 else 0)));
}

procedure {:inline 1} SW_f64_gt();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires ($stack[$sp - 2] is F64);
requires is_f64(($stack[$sp - 2])->value_f64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_f64 > (old($stack)[old($sp) - 1])->value_f64 then 1 else 0))];

implementation SW_f64_gt()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F64);
    assert is_f64(($tmp1)->value_f64);
    assert ($tmp2 is F64);
    assert is_f64(($tmp2)->value_f64);
    call push(I32(to_u32(if ($tmp2)->value_f64 > ($tmp1)->value_f64 then 1 else 0)));
}

procedure {:inline 1} SW_f64_ge();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires ($stack[$sp - 2] is F64);
requires is_f64(($stack[$sp - 2])->value_f64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_f64 >= (old($stack)[old($sp) - 1])->value_f64 then 1 else 0))];

implementation SW_f64_ge()
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is F64);
    assert is_f64(($tmp1)->value_f64);
    assert ($tmp2 is F64);
    assert is_f64(($tmp2)->value_f64);
    call push(I32(to_u32(if ($tmp2)->value_f64 >= ($tmp1)->value_f64 then 1 else 0)));
}

procedure {:inline 1} SW_f64_convert_i32_s();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F64(to_f64(real(i32_signed((old($stack)[old($sp) - 1])->value_i32))))];

implementation SW_f64_convert_i32_s()
{
    call popToTmp1();
    assert ($tmp1 is I32);
    assert is_u32(($tmp1)->value_i32);
    call push(F64(to_f64(real(i32_signed(($tmp1)->value_i32)))));
}

procedure {:inline 1} SW_f64_convert_i32_u();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F64(to_f64(real((old($stack)[old($sp) - 1])->value_i32)))];

implementation SW_f64_convert_i32_u()
{
    call popToTmp1();
    assert ($tmp1 is I32);
    assert is_u32(($tmp1)->value_i32);
    call push(F64(to_f64(real(($tmp1)->value_i32))));
}

procedure {:inline 1} SW_i32_trunc_f64_s();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires -2147483648 <= (if ($stack[$sp - 1])->value_f64 >= 0.0 then int(($stack[$sp - 1])->value_f64) else -int(-(($stack[$sp - 1])->value_f64))) && (if ($stack[$sp - 1])->value_f64 >= 0.0 then int(($stack[$sp - 1])->value_f64) else -int(-(($stack[$sp - 1])->value_f64))) < 2147483648;
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I32(to_u32((if (old($stack)[old($sp) - 1])->value_f64 >= 0.0 then int((old($stack)[old($sp) - 1])->value_f64) else -int(-((old($stack)[old($sp) - 1])->value_f64)))))];

implementation SW_i32_trunc_f64_s()
{
    call popToTmp1();
    assert ($tmp1 is F64);
    assert is_f64(($tmp1)->value_f64);
    assert -2147483648 <= (if ($tmp1)->value_f64 >= 0.0 then int(($tmp1)->value_f64) else -int(-(($tmp1)->value_f64))) && (if ($tmp1)->value_f64 >= 0.0 then int(($tmp1)->value_f64) else -int(-(($tmp1)->value_f64))) < 2147483648;
    call push(I32(to_u32((if ($tmp1)->value_f64 >= 0.0 then int(($tmp1)->value_f64) else -int(-(($tmp1)->value_f64))))));
}

procedure {:inline 1} SW_i32_trunc_f64_u();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires 0 <= (if ($stack[$sp - 1])->value_f64 >= 0.0 then int(($stack[$sp - 1])->value_f64) else -int(-(($stack[$sp - 1])->value_f64))) && (if ($stack[$sp - 1])->value_f64 >= 0.0 then int(($stack[$sp - 1])->value_f64) else -int(-(($stack[$sp - 1])->value_f64))) < 4294967296;
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I32((if (old($stack)[old($sp) - 1])->value_f64 >= 0.0 then int((old($stack)[old($sp) - 1])->value_f64) else -int(-((old($stack)[old($sp) - 1])->value_f64))))];

implementation SW_i32_trunc_f64_u()
{
    call popToTmp1();
    assert ($tmp1 is F64);
    assert is_f64(($tmp1)->value_f64);
    assert 0 <= (if ($tmp1)->value_f64 >= 0.0 then int(($tmp1)->value_f64) else -int(-(($tmp1)->value_f64))) && (if ($tmp1)->value_f64 >= 0.0 then int(($tmp1)->value_f64) else -int(-(($tmp1)->value_f64))) < 4294967296;
    call push(I32((if ($tmp1)->value_f64 >= 0.0 then int(($tmp1)->value_f64) else -int(-(($tmp1)->value_f64)))));
}

procedure {:inline 1} SW_f64_convert_i64_s();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F64(to_f64(real(i64_signed((old($stack)[old($sp) - 1])->value_i64))))];

implementation SW_f64_convert_i64_s()
{
    call popToTmp1();
    assert ($tmp1 is I64);
    assert is_u64(($tmp1)->value_i64);
    call push(F64(to_f64(real(i64_signed(($tmp1)->value_i64)))));
}

procedure {:inline 1} SW_f64_convert_i64_u();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F64(to_f64(real((old($stack)[old($sp) - 1])->value_i64)))];

implementation SW_f64_convert_i64_u()
{
    call popToTmp1();
    assert ($tmp1 is I64);
    assert is_u64(($tmp1)->value_i64);
    call push(F64(to_f64(real(($tmp1)->value_i64))));
}

procedure {:inline 1} SW_i64_trunc_f64_s();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires -9223372036854775808 <= (if ($stack[$sp - 1])->value_f64 >= 0.0 then int(($stack[$sp - 1])->value_f64) else -int(-(($stack[$sp - 1])->value_f64))) && (if ($stack[$sp - 1])->value_f64 >= 0.0 then int(($stack[$sp - 1])->value_f64) else -int(-(($stack[$sp - 1])->value_f64))) < 9223372036854775808;
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I64(to_u64((if (old($stack)[old($sp) - 1])->value_f64 >= 0.0 then int((old($stack)[old($sp) - 1])->value_f64) else -int(-((old($stack)[old($sp) - 1])->value_f64)))))];

implementation SW_i64_trunc_f64_s()
{
    call popToTmp1();
    assert ($tmp1 is F64);
    assert is_f64(($tmp1)->value_f64);
    assert -9223372036854775808 <= (if ($tmp1)->value_f64 >= 0.0 then int(($tmp1)->value_f64) else -int(-(($tmp1)->value_f64))) && (if ($tmp1)->value_f64 >= 0.0 then int(($tmp1)->value_f64) else -int(-(($tmp1)->value_f64))) < 9223372036854775808;
    call push(I64(to_u64((if ($tmp1)->value_f64 >= 0.0 then int(($tmp1)->value_f64) else -int(-(($tmp1)->value_f64))))));
}

procedure {:inline 1} SW_i64_trunc_f64_u();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires 0 <= (if ($stack[$sp - 1])->value_f64 >= 0.0 then int(($stack[$sp - 1])->value_f64) else -int(-(($stack[$sp - 1])->value_f64))) && (if ($stack[$sp - 1])->value_f64 >= 0.0 then int(($stack[$sp - 1])->value_f64) else -int(-(($stack[$sp - 1])->value_f64))) < 18446744073709551616;
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I64((if (old($stack)[old($sp) - 1])->value_f64 >= 0.0 then int((old($stack)[old($sp) - 1])->value_f64) else -int(-((old($stack)[old($sp) - 1])->value_f64))))];

implementation SW_i64_trunc_f64_u()
{
    call popToTmp1();
    assert ($tmp1 is F64);
    assert is_f64(($tmp1)->value_f64);
    assert 0 <= (if ($tmp1)->value_f64 >= 0.0 then int(($tmp1)->value_f64) else -int(-(($tmp1)->value_f64))) && (if ($tmp1)->value_f64 >= 0.0 then int(($tmp1)->value_f64) else -int(-(($tmp1)->value_f64))) < 18446744073709551616;
    call push(I64((if ($tmp1)->value_f64 >= 0.0 then int(($tmp1)->value_f64) else -int(-(($tmp1)->value_f64)))));
}

procedure {:inline 1} SW_f64_reinterpret_i64();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F64(f64_bits_to_real((old($stack)[old($sp) - 1])->value_i64))];

implementation SW_f64_reinterpret_i64()
{
    call popToTmp1();
    assert ($tmp1 is I64);
    assert is_u64(($tmp1)->value_i64);
    call push(F64(f64_bits_to_real(($tmp1)->value_i64)));
}

procedure {:inline 1} SW_i64_reinterpret_f64();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I64(f64_real_to_bits((old($stack)[old($sp) - 1])->value_f64))];

implementation SW_i64_reinterpret_f64()
{
    call popToTmp1();
    assert ($tmp1 is F64);
    assert is_f64(($tmp1)->value_f64);
    call push(I64(f64_real_to_bits(($tmp1)->value_f64)));
}

procedure {:inline 1} SW_f64_promote_f32();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F64((old($stack)[old($sp) - 1])->value_f32)];

implementation SW_f64_promote_f32()
{
    call popToTmp1();
    assert ($tmp1 is F32);
    assert is_f32(($tmp1)->value_f32);
    call push(F64(($tmp1)->value_f32));
}

procedure {:inline 1} SW_f32_demote_f64();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F32(to_f32((old($stack)[old($sp) - 1])->value_f64))];

implementation SW_f32_demote_f64()
{
    call popToTmp1();
    assert ($tmp1 is F64);
    assert is_f64(($tmp1)->value_f64);
    call push(F32(to_f32(($tmp1)->value_f64)));
}

procedure {:inline 1} SW_ref_is_null();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires (($stack[$sp - 1] is NullFuncRef) || ($stack[$sp - 1] is FuncRef) || ($stack[$sp - 1] is NullExternRef) || ($stack[$sp - 1] is ExternRef));
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I32(to_u32(if (old($stack)[old($sp) - 1] is NullFuncRef) || (old($stack)[old($sp) - 1] is NullExternRef) then 1 else 0))];

implementation SW_ref_is_null()
{
    call popToTmp1();
    assert (($tmp1 is NullFuncRef) || ($tmp1 is FuncRef) || ($tmp1 is NullExternRef) || ($tmp1 is ExternRef));
    call push(I32(to_u32(if ($tmp1 is NullFuncRef) || ($tmp1 is NullExternRef) then 1 else 0)));
}

procedure {:inline 1} SW_i32_load8_s(offset: int) returns (idx: int, load_i: int);
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp);
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 1])->value_i32 + offset;
ensures load_i == SW_read_s8($mem, idx);
ensures $stack == old($stack)[old($sp) - 1 := I32(to_u32(load_i))];

implementation SW_i32_load8_s(offset: int) returns (idx: int, load_i: int)
{
    call popToTmp1();
    assert ($tmp1 is I32);
    assert is_u32($tmp1->value_i32);
    idx := $tmp1->value_i32 + offset;
    call load_i := mem_read_s8(idx);
    call push(I32(to_u32(load_i)));
}

procedure {:inline 1} SW_i32_load16_s(offset: int) returns (idx: int, load_i: int);
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp);
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 1])->value_i32 + offset;
ensures load_i == SW_read_s16($mem, idx);
ensures $stack == old($stack)[old($sp) - 1 := I32(to_u32(load_i))];

implementation SW_i32_load16_s(offset: int) returns (idx: int, load_i: int)
{
    call popToTmp1();
    assert ($tmp1 is I32);
    assert is_u32($tmp1->value_i32);
    idx := $tmp1->value_i32 + offset;
    call load_i := mem_read_s16(idx);
    call push(I32(to_u32(load_i)));
}

procedure {:inline 1} SW_i32_load16_u(offset: int) returns (idx: int, load_i: int);
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp);
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 1])->value_i32 + offset;
ensures load_i == SW_read_u16($mem, idx);
ensures $stack == old($stack)[old($sp) - 1 := I32(load_i)];

implementation SW_i32_load16_u(offset: int) returns (idx: int, load_i: int)
{
    call popToTmp1();
    assert ($tmp1 is I32);
    assert is_u32($tmp1->value_i32);
    idx := $tmp1->value_i32 + offset;
    call load_i := mem_read_u16(idx);
    call push(I32(load_i));
}

procedure {:inline 1} SW_i32_store16(offset: int) returns (idx: int, store_i: int);
modifies $sp, $tmp1, $tmp2, $mem;
requires $sp >= 2;
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp) - 2;
ensures $tmp1 == old($stack)[old($sp) - 2];
ensures $tmp2 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 2])->value_i32 + offset;
ensures store_i == (old($stack)[old($sp) - 1])->value_i32;
ensures $mem == SW_write_u16(old($mem), idx, store_i);

implementation SW_i32_store16(offset: int) returns (idx: int, store_i: int)
{
    call popToTmp2();
    call popToTmp1();
    assert ($tmp1 is I32);
    assert is_u32($tmp1->value_i32);
    assert ($tmp2 is I32);
    idx := $tmp1->value_i32 + offset;
    store_i := ($tmp2)->value_i32;
    call mem_write_u16(idx, store_i);
}

procedure {:inline 1} SW_i64_load8_s(offset: int) returns (idx: int, load_i: int);
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp);
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 1])->value_i32 + offset;
ensures load_i == SW_read_s8($mem, idx);
ensures $stack == old($stack)[old($sp) - 1 := I64(to_u64(load_i))];

implementation SW_i64_load8_s(offset: int) returns (idx: int, load_i: int)
{
    call popToTmp1();
    assert ($tmp1 is I32);
    assert is_u32($tmp1->value_i32);
    idx := $tmp1->value_i32 + offset;
    call load_i := mem_read_s8(idx);
    call push(I64(to_u64(load_i)));
}

procedure {:inline 1} SW_i64_load8_u(offset: int) returns (idx: int, load_i: int);
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp);
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 1])->value_i32 + offset;
ensures load_i == SW_read_u8($mem, idx);
ensures $stack == old($stack)[old($sp) - 1 := I64(load_i)];

implementation SW_i64_load8_u(offset: int) returns (idx: int, load_i: int)
{
    call popToTmp1();
    assert ($tmp1 is I32);
    assert is_u32($tmp1->value_i32);
    idx := $tmp1->value_i32 + offset;
    call load_i := mem_read_u8(idx);
    call push(I64(load_i));
}

procedure {:inline 1} SW_i64_load16_s(offset: int) returns (idx: int, load_i: int);
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp);
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 1])->value_i32 + offset;
ensures load_i == SW_read_s16($mem, idx);
ensures $stack == old($stack)[old($sp) - 1 := I64(to_u64(load_i))];

implementation SW_i64_load16_s(offset: int) returns (idx: int, load_i: int)
{
    call popToTmp1();
    assert ($tmp1 is I32);
    assert is_u32($tmp1->value_i32);
    idx := $tmp1->value_i32 + offset;
    call load_i := mem_read_s16(idx);
    call push(I64(to_u64(load_i)));
}

procedure {:inline 1} SW_i64_load16_u(offset: int) returns (idx: int, load_i: int);
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp);
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 1])->value_i32 + offset;
ensures load_i == SW_read_u16($mem, idx);
ensures $stack == old($stack)[old($sp) - 1 := I64(load_i)];

implementation SW_i64_load16_u(offset: int) returns (idx: int, load_i: int)
{
    call popToTmp1();
    assert ($tmp1 is I32);
    assert is_u32($tmp1->value_i32);
    idx := $tmp1->value_i32 + offset;
    call load_i := mem_read_u16(idx);
    call push(I64(load_i));
}

procedure {:inline 1} SW_i64_load32_s(offset: int) returns (idx: int, load_i: int);
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp);
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 1])->value_i32 + offset;
ensures load_i == SW_read_s32($mem, idx);
ensures $stack == old($stack)[old($sp) - 1 := I64(to_u64(load_i))];

implementation SW_i64_load32_s(offset: int) returns (idx: int, load_i: int)
{
    call popToTmp1();
    assert ($tmp1 is I32);
    assert is_u32($tmp1->value_i32);
    idx := $tmp1->value_i32 + offset;
    call load_i := mem_read_s32(idx);
    call push(I64(to_u64(load_i)));
}

procedure {:inline 1} SW_i64_load32_u(offset: int) returns (idx: int, load_i: int);
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp);
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 1])->value_i32 + offset;
ensures load_i == SW_read_u32($mem, idx);
ensures $stack == old($stack)[old($sp) - 1 := I64(load_i)];

implementation SW_i64_load32_u(offset: int) returns (idx: int, load_i: int)
{
    call popToTmp1();
    assert ($tmp1 is I32);
    assert is_u32($tmp1->value_i32);
    idx := $tmp1->value_i32 + offset;
    call load_i := mem_read_u32(idx);
    call push(I64(load_i));
}

procedure {:inline 1} SW_i64_store8(offset: int) returns (idx: int, store_i: int);
modifies $sp, $tmp1, $tmp2, $mem;
requires $sp >= 2;
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
ensures $sp == old($sp) - 2;
ensures $tmp1 == old($stack)[old($sp) - 2];
ensures $tmp2 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 2])->value_i32 + offset;
ensures store_i == (old($stack)[old($sp) - 1])->value_i64;
ensures $mem == SW_write_u8(old($mem), idx, store_i);

implementation SW_i64_store8(offset: int) returns (idx: int, store_i: int)
{
    call popToTmp2();
    call popToTmp1();
    assert ($tmp1 is I32);
    assert is_u32($tmp1->value_i32);
    assert ($tmp2 is I64);
    idx := $tmp1->value_i32 + offset;
    store_i := ($tmp2)->value_i64;
    call mem_write_u8(idx, store_i);
}

procedure {:inline 1} SW_i64_store16(offset: int) returns (idx: int, store_i: int);
modifies $sp, $tmp1, $tmp2, $mem;
requires $sp >= 2;
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
ensures $sp == old($sp) - 2;
ensures $tmp1 == old($stack)[old($sp) - 2];
ensures $tmp2 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 2])->value_i32 + offset;
ensures store_i == (old($stack)[old($sp) - 1])->value_i64;
ensures $mem == SW_write_u16(old($mem), idx, store_i);

implementation SW_i64_store16(offset: int) returns (idx: int, store_i: int)
{
    call popToTmp2();
    call popToTmp1();
    assert ($tmp1 is I32);
    assert is_u32($tmp1->value_i32);
    assert ($tmp2 is I64);
    idx := $tmp1->value_i32 + offset;
    store_i := ($tmp2)->value_i64;
    call mem_write_u16(idx, store_i);
}

procedure {:inline 1} SW_i64_store32(offset: int) returns (idx: int, store_i: int);
modifies $sp, $tmp1, $tmp2, $mem;
requires $sp >= 2;
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
ensures $sp == old($sp) - 2;
ensures $tmp1 == old($stack)[old($sp) - 2];
ensures $tmp2 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 2])->value_i32 + offset;
ensures store_i == (old($stack)[old($sp) - 1])->value_i64;
ensures $mem == SW_write_u32(old($mem), idx, store_i);

implementation SW_i64_store32(offset: int) returns (idx: int, store_i: int)
{
    call popToTmp2();
    call popToTmp1();
    assert ($tmp1 is I32);
    assert is_u32($tmp1->value_i32);
    assert ($tmp2 is I64);
    idx := $tmp1->value_i32 + offset;
    store_i := ($tmp2)->value_i64;
    call mem_write_u32(idx, store_i);
}

procedure {:inline 1} SW_f32_load(offset: int) returns (idx: int, load_i: int);
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp);
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 1])->value_i32 + offset;
ensures load_i == SW_read_u32($mem, idx);
ensures $stack == old($stack)[old($sp) - 1 := F32(f32_bits_to_real(load_i))];

implementation SW_f32_load(offset: int) returns (idx: int, load_i: int)
{
    call popToTmp1();
    assert ($tmp1 is I32);
    assert is_u32($tmp1->value_i32);
    idx := $tmp1->value_i32 + offset;
    call load_i := mem_read_u32(idx);
    call push(F32(f32_bits_to_real(load_i)));
}

procedure {:inline 1} SW_f32_store(offset: int) returns (idx: int, store_i: int);
modifies $sp, $tmp1, $tmp2, $mem;
requires $sp >= 2;
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
ensures $sp == old($sp) - 2;
ensures $tmp1 == old($stack)[old($sp) - 2];
ensures $tmp2 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 2])->value_i32 + offset;
ensures store_i == f32_real_to_bits((old($stack)[old($sp) - 1])->value_f32);
ensures $mem == SW_write_u32(old($mem), idx, store_i);

implementation SW_f32_store(offset: int) returns (idx: int, store_i: int)
{
    call popToTmp2();
    call popToTmp1();
    assert ($tmp1 is I32);
    assert is_u32($tmp1->value_i32);
    assert ($tmp2 is F32);
    idx := $tmp1->value_i32 + offset;
    store_i := f32_real_to_bits(($tmp2)->value_f32);
    call mem_write_u32(idx, store_i);
}

procedure {:inline 1} SW_f64_load(offset: int) returns (idx: int, load_i: int);
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp);
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 1])->value_i32 + offset;
ensures load_i == SW_read_u64($mem, idx);
ensures $stack == old($stack)[old($sp) - 1 := F64(f64_bits_to_real(load_i))];

implementation SW_f64_load(offset: int) returns (idx: int, load_i: int)
{
    call popToTmp1();
    assert ($tmp1 is I32);
    assert is_u32($tmp1->value_i32);
    idx := $tmp1->value_i32 + offset;
    call load_i := mem_read_u64(idx);
    call push(F64(f64_bits_to_real(load_i)));
}

procedure {:inline 1} SW_f64_store(offset: int) returns (idx: int, store_i: int);
modifies $sp, $tmp1, $tmp2, $mem;
requires $sp >= 2;
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
ensures $sp == old($sp) - 2;
ensures $tmp1 == old($stack)[old($sp) - 2];
ensures $tmp2 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 2])->value_i32 + offset;
ensures store_i == f64_real_to_bits((old($stack)[old($sp) - 1])->value_f64);
ensures $mem == SW_write_u64(old($mem), idx, store_i);

implementation SW_f64_store(offset: int) returns (idx: int, store_i: int)
{
    call popToTmp2();
    call popToTmp1();
    assert ($tmp1 is I32);
    assert is_u32($tmp1->value_i32);
    assert ($tmp2 is F64);
    idx := $tmp1->value_i32 + offset;
    store_i := f64_real_to_bits(($tmp2)->value_f64);
    call mem_write_u64(idx, store_i);
}

procedure {:inline 1} popDiscard(n: int);
modifies $sp;
requires 0 <= n;
requires n <= $sp;
ensures $sp == old($sp) - n;

implementation popDiscard(n: int)
{
    $sp := $sp - n;
}

procedure {:inline 1} popArgs(n: int) returns (args: [int]WasmValue);
modifies $sp;
requires 0 <= n;
requires n <= $sp;
ensures $sp == old($sp) - n;
ensures (forall i: int :: 0 <= i && i < n ==> args[i] == old($stack)[old($sp) - n + i]);

implementation popArgs(n: int) returns (args: [int]WasmValue)
{
    args := (lambda i: int :: $stack[$sp - n + i]);
    $sp := $sp - n;
}

procedure {:inline 1} SW_memory_size() returns (load_i: int);
modifies $sp, $stack;
requires $sp >= 0;
ensures $sp == old($sp) - 0 + 1;
ensures $stack == old($stack)[old($sp) - 0 := I32(to_u32(load_i))];
ensures load_i == $mem_pages;

implementation SW_memory_size() returns (load_i: int)
{
    call load_i := memory_size();
    call push(I32(to_u32(load_i)));
}

procedure {:inline 1} SW_memory_grow() returns (load_i: int);
modifies $sp, $stack, $tmp1, $mem_pages;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp) - 1 + 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I32(to_u32(load_i))];
ensures load_i == old($mem_pages);
ensures $mem_pages == old($mem_pages) + (old($stack)[old($sp) - 1])->value_i32;

implementation SW_memory_grow() returns (load_i: int)
{
    call popToTmp1();
    assert ($tmp1 is I32);
    assert is_u32(($tmp1)->value_i32);
    call load_i := memory_grow($tmp1->value_i32);
    call push(I32(to_u32(load_i)));
}

procedure {:inline 1} SW_memory_fill();
modifies $sp, $tmp1, $tmp2, $tmp3, $mem;
requires $sp >= 3;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
requires ($stack[$sp - 3] is I32);
requires is_u32(($stack[$sp - 3])->value_i32);
ensures $sp == old($sp) - 3;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $tmp3 == old($stack)[old($sp) - 3];
ensures (forall a: int :: ((old($stack)[old($sp) - 3])->value_i32 <= a && a < (old($stack)[old($sp) - 3])->value_i32 + (old($stack)[old($sp) - 1])->value_i32) ==> $mem[a] == int_to_bv8((old($stack)[old($sp) - 2])->value_i32));
ensures (forall a: int :: (a < (old($stack)[old($sp) - 3])->value_i32 || a >= (old($stack)[old($sp) - 3])->value_i32 + (old($stack)[old($sp) - 1])->value_i32) ==> $mem[a] == old($mem)[a]);

implementation SW_memory_fill()
{
    call popToTmp1();
    call popToTmp2();
    call popToTmp3();
    assert ($tmp1 is I32);
    assert is_u32(($tmp1)->value_i32);
    assert ($tmp2 is I32);
    assert is_u32(($tmp2)->value_i32);
    assert ($tmp3 is I32);
    assert is_u32(($tmp3)->value_i32);
    call memory_fill($tmp3->value_i32, $tmp2->value_i32, $tmp1->value_i32);

}

procedure {:inline 1} SW_memory_copy();
modifies $sp, $tmp1, $tmp2, $tmp3, $mem;
requires $sp >= 3;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
requires ($stack[$sp - 3] is I32);
requires is_u32(($stack[$sp - 3])->value_i32);
ensures $sp == old($sp) - 3;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $tmp3 == old($stack)[old($sp) - 3];
ensures $mem == SW_copy(old($mem), (old($stack)[old($sp) - 3])->value_i32, (old($stack)[old($sp) - 2])->value_i32, (old($stack)[old($sp) - 1])->value_i32);

implementation SW_memory_copy()
{
    call popToTmp1();
    call popToTmp2();
    call popToTmp3();
    assert ($tmp1 is I32);
    assert is_u32(($tmp1)->value_i32);
    assert ($tmp2 is I32);
    assert is_u32(($tmp2)->value_i32);
    assert ($tmp3 is I32);
    assert is_u32(($tmp3)->value_i32);
    call memory_copy($tmp3->value_i32, $tmp2->value_i32, $tmp1->value_i32);

}

procedure {:inline 1} SW_table_size() returns (idx: int);
modifies $sp, $stack;
requires $sp >= 0;
ensures $sp == old($sp) - 0 + 1;
ensures $stack == old($stack)[old($sp) - 0 := I32(to_u32(idx))];
ensures idx == $table_size;

implementation SW_table_size() returns (idx: int)
{
    call idx := table_size();
    call push(I32(to_u32(idx)));
}

procedure {:inline 1} SW_table_get() returns (result: WasmValue);
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 1])->value_i32 < $table_size;
requires (($table[($stack[$sp - 1])->value_i32] is NullFuncRef) || ($table[($stack[$sp - 1])->value_i32] is FuncRef) || ($table[($stack[$sp - 1])->value_i32] is NullExternRef) || ($table[($stack[$sp - 1])->value_i32] is ExternRef));
ensures $sp == old($sp) - 1 + 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := result];
ensures result == $table[(old($stack)[old($sp) - 1])->value_i32];

implementation SW_table_get() returns (result: WasmValue)
{
    call popToTmp1();
    assert ($tmp1 is I32);
    assert is_u32(($tmp1)->value_i32);
    call result := table_get($tmp1->value_i32);
    call push(result);
}

procedure {:inline 1} SW_table_set();
modifies $sp, $tmp1, $tmp2, $table;
requires $sp >= 2;
requires (($stack[$sp - 1] is NullFuncRef) || ($stack[$sp - 1] is FuncRef) || ($stack[$sp - 1] is NullExternRef) || ($stack[$sp - 1] is ExternRef));
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
requires ($stack[$sp - 2])->value_i32 < $table_size;
ensures $sp == old($sp) - 2;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $table == old($table)[(old($stack)[old($sp) - 2])->value_i32 := old($stack)[old($sp) - 1]];

implementation SW_table_set()
{
    call popToTmp1();
    call popToTmp2();
    assert (($tmp1 is NullFuncRef) || ($tmp1 is FuncRef) || ($tmp1 is NullExternRef) || ($tmp1 is ExternRef));
    assert ($tmp2 is I32);
    assert is_u32(($tmp2)->value_i32);
    call table_set($tmp2->value_i32, $tmp1);

}

procedure {:inline 1} SW_table_grow() returns (oldSize: int);
modifies $sp, $stack, $tmp1, $tmp2, $table, $table_size;
requires $sp >= 2;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires (($stack[$sp - 2] is NullFuncRef) || ($stack[$sp - 2] is FuncRef) || ($stack[$sp - 2] is NullExternRef) || ($stack[$sp - 2] is ExternRef));
requires $table_size >= 0;
ensures $sp == old($sp) - 2 + 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(oldSize))];
ensures (($table_max == -1 || old($table_size) + (old($stack)[old($sp) - 1])->value_i32 <= $table_max) ==> (oldSize == old($table_size) && $table_size == old($table_size) + (old($stack)[old($sp) - 1])->value_i32));
ensures (!($table_max == -1 || old($table_size) + (old($stack)[old($sp) - 1])->value_i32 <= $table_max) ==> (oldSize == -1 && $table_size == old($table_size) && $table == old($table)));
ensures (forall i: int :: oldSize != -1 && old($table_size) <= i && i < $table_size ==> $table[i] == old($stack)[old($sp) - 2]);
ensures (forall i: int :: oldSize != -1 && (i < old($table_size) || i >= $table_size) ==> $table[i] == old($table)[i]);

implementation SW_table_grow() returns (oldSize: int)
{
    call popToTmp1();
    call popToTmp2();
    assert ($tmp1 is I32);
    assert is_u32(($tmp1)->value_i32);
    assert (($tmp2 is NullFuncRef) || ($tmp2 is FuncRef) || ($tmp2 is NullExternRef) || ($tmp2 is ExternRef));
    call oldSize := table_grow($tmp2, $tmp1->value_i32);
    call push(I32(to_u32(oldSize)));
}

procedure {:inline 1} SW_i32_const(value: int);
modifies $sp, $stack;
requires $sp >= 0;
ensures $sp == old($sp) + 1;
ensures $stack == old($stack)[old($sp) := I32(to_u32(value))];

implementation SW_i32_const(value: int)
{
    call push(I32(to_u32(value)));
}

procedure {:inline 1} SW_i64_const(value: int);
modifies $sp, $stack;
requires $sp >= 0;
ensures $sp == old($sp) + 1;
ensures $stack == old($stack)[old($sp) := I64(to_u64(value))];

implementation SW_i64_const(value: int)
{
    call push(I64(to_u64(value)));
}

procedure {:inline 1} SW_f32_const(value: real);
modifies $sp, $stack;
requires $sp >= 0;
ensures $sp == old($sp) + 1;
ensures $stack == old($stack)[old($sp) := F32(to_f32(value))];

implementation SW_f32_const(value: real)
{
    call push(F32(to_f32(value)));
}

procedure {:inline 1} SW_f64_const(value: real);
modifies $sp, $stack;
requires $sp >= 0;
ensures $sp == old($sp) + 1;
ensures $stack == old($stack)[old($sp) := F64(to_f64(value))];

implementation SW_f64_const(value: real)
{
    call push(F64(to_f64(value)));
}

procedure {:inline 1} SW_drop();
modifies $sp;
requires $sp >= 1;
ensures $sp == old($sp) - 1;

implementation SW_drop()
{
    call pop();
}

procedure {:inline 1} SW_ref_null_func();
modifies $sp, $stack;
requires $sp >= 0;
ensures $sp == old($sp) + 1;
ensures $stack == old($stack)[old($sp) := NullFuncRef()];

implementation SW_ref_null_func()
{
    call push(NullFuncRef());
}

procedure {:inline 1} SW_ref_null_extern();
modifies $sp, $stack;
requires $sp >= 0;
ensures $sp == old($sp) + 1;
ensures $stack == old($stack)[old($sp) := NullExternRef()];

implementation SW_ref_null_extern()
{
    call push(NullExternRef());
}

procedure {:inline 1} SW_ref_func(index: int);
modifies $sp, $stack;
requires $sp >= 0;
ensures $sp == old($sp) + 1;
ensures $stack == old($stack)[old($sp) := FuncRef(index)];

implementation SW_ref_func(index: int)
{
    call push(FuncRef(index));
}

procedure VM_Check_mem_read_u8(a: int) returns (result: int);
ensures result == SW_read_u8($mem, a);
implementation VM_Check_mem_read_u8(a: int) returns (result: int)
{
    call result := mem_read_u8(a);
}

procedure VM_Check_mem_read_s8(a: int) returns (result: int);
ensures result == SW_read_s8($mem, a);
implementation VM_Check_mem_read_s8(a: int) returns (result: int)
{
    call result := mem_read_s8(a);
}

procedure VM_Check_mem_read_u16(a: int) returns (result: int);
ensures result == SW_read_u16($mem, a);
implementation VM_Check_mem_read_u16(a: int) returns (result: int)
{
    call result := mem_read_u16(a);
}

procedure VM_Check_mem_read_s16(a: int) returns (result: int);
ensures result == SW_read_s16($mem, a);
implementation VM_Check_mem_read_s16(a: int) returns (result: int)
{
    call result := mem_read_s16(a);
}

procedure VM_Check_mem_read_u32(a: int) returns (result: int);
ensures result == SW_read_u32($mem, a);
implementation VM_Check_mem_read_u32(a: int) returns (result: int)
{
    call result := mem_read_u32(a);
}

procedure VM_Check_mem_read_s32(a: int) returns (result: int);
ensures result == SW_read_s32($mem, a);
implementation VM_Check_mem_read_s32(a: int) returns (result: int)
{
    call result := mem_read_s32(a);
}

procedure VM_Check_mem_read_u64(a: int) returns (result: int);
ensures result == SW_read_u64($mem, a);
implementation VM_Check_mem_read_u64(a: int) returns (result: int)
{
    call result := mem_read_u64(a);
}

procedure VM_Check_mem_read_s64(a: int) returns (result: int);
ensures result == SW_read_s64($mem, a);
implementation VM_Check_mem_read_s64(a: int) returns (result: int)
{
    call result := mem_read_s64(a);
}

procedure VM_Check_mem_write_u8(a: int, v: int);
ensures $mem == SW_write_u8(old($mem), a, v);
modifies $mem;
implementation VM_Check_mem_write_u8(a: int, v: int)
{
    call mem_write_u8(a, v);
}

procedure VM_Check_mem_write_u16(a: int, v: int);
ensures $mem == SW_write_u16(old($mem), a, v);
modifies $mem;
implementation VM_Check_mem_write_u16(a: int, v: int)
{
    call mem_write_u16(a, v);
}

procedure VM_Check_mem_write_u32(a: int, v: int);
ensures $mem == SW_write_u32(old($mem), a, v);
modifies $mem;
implementation VM_Check_mem_write_u32(a: int, v: int)
{
    call mem_write_u32(a, v);
}

procedure VM_Check_mem_write_u64(a: int, v: int);
ensures $mem == SW_write_u64(old($mem), a, v);
modifies $mem;
implementation VM_Check_mem_write_u64(a: int, v: int)
{
    call mem_write_u64(a, v);
}

procedure VM_Check_memory_size() returns (result: int);
ensures result == $mem_pages;
implementation VM_Check_memory_size() returns (result: int)
{
    call result := memory_size();
}

procedure VM_Check_memory_grow(delta: int) returns (oldSize: int);
ensures oldSize == old($mem_pages);
ensures $mem_pages == old($mem_pages) + delta;
modifies $mem_pages;
implementation VM_Check_memory_grow(delta: int) returns (oldSize: int)
{
    call oldSize := memory_grow(delta);
}

procedure VM_Check_memory_fill(dst: int, value: int, len: int);
modifies $mem;
requires((len) >= (0));
ensures(forall  a:int :: {$mem[a]} ((((a) >= (dst)) && ((a) < ((dst) + (len)))) ==> (($mem[a]) == (int_to_bv8(value)))));
ensures(forall  a:int :: {$mem[a]} ((((a) < (dst)) || ((a) >= ((dst) + (len)))) ==> (($mem[a]) == (old($mem[a])))));
implementation VM_Check_memory_fill(dst: int, value: int, len: int)
{
    call memory_fill(dst, value, len);
}

procedure VM_Check_memory_copy(dst: int, src: int, len: int);
modifies $mem;
requires len >= 0;
ensures $mem == SW_copy(old($mem), dst, src, len);

implementation VM_Check_memory_copy(dst: int, src: int, len: int)
{
    call memory_copy(dst, src, len);
}

procedure VM_Check_InitRuntime();
ensures $tmp1 == Undef() && $tmp2 == Undef() && $tmp3 == Undef();
modifies $sp;
modifies $tmp1;
modifies $tmp2;
modifies $tmp3;
ensures(($sp) == (0));
ensures((0) <= ($sp));
implementation VM_Check_InitRuntime()
{
    call InitRuntime();
}

procedure VM_Check_push(val: WasmValue);
modifies $sp;
modifies $stack;
requires((0) <= ($sp));
ensures(($sp) == ((old($sp)) + (1)));
ensures $stack == old($stack)[old($sp) := val];

ensures((0) <= ($sp));
implementation VM_Check_push(val: WasmValue)
{
    call push(val);
}

procedure VM_Check_popToTmp1();
modifies $sp;
modifies $tmp1;
requires(($sp) > (0));
ensures(($sp) == ((old($sp)) - (1)));

ensures(($tmp1) == (old($stack)[(old($sp)) - (1)]));
ensures((0) <= ($sp));
implementation VM_Check_popToTmp1()
{
    call popToTmp1();
}

procedure VM_Check_popToTmp2();
modifies $sp;
modifies $tmp2;
requires(($sp) > (0));
ensures(($sp) == ((old($sp)) - (1)));

ensures(($tmp2) == (old($stack)[(old($sp)) - (1)]));
ensures((0) <= ($sp));
implementation VM_Check_popToTmp2()
{
    call popToTmp2();
}

procedure VM_Check_popToTmp3();
modifies $sp;
modifies $tmp3;
requires(($sp) > (0));
ensures(($sp) == ((old($sp)) - (1)));

ensures(($tmp3) == (old($stack)[(old($sp)) - (1)]));
ensures((0) <= ($sp));
implementation VM_Check_popToTmp3()
{
    call popToTmp3();
}

procedure VM_Check_pop();
modifies $sp;
requires(($sp) > (0));
ensures(($sp) == ((old($sp)) - (1)));
ensures((0) <= ($sp));
implementation VM_Check_pop()
{
    call pop();
}

procedure VM_Check_table_get(idx: int) returns (result: WasmValue);
requires((idx) >= (0));
requires((idx) < ($table_size));
ensures((result) == ($table[idx]));
ensures(((result is NullFuncRef) || (result is FuncRef)) || ((result is NullExternRef) || (result is ExternRef)));
requires (($table[idx] is NullFuncRef) || ($table[idx] is FuncRef) || ($table[idx] is NullExternRef) || ($table[idx] is ExternRef));

implementation VM_Check_table_get(idx: int) returns (result: WasmValue)
{
    call result := table_get(idx);
}

procedure VM_Check_table_set(idx: int, value: WasmValue);
ensures $table == old($table)[idx := value];
modifies $table;
requires(((value is NullFuncRef) || (value is FuncRef)) || ((value is NullExternRef) || (value is ExternRef)));
requires((idx) >= (0));
requires((idx) < ($table_size));
implementation VM_Check_table_set(idx: int, value: WasmValue)
{
    call table_set(idx, value);
}

procedure VM_Check_table_size() returns (result: int);
ensures result == $table_size;
implementation VM_Check_table_size() returns (result: int)
{
    call result := table_size();
}

procedure VM_Check_table_grow(value: WasmValue, delta: int) returns (oldSize: int);
modifies $table;
modifies $table_size;
requires(((value is NullFuncRef) || (value is FuncRef)) || ((value is NullExternRef) || (value is ExternRef)));
requires((delta) >= (0));
ensures(((($table_max) == (-1)) || (((old($table_size)) + (delta)) <= ($table_max))) ==> ((oldSize) == (old($table_size))));
ensures(((($table_max) == (-1)) || (((old($table_size)) + (delta)) <= ($table_max))) ==> (($table_size) == ((old($table_size)) + (delta))));
ensures((!((($table_max) == (-1)) || (((old($table_size)) + (delta)) <= ($table_max)))) ==> ((oldSize) == (-1)));
ensures((!((($table_max) == (-1)) || (((old($table_size)) + (delta)) <= ($table_max)))) ==> (($table_size) == (old($table_size))));
ensures (forall i: int :: oldSize != -1 && old($table_size) <= i && i < $table_size ==> $table[i] == value);
ensures (forall i: int :: oldSize != -1 && (i < old($table_size) || i >= $table_size) ==> $table[i] == old($table)[i]);
ensures oldSize == -1 ==> $table == old($table);
requires $table_size >= 0;

implementation VM_Check_table_grow(value: WasmValue, delta: int) returns (oldSize: int)
{
    call oldSize := table_grow(value, delta);
}

procedure VM_Check_popDiscard3();
modifies $sp;
requires(($sp) >= (3));
ensures(($sp) == ((old($sp)) - (3)));
ensures((0) <= ($sp));
implementation VM_Check_popDiscard3()
{
    call popDiscard3();
}

procedure VM_Check_popDiscard2();
modifies $sp;
requires(($sp) >= (2));
ensures(($sp) == ((old($sp)) - (2)));
ensures((0) <= ($sp));
implementation VM_Check_popDiscard2()
{
    call popDiscard2();
}

procedure VM_Check_popDiscard5();
modifies $sp;
requires(($sp) >= (5));
ensures(($sp) == ((old($sp)) - (5)));
ensures((0) <= ($sp));
implementation VM_Check_popDiscard5()
{
    call popDiscard5();
}

procedure VM_Check_popDiscard6();
modifies $sp;
requires(($sp) >= (6));
ensures(($sp) == ((old($sp)) - (6)));
ensures((0) <= ($sp));
implementation VM_Check_popDiscard6()
{
    call popDiscard6();
}

procedure VM_Check_popDiscard4();
modifies $sp;
requires(($sp) >= (4));
ensures(($sp) == ((old($sp)) - (4)));
ensures((0) <= ($sp));
implementation VM_Check_popDiscard4()
{
    call popDiscard4();
}

procedure VM_Check_popArgs1() returns (a1: WasmValue);
modifies $sp;
requires(($sp) >= (1));
ensures(($sp) == ((old($sp)) - (1)));
ensures((0) <= ($sp));
ensures((a1) == (old($stack)[(old($sp)) - (1)]));
implementation VM_Check_popArgs1() returns (a1: WasmValue)
{
    call a1 := popArgs1();
}

procedure VM_Check_SW_i32_sub();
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
implementation VM_Check_SW_i32_sub()
{
    call SW_i32_sub();
}

procedure VM_Check_SW_i64_store(offset: int) returns (idx: int, store_i: int);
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
implementation VM_Check_SW_i64_store(offset: int) returns (idx: int, store_i: int)
{
    call idx, store_i := SW_i64_store(offset);
}

procedure VM_Check_SW_i32_add();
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
implementation VM_Check_SW_i32_add()
{
    call SW_i32_add();
}

procedure VM_Check_SW_i32_store(offset: int) returns (idx: int, store_i: int);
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
implementation VM_Check_SW_i32_store(offset: int) returns (idx: int, store_i: int)
{
    call idx, store_i := SW_i32_store(offset);
}

procedure VM_Check_SW_i64_load(offset: int) returns (idx: int, load_i: int);
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires (($stack[$sp - 1]) is I32);
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) + (0));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures idx == (((old($stack)[old($sp) - 1])->value_i32) + (offset));
ensures load_i == SW_read_s64($mem, idx);
ensures $stack == old($stack)[old($sp) - 1 := I64(to_u64(load_i))];
implementation VM_Check_SW_i64_load(offset: int) returns (idx: int, load_i: int)
{
    call idx, load_i := SW_i64_load(offset);
}

procedure VM_Check_SW_i64_le_s();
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
implementation VM_Check_SW_i64_le_s()
{
    call SW_i64_le_s();
}

procedure VM_Check_SW_i32_and();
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
implementation VM_Check_SW_i32_and()
{
    call SW_i32_and();
}

procedure VM_Check_SW_i32_eqz();
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires (($stack[$sp - 1]) is I32);
ensures $sp == (old($sp) + (0));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $stack == (old($stack)[old($sp) - 1 := I32(to_u32(if ((old($stack)[old($sp) - 1])->value_i32) == (0) then (1) else (0)))]);
implementation VM_Check_SW_i32_eqz()
{
    call SW_i32_eqz();
}

procedure VM_Check_SW_branch_test_i32();
modifies $sp, $tmp1;
requires $sp >= 1;
requires (($stack[$sp - 1]) is I32);
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) - 1);
ensures $tmp1 == (old($stack)[old($sp) - 1]);
implementation VM_Check_SW_branch_test_i32()
{
    call SW_branch_test_i32();
}

procedure VM_Check_SW_i32_load(offset: int) returns (idx: int, load_i: int);
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires (($stack[$sp - 1]) is I32);
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) + (0));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures idx == (((old($stack)[old($sp) - 1])->value_i32) + (offset));
ensures load_i == SW_read_s32($mem, idx);
ensures $stack == old($stack)[old($sp) - 1 := I32(to_u32(load_i))];
implementation VM_Check_SW_i32_load(offset: int) returns (idx: int, load_i: int)
{
    call idx, load_i := SW_i32_load(offset);
}

procedure VM_Check_SW_i32_lt_s();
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
implementation VM_Check_SW_i32_lt_s()
{
    call SW_i32_lt_s();
}

procedure VM_Check_SW_i32_wrap_i64();
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires (($stack[$sp - 1]) is I64);
requires (is_u64(($stack[$sp - 1])->value_i64));
ensures $sp == (old($sp) + (0));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $stack == (old($stack)[old($sp) - 1 := I32(to_u32((old($stack)[old($sp) - 1])->value_i64))]);
implementation VM_Check_SW_i32_wrap_i64()
{
    call SW_i32_wrap_i64();
}

procedure VM_Check_SW_i64_lt_s();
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
implementation VM_Check_SW_i64_lt_s()
{
    call SW_i64_lt_s();
}

procedure VM_Check_SW_i64_shr_s();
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
implementation VM_Check_SW_i64_shr_s()
{
    call SW_i64_shr_s();
}

procedure VM_Check_SW_i64_and();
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
implementation VM_Check_SW_i64_and()
{
    call SW_i64_and();
}

procedure VM_Check_SW_i32_eq();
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
implementation VM_Check_SW_i32_eq()
{
    call SW_i32_eq();
}

procedure VM_Check_SW_select_operands();
modifies $sp, $tmp1, $tmp2, $tmp3;
requires $sp >= 3;
requires (($stack[$sp - 1]) is I32);
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) - 3);
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $tmp2 == (old($stack)[old($sp) - 2]);
ensures $tmp3 == (old($stack)[old($sp) - 3]);
implementation VM_Check_SW_select_operands()
{
    call SW_select_operands();
}

procedure VM_Check_SW_i32_lt_u();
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
implementation VM_Check_SW_i32_lt_u()
{
    call SW_i32_lt_u();
}

procedure VM_Check_SW_i32_load8_u(offset: int) returns (idx: int, load_i: int);
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires (($stack[$sp - 1]) is I32);
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) + (0));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures idx == (((old($stack)[old($sp) - 1])->value_i32) + (offset));
ensures load_i == SW_read_u8($mem, idx);
ensures $stack == old($stack)[old($sp) - 1 := I32(to_u32(load_i))];
implementation VM_Check_SW_i32_load8_u(offset: int) returns (idx: int, load_i: int)
{
    call idx, load_i := SW_i32_load8_u(offset);
}

procedure VM_Check_SW_i32_shl();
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
implementation VM_Check_SW_i32_shl()
{
    call SW_i32_shl();
}

procedure VM_Check_SW_i32_shr_s();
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
implementation VM_Check_SW_i32_shr_s()
{
    call SW_i32_shr_s();
}

procedure VM_Check_SW_i32_ne();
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
implementation VM_Check_SW_i32_ne()
{
    call SW_i32_ne();
}

procedure VM_Check_SW_i32_store8(offset: int) returns (idx: int, store_i: int);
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
implementation VM_Check_SW_i32_store8(offset: int) returns (idx: int, store_i: int)
{
    call idx, store_i := SW_i32_store8(offset);
}

procedure VM_Check_SW_i64_ne();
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
implementation VM_Check_SW_i64_ne()
{
    call SW_i64_ne();
}

procedure VM_Check_SW_i64_extend_i32_u();
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires (($stack[$sp - 1]) is I32);
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) + (0));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $stack == (old($stack)[old($sp) - 1 := I64((old($stack)[old($sp) - 1])->value_i32)]);
implementation VM_Check_SW_i64_extend_i32_u()
{
    call SW_i64_extend_i32_u();
}

procedure VM_Check_SW_i64_shl();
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
implementation VM_Check_SW_i64_shl()
{
    call SW_i64_shl();
}

procedure VM_Check_SW_i64_add();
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
implementation VM_Check_SW_i64_add()
{
    call SW_i64_add();
}

procedure VM_Check_SW_i64_le_u();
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
implementation VM_Check_SW_i64_le_u()
{
    call SW_i64_le_u();
}

procedure VM_Check_SW_i64_shr_u();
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
implementation VM_Check_SW_i64_shr_u()
{
    call SW_i64_shr_u();
}

procedure VM_Check_SW_i64_eq();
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
implementation VM_Check_SW_i64_eq()
{
    call SW_i64_eq();
}

procedure VM_Check_SW_i32_mul();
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
implementation VM_Check_SW_i32_mul()
{
    call SW_i32_mul();
}

procedure VM_Check_SW_i64_extend_i32_s();
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires (($stack[$sp - 1]) is I32);
requires (is_u32(($stack[$sp - 1])->value_i32));
ensures $sp == (old($sp) + (0));
ensures $tmp1 == (old($stack)[old($sp) - 1]);
ensures $stack == (old($stack)[old($sp) - 1 := I64(to_u64(i32_signed((old($stack)[old($sp) - 1])->value_i32)))]);
implementation VM_Check_SW_i64_extend_i32_s()
{
    call SW_i64_extend_i32_s();
}

procedure VM_Check_SW_i64_gt_u();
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
implementation VM_Check_SW_i64_gt_u()
{
    call SW_i64_gt_u();
}

procedure VM_Check_SW_i64_div_u();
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
implementation VM_Check_SW_i64_div_u()
{
    call SW_i64_div_u();
}

procedure VM_Check_SW_i64_rem_u();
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
implementation VM_Check_SW_i64_rem_u()
{
    call SW_i64_rem_u();
}

procedure VM_Check_SW_select();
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
implementation VM_Check_SW_select()
{
    call SW_select();
}

procedure VM_Check_popDiscard1();
modifies $sp;
requires(($sp) >= (1));
ensures(($sp) == ((old($sp)) - (1)));
ensures((0) <= ($sp));
implementation VM_Check_popDiscard1()
{
    call popDiscard1();
}

procedure VM_Check_SW_i32_or();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(bv32_to_int(bv32_or(int_to_bv32((old($stack)[old($sp) - 2])->value_i32), int_to_bv32((old($stack)[old($sp) - 1])->value_i32))))];

implementation VM_Check_SW_i32_or()
{
    call SW_i32_or();
}

procedure VM_Check_SW_i32_xor();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(bv32_to_int(bv32_xor(int_to_bv32((old($stack)[old($sp) - 2])->value_i32), int_to_bv32((old($stack)[old($sp) - 1])->value_i32))))];

implementation VM_Check_SW_i32_xor()
{
    call SW_i32_xor();
}

procedure VM_Check_SW_i32_shr_u();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(bv32_to_int(bv32_shr_u(int_to_bv32((old($stack)[old($sp) - 2])->value_i32), int_to_bv32(((old($stack)[old($sp) - 1])->value_i32) mod 32))))];

implementation VM_Check_SW_i32_shr_u()
{
    call SW_i32_shr_u();
}

procedure VM_Check_SW_i32_rotl();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(bv32_to_int(bv32_or(bv32_shl(int_to_bv32((old($stack)[old($sp) - 2])->value_i32), int_to_bv32(((old($stack)[old($sp) - 1])->value_i32) mod 32)), bv32_shr_u(int_to_bv32((old($stack)[old($sp) - 2])->value_i32), int_to_bv32((32 - (((old($stack)[old($sp) - 1])->value_i32) mod 32)) mod 32)))))];

implementation VM_Check_SW_i32_rotl()
{
    call SW_i32_rotl();
}

procedure VM_Check_SW_i32_rotr();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(bv32_to_int(bv32_or(bv32_shr_u(int_to_bv32((old($stack)[old($sp) - 2])->value_i32), int_to_bv32(((old($stack)[old($sp) - 1])->value_i32) mod 32)), bv32_shl(int_to_bv32((old($stack)[old($sp) - 2])->value_i32), int_to_bv32((32 - (((old($stack)[old($sp) - 1])->value_i32) mod 32)) mod 32)))))];

implementation VM_Check_SW_i32_rotr()
{
    call SW_i32_rotr();
}

procedure VM_Check_SW_i32_le_s();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if i32_signed((old($stack)[old($sp) - 2])->value_i32) <= i32_signed((old($stack)[old($sp) - 1])->value_i32) then 1 else 0))];

implementation VM_Check_SW_i32_le_s()
{
    call SW_i32_le_s();
}

procedure VM_Check_SW_i32_le_u();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_i32 <= (old($stack)[old($sp) - 1])->value_i32 then 1 else 0))];

implementation VM_Check_SW_i32_le_u()
{
    call SW_i32_le_u();
}

procedure VM_Check_SW_i32_gt_s();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if i32_signed((old($stack)[old($sp) - 2])->value_i32) > i32_signed((old($stack)[old($sp) - 1])->value_i32) then 1 else 0))];

implementation VM_Check_SW_i32_gt_s()
{
    call SW_i32_gt_s();
}

procedure VM_Check_SW_i32_gt_u();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_i32 > (old($stack)[old($sp) - 1])->value_i32 then 1 else 0))];

implementation VM_Check_SW_i32_gt_u()
{
    call SW_i32_gt_u();
}

procedure VM_Check_SW_i32_ge_s();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if i32_signed((old($stack)[old($sp) - 2])->value_i32) >= i32_signed((old($stack)[old($sp) - 1])->value_i32) then 1 else 0))];

implementation VM_Check_SW_i32_ge_s()
{
    call SW_i32_ge_s();
}

procedure VM_Check_SW_i32_ge_u();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_i32 >= (old($stack)[old($sp) - 1])->value_i32 then 1 else 0))];

implementation VM_Check_SW_i32_ge_u()
{
    call SW_i32_ge_u();
}

procedure VM_Check_SW_i32_clz();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I32(i32_clz((old($stack)[old($sp) - 1])->value_i32))];

implementation VM_Check_SW_i32_clz()
{
    call SW_i32_clz();
}

procedure VM_Check_SW_i32_ctz();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I32(i32_ctz((old($stack)[old($sp) - 1])->value_i32))];

implementation VM_Check_SW_i32_ctz()
{
    call SW_i32_ctz();
}

procedure VM_Check_SW_i32_popcnt();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I32(i32_popcnt((old($stack)[old($sp) - 1])->value_i32))];

implementation VM_Check_SW_i32_popcnt()
{
    call SW_i32_popcnt();
}

procedure VM_Check_SW_i32_div_s();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
requires ($stack[$sp - 1])->value_i32 != 0;
requires i32_signed(($stack[$sp - 1])->value_i32) != 0;
requires !(i32_signed(($stack[$sp - 2])->value_i32) == -2147483648 && i32_signed(($stack[$sp - 1])->value_i32) == -1);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(int_div_s(i32_signed((old($stack)[old($sp) - 2])->value_i32), i32_signed((old($stack)[old($sp) - 1])->value_i32))))];

implementation VM_Check_SW_i32_div_s()
{
    call SW_i32_div_s();
}

procedure VM_Check_SW_i32_div_u();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
requires ($stack[$sp - 1])->value_i32 != 0;
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(int_div_u((old($stack)[old($sp) - 2])->value_i32, (old($stack)[old($sp) - 1])->value_i32)))];

implementation VM_Check_SW_i32_div_u()
{
    call SW_i32_div_u();
}

procedure VM_Check_SW_i32_rem_s();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
requires ($stack[$sp - 1])->value_i32 != 0;
requires i32_signed(($stack[$sp - 1])->value_i32) != 0;
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(int_rem_s(i32_signed((old($stack)[old($sp) - 2])->value_i32), i32_signed((old($stack)[old($sp) - 1])->value_i32))))];

implementation VM_Check_SW_i32_rem_s()
{
    call SW_i32_rem_s();
}

procedure VM_Check_SW_i32_rem_u();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
requires ($stack[$sp - 1])->value_i32 != 0;
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(int_rem_u((old($stack)[old($sp) - 2])->value_i32, (old($stack)[old($sp) - 1])->value_i32)))];

implementation VM_Check_SW_i32_rem_u()
{
    call SW_i32_rem_u();
}

procedure VM_Check_SW_i32_extend8_s();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I32(to_u32(if (((old($stack)[old($sp) - 1])->value_i32) mod 256) < 128 then (((old($stack)[old($sp) - 1])->value_i32) mod 256) else (((old($stack)[old($sp) - 1])->value_i32) mod 256) - 256))];

implementation VM_Check_SW_i32_extend8_s()
{
    call SW_i32_extend8_s();
}

procedure VM_Check_SW_i32_extend16_s();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I32(to_u32(if (((old($stack)[old($sp) - 1])->value_i32) mod 65536) < 32768 then (((old($stack)[old($sp) - 1])->value_i32) mod 65536) else (((old($stack)[old($sp) - 1])->value_i32) mod 65536) - 65536))];

implementation VM_Check_SW_i32_extend16_s()
{
    call SW_i32_extend16_s();
}

procedure VM_Check_SW_i64_sub();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
requires ($stack[$sp - 2] is I64);
requires is_u64(($stack[$sp - 2])->value_i64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I64(to_u64((old($stack)[old($sp) - 2])->value_i64 - (old($stack)[old($sp) - 1])->value_i64))];

implementation VM_Check_SW_i64_sub()
{
    call SW_i64_sub();
}

procedure VM_Check_SW_i64_mul();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
requires ($stack[$sp - 2] is I64);
requires is_u64(($stack[$sp - 2])->value_i64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I64(to_u64((old($stack)[old($sp) - 2])->value_i64 * (old($stack)[old($sp) - 1])->value_i64))];

implementation VM_Check_SW_i64_mul()
{
    call SW_i64_mul();
}

procedure VM_Check_SW_i64_or();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
requires ($stack[$sp - 2] is I64);
requires is_u64(($stack[$sp - 2])->value_i64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I64(bv64_to_int(bv64_or(int_to_bv64((old($stack)[old($sp) - 2])->value_i64), int_to_bv64((old($stack)[old($sp) - 1])->value_i64))))];

implementation VM_Check_SW_i64_or()
{
    call SW_i64_or();
}

procedure VM_Check_SW_i64_xor();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
requires ($stack[$sp - 2] is I64);
requires is_u64(($stack[$sp - 2])->value_i64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I64(bv64_to_int(bv64_xor(int_to_bv64((old($stack)[old($sp) - 2])->value_i64), int_to_bv64((old($stack)[old($sp) - 1])->value_i64))))];

implementation VM_Check_SW_i64_xor()
{
    call SW_i64_xor();
}

procedure VM_Check_SW_i64_rotl();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
requires ($stack[$sp - 2] is I64);
requires is_u64(($stack[$sp - 2])->value_i64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I64(bv64_to_int(bv64_or(bv64_shl(int_to_bv64((old($stack)[old($sp) - 2])->value_i64), int_to_bv64(((old($stack)[old($sp) - 1])->value_i64) mod 64)), bv64_shr_u(int_to_bv64((old($stack)[old($sp) - 2])->value_i64), int_to_bv64((64 - (((old($stack)[old($sp) - 1])->value_i64) mod 64)) mod 64)))))];

implementation VM_Check_SW_i64_rotl()
{
    call SW_i64_rotl();
}

procedure VM_Check_SW_i64_rotr();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
requires ($stack[$sp - 2] is I64);
requires is_u64(($stack[$sp - 2])->value_i64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I64(bv64_to_int(bv64_or(bv64_shr_u(int_to_bv64((old($stack)[old($sp) - 2])->value_i64), int_to_bv64(((old($stack)[old($sp) - 1])->value_i64) mod 64)), bv64_shl(int_to_bv64((old($stack)[old($sp) - 2])->value_i64), int_to_bv64((64 - (((old($stack)[old($sp) - 1])->value_i64) mod 64)) mod 64)))))];

implementation VM_Check_SW_i64_rotr()
{
    call SW_i64_rotr();
}

procedure VM_Check_SW_i64_lt_u();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
requires ($stack[$sp - 2] is I64);
requires is_u64(($stack[$sp - 2])->value_i64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_i64 < (old($stack)[old($sp) - 1])->value_i64 then 1 else 0))];

implementation VM_Check_SW_i64_lt_u()
{
    call SW_i64_lt_u();
}

procedure VM_Check_SW_i64_gt_s();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
requires ($stack[$sp - 2] is I64);
requires is_u64(($stack[$sp - 2])->value_i64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if i64_signed((old($stack)[old($sp) - 2])->value_i64) > i64_signed((old($stack)[old($sp) - 1])->value_i64) then 1 else 0))];

implementation VM_Check_SW_i64_gt_s()
{
    call SW_i64_gt_s();
}

procedure VM_Check_SW_i64_ge_s();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
requires ($stack[$sp - 2] is I64);
requires is_u64(($stack[$sp - 2])->value_i64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if i64_signed((old($stack)[old($sp) - 2])->value_i64) >= i64_signed((old($stack)[old($sp) - 1])->value_i64) then 1 else 0))];

implementation VM_Check_SW_i64_ge_s()
{
    call SW_i64_ge_s();
}

procedure VM_Check_SW_i64_ge_u();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
requires ($stack[$sp - 2] is I64);
requires is_u64(($stack[$sp - 2])->value_i64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_i64 >= (old($stack)[old($sp) - 1])->value_i64 then 1 else 0))];

implementation VM_Check_SW_i64_ge_u()
{
    call SW_i64_ge_u();
}

procedure VM_Check_SW_i64_eqz();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I32(to_u32(if (old($stack)[old($sp) - 1])->value_i64 == 0 then 1 else 0))];

implementation VM_Check_SW_i64_eqz()
{
    call SW_i64_eqz();
}

procedure VM_Check_SW_i64_clz();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I64(i64_clz((old($stack)[old($sp) - 1])->value_i64))];

implementation VM_Check_SW_i64_clz()
{
    call SW_i64_clz();
}

procedure VM_Check_SW_i64_ctz();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I64(i64_ctz((old($stack)[old($sp) - 1])->value_i64))];

implementation VM_Check_SW_i64_ctz()
{
    call SW_i64_ctz();
}

procedure VM_Check_SW_i64_popcnt();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I64(i64_popcnt((old($stack)[old($sp) - 1])->value_i64))];

implementation VM_Check_SW_i64_popcnt()
{
    call SW_i64_popcnt();
}

procedure VM_Check_SW_i64_div_s();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
requires ($stack[$sp - 2] is I64);
requires is_u64(($stack[$sp - 2])->value_i64);
requires ($stack[$sp - 1])->value_i64 != 0;
requires i64_signed(($stack[$sp - 1])->value_i64) != 0;
requires !(i64_signed(($stack[$sp - 2])->value_i64) == -9223372036854775808 && i64_signed(($stack[$sp - 1])->value_i64) == -1);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I64(to_u64(int_div_s(i64_signed((old($stack)[old($sp) - 2])->value_i64), i64_signed((old($stack)[old($sp) - 1])->value_i64))))];

implementation VM_Check_SW_i64_div_s()
{
    call SW_i64_div_s();
}

procedure VM_Check_SW_i64_rem_s();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
requires ($stack[$sp - 2] is I64);
requires is_u64(($stack[$sp - 2])->value_i64);
requires ($stack[$sp - 1])->value_i64 != 0;
requires i64_signed(($stack[$sp - 1])->value_i64) != 0;
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I64(to_u64(int_rem_s(i64_signed((old($stack)[old($sp) - 2])->value_i64), i64_signed((old($stack)[old($sp) - 1])->value_i64))))];

implementation VM_Check_SW_i64_rem_s()
{
    call SW_i64_rem_s();
}

procedure VM_Check_SW_i64_extend8_s();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I64(to_u64(if (((old($stack)[old($sp) - 1])->value_i64) mod 256) < 128 then (((old($stack)[old($sp) - 1])->value_i64) mod 256) else (((old($stack)[old($sp) - 1])->value_i64) mod 256) - 256))];

implementation VM_Check_SW_i64_extend8_s()
{
    call SW_i64_extend8_s();
}

procedure VM_Check_SW_i64_extend16_s();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I64(to_u64(if (((old($stack)[old($sp) - 1])->value_i64) mod 65536) < 32768 then (((old($stack)[old($sp) - 1])->value_i64) mod 65536) else (((old($stack)[old($sp) - 1])->value_i64) mod 65536) - 65536))];

implementation VM_Check_SW_i64_extend16_s()
{
    call SW_i64_extend16_s();
}

procedure VM_Check_SW_i64_extend32_s();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I64(to_u64(if (((old($stack)[old($sp) - 1])->value_i64) mod 4294967296) < 2147483648 then (((old($stack)[old($sp) - 1])->value_i64) mod 4294967296) else (((old($stack)[old($sp) - 1])->value_i64) mod 4294967296) - 4294967296))];

implementation VM_Check_SW_i64_extend32_s()
{
    call SW_i64_extend32_s();
}

procedure VM_Check_SW_f32_add();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires ($stack[$sp - 2] is F32);
requires is_f32(($stack[$sp - 2])->value_f32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := F32(to_f32((old($stack)[old($sp) - 2])->value_f32 + (old($stack)[old($sp) - 1])->value_f32))];

implementation VM_Check_SW_f32_add()
{
    call SW_f32_add();
}

procedure VM_Check_SW_f32_sub();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires ($stack[$sp - 2] is F32);
requires is_f32(($stack[$sp - 2])->value_f32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := F32(to_f32((old($stack)[old($sp) - 2])->value_f32 - (old($stack)[old($sp) - 1])->value_f32))];

implementation VM_Check_SW_f32_sub()
{
    call SW_f32_sub();
}

procedure VM_Check_SW_f32_mul();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires ($stack[$sp - 2] is F32);
requires is_f32(($stack[$sp - 2])->value_f32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := F32(to_f32((old($stack)[old($sp) - 2])->value_f32 * (old($stack)[old($sp) - 1])->value_f32))];

implementation VM_Check_SW_f32_mul()
{
    call SW_f32_mul();
}

procedure VM_Check_SW_f32_div();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires ($stack[$sp - 2] is F32);
requires is_f32(($stack[$sp - 2])->value_f32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := F32(to_f32((old($stack)[old($sp) - 2])->value_f32 / (old($stack)[old($sp) - 1])->value_f32))];

implementation VM_Check_SW_f32_div()
{
    call SW_f32_div();
}

procedure VM_Check_SW_f32_min();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires ($stack[$sp - 2] is F32);
requires is_f32(($stack[$sp - 2])->value_f32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := F32(to_f32(min_real((old($stack)[old($sp) - 2])->value_f32, (old($stack)[old($sp) - 1])->value_f32)))];

implementation VM_Check_SW_f32_min()
{
    call SW_f32_min();
}

procedure VM_Check_SW_f32_max();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires ($stack[$sp - 2] is F32);
requires is_f32(($stack[$sp - 2])->value_f32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := F32(to_f32(max_real((old($stack)[old($sp) - 2])->value_f32, (old($stack)[old($sp) - 1])->value_f32)))];

implementation VM_Check_SW_f32_max()
{
    call SW_f32_max();
}

procedure VM_Check_SW_f32_copysign();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires ($stack[$sp - 2] is F32);
requires is_f32(($stack[$sp - 2])->value_f32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := F32(to_f32(copysign_real((old($stack)[old($sp) - 2])->value_f32, (old($stack)[old($sp) - 1])->value_f32)))];

implementation VM_Check_SW_f32_copysign()
{
    call SW_f32_copysign();
}

procedure VM_Check_SW_f32_abs();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F32(to_f32(abs_real((old($stack)[old($sp) - 1])->value_f32)))];

implementation VM_Check_SW_f32_abs()
{
    call SW_f32_abs();
}

procedure VM_Check_SW_f32_neg();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F32(to_f32(-((old($stack)[old($sp) - 1])->value_f32)))];

implementation VM_Check_SW_f32_neg()
{
    call SW_f32_neg();
}

procedure VM_Check_SW_f32_sqrt();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F32(to_f32(sqrt_real((old($stack)[old($sp) - 1])->value_f32)))];

implementation VM_Check_SW_f32_sqrt()
{
    call SW_f32_sqrt();
}

procedure VM_Check_SW_f32_floor();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F32(to_f32(floor_real((old($stack)[old($sp) - 1])->value_f32)))];

implementation VM_Check_SW_f32_floor()
{
    call SW_f32_floor();
}

procedure VM_Check_SW_f32_nearest();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F32(to_f32(nearest_real((old($stack)[old($sp) - 1])->value_f32)))];

implementation VM_Check_SW_f32_nearest()
{
    call SW_f32_nearest();
}

procedure VM_Check_SW_f32_ceil();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F32(to_f32(ceil_real((old($stack)[old($sp) - 1])->value_f32)))];

implementation VM_Check_SW_f32_ceil()
{
    call SW_f32_ceil();
}

procedure VM_Check_SW_f32_trunc();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F32(to_f32(trunc_real((old($stack)[old($sp) - 1])->value_f32)))];

implementation VM_Check_SW_f32_trunc()
{
    call SW_f32_trunc();
}

procedure VM_Check_SW_f32_eq();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires ($stack[$sp - 2] is F32);
requires is_f32(($stack[$sp - 2])->value_f32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_f32 == (old($stack)[old($sp) - 1])->value_f32 then 1 else 0))];

implementation VM_Check_SW_f32_eq()
{
    call SW_f32_eq();
}

procedure VM_Check_SW_f32_ne();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires ($stack[$sp - 2] is F32);
requires is_f32(($stack[$sp - 2])->value_f32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_f32 != (old($stack)[old($sp) - 1])->value_f32 then 1 else 0))];

implementation VM_Check_SW_f32_ne()
{
    call SW_f32_ne();
}

procedure VM_Check_SW_f32_lt();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires ($stack[$sp - 2] is F32);
requires is_f32(($stack[$sp - 2])->value_f32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_f32 < (old($stack)[old($sp) - 1])->value_f32 then 1 else 0))];

implementation VM_Check_SW_f32_lt()
{
    call SW_f32_lt();
}

procedure VM_Check_SW_f32_le();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires ($stack[$sp - 2] is F32);
requires is_f32(($stack[$sp - 2])->value_f32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_f32 <= (old($stack)[old($sp) - 1])->value_f32 then 1 else 0))];

implementation VM_Check_SW_f32_le()
{
    call SW_f32_le();
}

procedure VM_Check_SW_f32_gt();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires ($stack[$sp - 2] is F32);
requires is_f32(($stack[$sp - 2])->value_f32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_f32 > (old($stack)[old($sp) - 1])->value_f32 then 1 else 0))];

implementation VM_Check_SW_f32_gt()
{
    call SW_f32_gt();
}

procedure VM_Check_SW_f32_ge();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires ($stack[$sp - 2] is F32);
requires is_f32(($stack[$sp - 2])->value_f32);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_f32 >= (old($stack)[old($sp) - 1])->value_f32 then 1 else 0))];

implementation VM_Check_SW_f32_ge()
{
    call SW_f32_ge();
}

procedure VM_Check_SW_f32_convert_i32_s();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F32(to_f32(real(i32_signed((old($stack)[old($sp) - 1])->value_i32))))];

implementation VM_Check_SW_f32_convert_i32_s()
{
    call SW_f32_convert_i32_s();
}

procedure VM_Check_SW_f32_convert_i32_u();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F32(to_f32(real((old($stack)[old($sp) - 1])->value_i32)))];

implementation VM_Check_SW_f32_convert_i32_u()
{
    call SW_f32_convert_i32_u();
}

procedure VM_Check_SW_i32_trunc_f32_s();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires -2147483648 <= (if ($stack[$sp - 1])->value_f32 >= 0.0 then int(($stack[$sp - 1])->value_f32) else -int(-(($stack[$sp - 1])->value_f32))) && (if ($stack[$sp - 1])->value_f32 >= 0.0 then int(($stack[$sp - 1])->value_f32) else -int(-(($stack[$sp - 1])->value_f32))) < 2147483648;
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I32(to_u32((if (old($stack)[old($sp) - 1])->value_f32 >= 0.0 then int((old($stack)[old($sp) - 1])->value_f32) else -int(-((old($stack)[old($sp) - 1])->value_f32)))))];

implementation VM_Check_SW_i32_trunc_f32_s()
{
    call SW_i32_trunc_f32_s();
}

procedure VM_Check_SW_i32_trunc_f32_u();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires 0 <= (if ($stack[$sp - 1])->value_f32 >= 0.0 then int(($stack[$sp - 1])->value_f32) else -int(-(($stack[$sp - 1])->value_f32))) && (if ($stack[$sp - 1])->value_f32 >= 0.0 then int(($stack[$sp - 1])->value_f32) else -int(-(($stack[$sp - 1])->value_f32))) < 4294967296;
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I32((if (old($stack)[old($sp) - 1])->value_f32 >= 0.0 then int((old($stack)[old($sp) - 1])->value_f32) else -int(-((old($stack)[old($sp) - 1])->value_f32))))];

implementation VM_Check_SW_i32_trunc_f32_u()
{
    call SW_i32_trunc_f32_u();
}

procedure VM_Check_SW_f32_convert_i64_s();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F32(to_f32(real(i64_signed((old($stack)[old($sp) - 1])->value_i64))))];

implementation VM_Check_SW_f32_convert_i64_s()
{
    call SW_f32_convert_i64_s();
}

procedure VM_Check_SW_f32_convert_i64_u();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F32(to_f32(real((old($stack)[old($sp) - 1])->value_i64)))];

implementation VM_Check_SW_f32_convert_i64_u()
{
    call SW_f32_convert_i64_u();
}

procedure VM_Check_SW_i64_trunc_f32_s();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires -9223372036854775808 <= (if ($stack[$sp - 1])->value_f32 >= 0.0 then int(($stack[$sp - 1])->value_f32) else -int(-(($stack[$sp - 1])->value_f32))) && (if ($stack[$sp - 1])->value_f32 >= 0.0 then int(($stack[$sp - 1])->value_f32) else -int(-(($stack[$sp - 1])->value_f32))) < 9223372036854775808;
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I64(to_u64((if (old($stack)[old($sp) - 1])->value_f32 >= 0.0 then int((old($stack)[old($sp) - 1])->value_f32) else -int(-((old($stack)[old($sp) - 1])->value_f32)))))];

implementation VM_Check_SW_i64_trunc_f32_s()
{
    call SW_i64_trunc_f32_s();
}

procedure VM_Check_SW_i64_trunc_f32_u();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
requires 0 <= (if ($stack[$sp - 1])->value_f32 >= 0.0 then int(($stack[$sp - 1])->value_f32) else -int(-(($stack[$sp - 1])->value_f32))) && (if ($stack[$sp - 1])->value_f32 >= 0.0 then int(($stack[$sp - 1])->value_f32) else -int(-(($stack[$sp - 1])->value_f32))) < 18446744073709551616;
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I64((if (old($stack)[old($sp) - 1])->value_f32 >= 0.0 then int((old($stack)[old($sp) - 1])->value_f32) else -int(-((old($stack)[old($sp) - 1])->value_f32))))];

implementation VM_Check_SW_i64_trunc_f32_u()
{
    call SW_i64_trunc_f32_u();
}

procedure VM_Check_SW_f32_reinterpret_i32();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F32(f32_bits_to_real((old($stack)[old($sp) - 1])->value_i32))];

implementation VM_Check_SW_f32_reinterpret_i32()
{
    call SW_f32_reinterpret_i32();
}

procedure VM_Check_SW_i32_reinterpret_f32();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I32(f32_real_to_bits((old($stack)[old($sp) - 1])->value_f32))];

implementation VM_Check_SW_i32_reinterpret_f32()
{
    call SW_i32_reinterpret_f32();
}

procedure VM_Check_SW_f64_add();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires ($stack[$sp - 2] is F64);
requires is_f64(($stack[$sp - 2])->value_f64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := F64(to_f64((old($stack)[old($sp) - 2])->value_f64 + (old($stack)[old($sp) - 1])->value_f64))];

implementation VM_Check_SW_f64_add()
{
    call SW_f64_add();
}

procedure VM_Check_SW_f64_sub();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires ($stack[$sp - 2] is F64);
requires is_f64(($stack[$sp - 2])->value_f64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := F64(to_f64((old($stack)[old($sp) - 2])->value_f64 - (old($stack)[old($sp) - 1])->value_f64))];

implementation VM_Check_SW_f64_sub()
{
    call SW_f64_sub();
}

procedure VM_Check_SW_f64_mul();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires ($stack[$sp - 2] is F64);
requires is_f64(($stack[$sp - 2])->value_f64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := F64(to_f64((old($stack)[old($sp) - 2])->value_f64 * (old($stack)[old($sp) - 1])->value_f64))];

implementation VM_Check_SW_f64_mul()
{
    call SW_f64_mul();
}

procedure VM_Check_SW_f64_div();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires ($stack[$sp - 2] is F64);
requires is_f64(($stack[$sp - 2])->value_f64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := F64(to_f64((old($stack)[old($sp) - 2])->value_f64 / (old($stack)[old($sp) - 1])->value_f64))];

implementation VM_Check_SW_f64_div()
{
    call SW_f64_div();
}

procedure VM_Check_SW_f64_min();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires ($stack[$sp - 2] is F64);
requires is_f64(($stack[$sp - 2])->value_f64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := F64(to_f64(min_real((old($stack)[old($sp) - 2])->value_f64, (old($stack)[old($sp) - 1])->value_f64)))];

implementation VM_Check_SW_f64_min()
{
    call SW_f64_min();
}

procedure VM_Check_SW_f64_max();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires ($stack[$sp - 2] is F64);
requires is_f64(($stack[$sp - 2])->value_f64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := F64(to_f64(max_real((old($stack)[old($sp) - 2])->value_f64, (old($stack)[old($sp) - 1])->value_f64)))];

implementation VM_Check_SW_f64_max()
{
    call SW_f64_max();
}

procedure VM_Check_SW_f64_copysign();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires ($stack[$sp - 2] is F64);
requires is_f64(($stack[$sp - 2])->value_f64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := F64(to_f64(copysign_real((old($stack)[old($sp) - 2])->value_f64, (old($stack)[old($sp) - 1])->value_f64)))];

implementation VM_Check_SW_f64_copysign()
{
    call SW_f64_copysign();
}

procedure VM_Check_SW_f64_abs();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F64(to_f64(abs_real((old($stack)[old($sp) - 1])->value_f64)))];

implementation VM_Check_SW_f64_abs()
{
    call SW_f64_abs();
}

procedure VM_Check_SW_f64_neg();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F64(to_f64(-((old($stack)[old($sp) - 1])->value_f64)))];

implementation VM_Check_SW_f64_neg()
{
    call SW_f64_neg();
}

procedure VM_Check_SW_f64_sqrt();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F64(to_f64(sqrt_real((old($stack)[old($sp) - 1])->value_f64)))];

implementation VM_Check_SW_f64_sqrt()
{
    call SW_f64_sqrt();
}

procedure VM_Check_SW_f64_floor();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F64(to_f64(floor_real((old($stack)[old($sp) - 1])->value_f64)))];

implementation VM_Check_SW_f64_floor()
{
    call SW_f64_floor();
}

procedure VM_Check_SW_f64_nearest();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F64(to_f64(nearest_real((old($stack)[old($sp) - 1])->value_f64)))];

implementation VM_Check_SW_f64_nearest()
{
    call SW_f64_nearest();
}

procedure VM_Check_SW_f64_ceil();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F64(to_f64(ceil_real((old($stack)[old($sp) - 1])->value_f64)))];

implementation VM_Check_SW_f64_ceil()
{
    call SW_f64_ceil();
}

procedure VM_Check_SW_f64_trunc();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F64(to_f64(trunc_real((old($stack)[old($sp) - 1])->value_f64)))];

implementation VM_Check_SW_f64_trunc()
{
    call SW_f64_trunc();
}

procedure VM_Check_SW_f64_eq();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires ($stack[$sp - 2] is F64);
requires is_f64(($stack[$sp - 2])->value_f64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_f64 == (old($stack)[old($sp) - 1])->value_f64 then 1 else 0))];

implementation VM_Check_SW_f64_eq()
{
    call SW_f64_eq();
}

procedure VM_Check_SW_f64_ne();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires ($stack[$sp - 2] is F64);
requires is_f64(($stack[$sp - 2])->value_f64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_f64 != (old($stack)[old($sp) - 1])->value_f64 then 1 else 0))];

implementation VM_Check_SW_f64_ne()
{
    call SW_f64_ne();
}

procedure VM_Check_SW_f64_lt();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires ($stack[$sp - 2] is F64);
requires is_f64(($stack[$sp - 2])->value_f64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_f64 < (old($stack)[old($sp) - 1])->value_f64 then 1 else 0))];

implementation VM_Check_SW_f64_lt()
{
    call SW_f64_lt();
}

procedure VM_Check_SW_f64_le();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires ($stack[$sp - 2] is F64);
requires is_f64(($stack[$sp - 2])->value_f64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_f64 <= (old($stack)[old($sp) - 1])->value_f64 then 1 else 0))];

implementation VM_Check_SW_f64_le()
{
    call SW_f64_le();
}

procedure VM_Check_SW_f64_gt();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires ($stack[$sp - 2] is F64);
requires is_f64(($stack[$sp - 2])->value_f64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_f64 > (old($stack)[old($sp) - 1])->value_f64 then 1 else 0))];

implementation VM_Check_SW_f64_gt()
{
    call SW_f64_gt();
}

procedure VM_Check_SW_f64_ge();
modifies $sp, $stack, $tmp1, $tmp2;
requires $sp >= 2;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires ($stack[$sp - 2] is F64);
requires is_f64(($stack[$sp - 2])->value_f64);
ensures $sp == old($sp) - 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(if (old($stack)[old($sp) - 2])->value_f64 >= (old($stack)[old($sp) - 1])->value_f64 then 1 else 0))];

implementation VM_Check_SW_f64_ge()
{
    call SW_f64_ge();
}

procedure VM_Check_SW_f64_convert_i32_s();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F64(to_f64(real(i32_signed((old($stack)[old($sp) - 1])->value_i32))))];

implementation VM_Check_SW_f64_convert_i32_s()
{
    call SW_f64_convert_i32_s();
}

procedure VM_Check_SW_f64_convert_i32_u();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F64(to_f64(real((old($stack)[old($sp) - 1])->value_i32)))];

implementation VM_Check_SW_f64_convert_i32_u()
{
    call SW_f64_convert_i32_u();
}

procedure VM_Check_SW_i32_trunc_f64_s();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires -2147483648 <= (if ($stack[$sp - 1])->value_f64 >= 0.0 then int(($stack[$sp - 1])->value_f64) else -int(-(($stack[$sp - 1])->value_f64))) && (if ($stack[$sp - 1])->value_f64 >= 0.0 then int(($stack[$sp - 1])->value_f64) else -int(-(($stack[$sp - 1])->value_f64))) < 2147483648;
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I32(to_u32((if (old($stack)[old($sp) - 1])->value_f64 >= 0.0 then int((old($stack)[old($sp) - 1])->value_f64) else -int(-((old($stack)[old($sp) - 1])->value_f64)))))];

implementation VM_Check_SW_i32_trunc_f64_s()
{
    call SW_i32_trunc_f64_s();
}

procedure VM_Check_SW_i32_trunc_f64_u();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires 0 <= (if ($stack[$sp - 1])->value_f64 >= 0.0 then int(($stack[$sp - 1])->value_f64) else -int(-(($stack[$sp - 1])->value_f64))) && (if ($stack[$sp - 1])->value_f64 >= 0.0 then int(($stack[$sp - 1])->value_f64) else -int(-(($stack[$sp - 1])->value_f64))) < 4294967296;
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I32((if (old($stack)[old($sp) - 1])->value_f64 >= 0.0 then int((old($stack)[old($sp) - 1])->value_f64) else -int(-((old($stack)[old($sp) - 1])->value_f64))))];

implementation VM_Check_SW_i32_trunc_f64_u()
{
    call SW_i32_trunc_f64_u();
}

procedure VM_Check_SW_f64_convert_i64_s();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F64(to_f64(real(i64_signed((old($stack)[old($sp) - 1])->value_i64))))];

implementation VM_Check_SW_f64_convert_i64_s()
{
    call SW_f64_convert_i64_s();
}

procedure VM_Check_SW_f64_convert_i64_u();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F64(to_f64(real((old($stack)[old($sp) - 1])->value_i64)))];

implementation VM_Check_SW_f64_convert_i64_u()
{
    call SW_f64_convert_i64_u();
}

procedure VM_Check_SW_i64_trunc_f64_s();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires -9223372036854775808 <= (if ($stack[$sp - 1])->value_f64 >= 0.0 then int(($stack[$sp - 1])->value_f64) else -int(-(($stack[$sp - 1])->value_f64))) && (if ($stack[$sp - 1])->value_f64 >= 0.0 then int(($stack[$sp - 1])->value_f64) else -int(-(($stack[$sp - 1])->value_f64))) < 9223372036854775808;
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I64(to_u64((if (old($stack)[old($sp) - 1])->value_f64 >= 0.0 then int((old($stack)[old($sp) - 1])->value_f64) else -int(-((old($stack)[old($sp) - 1])->value_f64)))))];

implementation VM_Check_SW_i64_trunc_f64_s()
{
    call SW_i64_trunc_f64_s();
}

procedure VM_Check_SW_i64_trunc_f64_u();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
requires 0 <= (if ($stack[$sp - 1])->value_f64 >= 0.0 then int(($stack[$sp - 1])->value_f64) else -int(-(($stack[$sp - 1])->value_f64))) && (if ($stack[$sp - 1])->value_f64 >= 0.0 then int(($stack[$sp - 1])->value_f64) else -int(-(($stack[$sp - 1])->value_f64))) < 18446744073709551616;
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I64((if (old($stack)[old($sp) - 1])->value_f64 >= 0.0 then int((old($stack)[old($sp) - 1])->value_f64) else -int(-((old($stack)[old($sp) - 1])->value_f64))))];

implementation VM_Check_SW_i64_trunc_f64_u()
{
    call SW_i64_trunc_f64_u();
}

procedure VM_Check_SW_f64_reinterpret_i64();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F64(f64_bits_to_real((old($stack)[old($sp) - 1])->value_i64))];

implementation VM_Check_SW_f64_reinterpret_i64()
{
    call SW_f64_reinterpret_i64();
}

procedure VM_Check_SW_i64_reinterpret_f64();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I64(f64_real_to_bits((old($stack)[old($sp) - 1])->value_f64))];

implementation VM_Check_SW_i64_reinterpret_f64()
{
    call SW_i64_reinterpret_f64();
}

procedure VM_Check_SW_f64_promote_f32();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F64((old($stack)[old($sp) - 1])->value_f32)];

implementation VM_Check_SW_f64_promote_f32()
{
    call SW_f64_promote_f32();
}

procedure VM_Check_SW_f32_demote_f64();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := F32(to_f32((old($stack)[old($sp) - 1])->value_f64))];

implementation VM_Check_SW_f32_demote_f64()
{
    call SW_f32_demote_f64();
}

procedure VM_Check_SW_ref_is_null();
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires (($stack[$sp - 1] is NullFuncRef) || ($stack[$sp - 1] is FuncRef) || ($stack[$sp - 1] is NullExternRef) || ($stack[$sp - 1] is ExternRef));
ensures $sp == old($sp) - 0;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I32(to_u32(if (old($stack)[old($sp) - 1] is NullFuncRef) || (old($stack)[old($sp) - 1] is NullExternRef) then 1 else 0))];

implementation VM_Check_SW_ref_is_null()
{
    call SW_ref_is_null();
}

procedure VM_Check_SW_i32_load8_s(offset: int) returns (idx: int, load_i: int);
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp);
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 1])->value_i32 + offset;
ensures load_i == SW_read_s8($mem, idx);
ensures $stack == old($stack)[old($sp) - 1 := I32(to_u32(load_i))];

implementation VM_Check_SW_i32_load8_s(offset: int) returns (idx: int, load_i: int)
{
    call idx, load_i := SW_i32_load8_s(offset);
}

procedure VM_Check_SW_i32_load16_s(offset: int) returns (idx: int, load_i: int);
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp);
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 1])->value_i32 + offset;
ensures load_i == SW_read_s16($mem, idx);
ensures $stack == old($stack)[old($sp) - 1 := I32(to_u32(load_i))];

implementation VM_Check_SW_i32_load16_s(offset: int) returns (idx: int, load_i: int)
{
    call idx, load_i := SW_i32_load16_s(offset);
}

procedure VM_Check_SW_i32_load16_u(offset: int) returns (idx: int, load_i: int);
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp);
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 1])->value_i32 + offset;
ensures load_i == SW_read_u16($mem, idx);
ensures $stack == old($stack)[old($sp) - 1 := I32(load_i)];

implementation VM_Check_SW_i32_load16_u(offset: int) returns (idx: int, load_i: int)
{
    call idx, load_i := SW_i32_load16_u(offset);
}

procedure VM_Check_SW_i32_store16(offset: int) returns (idx: int, store_i: int);
modifies $sp, $tmp1, $tmp2, $mem;
requires $sp >= 2;
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp) - 2;
ensures $tmp1 == old($stack)[old($sp) - 2];
ensures $tmp2 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 2])->value_i32 + offset;
ensures store_i == (old($stack)[old($sp) - 1])->value_i32;
ensures $mem == SW_write_u16(old($mem), idx, store_i);

implementation VM_Check_SW_i32_store16(offset: int) returns (idx: int, store_i: int)
{
    call idx, store_i := SW_i32_store16(offset);
}

procedure VM_Check_SW_i64_load8_s(offset: int) returns (idx: int, load_i: int);
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp);
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 1])->value_i32 + offset;
ensures load_i == SW_read_s8($mem, idx);
ensures $stack == old($stack)[old($sp) - 1 := I64(to_u64(load_i))];

implementation VM_Check_SW_i64_load8_s(offset: int) returns (idx: int, load_i: int)
{
    call idx, load_i := SW_i64_load8_s(offset);
}

procedure VM_Check_SW_i64_load8_u(offset: int) returns (idx: int, load_i: int);
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp);
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 1])->value_i32 + offset;
ensures load_i == SW_read_u8($mem, idx);
ensures $stack == old($stack)[old($sp) - 1 := I64(load_i)];

implementation VM_Check_SW_i64_load8_u(offset: int) returns (idx: int, load_i: int)
{
    call idx, load_i := SW_i64_load8_u(offset);
}

procedure VM_Check_SW_i64_load16_s(offset: int) returns (idx: int, load_i: int);
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp);
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 1])->value_i32 + offset;
ensures load_i == SW_read_s16($mem, idx);
ensures $stack == old($stack)[old($sp) - 1 := I64(to_u64(load_i))];

implementation VM_Check_SW_i64_load16_s(offset: int) returns (idx: int, load_i: int)
{
    call idx, load_i := SW_i64_load16_s(offset);
}

procedure VM_Check_SW_i64_load16_u(offset: int) returns (idx: int, load_i: int);
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp);
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 1])->value_i32 + offset;
ensures load_i == SW_read_u16($mem, idx);
ensures $stack == old($stack)[old($sp) - 1 := I64(load_i)];

implementation VM_Check_SW_i64_load16_u(offset: int) returns (idx: int, load_i: int)
{
    call idx, load_i := SW_i64_load16_u(offset);
}

procedure VM_Check_SW_i64_load32_s(offset: int) returns (idx: int, load_i: int);
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp);
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 1])->value_i32 + offset;
ensures load_i == SW_read_s32($mem, idx);
ensures $stack == old($stack)[old($sp) - 1 := I64(to_u64(load_i))];

implementation VM_Check_SW_i64_load32_s(offset: int) returns (idx: int, load_i: int)
{
    call idx, load_i := SW_i64_load32_s(offset);
}

procedure VM_Check_SW_i64_load32_u(offset: int) returns (idx: int, load_i: int);
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp);
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 1])->value_i32 + offset;
ensures load_i == SW_read_u32($mem, idx);
ensures $stack == old($stack)[old($sp) - 1 := I64(load_i)];

implementation VM_Check_SW_i64_load32_u(offset: int) returns (idx: int, load_i: int)
{
    call idx, load_i := SW_i64_load32_u(offset);
}

procedure VM_Check_SW_i64_store8(offset: int) returns (idx: int, store_i: int);
modifies $sp, $tmp1, $tmp2, $mem;
requires $sp >= 2;
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
ensures $sp == old($sp) - 2;
ensures $tmp1 == old($stack)[old($sp) - 2];
ensures $tmp2 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 2])->value_i32 + offset;
ensures store_i == (old($stack)[old($sp) - 1])->value_i64;
ensures $mem == SW_write_u8(old($mem), idx, store_i);

implementation VM_Check_SW_i64_store8(offset: int) returns (idx: int, store_i: int)
{
    call idx, store_i := SW_i64_store8(offset);
}

procedure VM_Check_SW_i64_store16(offset: int) returns (idx: int, store_i: int);
modifies $sp, $tmp1, $tmp2, $mem;
requires $sp >= 2;
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
ensures $sp == old($sp) - 2;
ensures $tmp1 == old($stack)[old($sp) - 2];
ensures $tmp2 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 2])->value_i32 + offset;
ensures store_i == (old($stack)[old($sp) - 1])->value_i64;
ensures $mem == SW_write_u16(old($mem), idx, store_i);

implementation VM_Check_SW_i64_store16(offset: int) returns (idx: int, store_i: int)
{
    call idx, store_i := SW_i64_store16(offset);
}

procedure VM_Check_SW_i64_store32(offset: int) returns (idx: int, store_i: int);
modifies $sp, $tmp1, $tmp2, $mem;
requires $sp >= 2;
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
requires ($stack[$sp - 1] is I64);
requires is_u64(($stack[$sp - 1])->value_i64);
ensures $sp == old($sp) - 2;
ensures $tmp1 == old($stack)[old($sp) - 2];
ensures $tmp2 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 2])->value_i32 + offset;
ensures store_i == (old($stack)[old($sp) - 1])->value_i64;
ensures $mem == SW_write_u32(old($mem), idx, store_i);

implementation VM_Check_SW_i64_store32(offset: int) returns (idx: int, store_i: int)
{
    call idx, store_i := SW_i64_store32(offset);
}

procedure VM_Check_SW_f32_load(offset: int) returns (idx: int, load_i: int);
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp);
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 1])->value_i32 + offset;
ensures load_i == SW_read_u32($mem, idx);
ensures $stack == old($stack)[old($sp) - 1 := F32(f32_bits_to_real(load_i))];

implementation VM_Check_SW_f32_load(offset: int) returns (idx: int, load_i: int)
{
    call idx, load_i := SW_f32_load(offset);
}

procedure VM_Check_SW_f32_store(offset: int) returns (idx: int, store_i: int);
modifies $sp, $tmp1, $tmp2, $mem;
requires $sp >= 2;
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
requires ($stack[$sp - 1] is F32);
requires is_f32(($stack[$sp - 1])->value_f32);
ensures $sp == old($sp) - 2;
ensures $tmp1 == old($stack)[old($sp) - 2];
ensures $tmp2 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 2])->value_i32 + offset;
ensures store_i == f32_real_to_bits((old($stack)[old($sp) - 1])->value_f32);
ensures $mem == SW_write_u32(old($mem), idx, store_i);

implementation VM_Check_SW_f32_store(offset: int) returns (idx: int, store_i: int)
{
    call idx, store_i := SW_f32_store(offset);
}

procedure VM_Check_SW_f64_load(offset: int) returns (idx: int, load_i: int);
modifies $sp, $tmp1, $stack;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp);
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 1])->value_i32 + offset;
ensures load_i == SW_read_u64($mem, idx);
ensures $stack == old($stack)[old($sp) - 1 := F64(f64_bits_to_real(load_i))];

implementation VM_Check_SW_f64_load(offset: int) returns (idx: int, load_i: int)
{
    call idx, load_i := SW_f64_load(offset);
}

procedure VM_Check_SW_f64_store(offset: int) returns (idx: int, store_i: int);
modifies $sp, $tmp1, $tmp2, $mem;
requires $sp >= 2;
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
requires ($stack[$sp - 1] is F64);
requires is_f64(($stack[$sp - 1])->value_f64);
ensures $sp == old($sp) - 2;
ensures $tmp1 == old($stack)[old($sp) - 2];
ensures $tmp2 == old($stack)[old($sp) - 1];
ensures idx == (old($stack)[old($sp) - 2])->value_i32 + offset;
ensures store_i == f64_real_to_bits((old($stack)[old($sp) - 1])->value_f64);
ensures $mem == SW_write_u64(old($mem), idx, store_i);

implementation VM_Check_SW_f64_store(offset: int) returns (idx: int, store_i: int)
{
    call idx, store_i := SW_f64_store(offset);
}

procedure VM_Check_popDiscard(n: int);
modifies $sp;
requires 0 <= n;
requires n <= $sp;
ensures $sp == old($sp) - n;

implementation VM_Check_popDiscard(n: int)
{
    call popDiscard(n);
}

procedure VM_Check_popArgs(n: int) returns (args: [int]WasmValue);
modifies $sp;
requires 0 <= n;
requires n <= $sp;
ensures $sp == old($sp) - n;
ensures (forall i: int :: 0 <= i && i < n ==> args[i] == old($stack)[old($sp) - n + i]);

implementation VM_Check_popArgs(n: int) returns (args: [int]WasmValue)
{
    call args := popArgs(n);
}

procedure VM_Check_SW_memory_size() returns (load_i: int);
modifies $sp, $stack;
requires $sp >= 0;
ensures $sp == old($sp) - 0 + 1;
ensures $stack == old($stack)[old($sp) - 0 := I32(to_u32(load_i))];
ensures load_i == $mem_pages;

implementation VM_Check_SW_memory_size() returns (load_i: int)
{
    call load_i := SW_memory_size();
}

procedure VM_Check_SW_memory_grow() returns (load_i: int);
modifies $sp, $stack, $tmp1, $mem_pages;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
ensures $sp == old($sp) - 1 + 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := I32(to_u32(load_i))];
ensures load_i == old($mem_pages);
ensures $mem_pages == old($mem_pages) + (old($stack)[old($sp) - 1])->value_i32;

implementation VM_Check_SW_memory_grow() returns (load_i: int)
{
    call load_i := SW_memory_grow();
}

procedure VM_Check_SW_memory_fill();
modifies $sp, $tmp1, $tmp2, $tmp3, $mem;
requires $sp >= 3;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
requires ($stack[$sp - 3] is I32);
requires is_u32(($stack[$sp - 3])->value_i32);
ensures $sp == old($sp) - 3;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $tmp3 == old($stack)[old($sp) - 3];
ensures (forall a: int :: ((old($stack)[old($sp) - 3])->value_i32 <= a && a < (old($stack)[old($sp) - 3])->value_i32 + (old($stack)[old($sp) - 1])->value_i32) ==> $mem[a] == int_to_bv8((old($stack)[old($sp) - 2])->value_i32));
ensures (forall a: int :: (a < (old($stack)[old($sp) - 3])->value_i32 || a >= (old($stack)[old($sp) - 3])->value_i32 + (old($stack)[old($sp) - 1])->value_i32) ==> $mem[a] == old($mem)[a]);

implementation VM_Check_SW_memory_fill()
{
    call SW_memory_fill();
}

procedure VM_Check_SW_memory_copy();
modifies $sp, $tmp1, $tmp2, $tmp3, $mem;
requires $sp >= 3;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
requires ($stack[$sp - 3] is I32);
requires is_u32(($stack[$sp - 3])->value_i32);
ensures $sp == old($sp) - 3;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $tmp3 == old($stack)[old($sp) - 3];
ensures $mem == SW_copy(old($mem), (old($stack)[old($sp) - 3])->value_i32, (old($stack)[old($sp) - 2])->value_i32, (old($stack)[old($sp) - 1])->value_i32);

implementation VM_Check_SW_memory_copy()
{
    call SW_memory_copy();
}

procedure VM_Check_SW_table_size() returns (idx: int);
modifies $sp, $stack;
requires $sp >= 0;
ensures $sp == old($sp) - 0 + 1;
ensures $stack == old($stack)[old($sp) - 0 := I32(to_u32(idx))];
ensures idx == $table_size;

implementation VM_Check_SW_table_size() returns (idx: int)
{
    call idx := SW_table_size();
}

procedure VM_Check_SW_table_get() returns (result: WasmValue);
modifies $sp, $stack, $tmp1;
requires $sp >= 1;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires ($stack[$sp - 1])->value_i32 < $table_size;
requires (($table[($stack[$sp - 1])->value_i32] is NullFuncRef) || ($table[($stack[$sp - 1])->value_i32] is FuncRef) || ($table[($stack[$sp - 1])->value_i32] is NullExternRef) || ($table[($stack[$sp - 1])->value_i32] is ExternRef));
ensures $sp == old($sp) - 1 + 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $stack == old($stack)[old($sp) - 1 := result];
ensures result == $table[(old($stack)[old($sp) - 1])->value_i32];

implementation VM_Check_SW_table_get() returns (result: WasmValue)
{
    call result := SW_table_get();
}

procedure VM_Check_SW_table_set();
modifies $sp, $tmp1, $tmp2, $table;
requires $sp >= 2;
requires (($stack[$sp - 1] is NullFuncRef) || ($stack[$sp - 1] is FuncRef) || ($stack[$sp - 1] is NullExternRef) || ($stack[$sp - 1] is ExternRef));
requires ($stack[$sp - 2] is I32);
requires is_u32(($stack[$sp - 2])->value_i32);
requires ($stack[$sp - 2])->value_i32 < $table_size;
ensures $sp == old($sp) - 2;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $table == old($table)[(old($stack)[old($sp) - 2])->value_i32 := old($stack)[old($sp) - 1]];

implementation VM_Check_SW_table_set()
{
    call SW_table_set();
}

procedure VM_Check_SW_table_grow() returns (oldSize: int);
modifies $sp, $stack, $tmp1, $tmp2, $table, $table_size;
requires $sp >= 2;
requires ($stack[$sp - 1] is I32);
requires is_u32(($stack[$sp - 1])->value_i32);
requires (($stack[$sp - 2] is NullFuncRef) || ($stack[$sp - 2] is FuncRef) || ($stack[$sp - 2] is NullExternRef) || ($stack[$sp - 2] is ExternRef));
requires $table_size >= 0;
ensures $sp == old($sp) - 2 + 1;
ensures $tmp1 == old($stack)[old($sp) - 1];
ensures $tmp2 == old($stack)[old($sp) - 2];
ensures $stack == old($stack)[old($sp) - 2 := I32(to_u32(oldSize))];
ensures (($table_max == -1 || old($table_size) + (old($stack)[old($sp) - 1])->value_i32 <= $table_max) ==> (oldSize == old($table_size) && $table_size == old($table_size) + (old($stack)[old($sp) - 1])->value_i32));
ensures (!($table_max == -1 || old($table_size) + (old($stack)[old($sp) - 1])->value_i32 <= $table_max) ==> (oldSize == -1 && $table_size == old($table_size) && $table == old($table)));
ensures (forall i: int :: oldSize != -1 && old($table_size) <= i && i < $table_size ==> $table[i] == old($stack)[old($sp) - 2]);
ensures (forall i: int :: oldSize != -1 && (i < old($table_size) || i >= $table_size) ==> $table[i] == old($table)[i]);

implementation VM_Check_SW_table_grow() returns (oldSize: int)
{
    call oldSize := SW_table_grow();
}

procedure VM_Check_SW_i32_const(value: int);
modifies $sp, $stack;
requires $sp >= 0;
ensures $sp == old($sp) + 1;
ensures $stack == old($stack)[old($sp) := I32(to_u32(value))];

implementation VM_Check_SW_i32_const(value: int)
{
    call SW_i32_const(value);
}

procedure VM_Check_SW_i64_const(value: int);
modifies $sp, $stack;
requires $sp >= 0;
ensures $sp == old($sp) + 1;
ensures $stack == old($stack)[old($sp) := I64(to_u64(value))];

implementation VM_Check_SW_i64_const(value: int)
{
    call SW_i64_const(value);
}

procedure VM_Check_SW_f32_const(value: real);
modifies $sp, $stack;
requires $sp >= 0;
ensures $sp == old($sp) + 1;
ensures $stack == old($stack)[old($sp) := F32(to_f32(value))];

implementation VM_Check_SW_f32_const(value: real)
{
    call SW_f32_const(value);
}

procedure VM_Check_SW_f64_const(value: real);
modifies $sp, $stack;
requires $sp >= 0;
ensures $sp == old($sp) + 1;
ensures $stack == old($stack)[old($sp) := F64(to_f64(value))];

implementation VM_Check_SW_f64_const(value: real)
{
    call SW_f64_const(value);
}

procedure VM_Check_SW_drop();
modifies $sp;
requires $sp >= 1;
ensures $sp == old($sp) - 1;

implementation VM_Check_SW_drop()
{
    call SW_drop();
}

procedure VM_Check_SW_ref_null_func();
modifies $sp, $stack;
requires $sp >= 0;
ensures $sp == old($sp) + 1;
ensures $stack == old($stack)[old($sp) := NullFuncRef()];

implementation VM_Check_SW_ref_null_func()
{
    call SW_ref_null_func();
}

procedure VM_Check_SW_ref_null_extern();
modifies $sp, $stack;
requires $sp >= 0;
ensures $sp == old($sp) + 1;
ensures $stack == old($stack)[old($sp) := NullExternRef()];

implementation VM_Check_SW_ref_null_extern()
{
    call SW_ref_null_extern();
}

procedure VM_Check_SW_ref_func(index: int);
modifies $sp, $stack;
requires $sp >= 0;
ensures $sp == old($sp) + 1;
ensures $stack == old($stack)[old($sp) := FuncRef(index)];

implementation VM_Check_SW_ref_func(index: int)
{
    call SW_ref_func(index);
}
