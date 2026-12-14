-- Values read by lua_numbers_test.cc.
--
-- Lua 5.4 integers are 64 bit. The ones above 2^53 cannot be represented by a double, so they must
-- reach the CCI configuration without going through one.

-- 0x1122334455667788 as a double is 0x1122334455667800
big_hex = 0x1122334455667788
big_dec = 1234605616436508552 -- the same value, in decimal

-- 2^53 + 1 is the first integer a double cannot represent (it would become 2^53)
first_inexact = 9007199254740993

-- 2^63 - 1 as a double is 2^63
max_i64 = 0x7fffffffffffffff

-- small values, and the limits of the signed range
small = 42
negative = -42
min_i64 = -0x7fffffffffffffff - 1
big_negative = -0x1122334455667788

-- nested tables are flattened to `<table>.<key>`
blk = { regs = { reset = 0x1122334455667788; }; }

-- Lua floats are doubles, even when the value is whole (`^`, exponents, decimal points and `/`
-- always give a float)
float_integral = 2^32
float_exp = 1e3
float_point = 4.0
fraction = 1.5

div_float = 8 / 2           -- the float 4.0
div_fraction = 7 / 2        -- the float 3.5
idiv = 8 // 2               -- the integer 4
idiv_floor = 7 // 2         -- the integer 3, rounded down
idiv_negative = -7 // 2     -- the integer -4, rounded down (not towards zero)
idiv_float = 7.0 // 2       -- the float 3.0 (a float operand gives a float)

-- Above 2^53 only `//` is exact: `/` converts to a double first, which rounds.
idiv_big = 0x1122334455667788 // 2
div_big = 0x1122334455667788 / 2

-- hexadecimal literals wrap around modulo 2^64 in Lua, so this is the integer -1
wrapped = 0xffffffffffffffff

-- Lua has no unsigned integers, so a value with bit 63 set (`wrapped` above) is a negative int64 in
-- the configuration, which a uint64_t parameter can't be set from. u64() makes it an unsigned
-- integer.
u64_max = u64(0xffffffffffffffff)
u64_msb = u64(0x8000000000000000)
u64_small = u64(42)               -- fits a signed integer too
u64_from_negative = u64(-1)       -- the same bits as 0xffffffffffffffff
u64_decimal = u64("18446744073709551615") -- as a literal this is a float, lossy and inexact
u64_hex_string = u64("0x8000000000000001")

-- Arithmetic on a u64 is unsigned, wraps modulo 2^64 and gives a u64. A plain integer operand counts
-- as its bit pattern (-1 is 0xffffffffffffffff). Floats are an error, and so is `/` (use `//`).
u64_add = u64(0xffff000000000000) + 0x1000
u64_add_lhs = 0x1000 + u64(0xffff000000000000)
u64_add_wrap = u64(0xffffffffffffffff) + 2
u64_sub_wrap = u64(0) - 1
u64_mul_wrap = u64(0x4000000000000001) * 4
u64_idiv = u64(0xffffffffffffffff) // 2     -- 0x7fffffffffffffff, signed it would be -1 // 2 = -1
u64_mod = u64(0xffffffffffffffff) % 10      -- 5, signed it would be -1 % 10 = 9
u64_and = u64(0xffffffffffffffff) & 0xff00
u64_or = u64(0x8000000000000000) | 1
u64_xor = u64(0xffffffffffffffff) ~ 0xff
u64_shl = u64(1) << 63
u64_shr = u64(0x8000000000000000) >> 63     -- logical, not arithmetic: 1, signed it would be -1
u64_shr_negative = u64(1) >> -63            -- a negative count shifts the other way
u64_shl_big = u64(1) << 64                  -- 0
u64_neg = -u64(1)
u64_bnot = ~u64(0)
u64_chain = (u64(0xffff000000000000) | 0x1000) & ~u64(0xff) -- bits 63..48 and bit 12

-- comparison is unsigned too
u64_gt = u64(0xffffffffffffffff) > 5
u64_lt = u64(1) < u64(0xffffffffffffffff)
u64_le = u64(7) <= 7
u64_eq = u64(7) == u64(7)
u64_ne = u64(7) ~= u64(8)
-- Lua doesn't ask a u64 when it is compared with a plain integer (different types): never equal
u64_eq_integer = u64(7) == 7
-- the same value as a plain integer is negative and the comparison signed
signed_gt = 0xffffffffffffffff > 5

u64_blk = { regs = { mask = u64(0xffffffffffffffff); }; }
u64_list = { u64(0xffffffffffffffff), 1 }

-- GET() gives a u64 for an unsigned value above 2^63 - 1 (a plain Lua integer would be negative), so
-- it can be calculated with and written back unsigned. Smaller values are plain integers.
-- The test sets get_in_big and get_in_small before reading this file.
get_big = GET("get_in_big")
get_big_type = type(GET("get_in_big"))
get_big_sub = GET("get_in_big") - 0xff
get_small = GET("get_in_small")
get_small_type = math.type(GET("get_in_small"))
