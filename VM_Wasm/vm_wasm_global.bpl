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

procedure {:inline 1} VM_Check_mem_read_u8(a: int) returns (result: int);
ensures result == SW_read_u8($mem, a);
implementation VM_Check_mem_read_u8(a: int) returns (result: int)
{
    call result := mem_read_u8(a);
}

procedure {:inline 1} VM_Check_mem_read_s8(a: int) returns (result: int);
ensures result == SW_read_s8($mem, a);
implementation VM_Check_mem_read_s8(a: int) returns (result: int)
{
    call result := mem_read_s8(a);
}

procedure {:inline 1} VM_Check_mem_read_u16(a: int) returns (result: int);
ensures result == SW_read_u16($mem, a);
implementation VM_Check_mem_read_u16(a: int) returns (result: int)
{
    call result := mem_read_u16(a);
}

procedure {:inline 1} VM_Check_mem_read_s16(a: int) returns (result: int);
ensures result == SW_read_s16($mem, a);
implementation VM_Check_mem_read_s16(a: int) returns (result: int)
{
    call result := mem_read_s16(a);
}

procedure {:inline 1} VM_Check_mem_read_u32(a: int) returns (result: int);
ensures result == SW_read_u32($mem, a);
implementation VM_Check_mem_read_u32(a: int) returns (result: int)
{
    call result := mem_read_u32(a);
}

procedure {:inline 1} VM_Check_mem_read_s32(a: int) returns (result: int);
ensures result == SW_read_s32($mem, a);
implementation VM_Check_mem_read_s32(a: int) returns (result: int)
{
    call result := mem_read_s32(a);
}

procedure {:inline 1} VM_Check_mem_read_u64(a: int) returns (result: int);
ensures result == SW_read_u64($mem, a);
implementation VM_Check_mem_read_u64(a: int) returns (result: int)
{
    call result := mem_read_u64(a);
}

procedure {:inline 1} VM_Check_mem_read_s64(a: int) returns (result: int);
ensures result == SW_read_s64($mem, a);
implementation VM_Check_mem_read_s64(a: int) returns (result: int)
{
    call result := mem_read_s64(a);
}

procedure {:inline 1} VM_Check_mem_write_u8(a: int, v: int);
ensures $mem == SW_write_u8(old($mem), a, v);
modifies $mem;
implementation VM_Check_mem_write_u8(a: int, v: int)
{
    call mem_write_u8(a, v);
}

procedure {:inline 1} VM_Check_mem_write_u16(a: int, v: int);
ensures $mem == SW_write_u16(old($mem), a, v);
modifies $mem;
implementation VM_Check_mem_write_u16(a: int, v: int)
{
    call mem_write_u16(a, v);
}

procedure {:inline 1} VM_Check_mem_write_u32(a: int, v: int);
ensures $mem == SW_write_u32(old($mem), a, v);
modifies $mem;
implementation VM_Check_mem_write_u32(a: int, v: int)
{
    call mem_write_u32(a, v);
}

procedure {:inline 1} VM_Check_mem_write_u64(a: int, v: int);
ensures $mem == SW_write_u64(old($mem), a, v);
modifies $mem;
implementation VM_Check_mem_write_u64(a: int, v: int)
{
    call mem_write_u64(a, v);
}

procedure {:inline 1} VM_Check_memory_size() returns (result: int);
ensures result == $mem_pages;
implementation VM_Check_memory_size() returns (result: int)
{
    call result := memory_size();
}

procedure {:inline 1} VM_Check_memory_grow(delta: int) returns (oldSize: int);
ensures oldSize == old($mem_pages);
ensures $mem_pages == old($mem_pages) + delta;
modifies $mem_pages;
implementation VM_Check_memory_grow(delta: int) returns (oldSize: int)
{
    call oldSize := memory_grow(delta);
}

procedure {:inline 1} VM_Check_memory_fill(dst: int, value: int, len: int);
modifies $mem;
requires((len) >= (0));
ensures(forall  a:int :: {$mem[a]} ((((a) >= (dst)) && ((a) < ((dst) + (len)))) ==> (($mem[a]) == (int_to_bv8(value)))));
ensures(forall  a:int :: {$mem[a]} ((((a) < (dst)) || ((a) >= ((dst) + (len)))) ==> (($mem[a]) == (old($mem[a])))));
implementation VM_Check_memory_fill(dst: int, value: int, len: int)
{
    call memory_fill(dst, value, len);
}

procedure {:inline 1} VM_Check_memory_copy(dst: int, src: int, len: int);
modifies $mem;
requires len >= 0;
ensures $mem == SW_copy(old($mem), dst, src, len);

implementation VM_Check_memory_copy(dst: int, src: int, len: int)
{
    call memory_copy(dst, src, len);
}

procedure {:inline 1} VM_Check_InitRuntime();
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

procedure {:inline 1} VM_Check_push(val: WasmValue);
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

procedure {:inline 1} VM_Check_popToTmp1();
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

procedure {:inline 1} VM_Check_popToTmp2();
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

procedure {:inline 1} VM_Check_popToTmp3();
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

procedure {:inline 1} VM_Check_pop();
modifies $sp;
requires(($sp) > (0));
ensures(($sp) == ((old($sp)) - (1)));
ensures((0) <= ($sp));
implementation VM_Check_pop()
{
    call pop();
}

procedure {:inline 1} VM_Check_table_get(idx: int) returns (result: WasmValue);
requires((idx) >= (0));
requires((idx) < ($table_size));
ensures((result) == ($table[idx]));
ensures(((result is NullFuncRef) || (result is FuncRef)) || ((result is NullExternRef) || (result is ExternRef)));
requires (($table[idx] is NullFuncRef) || ($table[idx] is FuncRef) || ($table[idx] is NullExternRef) || ($table[idx] is ExternRef));

implementation VM_Check_table_get(idx: int) returns (result: WasmValue)
{
    call result := table_get(idx);
}

procedure {:inline 1} VM_Check_table_set(idx: int, value: WasmValue);
ensures $table == old($table)[idx := value];
modifies $table;
requires(((value is NullFuncRef) || (value is FuncRef)) || ((value is NullExternRef) || (value is ExternRef)));
requires((idx) >= (0));
requires((idx) < ($table_size));
implementation VM_Check_table_set(idx: int, value: WasmValue)
{
    call table_set(idx, value);
}

procedure {:inline 1} VM_Check_table_size() returns (result: int);
ensures result == $table_size;
implementation VM_Check_table_size() returns (result: int)
{
    call result := table_size();
}

procedure {:inline 1} VM_Check_table_grow(value: WasmValue, delta: int) returns (oldSize: int);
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

procedure {:inline 1} VM_Check_popDiscard3();
modifies $sp;
requires(($sp) >= (3));
ensures(($sp) == ((old($sp)) - (3)));
ensures((0) <= ($sp));
implementation VM_Check_popDiscard3()
{
    call popDiscard3();
}

procedure {:inline 1} VM_Check_popDiscard2();
modifies $sp;
requires(($sp) >= (2));
ensures(($sp) == ((old($sp)) - (2)));
ensures((0) <= ($sp));
implementation VM_Check_popDiscard2()
{
    call popDiscard2();
}

procedure {:inline 1} VM_Check_popDiscard5();
modifies $sp;
requires(($sp) >= (5));
ensures(($sp) == ((old($sp)) - (5)));
ensures((0) <= ($sp));
implementation VM_Check_popDiscard5()
{
    call popDiscard5();
}

procedure {:inline 1} VM_Check_popDiscard6();
modifies $sp;
requires(($sp) >= (6));
ensures(($sp) == ((old($sp)) - (6)));
ensures((0) <= ($sp));
implementation VM_Check_popDiscard6()
{
    call popDiscard6();
}

procedure {:inline 1} VM_Check_popDiscard4();
modifies $sp;
requires(($sp) >= (4));
ensures(($sp) == ((old($sp)) - (4)));
ensures((0) <= ($sp));
implementation VM_Check_popDiscard4()
{
    call popDiscard4();
}

procedure {:inline 1} VM_Check_popArgs1() returns (a1: WasmValue);
modifies $sp;
requires(($sp) >= (1));
ensures(($sp) == ((old($sp)) - (1)));
ensures((0) <= ($sp));
ensures((a1) == (old($stack)[(old($sp)) - (1)]));
implementation VM_Check_popArgs1() returns (a1: WasmValue)
{
    call a1 := popArgs1();
}

procedure {:inline 1} VM_Check_SW_i32_sub();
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

procedure {:inline 1} VM_Check_SW_i64_store(offset: int) returns (idx: int, store_i: int);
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

procedure {:inline 1} VM_Check_SW_i32_add();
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

procedure {:inline 1} VM_Check_SW_i32_store(offset: int) returns (idx: int, store_i: int);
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

procedure {:inline 1} VM_Check_SW_i64_load(offset: int) returns (idx: int, load_i: int);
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

procedure {:inline 1} VM_Check_SW_i64_le_s();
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

procedure {:inline 1} VM_Check_SW_i32_and();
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

procedure {:inline 1} VM_Check_SW_i32_eqz();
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

procedure {:inline 1} VM_Check_SW_branch_test_i32();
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

procedure {:inline 1} VM_Check_SW_i32_load(offset: int) returns (idx: int, load_i: int);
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

procedure {:inline 1} VM_Check_SW_i32_lt_s();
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

procedure {:inline 1} VM_Check_SW_i32_wrap_i64();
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

procedure {:inline 1} VM_Check_SW_i64_lt_s();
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

procedure {:inline 1} VM_Check_SW_i64_shr_s();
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

procedure {:inline 1} VM_Check_SW_i64_and();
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

procedure {:inline 1} VM_Check_SW_i32_eq();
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

procedure {:inline 1} VM_Check_SW_select_operands();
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

procedure {:inline 1} VM_Check_SW_i32_lt_u();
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

procedure {:inline 1} VM_Check_SW_i32_load8_u(offset: int) returns (idx: int, load_i: int);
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

procedure {:inline 1} VM_Check_SW_i32_shl();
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

procedure {:inline 1} VM_Check_SW_i32_shr_s();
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

procedure {:inline 1} VM_Check_SW_i32_ne();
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

procedure {:inline 1} VM_Check_SW_i32_store8(offset: int) returns (idx: int, store_i: int);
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

procedure {:inline 1} VM_Check_SW_i64_ne();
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

procedure {:inline 1} VM_Check_SW_i64_extend_i32_u();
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

procedure {:inline 1} VM_Check_SW_i64_shl();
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

procedure {:inline 1} VM_Check_SW_i64_add();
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

procedure {:inline 1} VM_Check_SW_i64_le_u();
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

procedure {:inline 1} VM_Check_SW_i64_shr_u();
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

procedure {:inline 1} VM_Check_SW_i64_eq();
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

procedure {:inline 1} VM_Check_SW_i32_mul();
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

procedure {:inline 1} VM_Check_SW_i64_extend_i32_s();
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

procedure {:inline 1} VM_Check_SW_i64_gt_u();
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

