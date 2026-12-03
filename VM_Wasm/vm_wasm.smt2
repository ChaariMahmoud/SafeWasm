(set-option :print-success false)
(set-info :smt-lib-version 2.6)
(set-option :smt.mbqi false)
(set-option :model.compact false)
(set-option :model.v2 true)
(set-option :pp.bv_literals false)
; done setting options


(declare-fun tickleBool (Bool) Bool)
(assert (and (tickleBool true) (tickleBool false)))
(declare-datatypes ((T@WasmValue 0)) (((Undef ) (I32 (|value_i32#I32| Int) ) (I64 (|value_i64#I64| Int) ) (F32 (|value_f32#F32| Real) ) (F64 (|value_f64#F64| Real) ) (NullFuncRef ) (NullExternRef ) (FuncRef (|function_index#FuncRef| Int) ) (ExternRef (|reference_id#ExternRef| Int) ) ) ))
(declare-fun is_u32 (Int) Bool)
(declare-fun i32_clz (Int) Int)
(declare-fun TWO31 () Int)
(declare-fun is_u64 (Int) Bool)
(declare-fun i64_clz (Int) Int)
(declare-fun TWO63 () Int)
(declare-fun i32_popcnt (Int) Int)
(declare-fun i64_popcnt (Int) Int)
(declare-fun i32_ctz (Int) Int)
(declare-fun i64_ctz (Int) Int)
(declare-fun is_f32 (Real) Bool)
(declare-fun is_f64 (Real) Bool)
(declare-fun to_f32 (Real) Real)
(declare-fun to_f64 (Real) Real)
(declare-fun f32_real_to_bits (Real) Int)
(declare-fun f64_real_to_bits (Real) Int)
(declare-fun i32_signed (Int) Int)
(declare-fun TWO32 () Int)
(declare-fun i64_signed (Int) Int)
(declare-fun TWO64 () Int)
(declare-fun floor_real (Real) Real)
(declare-fun f32_bits_to_real (Int) Real)
(declare-fun f64_bits_to_real (Int) Real)
(declare-fun to_u32 (Int) Int)
(declare-fun to_u64 (Int) Int)
(declare-fun sqrt_real (Real) Real)
(declare-fun |lambda#4| ((Array Int T@WasmValue) Int) (Array Int T@WasmValue))
(declare-fun real_to_bool (Real) Bool)
(declare-fun min_real (Real Real) Real)
(declare-fun max_real (Real Real) Real)
(declare-fun abs_real (Real) Real)
(declare-fun int_rem_u (Int Int) Int)
(declare-fun int_div_u (Int Int) Int)
(declare-fun int_rem_s (Int Int) Int)
(declare-fun int_div_s (Int Int) Int)
(declare-fun |lambda#1| (Int Int (_ BitVec 8) (Array Int (_ BitVec 8))) (Array Int (_ BitVec 8)))
(declare-fun |lambda#3| (Int Int T@WasmValue (Array Int T@WasmValue)) (Array Int T@WasmValue))
(declare-fun bool_to_real (Bool) Real)
(declare-fun nearest_real (Real) Real)
(declare-fun |lambda#0| (Int Int (Array Int (_ BitVec 8)) Int Int (Array Int (_ BitVec 8))) (Array Int (_ BitVec 8)))
(declare-fun copysign_real (Real Real) Real)
(declare-fun u32_lt (Int Int) Bool)
(declare-fun u64_lt (Int Int) Bool)
(declare-fun u32_gt (Int Int) Bool)
(declare-fun u64_gt (Int Int) Bool)
(declare-fun u32_le (Int Int) Bool)
(declare-fun u64_le (Int Int) Bool)
(declare-fun u32_ge (Int Int) Bool)
(declare-fun u64_ge (Int Int) Bool)
(assert (forall ((x Int) ) (!  (=> (and (is_u32 x) (> x 0)) (= (i32_clz x) (ite (< x TWO31) (+ 1 (i32_clz (* x 2))) 0)))
 :qid |vmwasmbpl.384:15|
 :skolemid |60|
)))
(assert (forall ((x@@0 Int) ) (!  (=> (and (is_u64 x@@0) (> x@@0 0)) (= (i64_clz x@@0) (ite (< x@@0 TWO63) (+ 1 (i64_clz (* x@@0 2))) 0)))
 :qid |vmwasmbpl.386:15|
 :skolemid |61|
)))
(assert (= (i32_popcnt 0) 0))
(assert (= (i64_popcnt 0) 0))
(assert (= (i32_clz 0) 32))
(assert (= (i32_ctz 0) 32))
(assert (= (i64_clz 0) 64))
(assert (= (i64_ctz 0) 64))
(assert (forall ((x@@1 Real) ) (!  (=> (is_f32 x@@1) (is_f64 x@@1))
 :qid |vmwasmbpl.240:15|
 :skolemid |26|
)))
(assert (forall ((x@@2 Real) ) (! (is_f32 (to_f32 x@@2))
 :qid |vmwasmbpl.232:15|
 :skolemid |22|
)))
(assert (forall ((x@@3 Real) ) (! (is_f64 (to_f64 x@@3))
 :qid |vmwasmbpl.234:15|
 :skolemid |23|
)))
(assert (forall ((value Real) ) (! (is_u32 (f32_real_to_bits value))
 :qid |vmwasmbpl.284:15|
 :skolemid |35|
 :pattern ( (f32_real_to_bits value))
)))
(assert (forall ((value@@0 Real) ) (! (is_u64 (f64_real_to_bits value@@0))
 :qid |vmwasmbpl.294:15|
 :skolemid |38|
 :pattern ( (f64_real_to_bits value@@0))
)))
(assert (forall ((x@@4 Int) ) (!  (=> (is_u32 x@@4) (= (i32_signed x@@4) (ite (< x@@4 TWO31) x@@4 (- x@@4 TWO32))))
 :qid |vmwasmbpl.45:15|
 :skolemid |8|
)))
(assert (forall ((x@@5 Int) ) (!  (=> (is_u64 x@@5) (= (i64_signed x@@5) (ite (< x@@5 TWO63) x@@5 (- x@@5 TWO64))))
 :qid |vmwasmbpl.47:15|
 :skolemid |9|
)))
(assert (forall ((r Real) ) (! (< r (+ (floor_real r) 1.0))
 :qid |vmwasmbpl.329:15|
 :skolemid |48|
)))
(assert (forall ((bits Int) ) (!  (=> (is_u32 bits) (is_f32 (f32_bits_to_real bits)))
 :qid |vmwasmbpl.286:15|
 :skolemid |36|
 :pattern ( (f32_bits_to_real bits))
)))
(assert (forall ((bits@@0 Int) ) (!  (=> (is_u64 bits@@0) (is_f64 (f64_bits_to_real bits@@0)))
 :qid |vmwasmbpl.296:15|
 :skolemid |39|
 :pattern ( (f64_bits_to_real bits@@0))
)))
(assert (forall ((x@@6 Int) ) (! (= (to_u32 x@@6) (mod x@@6 TWO32))
 :qid |vmwasmbpl.29:15|
 :skolemid |0|
)))
(assert (forall ((x@@7 Int) ) (! (= (to_u64 x@@7) (mod x@@7 TWO64))
 :qid |vmwasmbpl.31:15|
 :skolemid |1|
)))
(assert (forall ((r@@0 Real) ) (!  (=> (>= r@@0 0.0) (>= (sqrt_real r@@0) 0.0))
 :qid |vmwasmbpl.315:15|
 :skolemid |43|
 :pattern ( (sqrt_real r@@0))
)))
(assert (forall ((x@@8 Int) ) (!  (=> (and (is_u32 x@@8) (> x@@8 0)) (= (i32_ctz x@@8) (ite (= (mod x@@8 2) 1) 0 (+ 1 (i32_ctz (div x@@8 2))))))
 :qid |vmwasmbpl.380:15|
 :skolemid |58|
)))
(assert (forall ((x@@9 Int) ) (!  (=> (and (is_u64 x@@9) (> x@@9 0)) (= (i64_ctz x@@9) (ite (= (mod x@@9 2) 1) 0 (+ 1 (i64_ctz (div x@@9 2))))))
 :qid |vmwasmbpl.382:15|
 :skolemid |59|
)))
(assert (forall ((x@@10 Int) ) (!  (and (<= 0 (to_u32 x@@10)) (< (to_u32 x@@10) TWO32))
 :qid |vmwasmbpl.33:15|
 :skolemid |2|
)))
(assert (forall ((x@@11 Int) ) (!  (and (<= 0 (to_u64 x@@11)) (< (to_u64 x@@11) TWO64))
 :qid |vmwasmbpl.35:15|
 :skolemid |3|
)))
(assert (forall ((|l#0| (Array Int T@WasmValue)) (|l#1| Int) (i Int) ) (! (= (select (|lambda#4| |l#0| |l#1|) i) (select |l#0| (+ |l#1| i)))
 :qid |vmwasmbpl.112:5|
 :skolemid |83|
 :pattern ( (select (|lambda#4| |l#0| |l#1|) i))
)))
(assert (forall ((r@@1 Real) ) (! (= (= (real_to_bool r@@1) false) (= r@@1 0.0))
 :qid |vmwasmbpl.268:15|
 :skolemid |33|
 :pattern ( (real_to_bool r@@1))
)))
(assert (forall ((r@@2 Real) ) (! (= (real_to_bool r@@2) (ite (= r@@2 0.0) false true))
 :qid |vmwasmbpl.259:23|
 :skolemid |30|
 :pattern ( (real_to_bool r@@2))
)))
(assert (forall ((x@@12 Real) (y Real) ) (! (= (min_real x@@12 y) (ite (<= x@@12 y) x@@12 y))
 :qid |vmwasmbpl.298:19|
 :skolemid |40|
 :pattern ( (min_real x@@12 y))
)))
(assert (forall ((x@@13 Real) (y@@0 Real) ) (! (= (max_real x@@13 y@@0) (ite (>= x@@13 y@@0) x@@13 y@@0))
 :qid |vmwasmbpl.303:19|
 :skolemid |41|
 :pattern ( (max_real x@@13 y@@0))
)))
(assert (forall ((x@@14 Int) ) (!  (=> (is_u32 x@@14) (and (>= (i32_clz x@@14) 0) (<= (i32_clz x@@14) 32)))
 :qid |vmwasmbpl.364:15|
 :skolemid |50|
)))
(assert (forall ((x@@15 Int) ) (!  (=> (is_u32 x@@15) (and (>= (i32_ctz x@@15) 0) (<= (i32_ctz x@@15) 32)))
 :qid |vmwasmbpl.368:15|
 :skolemid |52|
)))
(assert (forall ((x@@16 Int) ) (!  (=> (is_u32 x@@16) (and (>= (i32_popcnt x@@16) 0) (<= (i32_popcnt x@@16) 32)))
 :qid |vmwasmbpl.372:15|
 :skolemid |54|
)))
(assert (forall ((x@@17 Int) ) (!  (=> (is_u64 x@@17) (and (>= (i64_clz x@@17) 0) (<= (i64_clz x@@17) 64)))
 :qid |vmwasmbpl.366:15|
 :skolemid |51|
)))
(assert (forall ((x@@18 Int) ) (!  (=> (is_u64 x@@18) (and (>= (i64_ctz x@@18) 0) (<= (i64_ctz x@@18) 64)))
 :qid |vmwasmbpl.370:15|
 :skolemid |53|
)))
(assert (forall ((x@@19 Int) ) (!  (=> (is_u64 x@@19) (and (>= (i64_popcnt x@@19) 0) (<= (i64_popcnt x@@19) 64)))
 :qid |vmwasmbpl.374:15|
 :skolemid |55|
)))
(assert (forall ((x@@20 Real) ) (! (= (abs_real x@@20) (ite (>= x@@20 0.0) x@@20 (- 0.0 x@@20)))
 :qid |vmwasmbpl.308:19|
 :skolemid |42|
 :pattern ( (abs_real x@@20))
)))
(assert (forall ((x@@21 Int) (y@@1 Int) ) (! (= (int_rem_u x@@21 y@@1) (- x@@21 (* (int_div_u x@@21 y@@1) y@@1)))
 :qid |vmwasmbpl.85:20|
 :skolemid |19|
 :pattern ( (int_rem_u x@@21 y@@1))
)))
(assert (forall ((x@@22 Int) (y@@2 Int) ) (! (= (int_rem_s x@@22 y@@2) (- x@@22 (* (int_div_s x@@22 y@@2) y@@2)))
 :qid |vmwasmbpl.95:20|
 :skolemid |21|
 :pattern ( (int_rem_s x@@22 y@@2))
)))
(assert (forall ((|l#0@@0| Int) (|l#1@@0| Int) (|l#2| (_ BitVec 8)) (|l#3| (Array Int (_ BitVec 8))) (a Int) ) (! (= (select (|lambda#1| |l#0@@0| |l#1@@0| |l#2| |l#3|) a) (ite  (and (<= |l#0@@0| a) (< a |l#1@@0|)) |l#2| (select |l#3| a)))
 :qid |vmwasmbpl.536:28|
 :skolemid |81|
 :pattern ( (select (|lambda#1| |l#0@@0| |l#1@@0| |l#2| |l#3|) a))
)))
(assert (forall ((|l#0@@1| Int) (|l#1@@1| Int) (|l#2@@0| T@WasmValue) (|l#3@@0| (Array Int T@WasmValue)) (i@@0 Int) ) (! (= (select (|lambda#3| |l#0@@1| |l#1@@1| |l#2@@0| |l#3@@0|) i@@0) (ite  (and (<= |l#0@@1| i@@0) (< i@@0 |l#1@@1|)) |l#2@@0| (select |l#3@@0| i@@0)))
 :qid |vmwasmbpl.684:9|
 :skolemid |82|
 :pattern ( (select (|lambda#3| |l#0@@1| |l#1@@1| |l#2@@0| |l#3@@0|) i@@0))
)))
(assert (= TWO32 4294967296))
(assert (forall ((r@@3 Real) ) (!  (=> (>= r@@3 0.0) (= (* (sqrt_real r@@3) (sqrt_real r@@3)) r@@3))
 :qid |vmwasmbpl.317:15|
 :skolemid |44|
 :pattern ( (sqrt_real r@@3))
)))
(assert (forall ((b Bool) ) (! (= (real_to_bool (bool_to_real b)) b)
 :qid |vmwasmbpl.266:15|
 :skolemid |32|
 :pattern ( (real_to_bool (bool_to_real b)))
)))
(assert (forall ((x@@23 Real) ) (! (= (to_f32 x@@23) x@@23)
 :qid |vmwasmbpl.242:15|
 :skolemid |27|
)))
(assert (forall ((x@@24 Real) ) (! (= (to_f64 x@@24) x@@24)
 :qid |vmwasmbpl.244:15|
 :skolemid |28|
)))
(assert (forall ((r@@4 Real) ) (! (<= (floor_real r@@4) r@@4)
 :qid |vmwasmbpl.327:15|
 :skolemid |47|
)))
(assert (forall ((r@@5 Real) ) (!  (and (<= (- (nearest_real r@@5) 0.5) r@@5) (<= r@@5 (+ (nearest_real r@@5) 0.5)))
 :qid |vmwasmbpl.321:15|
 :skolemid |45|
 :pattern ( (nearest_real r@@5))
)))
(assert (forall ((b@@0 Bool) ) (! (= (bool_to_real b@@0) (ite b@@0 1.0 0.0))
 :qid |vmwasmbpl.254:23|
 :skolemid |29|
 :pattern ( (bool_to_real b@@0))
)))
(assert (= TWO63 9223372036854775808))
(assert (forall ((x@@25 Int) ) (!  (=> (is_u32 x@@25) (= (to_u32 x@@25) x@@25))
 :qid |vmwasmbpl.41:15|
 :skolemid |6|
)))
(assert (forall ((x@@26 Int) ) (!  (=> (is_u64 x@@26) (= (to_u64 x@@26) x@@26))
 :qid |vmwasmbpl.43:15|
 :skolemid |7|
)))
(assert (forall ((x@@27 Real) ) (!  (=> (is_f32 x@@27) (= (to_f32 x@@27) x@@27))
 :qid |vmwasmbpl.236:15|
 :skolemid |24|
)))
(assert (forall ((x@@28 Real) ) (!  (=> (is_f64 x@@28) (= (to_f64 x@@28) x@@28))
 :qid |vmwasmbpl.238:15|
 :skolemid |25|
)))
(assert (forall ((|l#0@@2| Int) (|l#1@@2| Int) (|l#2@@1| (Array Int (_ BitVec 8))) (|l#3@@1| Int) (|l#4| Int) (|l#5| (Array Int (_ BitVec 8))) (a@@0 Int) ) (! (= (select (|lambda#0| |l#0@@2| |l#1@@2| |l#2@@1| |l#3@@1| |l#4| |l#5|) a@@0) (ite  (and (<= |l#0@@2| a@@0) (< a@@0 |l#1@@2|)) (select |l#2@@1| (+ |l#3@@1| (- a@@0 |l#4|))) (select |l#5| a@@0)))
 :qid |vmwasmbpl.388:41|
 :skolemid |80|
 :pattern ( (select (|lambda#0| |l#0@@2| |l#1@@2| |l#2@@1| |l#3@@1| |l#4| |l#5|) a@@0))
)))
(assert (forall ((b@@1 Bool) ) (!  (or (= (bool_to_real b@@1) 0.0) (= (bool_to_real b@@1) 1.0))
 :qid |vmwasmbpl.264:15|
 :skolemid |31|
 :pattern ( (bool_to_real b@@1))
)))
(assert (forall ((x@@29 Int) (y@@3 Int) ) (! (= (int_div_s x@@29 y@@3) (ite  (or (and (< x@@29 0) (>= y@@3 0)) (and (>= x@@29 0) (< y@@3 0))) (- 0 (int_div_u (ite (>= x@@29 0) x@@29 (- 0 x@@29)) (ite (>= y@@3 0) y@@3 (- 0 y@@3)))) (int_div_u (ite (>= x@@29 0) x@@29 (- 0 x@@29)) (ite (>= y@@3 0) y@@3 (- 0 y@@3)))))
 :qid |vmwasmbpl.90:20|
 :skolemid |20|
 :pattern ( (int_div_s x@@29 y@@3))
)))
(assert (forall ((bits@@1 Int) ) (!  (=> (is_u32 bits@@1) (= (f32_real_to_bits (f32_bits_to_real bits@@1)) bits@@1))
 :qid |vmwasmbpl.282:15|
 :skolemid |34|
 :pattern ( (f32_real_to_bits (f32_bits_to_real bits@@1)))
)))
(assert (forall ((bits@@2 Int) ) (!  (=> (is_u64 bits@@2) (= (f64_real_to_bits (f64_bits_to_real bits@@2)) bits@@2))
 :qid |vmwasmbpl.292:15|
 :skolemid |37|
 :pattern ( (f64_real_to_bits (f64_bits_to_real bits@@2)))
)))
(assert (forall ((x@@30 Int) (y@@4 Int) ) (!  (=> (and (>= x@@30 0) (> y@@4 0)) (and (>= (int_div_u x@@30 y@@4) 0) (and (<= (* (int_div_u x@@30 y@@4) y@@4) x@@30) (< x@@30 (* (+ (int_div_u x@@30 y@@4) 1) y@@4)))))
 :qid |vmwasmbpl.83:15|
 :skolemid |18|
)))
(assert (forall ((x@@31 Int) ) (! (= (is_u32 x@@31)  (and (<= 0 x@@31) (< x@@31 TWO32)))
 :qid |vmwasmbpl.37:15|
 :skolemid |4|
)))
(assert (forall ((x@@32 Int) ) (! (= (is_u64 x@@32)  (and (<= 0 x@@32) (< x@@32 TWO64)))
 :qid |vmwasmbpl.39:15|
 :skolemid |5|
)))
(assert (forall ((x@@33 Real) (y@@5 Real) ) (! (= (copysign_real x@@33 y@@5) (ite (< y@@5 0.0) (- 0.0 (abs_real x@@33)) (abs_real x@@33)))
 :qid |vmwasmbpl.335:24|
 :skolemid |49|
 :pattern ( (copysign_real x@@33 y@@5))
)))
(assert (forall ((r@@6 Real) ) (! (= (nearest_real (nearest_real r@@6)) (nearest_real r@@6))
 :qid |vmwasmbpl.323:15|
 :skolemid |46|
 :pattern ( (nearest_real r@@6))
)))
(assert (forall ((x@@34 Int) (y@@6 Int) ) (!  (=> (and (is_u32 x@@34) (is_u32 y@@6)) (= (u32_lt x@@34 y@@6) (< x@@34 y@@6)))
 :qid |vmwasmbpl.65:15|
 :skolemid |10|
)))
(assert (forall ((x@@35 Int) (y@@7 Int) ) (!  (=> (and (is_u64 x@@35) (is_u64 y@@7)) (= (u64_lt x@@35 y@@7) (< x@@35 y@@7)))
 :qid |vmwasmbpl.73:15|
 :skolemid |14|
)))
(assert (forall ((x@@36 Int) (y@@8 Int) ) (!  (=> (and (is_u32 x@@36) (is_u32 y@@8)) (= (u32_gt x@@36 y@@8) (> x@@36 y@@8)))
 :qid |vmwasmbpl.69:15|
 :skolemid |12|
)))
(assert (forall ((x@@37 Int) (y@@9 Int) ) (!  (=> (and (is_u64 x@@37) (is_u64 y@@9)) (= (u64_gt x@@37 y@@9) (> x@@37 y@@9)))
 :qid |vmwasmbpl.77:15|
 :skolemid |16|
)))
(assert (= TWO31 2147483648))
(assert (forall ((x@@38 Int) (y@@10 Int) ) (!  (=> (and (is_u32 x@@38) (is_u32 y@@10)) (= (u32_le x@@38 y@@10) (<= x@@38 y@@10)))
 :qid |vmwasmbpl.67:15|
 :skolemid |11|
)))
(assert (forall ((x@@39 Int) (y@@11 Int) ) (!  (=> (and (is_u64 x@@39) (is_u64 y@@11)) (= (u64_le x@@39 y@@11) (<= x@@39 y@@11)))
 :qid |vmwasmbpl.75:15|
 :skolemid |15|
)))
(assert (forall ((x@@40 Int) (y@@12 Int) ) (!  (=> (and (is_u32 x@@40) (is_u32 y@@12)) (= (u32_ge x@@40 y@@12) (>= x@@40 y@@12)))
 :qid |vmwasmbpl.71:15|
 :skolemid |13|
)))
(assert (forall ((x@@41 Int) (y@@13 Int) ) (!  (=> (and (is_u64 x@@41) (is_u64 y@@13)) (= (u64_ge x@@41 y@@13) (>= x@@41 y@@13)))
 :qid |vmwasmbpl.79:15|
 :skolemid |17|
)))
(assert (forall ((x@@42 Int) ) (!  (=> (and (is_u32 x@@42) (> x@@42 0)) (= (i32_popcnt x@@42) (+ (i32_popcnt (div x@@42 2)) (mod x@@42 2))))
 :qid |vmwasmbpl.376:15|
 :skolemid |56|
)))
(assert (forall ((x@@43 Int) ) (!  (=> (and (is_u64 x@@43) (> x@@43 0)) (= (i64_popcnt x@@43) (+ (i64_popcnt (div x@@43 2)) (mod x@@43 2))))
 :qid |vmwasmbpl.378:15|
 :skolemid |57|
)))
(assert (= TWO64 18446744073709551616))
(push 1)
(declare-fun ControlFlow (Int Int) Int)
(declare-fun $sp@5 () Int)
(declare-fun $sp () Int)
(declare-fun $tmp1@1 () T@WasmValue)
(declare-fun $stack () (Array Int T@WasmValue))
(declare-fun $tmp2@1 () T@WasmValue)
(declare-fun $stack@1 () (Array Int T@WasmValue))
(declare-fun $sp@2 () Int)
(declare-fun $stack@0 () (Array Int T@WasmValue))
(declare-fun $sp@4 () Int)
(declare-fun inline$push$1$val@0 () T@WasmValue)
(declare-fun $sp@3 () Int)
(declare-fun $tmp1@0 () T@WasmValue)
(declare-fun $tmp2@0 () T@WasmValue)
(declare-fun $sp@1 () Int)
(declare-fun inline$push$0$val@0 () T@WasmValue)
(declare-fun $sp@0 () Int)
(set-info :boogie-vc-id VM_Check_SW_i32_add)
(set-option :timeout 0)
(set-option :rlimit 0)
(set-option :smt.mbqi false)
(set-option :model.compact false)
(set-option :model.v2 true)
(set-option :pp.bv_literals false)
(assert (not
 (=> (= (ControlFlow 0 0) 81) (let ((anon0$2_correct  (and (=> (= (ControlFlow 0 2) (- 0 5)) (= $sp@5 (+ $sp (- 0 1)))) (=> (= $sp@5 (+ $sp (- 0 1))) (and (=> (= (ControlFlow 0 2) (- 0 4)) (= $tmp1@1 (select $stack (- $sp 1)))) (=> (= $tmp1@1 (select $stack (- $sp 1))) (and (=> (= (ControlFlow 0 2) (- 0 3)) (= $tmp2@1 (select $stack (- $sp 2)))) (=> (= $tmp2@1 (select $stack (- $sp 2))) (=> (= (ControlFlow 0 2) (- 0 1)) (= $stack@1 (store $stack (- $sp 2) (I32 (to_u32 (+ (|value_i32#I32| (select $stack (- $sp 2))) (|value_i32#I32| (select $stack (- $sp 1)))))))))))))))))
(let ((inline$SW_i32_add$1$Return_correct  (and (=> (= (ControlFlow 0 6) (- 0 10)) (= $sp@5 (+ $sp@2 (- 0 1)))) (=> (= $sp@5 (+ $sp@2 (- 0 1))) (and (=> (= (ControlFlow 0 6) (- 0 9)) (= $tmp1@1 (select $stack@0 (- $sp@2 1)))) (=> (= $tmp1@1 (select $stack@0 (- $sp@2 1))) (and (=> (= (ControlFlow 0 6) (- 0 8)) (= $tmp2@1 (select $stack@0 (- $sp@2 2)))) (=> (= $tmp2@1 (select $stack@0 (- $sp@2 2))) (and (=> (= (ControlFlow 0 6) (- 0 7)) (= $stack@1 (store $stack@0 (- $sp@2 2) (I32 (to_u32 (+ (|value_i32#I32| (select $stack@0 (- $sp@2 2))) (|value_i32#I32| (select $stack@0 (- $sp@2 1))))))))) (=> (= $stack@1 (store $stack@0 (- $sp@2 2) (I32 (to_u32 (+ (|value_i32#I32| (select $stack@0 (- $sp@2 2))) (|value_i32#I32| (select $stack@0 (- $sp@2 1)))))))) (=> (= (ControlFlow 0 6) 2) anon0$2_correct)))))))))))
(let ((inline$push$1$Return_correct  (and (=> (= (ControlFlow 0 11) (- 0 14)) (= $sp@5 (+ $sp@4 1))) (=> (= $sp@5 (+ $sp@4 1)) (and (=> (= (ControlFlow 0 11) (- 0 13)) (= $stack@1 (store $stack@0 $sp@4 inline$push$1$val@0))) (=> (= $stack@1 (store $stack@0 $sp@4 inline$push$1$val@0)) (and (=> (= (ControlFlow 0 11) (- 0 12)) (<= 0 $sp@5)) (=> (<= 0 $sp@5) (=> (= (ControlFlow 0 11) 6) inline$SW_i32_add$1$Return_correct)))))))))
(let ((inline$push$1$anon0_correct  (=> (= $stack@1 (store $stack@0 $sp@4 inline$push$1$val@0)) (=> (and (= $sp@5 (+ $sp@4 1)) (= (ControlFlow 0 15) 11)) inline$push$1$Return_correct))))
(let ((inline$push$1$Entry_correct  (=> (= inline$push$1$val@0 (I32 (to_u32 (+ (|value_i32#I32| $tmp2@1) (|value_i32#I32| $tmp1@1))))) (and (=> (= (ControlFlow 0 16) (- 0 17)) (<= 0 $sp@4)) (=> (<= 0 $sp@4) (=> (= (ControlFlow 0 16) 15) inline$push$1$anon0_correct))))))
(let ((inline$SW_i32_add$1$anon0$2_correct  (and (=> (= (ControlFlow 0 18) (- 0 22)) (is-I32 $tmp1@1)) (=> (is-I32 $tmp1@1) (and (=> (= (ControlFlow 0 18) (- 0 21)) (is-I32 $tmp2@1)) (=> (is-I32 $tmp2@1) (and (=> (= (ControlFlow 0 18) (- 0 20)) (is_u32 (|value_i32#I32| $tmp2@1))) (=> (is_u32 (|value_i32#I32| $tmp2@1)) (and (=> (= (ControlFlow 0 18) (- 0 19)) (is_u32 (|value_i32#I32| $tmp1@1))) (=> (is_u32 (|value_i32#I32| $tmp1@1)) (=> (= (ControlFlow 0 18) 16) inline$push$1$Entry_correct)))))))))))
(let ((inline$popToTmp2$1$Return_correct  (and (=> (= (ControlFlow 0 23) (- 0 26)) (= $sp@4 (- $sp@3 1))) (=> (= $sp@4 (- $sp@3 1)) (and (=> (= (ControlFlow 0 23) (- 0 25)) (= $tmp2@1 (select $stack@0 (- $sp@3 1)))) (=> (= $tmp2@1 (select $stack@0 (- $sp@3 1))) (and (=> (= (ControlFlow 0 23) (- 0 24)) (<= 0 $sp@4)) (=> (<= 0 $sp@4) (=> (= (ControlFlow 0 23) 18) inline$SW_i32_add$1$anon0$2_correct)))))))))
(let ((inline$popToTmp2$1$anon0_correct  (=> (= $sp@4 (- $sp@3 1)) (=> (and (= $tmp2@1 (select $stack@0 $sp@4)) (= (ControlFlow 0 27) 23)) inline$popToTmp2$1$Return_correct))))
(let ((inline$popToTmp2$1$Entry_correct  (and (=> (= (ControlFlow 0 28) (- 0 29)) (> $sp@3 0)) (=> (> $sp@3 0) (=> (= (ControlFlow 0 28) 27) inline$popToTmp2$1$anon0_correct)))))
(let ((inline$popToTmp1$1$Return_correct  (and (=> (= (ControlFlow 0 30) (- 0 33)) (= $sp@3 (- $sp@2 1))) (=> (= $sp@3 (- $sp@2 1)) (and (=> (= (ControlFlow 0 30) (- 0 32)) (= $tmp1@1 (select $stack@0 (- $sp@2 1)))) (=> (= $tmp1@1 (select $stack@0 (- $sp@2 1))) (and (=> (= (ControlFlow 0 30) (- 0 31)) (<= 0 $sp@3)) (=> (<= 0 $sp@3) (=> (= (ControlFlow 0 30) 28) inline$popToTmp2$1$Entry_correct)))))))))
(let ((inline$popToTmp1$1$anon0_correct  (=> (= $sp@3 (- $sp@2 1)) (=> (and (= $tmp1@1 (select $stack@0 $sp@3)) (= (ControlFlow 0 34) 30)) inline$popToTmp1$1$Return_correct))))
(let ((inline$popToTmp1$1$Entry_correct  (and (=> (= (ControlFlow 0 35) (- 0 36)) (> $sp@2 0)) (=> (> $sp@2 0) (=> (= (ControlFlow 0 35) 34) inline$popToTmp1$1$anon0_correct)))))
(let ((inline$SW_i32_add$1$Entry_correct  (and (=> (= (ControlFlow 0 37) (- 0 42)) (>= $sp@2 2)) (=> (>= $sp@2 2) (and (=> (= (ControlFlow 0 37) (- 0 41)) (is-I32 (select $stack@0 (- $sp@2 1)))) (=> (is-I32 (select $stack@0 (- $sp@2 1))) (and (=> (= (ControlFlow 0 37) (- 0 40)) (is-I32 (select $stack@0 (- $sp@2 2)))) (=> (is-I32 (select $stack@0 (- $sp@2 2))) (and (=> (= (ControlFlow 0 37) (- 0 39)) (is_u32 (|value_i32#I32| (select $stack@0 (- $sp@2 2))))) (=> (is_u32 (|value_i32#I32| (select $stack@0 (- $sp@2 2)))) (and (=> (= (ControlFlow 0 37) (- 0 38)) (is_u32 (|value_i32#I32| (select $stack@0 (- $sp@2 1))))) (=> (is_u32 (|value_i32#I32| (select $stack@0 (- $sp@2 1)))) (=> (= (ControlFlow 0 37) 35) inline$popToTmp1$1$Entry_correct)))))))))))))
(let ((anon0$1_correct  (=> (and (>= $sp@2 2) (is-I32 (select $stack@0 (- $sp@2 1)))) (=> (and (and (is-I32 (select $stack@0 (- $sp@2 2))) (is_u32 (|value_i32#I32| (select $stack@0 (- $sp@2 2))))) (and (is_u32 (|value_i32#I32| (select $stack@0 (- $sp@2 1)))) (= (ControlFlow 0 43) 37))) inline$SW_i32_add$1$Entry_correct))))
(let ((inline$SW_i32_add$0$Return_correct  (and (=> (= (ControlFlow 0 44) (- 0 48)) (= $sp@2 (+ $sp (- 0 1)))) (=> (= $sp@2 (+ $sp (- 0 1))) (and (=> (= (ControlFlow 0 44) (- 0 47)) (= $tmp1@0 (select $stack (- $sp 1)))) (=> (= $tmp1@0 (select $stack (- $sp 1))) (and (=> (= (ControlFlow 0 44) (- 0 46)) (= $tmp2@0 (select $stack (- $sp 2)))) (=> (= $tmp2@0 (select $stack (- $sp 2))) (and (=> (= (ControlFlow 0 44) (- 0 45)) (= $stack@0 (store $stack (- $sp 2) (I32 (to_u32 (+ (|value_i32#I32| (select $stack (- $sp 2))) (|value_i32#I32| (select $stack (- $sp 1))))))))) (=> (= $stack@0 (store $stack (- $sp 2) (I32 (to_u32 (+ (|value_i32#I32| (select $stack (- $sp 2))) (|value_i32#I32| (select $stack (- $sp 1)))))))) (=> (= (ControlFlow 0 44) 43) anon0$1_correct)))))))))))
(let ((inline$push$0$Return_correct  (and (=> (= (ControlFlow 0 49) (- 0 52)) (= $sp@2 (+ $sp@1 1))) (=> (= $sp@2 (+ $sp@1 1)) (and (=> (= (ControlFlow 0 49) (- 0 51)) (= $stack@0 (store $stack $sp@1 inline$push$0$val@0))) (=> (= $stack@0 (store $stack $sp@1 inline$push$0$val@0)) (and (=> (= (ControlFlow 0 49) (- 0 50)) (<= 0 $sp@2)) (=> (<= 0 $sp@2) (=> (= (ControlFlow 0 49) 44) inline$SW_i32_add$0$Return_correct)))))))))
(let ((inline$push$0$anon0_correct  (=> (= $stack@0 (store $stack $sp@1 inline$push$0$val@0)) (=> (and (= $sp@2 (+ $sp@1 1)) (= (ControlFlow 0 53) 49)) inline$push$0$Return_correct))))
(let ((inline$push$0$Entry_correct  (=> (= inline$push$0$val@0 (I32 (to_u32 (+ (|value_i32#I32| $tmp2@0) (|value_i32#I32| $tmp1@0))))) (and (=> (= (ControlFlow 0 54) (- 0 55)) (<= 0 $sp@1)) (=> (<= 0 $sp@1) (=> (= (ControlFlow 0 54) 53) inline$push$0$anon0_correct))))))
(let ((inline$SW_i32_add$0$anon0$2_correct  (and (=> (= (ControlFlow 0 56) (- 0 60)) (is-I32 $tmp1@0)) (=> (is-I32 $tmp1@0) (and (=> (= (ControlFlow 0 56) (- 0 59)) (is-I32 $tmp2@0)) (=> (is-I32 $tmp2@0) (and (=> (= (ControlFlow 0 56) (- 0 58)) (is_u32 (|value_i32#I32| $tmp2@0))) (=> (is_u32 (|value_i32#I32| $tmp2@0)) (and (=> (= (ControlFlow 0 56) (- 0 57)) (is_u32 (|value_i32#I32| $tmp1@0))) (=> (is_u32 (|value_i32#I32| $tmp1@0)) (=> (= (ControlFlow 0 56) 54) inline$push$0$Entry_correct)))))))))))
(let ((inline$popToTmp2$0$Return_correct  (and (=> (= (ControlFlow 0 61) (- 0 64)) (= $sp@1 (- $sp@0 1))) (=> (= $sp@1 (- $sp@0 1)) (and (=> (= (ControlFlow 0 61) (- 0 63)) (= $tmp2@0 (select $stack (- $sp@0 1)))) (=> (= $tmp2@0 (select $stack (- $sp@0 1))) (and (=> (= (ControlFlow 0 61) (- 0 62)) (<= 0 $sp@1)) (=> (<= 0 $sp@1) (=> (= (ControlFlow 0 61) 56) inline$SW_i32_add$0$anon0$2_correct)))))))))
(let ((inline$popToTmp2$0$anon0_correct  (=> (= $sp@1 (- $sp@0 1)) (=> (and (= $tmp2@0 (select $stack $sp@1)) (= (ControlFlow 0 65) 61)) inline$popToTmp2$0$Return_correct))))
(let ((inline$popToTmp2$0$Entry_correct  (and (=> (= (ControlFlow 0 66) (- 0 67)) (> $sp@0 0)) (=> (> $sp@0 0) (=> (= (ControlFlow 0 66) 65) inline$popToTmp2$0$anon0_correct)))))
(let ((inline$popToTmp1$0$Return_correct  (and (=> (= (ControlFlow 0 68) (- 0 71)) (= $sp@0 (- $sp 1))) (=> (= $sp@0 (- $sp 1)) (and (=> (= (ControlFlow 0 68) (- 0 70)) (= $tmp1@0 (select $stack (- $sp 1)))) (=> (= $tmp1@0 (select $stack (- $sp 1))) (and (=> (= (ControlFlow 0 68) (- 0 69)) (<= 0 $sp@0)) (=> (<= 0 $sp@0) (=> (= (ControlFlow 0 68) 66) inline$popToTmp2$0$Entry_correct)))))))))
(let ((inline$popToTmp1$0$anon0_correct  (=> (= $sp@0 (- $sp 1)) (=> (and (= $tmp1@0 (select $stack $sp@0)) (= (ControlFlow 0 72) 68)) inline$popToTmp1$0$Return_correct))))
(let ((inline$popToTmp1$0$Entry_correct  (and (=> (= (ControlFlow 0 73) (- 0 74)) (> $sp 0)) (=> (> $sp 0) (=> (= (ControlFlow 0 73) 72) inline$popToTmp1$0$anon0_correct)))))
(let ((inline$SW_i32_add$0$Entry_correct  (and (=> (= (ControlFlow 0 75) (- 0 80)) (>= $sp 2)) (=> (>= $sp 2) (and (=> (= (ControlFlow 0 75) (- 0 79)) (is-I32 (select $stack (- $sp 1)))) (=> (is-I32 (select $stack (- $sp 1))) (and (=> (= (ControlFlow 0 75) (- 0 78)) (is-I32 (select $stack (- $sp 2)))) (=> (is-I32 (select $stack (- $sp 2))) (and (=> (= (ControlFlow 0 75) (- 0 77)) (is_u32 (|value_i32#I32| (select $stack (- $sp 2))))) (=> (is_u32 (|value_i32#I32| (select $stack (- $sp 2)))) (and (=> (= (ControlFlow 0 75) (- 0 76)) (is_u32 (|value_i32#I32| (select $stack (- $sp 1))))) (=> (is_u32 (|value_i32#I32| (select $stack (- $sp 1)))) (=> (= (ControlFlow 0 75) 73) inline$popToTmp1$0$Entry_correct)))))))))))))
(let ((anon0_correct  (=> (and (>= $sp 2) (is-I32 (select $stack (- $sp 1)))) (=> (and (and (is-I32 (select $stack (- $sp 2))) (is_u32 (|value_i32#I32| (select $stack (- $sp 2))))) (and (is_u32 (|value_i32#I32| (select $stack (- $sp 1)))) (= (ControlFlow 0 81) 75))) inline$SW_i32_add$0$Entry_correct))))
anon0_correct))))))))))))))))))))))))))))
))
(check-sat)
(get-info :reason-unknown)
