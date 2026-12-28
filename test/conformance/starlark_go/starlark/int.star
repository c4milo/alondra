# Tests of Starlark 'int'

load("verify.star", "verify")

# basic arithmetic
verify.eq(0 - 1, -1)
verify.eq(0 + 1, +1)
verify.eq(1 + 1, 2)
verify.eq(5 + 7, 12)
verify.eq(5 * 7, 35)
verify.eq(5 - 7, -2)

# int boundaries
maxint64 = (1 << 63) - 1
minint64 = -1 << 63
maxint32 = (1 << 31) - 1
minint32 = -1 << 31
verify.eq(maxint64, 9223372036854775807)
verify.eq(minint64, -9223372036854775808)
verify.eq(maxint32, 2147483647)
verify.eq(minint32, -2147483648)

# truth
def truth():
    verify.true(not 0)
    for m in [1, maxint32]:  # Test small/big ranges
        verify.true(123 * m)
        verify.true(-1 * m)

truth()

# floored division
# (For real division, see float.star.)
def division():
    for m in [1, maxint32]:  # Test small/big ranges
        verify.eq((100 * m) // (7 * m), 14)
        verify.eq((100 * m) // (-7 * m), -15)
        verify.eq((-100 * m) // (7 * m), -15)  # NB: different from Go/Java
        verify.eq((-100 * m) // (-7 * m), 14)  # NB: different from Go/Java
        verify.eq((98 * m) // (7 * m), 14)
        verify.eq((98 * m) // (-7 * m), -14)
        verify.eq((-98 * m) // (7 * m), -14)
        verify.eq((-98 * m) // (-7 * m), 14)

division()

# remainder
def remainder():
    for m in [1, maxint32]:  # Test small/big ranges
        verify.eq((100 * m) % (7 * m), 2 * m)
        verify.eq((100 * m) % (-7 * m), -5 * m)  # NB: different from Go/Java
        verify.eq((-100 * m) % (7 * m), 5 * m)  # NB: different from Go/Java
        verify.eq((-100 * m) % (-7 * m), -2 * m)
        verify.eq((98 * m) % (7 * m), 0)
        verify.eq((98 * m) % (-7 * m), 0)
        verify.eq((-98 * m) % (7 * m), 0)
        verify.eq((-98 * m) % (-7 * m), 0)

remainder()

# compound assignment
def compound():
    x = 1
    x += 1
    verify.eq(x, 2)
    x -= 3
    verify.eq(x, -1)
    x *= 39
    verify.eq(x, -39)
    x //= 4
    verify.eq(x, -10)
    x /= -2
    verify.eq(x, 5)
    x %= 3
    verify.eq(x, 2)

    x = 2
    x &= 1
    verify.eq(x, 0)
    x |= 2
    verify.eq(x, 2)
    x ^= 3
    verify.eq(x, 1)
    x <<= 2
    verify.eq(x, 4)
    x >>= 2
    verify.eq(x, 1)

compound()

# int conversion
# See float.star for float-to-int conversions.
# We follow Python 3 here, but I can't see the method in its madness.
# int from bool/int/float
verify.fails(int, "missing argument")  # int()
verify.eq(int(False), 0)
verify.eq(int(True), 1)
verify.eq(int(3), 3)
verify.eq(int(3.1), 3)
verify.fails(lambda: int(3, base = 10), "non-string with explicit base")
verify.fails(lambda: int(True, 10), "non-string with explicit base")

# int from string, base implicitly 10
verify.eq(int("100000000000000000000"), 10000000000 * 10000000000)
verify.eq(int("-100000000000000000000"), -10000000000 * 10000000000)
verify.eq(int("123"), 123)
verify.eq(int("-123"), -123)
verify.eq(int("0123"), 123)  # not octal
verify.eq(int("-0123"), -123)
verify.fails(lambda: int("0x12"), "invalid literal with base 10")
verify.fails(lambda: int("-0x12"), "invalid literal with base 10")
verify.fails(lambda: int("0o123"), "invalid literal.*base 10")
verify.fails(lambda: int("-0o123"), "invalid literal.*base 10")

# int from string, explicit base
verify.eq(int("0"), 0)
verify.eq(int("00"), 0)
verify.eq(int("0", base = 10), 0)
verify.eq(int("00", base = 10), 0)
verify.eq(int("0", base = 8), 0)
verify.eq(int("00", base = 8), 0)
verify.eq(int("-0"), 0)
verify.eq(int("-00"), 0)
verify.eq(int("-0", base = 10), 0)
verify.eq(int("-00", base = 10), 0)
verify.eq(int("-0", base = 8), 0)
verify.eq(int("-00", base = 8), 0)
verify.eq(int("+0"), 0)
verify.eq(int("+00"), 0)
verify.eq(int("+0", base = 10), 0)
verify.eq(int("+00", base = 10), 0)
verify.eq(int("+0", base = 8), 0)
verify.eq(int("+00", base = 8), 0)
verify.eq(int("11", base = 9), 10)
verify.eq(int("-11", base = 9), -10)
verify.eq(int("10011", base = 2), 19)
verify.eq(int("-10011", base = 2), -19)
verify.eq(int("123", 8), 83)
verify.eq(int("-123", 8), -83)
verify.eq(int("0123", 8), 83)  # redundant zeros permitted
verify.eq(int("-0123", 8), -83)
verify.eq(int("00123", 8), 83)
verify.eq(int("-00123", 8), -83)
verify.eq(int("0o123", 8), 83)
verify.eq(int("-0o123", 8), -83)
verify.eq(int("123", 7), 66)  # 1*7*7 + 2*7 + 3
verify.eq(int("-123", 7), -66)
verify.eq(int("12", 16), 18)
verify.eq(int("-12", 16), -18)
verify.eq(int("0x12", 16), 18)
verify.eq(int("-0x12", 16), -18)
verify.eq(0x1000000000000001 * 0x1000000000000001, 0x1000000000000002000000000000001)
verify.eq(int("1010", 2), 10)
verify.eq(int("111111101", 2), 509)
verify.eq(int("0b0101", 0), 5)
verify.eq(int("0b0101", 2), 5) # prefix is redundant with explicit base
verify.eq(int("0b00000", 0), 0)
verify.eq(1111111111111111 * 1111111111111111, 1234567901234567654320987654321)
verify.fails(lambda: int("0x123", 8), "invalid literal.*base 8")
verify.fails(lambda: int("-0x123", 8), "invalid literal.*base 8")
verify.fails(lambda: int("0o123", 16), "invalid literal.*base 16")
verify.fails(lambda: int("-0o123", 16), "invalid literal.*base 16")
verify.fails(lambda: int("0x110", 2), "invalid literal.*base 2")

# Base prefix is honored only if base=0, or if the prefix matches the explicit base.
# See https://github.com/google/starlark-go/issues/337
verify.fails(lambda: int("0b0"), "invalid literal.*base 10")
verify.eq(int("0b0", 0), 0)
verify.eq(int("0b0", 2), 0)
verify.eq(int("0b0", 16), 0xb0)
verify.eq(int("0x0b0", 16), 0xb0)
verify.eq(int("0x0b0", 0), 0xb0)
verify.eq(int("0x0b0101", 16), 0x0b0101)

# int from string, auto detect base
verify.eq(int("123", 0), 123)
verify.eq(int("+123", 0), +123)
verify.eq(int("-123", 0), -123)
verify.eq(int("0x12", 0), 18)
verify.eq(int("+0x12", 0), +18)
verify.eq(int("-0x12", 0), -18)
verify.eq(int("0o123", 0), 83)
verify.eq(int("+0o123", 0), +83)
verify.eq(int("-0o123", 0), -83)
verify.fails(lambda: int("0123", 0), "invalid literal.*base 0")  # valid in Python 2.7
verify.fails(lambda: int("-0123", 0), "invalid literal.*base 0")

# github.com/google/starlark-go/issues/108
verify.fails(lambda: int("0Oxa", 8), "invalid literal with base 8: 0Oxa")

# follow-on bugs to issue 108
verify.fails(lambda: int("--4"), "invalid literal with base 10: --4")
verify.fails(lambda: int("++4"), "invalid literal with base 10: \\+\\+4")
verify.fails(lambda: int("+-4"), "invalid literal with base 10: \\+-4")
verify.fails(lambda: int("0x-4", 16), "invalid literal with base 16: 0x-4")

# bitwise union (int|int), intersection (int&int), XOR (int^int), unary not (~int),
# left shift (int<<int), and right shift (int>>int).
# TODO(adonovan): this is not yet in the Starlark spec,
# but there is consensus that it should be.
verify.eq(1 | 2, 3)
verify.eq(3 | 6, 7)
verify.eq((1 | 2) & (2 | 4), 2)
verify.eq(1 ^ 2, 3)
verify.eq(2 ^ 2, 0)
verify.eq(1 | 0 ^ 1, 1)  # check | and ^ operators precedence
verify.eq(~1, -2)
verify.eq(~(-2), 1)
verify.eq(~0, -1)
verify.eq(1 << 2, 4)
verify.eq(2 >> 1, 1)
verify.fails(lambda: 2 << -1, "negative shift count")
verify.fails(lambda: 1 << (1 << 40), "shift count too large")

# comparisons
# TODO(adonovan): test: < > == != etc
def comparisons():
    for m in [1, maxint32 / 2, maxint32]:  # Test small/big ranges
        verify.lt(-2 * m, -1 * m)
        verify.lt(-1 * m, 0 * m)
        verify.lt(0 * m, 1 * m)
        verify.lt(1 * m, 2 * m)
        verify.true(2 * m >= 2 * m)
        verify.true(2 * m > 1 * m)
        verify.true(1 * m >= 1 * m)
        verify.true(1 * m > 0 * m)
        verify.true(0 * m >= 0 * m)
        verify.true(0 * m > -1 * m)
        verify.true(-1 * m >= -1 * m)
        verify.true(-1 * m > -2 * m)

comparisons()

# precision
verify.eq(str(maxint64), "9223372036854775807")
verify.eq(str(maxint64 + 1), "9223372036854775808")
verify.eq(str(minint64), "-9223372036854775808")
verify.eq(str(minint64 - 1), "-9223372036854775809")
verify.eq(str(minint64 * minint64), "85070591730234615865843651857942052864")
verify.eq(str(maxint32 + 1), "2147483648")
verify.eq(str(minint32 - 1), "-2147483649")
verify.eq(str(minint32 * minint32), "4611686018427387904")
verify.eq(str(minint32 | maxint32), "-1")
verify.eq(str(minint32 & minint32), "-2147483648")
verify.eq(str(minint32 ^ maxint32), "-1")
verify.eq(str(minint32 // -1), "2147483648")

# string formatting
verify.eq("%o %x %d" % (0o755, 0xDEADBEEF, 42), "755 deadbeef 42")
nums = [-95, -1, 0, +1, +95]
verify.eq(" ".join(["%o" % x for x in nums]), "-137 -1 0 1 137")
verify.eq(" ".join(["%d" % x for x in nums]), "-95 -1 0 1 95")
verify.eq(" ".join(["%i" % x for x in nums]), "-95 -1 0 1 95")
verify.eq(" ".join(["%x" % x for x in nums]), "-5f -1 0 1 5f")
verify.eq(" ".join(["%X" % x for x in nums]), "-5F -1 0 1 5F")
verify.eq("%o %x %d" % (123, 123, 123), "173 7b 123")
verify.eq("%o %x %d" % (123.1, 123.1, 123.1), "173 7b 123")  # non-int operands are acceptable
verify.fails(lambda: "%d" % True, "cannot convert bool to int")