procedure {:inline 1} VM_Check_SW_i64_div_u();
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

procedure {:inline 1} VM_Check_SW_i64_rem_u();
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

procedure {:inline 1} VM_Check_SW_select();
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

procedure {:inline 1} VM_Check_popDiscard1();
modifies $sp;
requires(($sp) >= (1));
ensures(($sp) == ((old($sp)) - (1)));
ensures((0) <= ($sp));
implementation VM_Check_popDiscard1()
{
    call popDiscard1();
}

procedure {:inline 1} VM_Check_SW_i32_or();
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

procedure {:inline 1} VM_Check_SW_i32_xor();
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

procedure {:inline 1} VM_Check_SW_i32_shr_u();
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

procedure {:inline 1} VM_Check_SW_i32_rotl();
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

procedure {:inline 1} VM_Check_SW_i32_rotr();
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

procedure {:inline 1} VM_Check_SW_i32_le_s();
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

procedure {:inline 1} VM_Check_SW_i32_le_u();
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

procedure {:inline 1} VM_Check_SW_i32_gt_s();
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

procedure {:inline 1} VM_Check_SW_i32_gt_u();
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

procedure {:inline 1} VM_Check_SW_i32_ge_s();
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

procedure {:inline 1} VM_Check_SW_i32_ge_u();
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

procedure {:inline 1} VM_Check_SW_i32_clz();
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

procedure {:inline 1} VM_Check_SW_i32_ctz();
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

procedure {:inline 1} VM_Check_SW_i32_popcnt();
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

procedure {:inline 1} VM_Check_SW_i32_div_s();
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

procedure {:inline 1} VM_Check_SW_i32_div_u();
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

procedure {:inline 1} VM_Check_SW_i32_rem_s();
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

procedure {:inline 1} VM_Check_SW_i32_rem_u();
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

procedure {:inline 1} VM_Check_SW_i32_extend8_s();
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

procedure {:inline 1} VM_Check_SW_i32_extend16_s();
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

procedure {:inline 1} VM_Check_SW_i64_sub();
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

procedure {:inline 1} VM_Check_SW_i64_mul();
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

procedure {:inline 1} VM_Check_SW_i64_or();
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

procedure {:inline 1} VM_Check_SW_i64_xor();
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

procedure {:inline 1} VM_Check_SW_i64_rotl();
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

procedure {:inline 1} VM_Check_SW_i64_rotr();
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

procedure {:inline 1} VM_Check_SW_i64_lt_u();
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

procedure {:inline 1} VM_Check_SW_i64_gt_s();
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

procedure {:inline 1} VM_Check_SW_i64_ge_s();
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

procedure {:inline 1} VM_Check_SW_i64_ge_u();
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

procedure {:inline 1} VM_Check_SW_i64_eqz();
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

procedure {:inline 1} VM_Check_SW_i64_clz();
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

procedure {:inline 1} VM_Check_SW_i64_ctz();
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

procedure {:inline 1} VM_Check_SW_i64_popcnt();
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

procedure {:inline 1} VM_Check_SW_i64_div_s();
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

procedure {:inline 1} VM_Check_SW_i64_rem_s();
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

procedure {:inline 1} VM_Check_SW_i64_extend8_s();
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

procedure {:inline 1} VM_Check_SW_i64_extend16_s();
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

procedure {:inline 1} VM_Check_SW_i64_extend32_s();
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

procedure {:inline 1} VM_Check_SW_f32_add();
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

procedure {:inline 1} VM_Check_SW_f32_sub();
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

procedure {:inline 1} VM_Check_SW_f32_mul();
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

procedure {:inline 1} VM_Check_SW_f32_div();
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

procedure {:inline 1} VM_Check_SW_f32_min();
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

procedure {:inline 1} VM_Check_SW_f32_max();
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

procedure {:inline 1} VM_Check_SW_f32_copysign();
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

procedure {:inline 1} VM_Check_SW_f32_abs();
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

procedure {:inline 1} VM_Check_SW_f32_neg();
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

procedure {:inline 1} VM_Check_SW_f32_sqrt();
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

procedure {:inline 1} VM_Check_SW_f32_floor();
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

procedure {:inline 1} VM_Check_SW_f32_nearest();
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

procedure {:inline 1} VM_Check_SW_f32_ceil();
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

procedure {:inline 1} VM_Check_SW_f32_trunc();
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

procedure {:inline 1} VM_Check_SW_f32_eq();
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

procedure {:inline 1} VM_Check_SW_f32_ne();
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

procedure {:inline 1} VM_Check_SW_f32_lt();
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

procedure {:inline 1} VM_Check_SW_f32_le();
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

procedure {:inline 1} VM_Check_SW_f32_gt();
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

procedure {:inline 1} VM_Check_SW_f32_ge();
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

procedure {:inline 1} VM_Check_SW_f32_convert_i32_s();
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

procedure {:inline 1} VM_Check_SW_f32_convert_i32_u();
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

procedure {:inline 1} VM_Check_SW_i32_trunc_f32_s();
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

procedure {:inline 1} VM_Check_SW_i32_trunc_f32_u();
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

procedure {:inline 1} VM_Check_SW_f32_convert_i64_s();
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

procedure {:inline 1} VM_Check_SW_f32_convert_i64_u();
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

procedure {:inline 1} VM_Check_SW_i64_trunc_f32_s();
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

procedure {:inline 1} VM_Check_SW_i64_trunc_f32_u();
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

procedure {:inline 1} VM_Check_SW_f32_reinterpret_i32();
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

procedure {:inline 1} VM_Check_SW_i32_reinterpret_f32();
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

procedure {:inline 1} VM_Check_SW_f64_add();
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

procedure {:inline 1} VM_Check_SW_f64_sub();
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

procedure {:inline 1} VM_Check_SW_f64_mul();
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

procedure {:inline 1} VM_Check_SW_f64_div();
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

procedure {:inline 1} VM_Check_SW_f64_min();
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

procedure {:inline 1} VM_Check_SW_f64_max();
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

procedure {:inline 1} VM_Check_SW_f64_copysign();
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

procedure {:inline 1} VM_Check_SW_f64_abs();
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

procedure {:inline 1} VM_Check_SW_f64_neg();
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

procedure {:inline 1} VM_Check_SW_f64_sqrt();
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

procedure {:inline 1} VM_Check_SW_f64_floor();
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

procedure {:inline 1} VM_Check_SW_f64_nearest();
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

procedure {:inline 1} VM_Check_SW_f64_ceil();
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

procedure {:inline 1} VM_Check_SW_f64_trunc();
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

procedure {:inline 1} VM_Check_SW_f64_eq();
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

procedure {:inline 1} VM_Check_SW_f64_ne();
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

procedure {:inline 1} VM_Check_SW_f64_lt();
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

procedure {:inline 1} VM_Check_SW_f64_le();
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

procedure {:inline 1} VM_Check_SW_f64_gt();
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

procedure {:inline 1} VM_Check_SW_f64_ge();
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

procedure {:inline 1} VM_Check_SW_f64_convert_i32_s();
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

procedure {:inline 1} VM_Check_SW_f64_convert_i32_u();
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

procedure {:inline 1} VM_Check_SW_i32_trunc_f64_s();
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

procedure {:inline 1} VM_Check_SW_i32_trunc_f64_u();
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

procedure {:inline 1} VM_Check_SW_f64_convert_i64_s();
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

procedure {:inline 1} VM_Check_SW_f64_convert_i64_u();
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

procedure {:inline 1} VM_Check_SW_i64_trunc_f64_s();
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

procedure {:inline 1} VM_Check_SW_i64_trunc_f64_u();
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

procedure {:inline 1} VM_Check_SW_f64_reinterpret_i64();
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

procedure {:inline 1} VM_Check_SW_i64_reinterpret_f64();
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

procedure {:inline 1} VM_Check_SW_f64_promote_f32();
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

procedure {:inline 1} VM_Check_SW_f32_demote_f64();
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

procedure {:inline 1} VM_Check_SW_ref_is_null();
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

procedure {:inline 1} VM_Check_SW_i32_load8_s(offset: int) returns (idx: int, load_i: int);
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

procedure {:inline 1} VM_Check_SW_i32_load16_s(offset: int) returns (idx: int, load_i: int);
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

procedure {:inline 1} VM_Check_SW_i32_load16_u(offset: int) returns (idx: int, load_i: int);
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

procedure {:inline 1} VM_Check_SW_i32_store16(offset: int) returns (idx: int, store_i: int);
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

procedure {:inline 1} VM_Check_SW_i64_load8_s(offset: int) returns (idx: int, load_i: int);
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

procedure {:inline 1} VM_Check_SW_i64_load8_u(offset: int) returns (idx: int, load_i: int);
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

procedure {:inline 1} VM_Check_SW_i64_load16_s(offset: int) returns (idx: int, load_i: int);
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

procedure {:inline 1} VM_Check_SW_i64_load16_u(offset: int) returns (idx: int, load_i: int);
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

procedure {:inline 1} VM_Check_SW_i64_load32_s(offset: int) returns (idx: int, load_i: int);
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

procedure {:inline 1} VM_Check_SW_i64_load32_u(offset: int) returns (idx: int, load_i: int);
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

procedure {:inline 1} VM_Check_SW_i64_store8(offset: int) returns (idx: int, store_i: int);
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

procedure {:inline 1} VM_Check_SW_i64_store16(offset: int) returns (idx: int, store_i: int);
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

procedure {:inline 1} VM_Check_SW_i64_store32(offset: int) returns (idx: int, store_i: int);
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

procedure {:inline 1} VM_Check_SW_f32_load(offset: int) returns (idx: int, load_i: int);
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

procedure {:inline 1} VM_Check_SW_f32_store(offset: int) returns (idx: int, store_i: int);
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

procedure {:inline 1} VM_Check_SW_f64_load(offset: int) returns (idx: int, load_i: int);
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

procedure {:inline 1} VM_Check_SW_f64_store(offset: int) returns (idx: int, store_i: int);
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

procedure {:inline 1} VM_Check_popDiscard(n: int);
modifies $sp;
requires 0 <= n;
requires n <= $sp;
ensures $sp == old($sp) - n;

implementation VM_Check_popDiscard(n: int)
{
    call popDiscard(n);
}

procedure {:inline 1} VM_Check_popArgs(n: int) returns (args: [int]WasmValue);
modifies $sp;
requires 0 <= n;
requires n <= $sp;
ensures $sp == old($sp) - n;
ensures (forall i: int :: 0 <= i && i < n ==> args[i] == old($stack)[old($sp) - n + i]);

implementation VM_Check_popArgs(n: int) returns (args: [int]WasmValue)
{
    call args := popArgs(n);
}

procedure {:inline 1} VM_Check_SW_memory_size() returns (load_i: int);
modifies $sp, $stack;
requires $sp >= 0;
ensures $sp == old($sp) - 0 + 1;
ensures $stack == old($stack)[old($sp) - 0 := I32(to_u32(load_i))];
ensures load_i == $mem_pages;

implementation VM_Check_SW_memory_size() returns (load_i: int)
{
    call load_i := SW_memory_size();
}

procedure {:inline 1} VM_Check_SW_memory_grow() returns (load_i: int);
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

procedure {:inline 1} VM_Check_SW_memory_fill();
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

procedure {:inline 1} VM_Check_SW_memory_copy();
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

procedure {:inline 1} VM_Check_SW_table_size() returns (idx: int);
modifies $sp, $stack;
requires $sp >= 0;
ensures $sp == old($sp) - 0 + 1;
ensures $stack == old($stack)[old($sp) - 0 := I32(to_u32(idx))];
ensures idx == $table_size;

implementation VM_Check_SW_table_size() returns (idx: int)
{
    call idx := SW_table_size();
}

procedure {:inline 1} VM_Check_SW_table_get() returns (result: WasmValue);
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

procedure {:inline 1} VM_Check_SW_table_set();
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

procedure {:inline 1} VM_Check_SW_table_grow() returns (oldSize: int);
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

procedure {:inline 1} VM_Check_SW_i32_const(value: int);
modifies $sp, $stack;
requires $sp >= 0;
ensures $sp == old($sp) + 1;
ensures $stack == old($stack)[old($sp) := I32(to_u32(value))];

implementation VM_Check_SW_i32_const(value: int)
{
    call SW_i32_const(value);
}

procedure {:inline 1} VM_Check_SW_i64_const(value: int);
modifies $sp, $stack;
requires $sp >= 0;
ensures $sp == old($sp) + 1;
ensures $stack == old($stack)[old($sp) := I64(to_u64(value))];

implementation VM_Check_SW_i64_const(value: int)
{
    call SW_i64_const(value);
}

procedure {:inline 1} VM_Check_SW_f32_const(value: real);
modifies $sp, $stack;
requires $sp >= 0;
ensures $sp == old($sp) + 1;
ensures $stack == old($stack)[old($sp) := F32(to_f32(value))];

implementation VM_Check_SW_f32_const(value: real)
{
    call SW_f32_const(value);
}

procedure {:inline 1} VM_Check_SW_f64_const(value: real);
modifies $sp, $stack;
requires $sp >= 0;
ensures $sp == old($sp) + 1;
ensures $stack == old($stack)[old($sp) := F64(to_f64(value))];

implementation VM_Check_SW_f64_const(value: real)
{
    call SW_f64_const(value);
}

procedure {:inline 1} VM_Check_SW_drop();
modifies $sp;
requires $sp >= 1;
ensures $sp == old($sp) - 1;

implementation VM_Check_SW_drop()
{
    call SW_drop();
}

procedure {:inline 1} VM_Check_SW_ref_null_func();
modifies $sp, $stack;
requires $sp >= 0;
ensures $sp == old($sp) + 1;
ensures $stack == old($stack)[old($sp) := NullFuncRef()];

implementation VM_Check_SW_ref_null_func()
{
    call SW_ref_null_func();
}

procedure {:inline 1} VM_Check_SW_ref_null_extern();
modifies $sp, $stack;
requires $sp >= 0;
ensures $sp == old($sp) + 1;
ensures $stack == old($stack)[old($sp) := NullExternRef()];

implementation VM_Check_SW_ref_null_extern()
{
    call SW_ref_null_extern();
}

procedure {:inline 1} VM_Check_SW_ref_func(index: int);
modifies $sp, $stack;
requires $sp >= 0;
ensures $sp == old($sp) + 1;
ensures $stack == old($stack)[old($sp) := FuncRef(index)];

implementation VM_Check_SW_ref_func(index: int)
{
    call SW_ref_func(index);
}

// Global proof entry: all 206 alternatives must verify.
procedure VM_Wasm_All();
    modifies $stack, $sp, $tmp1, $tmp2, $tmp3, $mem, $mem_pages, $table, $table_size, $table_max;
implementation VM_Wasm_All()
{
    var g0_a0: int;
    var g0_r0: int;
    var g1_a0: int;
    var g1_r0: int;
    var g2_a0: int;
    var g2_r0: int;
    var g3_a0: int;
    var g3_r0: int;
    var g4_a0: int;
    var g4_r0: int;
    var g5_a0: int;
    var g5_r0: int;
    var g6_a0: int;
    var g6_r0: int;
    var g7_a0: int;
    var g7_r0: int;
    var g8_a0: int;
    var g8_a1: int;
    var g9_a0: int;
    var g9_a1: int;
    var g10_a0: int;
    var g10_a1: int;
    var g11_a0: int;
    var g11_a1: int;
    var g12_r0: int;
    var g13_a0: int;
    var g13_r0: int;
    var g14_a0: int;
    var g14_a1: int;
    var g14_a2: int;
    var g15_a0: int;
    var g15_a1: int;
    var g15_a2: int;
    var g17_a0: WasmValue;
    var g22_a0: int;
    var g22_r0: WasmValue;
    var g23_a0: int;
    var g23_a1: WasmValue;
    var g24_r0: int;
    var g25_a0: WasmValue;
    var g25_a1: int;
    var g25_r0: int;
    var g31_r0: WasmValue;
    var g33_a0: int;
    var g33_r0: int;
    var g33_r1: int;
    var g35_a0: int;
    var g35_r0: int;
    var g35_r1: int;
    var g36_a0: int;
    var g36_r0: int;
    var g36_r1: int;
    var g41_a0: int;
    var g41_r0: int;
    var g41_r1: int;
    var g50_a0: int;
    var g50_r0: int;
    var g50_r1: int;
    var g54_a0: int;
    var g54_r0: int;
    var g54_r1: int;
    var g171_a0: int;
    var g171_r0: int;
    var g171_r1: int;
    var g172_a0: int;
    var g172_r0: int;
    var g172_r1: int;
    var g173_a0: int;
    var g173_r0: int;
    var g173_r1: int;
    var g174_a0: int;
    var g174_r0: int;
    var g174_r1: int;
    var g175_a0: int;
    var g175_r0: int;
    var g175_r1: int;
    var g176_a0: int;
    var g176_r0: int;
    var g176_r1: int;
    var g177_a0: int;
    var g177_r0: int;
    var g177_r1: int;
    var g178_a0: int;
    var g178_r0: int;
    var g178_r1: int;
    var g179_a0: int;
    var g179_r0: int;
    var g179_r1: int;
    var g180_a0: int;
    var g180_r0: int;
    var g180_r1: int;
    var g181_a0: int;
    var g181_r0: int;
    var g181_r1: int;
    var g182_a0: int;
    var g182_r0: int;
    var g182_r1: int;
    var g183_a0: int;
    var g183_r0: int;
    var g183_r1: int;
    var g184_a0: int;
    var g184_r0: int;
    var g184_r1: int;
    var g185_a0: int;
    var g185_r0: int;
    var g185_r1: int;
    var g186_a0: int;
    var g186_r0: int;
    var g186_r1: int;
    var g187_a0: int;
    var g187_r0: int;
    var g187_r1: int;
    var g188_a0: int;
    var g189_a0: int;
    var g189_r0: [int]WasmValue;
    var g190_r0: int;
    var g191_r0: int;
    var g194_r0: int;
    var g195_r0: WasmValue;
    var g197_r0: int;
    var g198_a0: int;
    var g199_a0: int;
    var g200_a0: real;
    var g201_a0: real;
    var g205_a0: int;
Entry:
    goto Case_0, Case_1, Case_2, Case_3, Case_4, Case_5, Case_6, Case_7, Case_8, Case_9, Case_10, Case_11, Case_12, Case_13, Case_14, Case_15, Case_16, Case_17, Case_18, Case_19, Case_20, Case_21, Case_22, Case_23, Case_24, Case_25, Case_26, Case_27, Case_28, Case_29, Case_30, Case_31, Case_32, Case_33, Case_34, Case_35, Case_36, Case_37, Case_38, Case_39, Case_40, Case_41, Case_42, Case_43, Case_44, Case_45, Case_46, Case_47, Case_48, Case_49, Case_50, Case_51, Case_52, Case_53, Case_54, Case_55, Case_56, Case_57, Case_58, Case_59, Case_60, Case_61, Case_62, Case_63, Case_64, Case_65, Case_66, Case_67, Case_68, Case_69, Case_70, Case_71, Case_72, Case_73, Case_74, Case_75, Case_76, Case_77, Case_78, Case_79, Case_80, Case_81, Case_82, Case_83, Case_84, Case_85, Case_86, Case_87, Case_88, Case_89, Case_90, Case_91, Case_92, Case_93, Case_94, Case_95, Case_96, Case_97, Case_98, Case_99, Case_100, Case_101, Case_102, Case_103, Case_104, Case_105, Case_106, Case_107, Case_108, Case_109, Case_110, Case_111, Case_112, Case_113, Case_114, Case_115, Case_116, Case_117, Case_118, Case_119, Case_120, Case_121, Case_122, Case_123, Case_124, Case_125, Case_126, Case_127, Case_128, Case_129, Case_130, Case_131, Case_132, Case_133, Case_134, Case_135, Case_136, Case_137, Case_138, Case_139, Case_140, Case_141, Case_142, Case_143, Case_144, Case_145, Case_146, Case_147, Case_148, Case_149, Case_150, Case_151, Case_152, Case_153, Case_154, Case_155, Case_156, Case_157, Case_158, Case_159, Case_160, Case_161, Case_162, Case_163, Case_164, Case_165, Case_166, Case_167, Case_168, Case_169, Case_170, Case_171, Case_172, Case_173, Case_174, Case_175, Case_176, Case_177, Case_178, Case_179, Case_180, Case_181, Case_182, Case_183, Case_184, Case_185, Case_186, Case_187, Case_188, Case_189, Case_190, Case_191, Case_192, Case_193, Case_194, Case_195, Case_196, Case_197, Case_198, Case_199, Case_200, Case_201, Case_202, Case_203, Case_204, Case_205;

Case_0:
    // VM_Check_mem_read_u8: arbitrary state restricted to its entry preconditions.
    call g0_r0 := VM_Check_mem_read_u8(g0_a0);
    return;

Case_1:
    // VM_Check_mem_read_s8: arbitrary state restricted to its entry preconditions.
    call g1_r0 := VM_Check_mem_read_s8(g1_a0);
    return;

Case_2:
    // VM_Check_mem_read_u16: arbitrary state restricted to its entry preconditions.
    call g2_r0 := VM_Check_mem_read_u16(g2_a0);
    return;

Case_3:
    // VM_Check_mem_read_s16: arbitrary state restricted to its entry preconditions.
    call g3_r0 := VM_Check_mem_read_s16(g3_a0);
    return;

Case_4:
    // VM_Check_mem_read_u32: arbitrary state restricted to its entry preconditions.
    call g4_r0 := VM_Check_mem_read_u32(g4_a0);
    return;

Case_5:
    // VM_Check_mem_read_s32: arbitrary state restricted to its entry preconditions.
    call g5_r0 := VM_Check_mem_read_s32(g5_a0);
    return;

Case_6:
    // VM_Check_mem_read_u64: arbitrary state restricted to its entry preconditions.
    call g6_r0 := VM_Check_mem_read_u64(g6_a0);
    return;

Case_7:
    // VM_Check_mem_read_s64: arbitrary state restricted to its entry preconditions.
    call g7_r0 := VM_Check_mem_read_s64(g7_a0);
    return;

Case_8:
    // VM_Check_mem_write_u8: arbitrary state restricted to its entry preconditions.
    call VM_Check_mem_write_u8(g8_a0, g8_a1);
    return;

Case_9:
    // VM_Check_mem_write_u16: arbitrary state restricted to its entry preconditions.
    call VM_Check_mem_write_u16(g9_a0, g9_a1);
    return;

Case_10:
    // VM_Check_mem_write_u32: arbitrary state restricted to its entry preconditions.
    call VM_Check_mem_write_u32(g10_a0, g10_a1);
    return;

Case_11:
    // VM_Check_mem_write_u64: arbitrary state restricted to its entry preconditions.
    call VM_Check_mem_write_u64(g11_a0, g11_a1);
    return;

Case_12:
    // VM_Check_memory_size: arbitrary state restricted to its entry preconditions.
    call g12_r0 := VM_Check_memory_size();
    return;

Case_13:
    // VM_Check_memory_grow: arbitrary state restricted to its entry preconditions.
    call g13_r0 := VM_Check_memory_grow(g13_a0);
    return;

Case_14:
    // VM_Check_memory_fill: arbitrary state restricted to its entry preconditions.
    assume ((g14_a2) >= (0));
    call VM_Check_memory_fill(g14_a0, g14_a1, g14_a2);
    return;

Case_15:
    // VM_Check_memory_copy: arbitrary state restricted to its entry preconditions.
    assume g15_a2 >= 0;
    call VM_Check_memory_copy(g15_a0, g15_a1, g15_a2);
    return;

Case_16:
    // VM_Check_InitRuntime: arbitrary state restricted to its entry preconditions.
    call VM_Check_InitRuntime();
    return;

Case_17:
    // VM_Check_push: arbitrary state restricted to its entry preconditions.
    assume ((0) <= ($sp));
    call VM_Check_push(g17_a0);
    return;

Case_18:
    // VM_Check_popToTmp1: arbitrary state restricted to its entry preconditions.
    assume (($sp) > (0));
    call VM_Check_popToTmp1();
    return;

Case_19:
    // VM_Check_popToTmp2: arbitrary state restricted to its entry preconditions.
    assume (($sp) > (0));
    call VM_Check_popToTmp2();
    return;

Case_20:
    // VM_Check_popToTmp3: arbitrary state restricted to its entry preconditions.
    assume (($sp) > (0));
    call VM_Check_popToTmp3();
    return;

Case_21:
    // VM_Check_pop: arbitrary state restricted to its entry preconditions.
    assume (($sp) > (0));
    call VM_Check_pop();
    return;

Case_22:
    // VM_Check_table_get: arbitrary state restricted to its entry preconditions.
    assume ((g22_a0) >= (0));
    assume ((g22_a0) < ($table_size));
    assume (($table[g22_a0] is NullFuncRef) || ($table[g22_a0] is FuncRef) || ($table[g22_a0] is NullExternRef) || ($table[g22_a0] is ExternRef));
    call g22_r0 := VM_Check_table_get(g22_a0);
    return;

Case_23:
    // VM_Check_table_set: arbitrary state restricted to its entry preconditions.
    assume (((g23_a1 is NullFuncRef) || (g23_a1 is FuncRef)) || ((g23_a1 is NullExternRef) || (g23_a1 is ExternRef)));
    assume ((g23_a0) >= (0));
    assume ((g23_a0) < ($table_size));
    call VM_Check_table_set(g23_a0, g23_a1);
    return;

Case_24:
    // VM_Check_table_size: arbitrary state restricted to its entry preconditions.
    call g24_r0 := VM_Check_table_size();
    return;

Case_25:
    // VM_Check_table_grow: arbitrary state restricted to its entry preconditions.
    assume (((g25_a0 is NullFuncRef) || (g25_a0 is FuncRef)) || ((g25_a0 is NullExternRef) || (g25_a0 is ExternRef)));
    assume ((g25_a1) >= (0));
    assume $table_size >= 0;
    call g25_r0 := VM_Check_table_grow(g25_a0, g25_a1);
    return;

Case_26:
    // VM_Check_popDiscard3: arbitrary state restricted to its entry preconditions.
    assume (($sp) >= (3));
    call VM_Check_popDiscard3();
    return;

Case_27:
    // VM_Check_popDiscard2: arbitrary state restricted to its entry preconditions.
    assume (($sp) >= (2));
    call VM_Check_popDiscard2();
    return;

Case_28:
    // VM_Check_popDiscard5: arbitrary state restricted to its entry preconditions.
    assume (($sp) >= (5));
    call VM_Check_popDiscard5();
    return;

Case_29:
    // VM_Check_popDiscard6: arbitrary state restricted to its entry preconditions.
    assume (($sp) >= (6));
    call VM_Check_popDiscard6();
    return;

Case_30:
    // VM_Check_popDiscard4: arbitrary state restricted to its entry preconditions.
    assume (($sp) >= (4));
    call VM_Check_popDiscard4();
    return;

Case_31:
    // VM_Check_popArgs1: arbitrary state restricted to its entry preconditions.
    assume (($sp) >= (1));
    call g31_r0 := VM_Check_popArgs1();
    return;

Case_32:
    // VM_Check_SW_i32_sub: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume (($stack[$sp - 1]) is I32);
    assume (($stack[$sp - 2]) is I32);
    assume (is_u32(($stack[$sp - 2])->value_i32));
    assume (is_u32(($stack[$sp - 1])->value_i32));
    call VM_Check_SW_i32_sub();
    return;

Case_33:
    // VM_Check_SW_i64_store: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume (($stack[$sp - 2]) is I32);
    assume (is_u32(($stack[$sp - 2])->value_i32));
    assume (($stack[$sp - 1]) is I64);
    assume (is_u64(($stack[$sp - 1])->value_i64));
    call g33_r0, g33_r1 := VM_Check_SW_i64_store(g33_a0);
    return;

Case_34:
    // VM_Check_SW_i32_add: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume (($stack[$sp - 1]) is I32);
    assume (($stack[$sp - 2]) is I32);
    assume (is_u32(($stack[$sp - 2])->value_i32));
    assume (is_u32(($stack[$sp - 1])->value_i32));
    call VM_Check_SW_i32_add();
    return;

Case_35:
    // VM_Check_SW_i32_store: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume (($stack[$sp - 2]) is I32);
    assume (is_u32(($stack[$sp - 2])->value_i32));
    assume (($stack[$sp - 1]) is I32);
    assume (is_u32(($stack[$sp - 1])->value_i32));
    call g35_r0, g35_r1 := VM_Check_SW_i32_store(g35_a0);
    return;

Case_36:
    // VM_Check_SW_i64_load: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume (($stack[$sp - 1]) is I32);
    assume (is_u32(($stack[$sp - 1])->value_i32));
    call g36_r0, g36_r1 := VM_Check_SW_i64_load(g36_a0);
    return;

Case_37:
    // VM_Check_SW_i64_le_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume (($stack[$sp - 1]) is I64);
    assume (($stack[$sp - 2]) is I64);
    assume (is_u64(($stack[$sp - 2])->value_i64));
    assume (is_u64(($stack[$sp - 1])->value_i64));
    call VM_Check_SW_i64_le_s();
    return;

Case_38:
    // VM_Check_SW_i32_and: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume (($stack[$sp - 2]) is I32);
    assume (($stack[$sp - 1]) is I32);
    assume (is_u32(($stack[$sp - 2])->value_i32));
    assume (is_u32(($stack[$sp - 1])->value_i32));
    call VM_Check_SW_i32_and();
    return;

Case_39:
    // VM_Check_SW_i32_eqz: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume (($stack[$sp - 1]) is I32);
    call VM_Check_SW_i32_eqz();
    return;

Case_40:
    // VM_Check_SW_branch_test_i32: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume (($stack[$sp - 1]) is I32);
    assume (is_u32(($stack[$sp - 1])->value_i32));
    call VM_Check_SW_branch_test_i32();
    return;

Case_41:
    // VM_Check_SW_i32_load: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume (($stack[$sp - 1]) is I32);
    assume (is_u32(($stack[$sp - 1])->value_i32));
    call g41_r0, g41_r1 := VM_Check_SW_i32_load(g41_a0);
    return;

Case_42:
    // VM_Check_SW_i32_lt_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume (($stack[$sp - 1]) is I32);
    assume (($stack[$sp - 2]) is I32);
    assume (is_u32(($stack[$sp - 2])->value_i32));
    assume (is_u32(($stack[$sp - 1])->value_i32));
    call VM_Check_SW_i32_lt_s();
    return;

Case_43:
    // VM_Check_SW_i32_wrap_i64: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume (($stack[$sp - 1]) is I64);
    assume (is_u64(($stack[$sp - 1])->value_i64));
    call VM_Check_SW_i32_wrap_i64();
    return;

Case_44:
    // VM_Check_SW_i64_lt_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume (($stack[$sp - 1]) is I64);
    assume (($stack[$sp - 2]) is I64);
    assume (is_u64(($stack[$sp - 2])->value_i64));
    assume (is_u64(($stack[$sp - 1])->value_i64));
    call VM_Check_SW_i64_lt_s();
    return;

Case_45:
    // VM_Check_SW_i64_shr_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume (($stack[$sp - 2]) is I64);
    assume (($stack[$sp - 1]) is I64);
    assume (is_u64(($stack[$sp - 2])->value_i64));
    assume (is_u64(($stack[$sp - 1])->value_i64));
    call VM_Check_SW_i64_shr_s();
    return;

Case_46:
    // VM_Check_SW_i64_and: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume (($stack[$sp - 2]) is I64);
    assume (($stack[$sp - 1]) is I64);
    assume (is_u64(($stack[$sp - 2])->value_i64));
    assume (is_u64(($stack[$sp - 1])->value_i64));
    call VM_Check_SW_i64_and();
    return;

Case_47:
    // VM_Check_SW_i32_eq: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume (($stack[$sp - 1]) is I32);
    assume (($stack[$sp - 2]) is I32);
    assume (is_u32(($stack[$sp - 2])->value_i32));
    assume (is_u32(($stack[$sp - 1])->value_i32));
    call VM_Check_SW_i32_eq();
    return;

Case_48:
    // VM_Check_SW_select_operands: arbitrary state restricted to its entry preconditions.
    assume $sp >= 3;
    assume (($stack[$sp - 1]) is I32);
    assume (is_u32(($stack[$sp - 1])->value_i32));
    call VM_Check_SW_select_operands();
    return;

Case_49:
    // VM_Check_SW_i32_lt_u: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume (($stack[$sp - 1]) is I32);
    assume (($stack[$sp - 2]) is I32);
    assume (is_u32(($stack[$sp - 2])->value_i32));
    assume (is_u32(($stack[$sp - 1])->value_i32));
    call VM_Check_SW_i32_lt_u();
    return;

Case_50:
    // VM_Check_SW_i32_load8_u: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume (($stack[$sp - 1]) is I32);
    assume (is_u32(($stack[$sp - 1])->value_i32));
    call g50_r0, g50_r1 := VM_Check_SW_i32_load8_u(g50_a0);
    return;

Case_51:
    // VM_Check_SW_i32_shl: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume (($stack[$sp - 2]) is I32);
    assume (($stack[$sp - 1]) is I32);
    assume (is_u32(($stack[$sp - 2])->value_i32));
    assume (is_u32(($stack[$sp - 1])->value_i32));
    call VM_Check_SW_i32_shl();
    return;

Case_52:
    // VM_Check_SW_i32_shr_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume (($stack[$sp - 2]) is I32);
    assume (($stack[$sp - 1]) is I32);
    assume (is_u32(($stack[$sp - 2])->value_i32));
    assume (is_u32(($stack[$sp - 1])->value_i32));
    call VM_Check_SW_i32_shr_s();
    return;

Case_53:
    // VM_Check_SW_i32_ne: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume (($stack[$sp - 1]) is I32);
    assume (($stack[$sp - 2]) is I32);
    assume (is_u32(($stack[$sp - 2])->value_i32));
    assume (is_u32(($stack[$sp - 1])->value_i32));
    call VM_Check_SW_i32_ne();
    return;

Case_54:
    // VM_Check_SW_i32_store8: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume (($stack[$sp - 2]) is I32);
    assume (is_u32(($stack[$sp - 2])->value_i32));
    assume (($stack[$sp - 1]) is I32);
    assume (is_u32(($stack[$sp - 1])->value_i32));
    call g54_r0, g54_r1 := VM_Check_SW_i32_store8(g54_a0);
    return;

Case_55:
    // VM_Check_SW_i64_ne: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume (($stack[$sp - 1]) is I64);
    assume (($stack[$sp - 2]) is I64);
    assume (is_u64(($stack[$sp - 2])->value_i64));
    assume (is_u64(($stack[$sp - 1])->value_i64));
    call VM_Check_SW_i64_ne();
    return;

Case_56:
    // VM_Check_SW_i64_extend_i32_u: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume (($stack[$sp - 1]) is I32);
    assume (is_u32(($stack[$sp - 1])->value_i32));
    call VM_Check_SW_i64_extend_i32_u();
    return;

Case_57:
    // VM_Check_SW_i64_shl: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume (($stack[$sp - 2]) is I64);
    assume (($stack[$sp - 1]) is I64);
    assume (is_u64(($stack[$sp - 2])->value_i64));
    assume (is_u64(($stack[$sp - 1])->value_i64));
    call VM_Check_SW_i64_shl();
    return;

Case_58:
    // VM_Check_SW_i64_add: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume (($stack[$sp - 1]) is I64);
    assume (($stack[$sp - 2]) is I64);
    assume (is_u64(($stack[$sp - 2])->value_i64));
    assume (is_u64(($stack[$sp - 1])->value_i64));
    call VM_Check_SW_i64_add();
    return;

Case_59:
    // VM_Check_SW_i64_le_u: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume (($stack[$sp - 1]) is I64);
    assume (($stack[$sp - 2]) is I64);
    assume (is_u64(($stack[$sp - 2])->value_i64));
    assume (is_u64(($stack[$sp - 1])->value_i64));
    call VM_Check_SW_i64_le_u();
    return;

Case_60:
    // VM_Check_SW_i64_shr_u: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume (($stack[$sp - 2]) is I64);
    assume (($stack[$sp - 1]) is I64);
    assume (is_u64(($stack[$sp - 2])->value_i64));
    assume (is_u64(($stack[$sp - 1])->value_i64));
    call VM_Check_SW_i64_shr_u();
    return;

Case_61:
    // VM_Check_SW_i64_eq: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume (($stack[$sp - 1]) is I64);
    assume (($stack[$sp - 2]) is I64);
    assume (is_u64(($stack[$sp - 2])->value_i64));
    assume (is_u64(($stack[$sp - 1])->value_i64));
    call VM_Check_SW_i64_eq();
    return;

Case_62:
    // VM_Check_SW_i32_mul: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume (($stack[$sp - 1]) is I32);
    assume (($stack[$sp - 2]) is I32);
    assume (is_u32(($stack[$sp - 2])->value_i32));
    assume (is_u32(($stack[$sp - 1])->value_i32));
    call VM_Check_SW_i32_mul();
    return;

Case_63:
    // VM_Check_SW_i64_extend_i32_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume (($stack[$sp - 1]) is I32);
    assume (is_u32(($stack[$sp - 1])->value_i32));
    call VM_Check_SW_i64_extend_i32_s();
    return;

Case_64:
    // VM_Check_SW_i64_gt_u: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume (($stack[$sp - 1]) is I64);
    assume (($stack[$sp - 2]) is I64);
    assume (is_u64(($stack[$sp - 2])->value_i64));
    assume (is_u64(($stack[$sp - 1])->value_i64));
    call VM_Check_SW_i64_gt_u();
    return;

Case_65:
    // VM_Check_SW_i64_div_u: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume (($stack[$sp - 1]) is I64);
    assume (($stack[$sp - 2]) is I64);
    assume (is_u64(($stack[$sp - 2])->value_i64));
    assume (is_u64(($stack[$sp - 1])->value_i64));
    assume ((($stack[$sp - 1])->value_i64) != (0));
    call VM_Check_SW_i64_div_u();
    return;

Case_66:
    // VM_Check_SW_i64_rem_u: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume (($stack[$sp - 1]) is I64);
    assume (($stack[$sp - 2]) is I64);
    assume (is_u64(($stack[$sp - 2])->value_i64));
    assume (is_u64(($stack[$sp - 1])->value_i64));
    assume ((($stack[$sp - 1])->value_i64) != (0));
    call VM_Check_SW_i64_rem_u();
    return;

Case_67:
    // VM_Check_SW_select: arbitrary state restricted to its entry preconditions.
    assume $sp >= 3;
    assume $stack[$sp - 1] is I32;
    assume is_u32($stack[$sp - 1]->value_i32);
    call VM_Check_SW_select();
    return;

Case_68:
    // VM_Check_popDiscard1: arbitrary state restricted to its entry preconditions.
    assume (($sp) >= (1));
    call VM_Check_popDiscard1();
    return;

Case_69:
    // VM_Check_SW_i32_or: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    assume ($stack[$sp - 2] is I32);
    assume is_u32(($stack[$sp - 2])->value_i32);
    call VM_Check_SW_i32_or();
    return;

Case_70:
    // VM_Check_SW_i32_xor: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    assume ($stack[$sp - 2] is I32);
    assume is_u32(($stack[$sp - 2])->value_i32);
    call VM_Check_SW_i32_xor();
    return;

Case_71:
    // VM_Check_SW_i32_shr_u: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    assume ($stack[$sp - 2] is I32);
    assume is_u32(($stack[$sp - 2])->value_i32);
    call VM_Check_SW_i32_shr_u();
    return;

Case_72:
    // VM_Check_SW_i32_rotl: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    assume ($stack[$sp - 2] is I32);
    assume is_u32(($stack[$sp - 2])->value_i32);
    call VM_Check_SW_i32_rotl();
    return;

Case_73:
    // VM_Check_SW_i32_rotr: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    assume ($stack[$sp - 2] is I32);
    assume is_u32(($stack[$sp - 2])->value_i32);
    call VM_Check_SW_i32_rotr();
    return;

Case_74:
    // VM_Check_SW_i32_le_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    assume ($stack[$sp - 2] is I32);
    assume is_u32(($stack[$sp - 2])->value_i32);
    call VM_Check_SW_i32_le_s();
    return;

Case_75:
    // VM_Check_SW_i32_le_u: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    assume ($stack[$sp - 2] is I32);
    assume is_u32(($stack[$sp - 2])->value_i32);
    call VM_Check_SW_i32_le_u();
    return;

Case_76:
    // VM_Check_SW_i32_gt_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    assume ($stack[$sp - 2] is I32);
    assume is_u32(($stack[$sp - 2])->value_i32);
    call VM_Check_SW_i32_gt_s();
    return;

Case_77:
    // VM_Check_SW_i32_gt_u: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    assume ($stack[$sp - 2] is I32);
    assume is_u32(($stack[$sp - 2])->value_i32);
    call VM_Check_SW_i32_gt_u();
    return;

Case_78:
    // VM_Check_SW_i32_ge_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    assume ($stack[$sp - 2] is I32);
    assume is_u32(($stack[$sp - 2])->value_i32);
    call VM_Check_SW_i32_ge_s();
    return;

Case_79:
    // VM_Check_SW_i32_ge_u: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    assume ($stack[$sp - 2] is I32);
    assume is_u32(($stack[$sp - 2])->value_i32);
    call VM_Check_SW_i32_ge_u();
    return;

Case_80:
    // VM_Check_SW_i32_clz: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    call VM_Check_SW_i32_clz();
    return;

Case_81:
    // VM_Check_SW_i32_ctz: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    call VM_Check_SW_i32_ctz();
    return;

Case_82:
    // VM_Check_SW_i32_popcnt: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    call VM_Check_SW_i32_popcnt();
    return;

Case_83:
    // VM_Check_SW_i32_div_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    assume ($stack[$sp - 2] is I32);
    assume is_u32(($stack[$sp - 2])->value_i32);
    assume ($stack[$sp - 1])->value_i32 != 0;
    assume i32_signed(($stack[$sp - 1])->value_i32) != 0;
    assume !(i32_signed(($stack[$sp - 2])->value_i32) == -2147483648 && i32_signed(($stack[$sp - 1])->value_i32) == -1);
    call VM_Check_SW_i32_div_s();
    return;

Case_84:
    // VM_Check_SW_i32_div_u: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    assume ($stack[$sp - 2] is I32);
    assume is_u32(($stack[$sp - 2])->value_i32);
    assume ($stack[$sp - 1])->value_i32 != 0;
    call VM_Check_SW_i32_div_u();
    return;

Case_85:
    // VM_Check_SW_i32_rem_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    assume ($stack[$sp - 2] is I32);
    assume is_u32(($stack[$sp - 2])->value_i32);
    assume ($stack[$sp - 1])->value_i32 != 0;
    assume i32_signed(($stack[$sp - 1])->value_i32) != 0;
    call VM_Check_SW_i32_rem_s();
    return;

Case_86:
    // VM_Check_SW_i32_rem_u: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    assume ($stack[$sp - 2] is I32);
    assume is_u32(($stack[$sp - 2])->value_i32);
    assume ($stack[$sp - 1])->value_i32 != 0;
    call VM_Check_SW_i32_rem_u();
    return;

Case_87:
    // VM_Check_SW_i32_extend8_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    call VM_Check_SW_i32_extend8_s();
    return;

Case_88:
    // VM_Check_SW_i32_extend16_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    call VM_Check_SW_i32_extend16_s();
    return;

Case_89:
    // VM_Check_SW_i64_sub: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is I64);
    assume is_u64(($stack[$sp - 1])->value_i64);
    assume ($stack[$sp - 2] is I64);
    assume is_u64(($stack[$sp - 2])->value_i64);
    call VM_Check_SW_i64_sub();
    return;

Case_90:
    // VM_Check_SW_i64_mul: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is I64);
    assume is_u64(($stack[$sp - 1])->value_i64);
    assume ($stack[$sp - 2] is I64);
    assume is_u64(($stack[$sp - 2])->value_i64);
    call VM_Check_SW_i64_mul();
    return;

Case_91:
    // VM_Check_SW_i64_or: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is I64);
    assume is_u64(($stack[$sp - 1])->value_i64);
    assume ($stack[$sp - 2] is I64);
    assume is_u64(($stack[$sp - 2])->value_i64);
    call VM_Check_SW_i64_or();
    return;

Case_92:
    // VM_Check_SW_i64_xor: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is I64);
    assume is_u64(($stack[$sp - 1])->value_i64);
    assume ($stack[$sp - 2] is I64);
    assume is_u64(($stack[$sp - 2])->value_i64);
    call VM_Check_SW_i64_xor();
    return;

Case_93:
    // VM_Check_SW_i64_rotl: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is I64);
    assume is_u64(($stack[$sp - 1])->value_i64);
    assume ($stack[$sp - 2] is I64);
    assume is_u64(($stack[$sp - 2])->value_i64);
    call VM_Check_SW_i64_rotl();
    return;

Case_94:
    // VM_Check_SW_i64_rotr: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is I64);
    assume is_u64(($stack[$sp - 1])->value_i64);
    assume ($stack[$sp - 2] is I64);
    assume is_u64(($stack[$sp - 2])->value_i64);
    call VM_Check_SW_i64_rotr();
    return;

Case_95:
    // VM_Check_SW_i64_lt_u: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is I64);
    assume is_u64(($stack[$sp - 1])->value_i64);
    assume ($stack[$sp - 2] is I64);
    assume is_u64(($stack[$sp - 2])->value_i64);
    call VM_Check_SW_i64_lt_u();
    return;

Case_96:
    // VM_Check_SW_i64_gt_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is I64);
    assume is_u64(($stack[$sp - 1])->value_i64);
    assume ($stack[$sp - 2] is I64);
    assume is_u64(($stack[$sp - 2])->value_i64);
    call VM_Check_SW_i64_gt_s();
    return;

Case_97:
    // VM_Check_SW_i64_ge_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is I64);
    assume is_u64(($stack[$sp - 1])->value_i64);
    assume ($stack[$sp - 2] is I64);
    assume is_u64(($stack[$sp - 2])->value_i64);
    call VM_Check_SW_i64_ge_s();
    return;

Case_98:
    // VM_Check_SW_i64_ge_u: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is I64);
    assume is_u64(($stack[$sp - 1])->value_i64);
    assume ($stack[$sp - 2] is I64);
    assume is_u64(($stack[$sp - 2])->value_i64);
    call VM_Check_SW_i64_ge_u();
    return;

Case_99:
    // VM_Check_SW_i64_eqz: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I64);
    assume is_u64(($stack[$sp - 1])->value_i64);
    call VM_Check_SW_i64_eqz();
    return;

Case_100:
    // VM_Check_SW_i64_clz: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I64);
    assume is_u64(($stack[$sp - 1])->value_i64);
    call VM_Check_SW_i64_clz();
    return;

Case_101:
    // VM_Check_SW_i64_ctz: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I64);
    assume is_u64(($stack[$sp - 1])->value_i64);
    call VM_Check_SW_i64_ctz();
    return;

Case_102:
    // VM_Check_SW_i64_popcnt: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I64);
    assume is_u64(($stack[$sp - 1])->value_i64);
    call VM_Check_SW_i64_popcnt();
    return;

Case_103:
    // VM_Check_SW_i64_div_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is I64);
    assume is_u64(($stack[$sp - 1])->value_i64);
    assume ($stack[$sp - 2] is I64);
    assume is_u64(($stack[$sp - 2])->value_i64);
    assume ($stack[$sp - 1])->value_i64 != 0;
    assume i64_signed(($stack[$sp - 1])->value_i64) != 0;
    assume !(i64_signed(($stack[$sp - 2])->value_i64) == -9223372036854775808 && i64_signed(($stack[$sp - 1])->value_i64) == -1);
    call VM_Check_SW_i64_div_s();
    return;

Case_104:
    // VM_Check_SW_i64_rem_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is I64);
    assume is_u64(($stack[$sp - 1])->value_i64);
    assume ($stack[$sp - 2] is I64);
    assume is_u64(($stack[$sp - 2])->value_i64);
    assume ($stack[$sp - 1])->value_i64 != 0;
    assume i64_signed(($stack[$sp - 1])->value_i64) != 0;
    call VM_Check_SW_i64_rem_s();
    return;

Case_105:
    // VM_Check_SW_i64_extend8_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I64);
    assume is_u64(($stack[$sp - 1])->value_i64);
    call VM_Check_SW_i64_extend8_s();
    return;

Case_106:
    // VM_Check_SW_i64_extend16_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I64);
    assume is_u64(($stack[$sp - 1])->value_i64);
    call VM_Check_SW_i64_extend16_s();
    return;

Case_107:
    // VM_Check_SW_i64_extend32_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I64);
    assume is_u64(($stack[$sp - 1])->value_i64);
    call VM_Check_SW_i64_extend32_s();
    return;

Case_108:
    // VM_Check_SW_f32_add: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is F32);
    assume is_f32(($stack[$sp - 1])->value_f32);
    assume ($stack[$sp - 2] is F32);
    assume is_f32(($stack[$sp - 2])->value_f32);
    call VM_Check_SW_f32_add();
    return;

Case_109:
    // VM_Check_SW_f32_sub: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is F32);
    assume is_f32(($stack[$sp - 1])->value_f32);
    assume ($stack[$sp - 2] is F32);
    assume is_f32(($stack[$sp - 2])->value_f32);
    call VM_Check_SW_f32_sub();
    return;

Case_110:
    // VM_Check_SW_f32_mul: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is F32);
    assume is_f32(($stack[$sp - 1])->value_f32);
    assume ($stack[$sp - 2] is F32);
    assume is_f32(($stack[$sp - 2])->value_f32);
    call VM_Check_SW_f32_mul();
    return;

Case_111:
    // VM_Check_SW_f32_div: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is F32);
    assume is_f32(($stack[$sp - 1])->value_f32);
    assume ($stack[$sp - 2] is F32);
    assume is_f32(($stack[$sp - 2])->value_f32);
    call VM_Check_SW_f32_div();
    return;

Case_112:
    // VM_Check_SW_f32_min: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is F32);
    assume is_f32(($stack[$sp - 1])->value_f32);
    assume ($stack[$sp - 2] is F32);
    assume is_f32(($stack[$sp - 2])->value_f32);
    call VM_Check_SW_f32_min();
    return;

Case_113:
    // VM_Check_SW_f32_max: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is F32);
    assume is_f32(($stack[$sp - 1])->value_f32);
    assume ($stack[$sp - 2] is F32);
    assume is_f32(($stack[$sp - 2])->value_f32);
    call VM_Check_SW_f32_max();
    return;

Case_114:
    // VM_Check_SW_f32_copysign: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is F32);
    assume is_f32(($stack[$sp - 1])->value_f32);
    assume ($stack[$sp - 2] is F32);
    assume is_f32(($stack[$sp - 2])->value_f32);
    call VM_Check_SW_f32_copysign();
    return;

Case_115:
    // VM_Check_SW_f32_abs: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is F32);
    assume is_f32(($stack[$sp - 1])->value_f32);
    call VM_Check_SW_f32_abs();
    return;

Case_116:
    // VM_Check_SW_f32_neg: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is F32);
    assume is_f32(($stack[$sp - 1])->value_f32);
    call VM_Check_SW_f32_neg();
    return;

Case_117:
    // VM_Check_SW_f32_sqrt: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is F32);
    assume is_f32(($stack[$sp - 1])->value_f32);
    call VM_Check_SW_f32_sqrt();
    return;

Case_118:
    // VM_Check_SW_f32_floor: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is F32);
    assume is_f32(($stack[$sp - 1])->value_f32);
    call VM_Check_SW_f32_floor();
    return;

Case_119:
    // VM_Check_SW_f32_nearest: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is F32);
    assume is_f32(($stack[$sp - 1])->value_f32);
    call VM_Check_SW_f32_nearest();
    return;

Case_120:
    // VM_Check_SW_f32_ceil: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is F32);
    assume is_f32(($stack[$sp - 1])->value_f32);
    call VM_Check_SW_f32_ceil();
    return;

Case_121:
    // VM_Check_SW_f32_trunc: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is F32);
    assume is_f32(($stack[$sp - 1])->value_f32);
    call VM_Check_SW_f32_trunc();
    return;

Case_122:
    // VM_Check_SW_f32_eq: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is F32);
    assume is_f32(($stack[$sp - 1])->value_f32);
    assume ($stack[$sp - 2] is F32);
    assume is_f32(($stack[$sp - 2])->value_f32);
    call VM_Check_SW_f32_eq();
    return;

Case_123:
    // VM_Check_SW_f32_ne: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is F32);
    assume is_f32(($stack[$sp - 1])->value_f32);
    assume ($stack[$sp - 2] is F32);
    assume is_f32(($stack[$sp - 2])->value_f32);
    call VM_Check_SW_f32_ne();
    return;

Case_124:
    // VM_Check_SW_f32_lt: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is F32);
    assume is_f32(($stack[$sp - 1])->value_f32);
    assume ($stack[$sp - 2] is F32);
    assume is_f32(($stack[$sp - 2])->value_f32);
    call VM_Check_SW_f32_lt();
    return;

Case_125:
    // VM_Check_SW_f32_le: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is F32);
    assume is_f32(($stack[$sp - 1])->value_f32);
    assume ($stack[$sp - 2] is F32);
    assume is_f32(($stack[$sp - 2])->value_f32);
    call VM_Check_SW_f32_le();
    return;

Case_126:
    // VM_Check_SW_f32_gt: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is F32);
    assume is_f32(($stack[$sp - 1])->value_f32);
    assume ($stack[$sp - 2] is F32);
    assume is_f32(($stack[$sp - 2])->value_f32);
    call VM_Check_SW_f32_gt();
    return;

Case_127:
    // VM_Check_SW_f32_ge: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is F32);
    assume is_f32(($stack[$sp - 1])->value_f32);
    assume ($stack[$sp - 2] is F32);
    assume is_f32(($stack[$sp - 2])->value_f32);
    call VM_Check_SW_f32_ge();
    return;

Case_128:
    // VM_Check_SW_f32_convert_i32_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    call VM_Check_SW_f32_convert_i32_s();
    return;

Case_129:
    // VM_Check_SW_f32_convert_i32_u: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    call VM_Check_SW_f32_convert_i32_u();
    return;

Case_130:
    // VM_Check_SW_i32_trunc_f32_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is F32);
    assume is_f32(($stack[$sp - 1])->value_f32);
    assume -2147483648 <= (if ($stack[$sp - 1])->value_f32 >= 0.0 then int(($stack[$sp - 1])->value_f32) else -int(-(($stack[$sp - 1])->value_f32))) && (if ($stack[$sp - 1])->value_f32 >= 0.0 then int(($stack[$sp - 1])->value_f32) else -int(-(($stack[$sp - 1])->value_f32))) < 2147483648;
    call VM_Check_SW_i32_trunc_f32_s();
    return;

Case_131:
    // VM_Check_SW_i32_trunc_f32_u: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is F32);
    assume is_f32(($stack[$sp - 1])->value_f32);
    assume 0 <= (if ($stack[$sp - 1])->value_f32 >= 0.0 then int(($stack[$sp - 1])->value_f32) else -int(-(($stack[$sp - 1])->value_f32))) && (if ($stack[$sp - 1])->value_f32 >= 0.0 then int(($stack[$sp - 1])->value_f32) else -int(-(($stack[$sp - 1])->value_f32))) < 4294967296;
    call VM_Check_SW_i32_trunc_f32_u();
    return;

Case_132:
    // VM_Check_SW_f32_convert_i64_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I64);
    assume is_u64(($stack[$sp - 1])->value_i64);
    call VM_Check_SW_f32_convert_i64_s();
    return;

Case_133:
    // VM_Check_SW_f32_convert_i64_u: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I64);
    assume is_u64(($stack[$sp - 1])->value_i64);
    call VM_Check_SW_f32_convert_i64_u();
    return;

Case_134:
    // VM_Check_SW_i64_trunc_f32_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is F32);
    assume is_f32(($stack[$sp - 1])->value_f32);
    assume -9223372036854775808 <= (if ($stack[$sp - 1])->value_f32 >= 0.0 then int(($stack[$sp - 1])->value_f32) else -int(-(($stack[$sp - 1])->value_f32))) && (if ($stack[$sp - 1])->value_f32 >= 0.0 then int(($stack[$sp - 1])->value_f32) else -int(-(($stack[$sp - 1])->value_f32))) < 9223372036854775808;
    call VM_Check_SW_i64_trunc_f32_s();
    return;

Case_135:
    // VM_Check_SW_i64_trunc_f32_u: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is F32);
    assume is_f32(($stack[$sp - 1])->value_f32);
    assume 0 <= (if ($stack[$sp - 1])->value_f32 >= 0.0 then int(($stack[$sp - 1])->value_f32) else -int(-(($stack[$sp - 1])->value_f32))) && (if ($stack[$sp - 1])->value_f32 >= 0.0 then int(($stack[$sp - 1])->value_f32) else -int(-(($stack[$sp - 1])->value_f32))) < 18446744073709551616;
    call VM_Check_SW_i64_trunc_f32_u();
    return;

Case_136:
    // VM_Check_SW_f32_reinterpret_i32: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    call VM_Check_SW_f32_reinterpret_i32();
    return;

Case_137:
    // VM_Check_SW_i32_reinterpret_f32: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is F32);
    assume is_f32(($stack[$sp - 1])->value_f32);
    call VM_Check_SW_i32_reinterpret_f32();
    return;

Case_138:
    // VM_Check_SW_f64_add: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is F64);
    assume is_f64(($stack[$sp - 1])->value_f64);
    assume ($stack[$sp - 2] is F64);
    assume is_f64(($stack[$sp - 2])->value_f64);
    call VM_Check_SW_f64_add();
    return;

Case_139:
    // VM_Check_SW_f64_sub: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is F64);
    assume is_f64(($stack[$sp - 1])->value_f64);
    assume ($stack[$sp - 2] is F64);
    assume is_f64(($stack[$sp - 2])->value_f64);
    call VM_Check_SW_f64_sub();
    return;

Case_140:
    // VM_Check_SW_f64_mul: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is F64);
    assume is_f64(($stack[$sp - 1])->value_f64);
    assume ($stack[$sp - 2] is F64);
    assume is_f64(($stack[$sp - 2])->value_f64);
    call VM_Check_SW_f64_mul();
    return;

Case_141:
    // VM_Check_SW_f64_div: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is F64);
    assume is_f64(($stack[$sp - 1])->value_f64);
    assume ($stack[$sp - 2] is F64);
    assume is_f64(($stack[$sp - 2])->value_f64);
    call VM_Check_SW_f64_div();
    return;

Case_142:
    // VM_Check_SW_f64_min: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is F64);
    assume is_f64(($stack[$sp - 1])->value_f64);
    assume ($stack[$sp - 2] is F64);
    assume is_f64(($stack[$sp - 2])->value_f64);
    call VM_Check_SW_f64_min();
    return;

Case_143:
    // VM_Check_SW_f64_max: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is F64);
    assume is_f64(($stack[$sp - 1])->value_f64);
    assume ($stack[$sp - 2] is F64);
    assume is_f64(($stack[$sp - 2])->value_f64);
    call VM_Check_SW_f64_max();
    return;

Case_144:
    // VM_Check_SW_f64_copysign: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is F64);
    assume is_f64(($stack[$sp - 1])->value_f64);
    assume ($stack[$sp - 2] is F64);
    assume is_f64(($stack[$sp - 2])->value_f64);
    call VM_Check_SW_f64_copysign();
    return;

Case_145:
    // VM_Check_SW_f64_abs: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is F64);
    assume is_f64(($stack[$sp - 1])->value_f64);
    call VM_Check_SW_f64_abs();
    return;

Case_146:
    // VM_Check_SW_f64_neg: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is F64);
    assume is_f64(($stack[$sp - 1])->value_f64);
    call VM_Check_SW_f64_neg();
    return;

Case_147:
    // VM_Check_SW_f64_sqrt: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is F64);
    assume is_f64(($stack[$sp - 1])->value_f64);
    call VM_Check_SW_f64_sqrt();
    return;

Case_148:
    // VM_Check_SW_f64_floor: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is F64);
    assume is_f64(($stack[$sp - 1])->value_f64);
    call VM_Check_SW_f64_floor();
    return;

Case_149:
    // VM_Check_SW_f64_nearest: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is F64);
    assume is_f64(($stack[$sp - 1])->value_f64);
    call VM_Check_SW_f64_nearest();
    return;

Case_150:
    // VM_Check_SW_f64_ceil: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is F64);
    assume is_f64(($stack[$sp - 1])->value_f64);
    call VM_Check_SW_f64_ceil();
    return;

Case_151:
    // VM_Check_SW_f64_trunc: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is F64);
    assume is_f64(($stack[$sp - 1])->value_f64);
    call VM_Check_SW_f64_trunc();
    return;

Case_152:
    // VM_Check_SW_f64_eq: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is F64);
    assume is_f64(($stack[$sp - 1])->value_f64);
    assume ($stack[$sp - 2] is F64);
    assume is_f64(($stack[$sp - 2])->value_f64);
    call VM_Check_SW_f64_eq();
    return;

Case_153:
    // VM_Check_SW_f64_ne: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is F64);
    assume is_f64(($stack[$sp - 1])->value_f64);
    assume ($stack[$sp - 2] is F64);
    assume is_f64(($stack[$sp - 2])->value_f64);
    call VM_Check_SW_f64_ne();
    return;

Case_154:
    // VM_Check_SW_f64_lt: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is F64);
    assume is_f64(($stack[$sp - 1])->value_f64);
    assume ($stack[$sp - 2] is F64);
    assume is_f64(($stack[$sp - 2])->value_f64);
    call VM_Check_SW_f64_lt();
    return;

Case_155:
    // VM_Check_SW_f64_le: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is F64);
    assume is_f64(($stack[$sp - 1])->value_f64);
    assume ($stack[$sp - 2] is F64);
    assume is_f64(($stack[$sp - 2])->value_f64);
    call VM_Check_SW_f64_le();
    return;

Case_156:
    // VM_Check_SW_f64_gt: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is F64);
    assume is_f64(($stack[$sp - 1])->value_f64);
    assume ($stack[$sp - 2] is F64);
    assume is_f64(($stack[$sp - 2])->value_f64);
    call VM_Check_SW_f64_gt();
    return;

Case_157:
    // VM_Check_SW_f64_ge: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is F64);
    assume is_f64(($stack[$sp - 1])->value_f64);
    assume ($stack[$sp - 2] is F64);
    assume is_f64(($stack[$sp - 2])->value_f64);
    call VM_Check_SW_f64_ge();
    return;

Case_158:
    // VM_Check_SW_f64_convert_i32_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    call VM_Check_SW_f64_convert_i32_s();
    return;

Case_159:
    // VM_Check_SW_f64_convert_i32_u: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    call VM_Check_SW_f64_convert_i32_u();
    return;

Case_160:
    // VM_Check_SW_i32_trunc_f64_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is F64);
    assume is_f64(($stack[$sp - 1])->value_f64);
    assume -2147483648 <= (if ($stack[$sp - 1])->value_f64 >= 0.0 then int(($stack[$sp - 1])->value_f64) else -int(-(($stack[$sp - 1])->value_f64))) && (if ($stack[$sp - 1])->value_f64 >= 0.0 then int(($stack[$sp - 1])->value_f64) else -int(-(($stack[$sp - 1])->value_f64))) < 2147483648;
    call VM_Check_SW_i32_trunc_f64_s();
    return;

Case_161:
    // VM_Check_SW_i32_trunc_f64_u: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is F64);
    assume is_f64(($stack[$sp - 1])->value_f64);
    assume 0 <= (if ($stack[$sp - 1])->value_f64 >= 0.0 then int(($stack[$sp - 1])->value_f64) else -int(-(($stack[$sp - 1])->value_f64))) && (if ($stack[$sp - 1])->value_f64 >= 0.0 then int(($stack[$sp - 1])->value_f64) else -int(-(($stack[$sp - 1])->value_f64))) < 4294967296;
    call VM_Check_SW_i32_trunc_f64_u();
    return;

Case_162:
    // VM_Check_SW_f64_convert_i64_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I64);
    assume is_u64(($stack[$sp - 1])->value_i64);
    call VM_Check_SW_f64_convert_i64_s();
    return;

Case_163:
    // VM_Check_SW_f64_convert_i64_u: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I64);
    assume is_u64(($stack[$sp - 1])->value_i64);
    call VM_Check_SW_f64_convert_i64_u();
    return;

Case_164:
    // VM_Check_SW_i64_trunc_f64_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is F64);
    assume is_f64(($stack[$sp - 1])->value_f64);
    assume -9223372036854775808 <= (if ($stack[$sp - 1])->value_f64 >= 0.0 then int(($stack[$sp - 1])->value_f64) else -int(-(($stack[$sp - 1])->value_f64))) && (if ($stack[$sp - 1])->value_f64 >= 0.0 then int(($stack[$sp - 1])->value_f64) else -int(-(($stack[$sp - 1])->value_f64))) < 9223372036854775808;
    call VM_Check_SW_i64_trunc_f64_s();
    return;

Case_165:
    // VM_Check_SW_i64_trunc_f64_u: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is F64);
    assume is_f64(($stack[$sp - 1])->value_f64);
    assume 0 <= (if ($stack[$sp - 1])->value_f64 >= 0.0 then int(($stack[$sp - 1])->value_f64) else -int(-(($stack[$sp - 1])->value_f64))) && (if ($stack[$sp - 1])->value_f64 >= 0.0 then int(($stack[$sp - 1])->value_f64) else -int(-(($stack[$sp - 1])->value_f64))) < 18446744073709551616;
    call VM_Check_SW_i64_trunc_f64_u();
    return;

Case_166:
    // VM_Check_SW_f64_reinterpret_i64: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I64);
    assume is_u64(($stack[$sp - 1])->value_i64);
    call VM_Check_SW_f64_reinterpret_i64();
    return;

Case_167:
    // VM_Check_SW_i64_reinterpret_f64: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is F64);
    assume is_f64(($stack[$sp - 1])->value_f64);
    call VM_Check_SW_i64_reinterpret_f64();
    return;

Case_168:
    // VM_Check_SW_f64_promote_f32: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is F32);
    assume is_f32(($stack[$sp - 1])->value_f32);
    call VM_Check_SW_f64_promote_f32();
    return;

Case_169:
    // VM_Check_SW_f32_demote_f64: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is F64);
    assume is_f64(($stack[$sp - 1])->value_f64);
    call VM_Check_SW_f32_demote_f64();
    return;

Case_170:
    // VM_Check_SW_ref_is_null: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume (($stack[$sp - 1] is NullFuncRef) || ($stack[$sp - 1] is FuncRef) || ($stack[$sp - 1] is NullExternRef) || ($stack[$sp - 1] is ExternRef));
    call VM_Check_SW_ref_is_null();
    return;

Case_171:
    // VM_Check_SW_i32_load8_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    call g171_r0, g171_r1 := VM_Check_SW_i32_load8_s(g171_a0);
    return;

Case_172:
    // VM_Check_SW_i32_load16_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    call g172_r0, g172_r1 := VM_Check_SW_i32_load16_s(g172_a0);
    return;

Case_173:
    // VM_Check_SW_i32_load16_u: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    call g173_r0, g173_r1 := VM_Check_SW_i32_load16_u(g173_a0);
    return;

Case_174:
    // VM_Check_SW_i32_store16: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 2] is I32);
    assume is_u32(($stack[$sp - 2])->value_i32);
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    call g174_r0, g174_r1 := VM_Check_SW_i32_store16(g174_a0);
    return;

Case_175:
    // VM_Check_SW_i64_load8_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    call g175_r0, g175_r1 := VM_Check_SW_i64_load8_s(g175_a0);
    return;

Case_176:
    // VM_Check_SW_i64_load8_u: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    call g176_r0, g176_r1 := VM_Check_SW_i64_load8_u(g176_a0);
    return;

Case_177:
    // VM_Check_SW_i64_load16_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    call g177_r0, g177_r1 := VM_Check_SW_i64_load16_s(g177_a0);
    return;

Case_178:
    // VM_Check_SW_i64_load16_u: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    call g178_r0, g178_r1 := VM_Check_SW_i64_load16_u(g178_a0);
    return;

Case_179:
    // VM_Check_SW_i64_load32_s: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    call g179_r0, g179_r1 := VM_Check_SW_i64_load32_s(g179_a0);
    return;

Case_180:
    // VM_Check_SW_i64_load32_u: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    call g180_r0, g180_r1 := VM_Check_SW_i64_load32_u(g180_a0);
    return;

Case_181:
    // VM_Check_SW_i64_store8: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 2] is I32);
    assume is_u32(($stack[$sp - 2])->value_i32);
    assume ($stack[$sp - 1] is I64);
    assume is_u64(($stack[$sp - 1])->value_i64);
    call g181_r0, g181_r1 := VM_Check_SW_i64_store8(g181_a0);
    return;

Case_182:
    // VM_Check_SW_i64_store16: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 2] is I32);
    assume is_u32(($stack[$sp - 2])->value_i32);
    assume ($stack[$sp - 1] is I64);
    assume is_u64(($stack[$sp - 1])->value_i64);
    call g182_r0, g182_r1 := VM_Check_SW_i64_store16(g182_a0);
    return;

Case_183:
    // VM_Check_SW_i64_store32: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 2] is I32);
    assume is_u32(($stack[$sp - 2])->value_i32);
    assume ($stack[$sp - 1] is I64);
    assume is_u64(($stack[$sp - 1])->value_i64);
    call g183_r0, g183_r1 := VM_Check_SW_i64_store32(g183_a0);
    return;

Case_184:
    // VM_Check_SW_f32_load: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    call g184_r0, g184_r1 := VM_Check_SW_f32_load(g184_a0);
    return;

Case_185:
    // VM_Check_SW_f32_store: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 2] is I32);
    assume is_u32(($stack[$sp - 2])->value_i32);
    assume ($stack[$sp - 1] is F32);
    assume is_f32(($stack[$sp - 1])->value_f32);
    call g185_r0, g185_r1 := VM_Check_SW_f32_store(g185_a0);
    return;

Case_186:
    // VM_Check_SW_f64_load: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    call g186_r0, g186_r1 := VM_Check_SW_f64_load(g186_a0);
    return;

Case_187:
    // VM_Check_SW_f64_store: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 2] is I32);
    assume is_u32(($stack[$sp - 2])->value_i32);
    assume ($stack[$sp - 1] is F64);
    assume is_f64(($stack[$sp - 1])->value_f64);
    call g187_r0, g187_r1 := VM_Check_SW_f64_store(g187_a0);
    return;

Case_188:
    // VM_Check_popDiscard: arbitrary state restricted to its entry preconditions.
    assume 0 <= g188_a0;
    assume g188_a0 <= $sp;
    call VM_Check_popDiscard(g188_a0);
    return;

Case_189:
    // VM_Check_popArgs: arbitrary state restricted to its entry preconditions.
    assume 0 <= g189_a0;
    assume g189_a0 <= $sp;
    call g189_r0 := VM_Check_popArgs(g189_a0);
    return;

Case_190:
    // VM_Check_SW_memory_size: arbitrary state restricted to its entry preconditions.
    assume $sp >= 0;
    call g190_r0 := VM_Check_SW_memory_size();
    return;

Case_191:
    // VM_Check_SW_memory_grow: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    call g191_r0 := VM_Check_SW_memory_grow();
    return;

Case_192:
    // VM_Check_SW_memory_fill: arbitrary state restricted to its entry preconditions.
    assume $sp >= 3;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    assume ($stack[$sp - 2] is I32);
    assume is_u32(($stack[$sp - 2])->value_i32);
    assume ($stack[$sp - 3] is I32);
    assume is_u32(($stack[$sp - 3])->value_i32);
    call VM_Check_SW_memory_fill();
    return;

Case_193:
    // VM_Check_SW_memory_copy: arbitrary state restricted to its entry preconditions.
    assume $sp >= 3;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    assume ($stack[$sp - 2] is I32);
    assume is_u32(($stack[$sp - 2])->value_i32);
    assume ($stack[$sp - 3] is I32);
    assume is_u32(($stack[$sp - 3])->value_i32);
    call VM_Check_SW_memory_copy();
    return;

Case_194:
    // VM_Check_SW_table_size: arbitrary state restricted to its entry preconditions.
    assume $sp >= 0;
    call g194_r0 := VM_Check_SW_table_size();
    return;

Case_195:
    // VM_Check_SW_table_get: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    assume ($stack[$sp - 1])->value_i32 < $table_size;
    assume (($table[($stack[$sp - 1])->value_i32] is NullFuncRef) || ($table[($stack[$sp - 1])->value_i32] is FuncRef) || ($table[($stack[$sp - 1])->value_i32] is NullExternRef) || ($table[($stack[$sp - 1])->value_i32] is ExternRef));
    call g195_r0 := VM_Check_SW_table_get();
    return;

Case_196:
    // VM_Check_SW_table_set: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume (($stack[$sp - 1] is NullFuncRef) || ($stack[$sp - 1] is FuncRef) || ($stack[$sp - 1] is NullExternRef) || ($stack[$sp - 1] is ExternRef));
    assume ($stack[$sp - 2] is I32);
    assume is_u32(($stack[$sp - 2])->value_i32);
    assume ($stack[$sp - 2])->value_i32 < $table_size;
    call VM_Check_SW_table_set();
    return;

Case_197:
    // VM_Check_SW_table_grow: arbitrary state restricted to its entry preconditions.
    assume $sp >= 2;
    assume ($stack[$sp - 1] is I32);
    assume is_u32(($stack[$sp - 1])->value_i32);
    assume (($stack[$sp - 2] is NullFuncRef) || ($stack[$sp - 2] is FuncRef) || ($stack[$sp - 2] is NullExternRef) || ($stack[$sp - 2] is ExternRef));
    assume $table_size >= 0;
    call g197_r0 := VM_Check_SW_table_grow();
    return;

Case_198:
    // VM_Check_SW_i32_const: arbitrary state restricted to its entry preconditions.
    assume $sp >= 0;
    call VM_Check_SW_i32_const(g198_a0);
    return;

Case_199:
    // VM_Check_SW_i64_const: arbitrary state restricted to its entry preconditions.
    assume $sp >= 0;
    call VM_Check_SW_i64_const(g199_a0);
    return;

Case_200:
    // VM_Check_SW_f32_const: arbitrary state restricted to its entry preconditions.
    assume $sp >= 0;
    call VM_Check_SW_f32_const(g200_a0);
    return;

Case_201:
    // VM_Check_SW_f64_const: arbitrary state restricted to its entry preconditions.
    assume $sp >= 0;
    call VM_Check_SW_f64_const(g201_a0);
    return;

Case_202:
    // VM_Check_SW_drop: arbitrary state restricted to its entry preconditions.
    assume $sp >= 1;
    call VM_Check_SW_drop();
    return;

Case_203:
    // VM_Check_SW_ref_null_func: arbitrary state restricted to its entry preconditions.
    assume $sp >= 0;
    call VM_Check_SW_ref_null_func();
    return;

Case_204:
    // VM_Check_SW_ref_null_extern: arbitrary state restricted to its entry preconditions.
    assume $sp >= 0;
    call VM_Check_SW_ref_null_extern();
    return;

Case_205:
    // VM_Check_SW_ref_func: arbitrary state restricted to its entry preconditions.
    assume $sp >= 0;
    call VM_Check_SW_ref_func(g205_a0);
    return;
}
