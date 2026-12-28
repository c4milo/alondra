# Tests of Starlark 'float'
# option:set

load("verify.star", "verify")

# TODO(adonovan): more tests:
# - precision
# - limits

# type
verify.eq(type(0.0), "float")

# truth
verify.true(123.0)
verify.true(-1.0)
verify.true(not 0.0)
verify.true(-1.0e-45)
verify.true(float("NaN"))

# not iterable
verify.fails(lambda: len(0.0), 'has no len')
verify.fails(lambda: [x for x in 0.0], 'float value is not iterable')

# literals
verify.eq(type(1.234), "float")
verify.eq(type(1e10), "float")
verify.eq(type(1e+10), "float")
verify.eq(type(1e-10), "float")
verify.eq(type(1.234e10), "float")
verify.eq(type(1.234e+10), "float")
verify.eq(type(1.234e-10), "float")

# int/float equality
verify.eq(0.0, 0)
verify.eq(0, 0.0)
verify.eq(1.0, 1)
verify.eq(1, 1.0)
verify.true(1.23e45 != 1229999999999999973814869011019624571608236031)
verify.true(1.23e45 == 1229999999999999973814869011019624571608236032)
verify.true(1.23e45 != 1229999999999999973814869011019624571608236033)
verify.true(1229999999999999973814869011019624571608236031 != 1.23e45)
verify.true(1229999999999999973814869011019624571608236032 == 1.23e45)
verify.true(1229999999999999973814869011019624571608236033 != 1.23e45)

# loss of precision
p53 = 1<<53
verify.eq(float(p53-1), p53-1)
verify.eq(float(p53+0), p53+0)
verify.eq(float(p53+1), p53+0) #
verify.eq(float(p53+2), p53+2)
verify.eq(float(p53+3), p53+4) #
verify.eq(float(p53+4), p53+4)
verify.eq(float(p53+5), p53+4) #
verify.eq(float(p53+6), p53+6)
verify.eq(float(p53+7), p53+8) #
verify.eq(float(p53+8), p53+8)

# Regression test for https://github.com/google/starlark-go/issues/375.
maxint64 = (1<<63)-1
verify.eq(int(float(maxint64)), 9223372036854775808)

verify.true(float(p53+1) != p53+1) # comparisons are exact
verify.eq(float(p53+1) - (p53+1), 0) # arithmetic entails rounding

verify.fails(lambda: {123.0: "f", 123: "i"}, "duplicate key: 123")

# equal int/float values have same hash
d = {123.0: "x"}
d[123] = "y"
verify.eq(len(d), 1)
verify.eq(d[123.0], "y")

# literals (mostly covered by scanner tests)
verify.eq(str(0.), "0.0")
verify.eq(str(.0), "0.0")
verify.true(5.0 != 4.999999999999999)
verify.eq(5.0, 4.9999999999999999) # both literals denote 5.0
verify.eq(1.23e45, 1.23 * 1000000000000000000000000000000000000000000000)
verify.eq(str(1.23e-45 - (1.23 / 1000000000000000000000000000000000000000000000)), "-1.5557538194652854e-61")

nan = float("NaN")
inf = float("+Inf")
neginf = float("-Inf")
negzero = (-1e-323 / 10)

# -- arithmetic --

# +float, -float
verify.eq(+(123.0), 123.0)
verify.eq(-(123.0), -123.0)
verify.eq(-(-(123.0)), 123.0)
verify.eq(+(inf), inf)
verify.eq(-(inf), neginf)
verify.eq(-(neginf), inf)
verify.eq(str(-(nan)), "nan")
# +
verify.eq(1.2e3 + 5.6e7, 5.60012e+07)
verify.eq(1.2e3 + 1, 1201)
verify.eq(1 + 1.2e3, 1201)
verify.eq(str(1.2e3 + nan), "nan")
verify.eq(inf + 0, inf)
verify.eq(inf + 1, inf)
verify.eq(inf + inf, inf)
verify.eq(str(inf + neginf), "nan")
# -
verify.eq(1.2e3 - 5.6e7, -5.59988e+07)
verify.eq(1.2e3 - 1, 1199)
verify.eq(1 - 1.2e3, -1199)
verify.eq(str(1.2e3 - nan), "nan")
verify.eq(inf - 0, inf)
verify.eq(inf - 1, inf)
verify.eq(str(inf - inf), "nan")
verify.eq(inf - neginf, inf)
# *
verify.eq(1.5e6 * 2.2e3, 3.3e9)
verify.eq(1.5e6 * 123, 1.845e+08)
verify.eq(123 * 1.5e6, 1.845e+08)
verify.eq(str(1.2e3 * nan), "nan")
verify.eq(str(inf * 0), "nan")
verify.eq(inf * 1, inf)
verify.eq(inf * inf, inf)
verify.eq(inf * neginf, neginf)
# %
verify.eq(100.0 % 7.0, 2)
verify.eq(100.0 % -7.0, -5) # NB: different from Go / Java
verify.eq(-100.0 % 7.0, 5) # NB: different from Go / Java
verify.eq(-100.0 % -7.0, -2)
verify.eq(-100.0 % 7, 5)
verify.eq(100 % 7.0, 2)
verify.eq(str(1.2e3 % nan), "nan")
verify.eq(str(inf % 1), "nan")
verify.eq(str(inf % inf), "nan")
verify.eq(str(inf % neginf), "nan")
# /
verify.eq(str(100.0 / 7.0), "14.285714285714286")
verify.eq(str(100 / 7.0), "14.285714285714286")
verify.eq(str(100.0 / 7), "14.285714285714286")
verify.eq(str(100.0 / nan), "nan")
# //
verify.eq(100.0 // 7.0, 14)
verify.eq(100 // 7.0, 14)
verify.eq(100.0 // 7, 14)
verify.eq(100.0 // -7.0, -15)
verify.eq(100 // -7.0, -15)
verify.eq(100.0 // -7, -15)
verify.eq(str(1 // neginf), "-0.0")
verify.eq(str(100.0 // nan), "nan")

# addition
verify.eq(0.0 + 1.0, 1.0)
verify.eq(1.0 + 1.0, 2.0)
verify.eq(1.25 + 2.75, 4.0)
verify.eq(5.0 + 7.0, 12.0)
verify.eq(5.1 + 7, 12.1)  # float + int
verify.eq(7 + 5.1, 12.1)  # int + float

# subtraction
verify.eq(5.0 - 7.0, -2.0)
verify.eq(5.1 - 7.1, -2.0)
verify.eq(5.5 - 7, -1.5)
verify.eq(5 - 7.5, -2.5)
verify.eq(0.0 - 1.0, -1.0)

# multiplication
verify.eq(5.0 * 7.0, 35.0)
verify.eq(5.5 * 2.5, 13.75)
verify.eq(5.5 * 7, 38.5)
verify.eq(5 * 7.1, 35.5)

# real division (like Python 3)
# The / operator is available only when the 'fp' dialect option is enabled.
verify.eq(100.0 / 8.0, 12.5)
verify.eq(100.0 / -8.0, -12.5)
verify.eq(-100.0 / 8.0, -12.5)
verify.eq(-100.0 / -8.0, 12.5)
verify.eq(98.0 / 8.0, 12.25)
verify.eq(98.0 / -8.0, -12.25)
verify.eq(-98.0 / 8.0, -12.25)
verify.eq(-98.0 / -8.0, 12.25)
verify.eq(2.5 / 2.0, 1.25)
verify.eq(2.5 / 2, 1.25)
verify.eq(5 / 4.0, 1.25)
verify.eq(5 / 4, 1.25)
verify.fails(lambda: 1.0 / 0, "floating-point division by zero")
verify.fails(lambda: 1.0 / 0.0, "floating-point division by zero")
verify.fails(lambda: 1 / 0.0, "floating-point division by zero")

# floored division
verify.eq(100.0 // 8.0, 12.0)
verify.eq(100.0 // -8.0, -13.0)
verify.eq(-100.0 // 8.0, -13.0)
verify.eq(-100.0 // -8.0, 12.0)
verify.eq(98.0 // 8.0, 12.0)
verify.eq(98.0 // -8.0, -13.0)
verify.eq(-98.0 // 8.0, -13.0)
verify.eq(-98.0 // -8.0, 12.0)
verify.eq(2.5 // 2.0, 1.0)
verify.eq(2.5 // 2, 1.0)
verify.eq(5 // 4.0, 1.0)
verify.eq(5 // 4, 1)
verify.eq(type(5 // 4), "int")
verify.fails(lambda: 1.0 // 0, "floored division by zero")
verify.fails(lambda: 1.0 // 0.0, "floored division by zero")
verify.fails(lambda: 1 // 0.0, "floored division by zero")

# remainder
verify.eq(100.0 % 8.0, 4.0)
verify.eq(100.0 % -8.0, -4.0)
verify.eq(-100.0 % 8.0, 4.0)
verify.eq(-100.0 % -8.0, -4.0)
verify.eq(98.0 % 8.0, 2.0)
verify.eq(98.0 % -8.0, -6.0)
verify.eq(-98.0 % 8.0, 6.0)
verify.eq(-98.0 % -8.0, -2.0)
verify.eq(2.5 % 2.0, 0.5)
verify.eq(2.5 % 2, 0.5)
verify.eq(5 % 4.0, 1.0)
verify.fails(lambda: 1.0 % 0, "floating-point modulo by zero")
verify.fails(lambda: 1.0 % 0.0, "floating-point modulo by zero")
verify.fails(lambda: 1 % 0.0, "floating-point modulo by zero")

# floats cannot be used as indices, even if integral
verify.fails(lambda: "abc"[1.0], "want int")
verify.fails(lambda: ["A", "B", "C"].insert(1.0, "D"), "want int")
verify.fails(lambda: range(3)[1.0], "got float, want int")

# -- comparisons --
# NaN
verify.true(nan == nan) # \
verify.true(nan >= nan) #  unlike Python
verify.true(nan <= nan) # /
verify.true(not (nan > nan))
verify.true(not (nan < nan))
verify.true(not (nan != nan)) # unlike Python
# Sort is stable: 0.0 and -0.0 are equal, but they are not permuted.
# Similarly 1 and 1.0.
verify.eq(
    str(sorted([inf, neginf, nan, 1e300, -1e300, 1.0, -1.0, 1, -1, 1e-300, -1e-300, 0, 0.0, negzero, 1e-300, -1e-300])),
    "[-inf, -1e+300, -1.0, -1, -1e-300, -1e-300, 0, 0.0, -0.0, 1e-300, 1e-300, 1.0, 1, 1e+300, +inf, nan]")

# Sort is stable, and its result contains no adjacent x, y such that y > x.
# Note: Python's reverse sort is unstable; see https://bugs.python.org/issue36095.
verify.eq(str(sorted([7, 3, nan, 1, 9])), "[1, 3, 7, 9, nan]")
verify.eq(str(sorted([7, 3, nan, 1, 9], reverse=True)), "[nan, 9, 7, 3, 1]")

# All NaN values compare equal. (Identical objects compare equal.)
nandict = {nan: 1}
nandict[nan] = 2
verify.eq(len(nandict), 1) # (same as Python)
verify.eq(nandict[nan], 2) # (same as Python)
verify.fails(lambda: {nan: 1, nan: 2}, "duplicate key: nan")

nandict[float('nan')] = 3 # a distinct NaN object
verify.eq(str(nandict), "{nan: 3}") # (Python: {nan: 2, nan: 3})

verify.eq(str({inf: 1, neginf: 2}), "{+inf: 1, -inf: 2}")

# zero
verify.eq(0.0, negzero)

# inf
verify.eq(+inf / +inf, nan)
verify.eq(+inf / -inf, nan)
verify.eq(-inf / +inf, nan)
verify.eq(0.0 / +inf, 0.0)
verify.eq(0.0 / -inf, 0.0)
verify.true(inf > -inf)
verify.eq(inf, -neginf)
# TODO(adonovan): verify inf > any finite number, etc.

# negative zero
negz = -0
verify.eq(negz, 0)

# min/max ordering with NaN (the greatest float value)
verify.eq(max([1, nan, 3]), nan)
verify.eq(max([nan, 2, 3]), nan)
verify.eq(min([1, nan, 3]), 1)
verify.eq(min([nan, 2, 3]), 2)

# float/float comparisons
fltmax = 1.7976931348623157e+308 # approx
fltmin = 4.9406564584124654e-324 # approx
verify.lt(-inf, -fltmax)
verify.lt(-fltmax, -1.0)
verify.lt(-1.0, -fltmin)
verify.lt(-fltmin, 0.0)
verify.lt(0, fltmin)
verify.lt(fltmin, 1.0)
verify.lt(1.0, fltmax)
verify.lt(fltmax, inf)

# int/float comparisons
verify.eq(0, 0.0)
verify.eq(1, 1.0)
verify.eq(-1, -1.0)
verify.ne(-1, -1.0 + 1e-7)
verify.lt(-2, -2 + 1e-15)

# int conversion (rounds towards zero)
verify.eq(int(100.1), 100)
verify.eq(int(100.0), 100)
verify.eq(int(99.9), 99)
verify.eq(int(-99.9), -99)
verify.eq(int(-100.0), -100)
verify.eq(int(-100.1), -100)
verify.eq(int(1e100), int("10000000000000000159028911097599180468360808563945281389781327557747838772170381060813469985856815104"))
verify.fails(lambda: int(inf), "cannot convert.*infinity")
verify.fails(lambda: int(nan), "cannot convert.*NaN")

# -- float() function --
verify.eq(float(), 0.0)
# float(bool)
verify.eq(float(False), 0.0)
verify.eq(float(True), 1.0)
# float(int)
verify.eq(float(0), 0.0)
verify.eq(float(1), 1.0)
verify.eq(float(123), 123.0)
verify.eq(float(123 * 1000000 * 1000000 * 1000000 * 1000000 * 1000000), 1.23e+32)
# float(float)
verify.eq(float(1.1), 1.1)
verify.fails(lambda: float(None), "want number or string")
verify.ne(False, 0.0) # differs from Python
verify.ne(True, 1.0)
# float(string)
verify.eq(float("1.1"), 1.1)
verify.fails(lambda: float("1.1abc"), "invalid float literal")
verify.fails(lambda: float("1e100.0"), "invalid float literal")
verify.fails(lambda: float("1e1000"), "floating-point number too large")
verify.eq(float("-1.1"), -1.1)
verify.eq(float("+1.1"), +1.1)
verify.eq(float("+Inf"), inf)
verify.eq(float("-Inf"), neginf)
verify.eq(float("NaN"), nan)
verify.eq(float("NaN"), nan)
verify.eq(float("+NAN"), nan)
verify.eq(float("-nan"), nan)
verify.eq(str(float("Inf")), "+inf")
verify.eq(str(float("+INF")), "+inf")
verify.eq(str(float("-inf")), "-inf")
verify.eq(str(float("+InFiniTy")), "+inf")
verify.eq(str(float("-iNFiniTy")), "-inf")
verify.fails(lambda: float("one point two"), "invalid float literal: one point two")
verify.fails(lambda: float("1.2.3"), "invalid float literal: 1.2.3")
verify.fails(lambda: float(123 << 500 << 500 << 50), "int too large to convert to float")
verify.fails(lambda: float(-123 << 500 << 500 << 50), "int too large to convert to float")
verify.fails(lambda: float(str(-123 << 500 << 500 << 50)), "floating-point number too large")

# -- implicit float(int) conversions --
verify.fails(lambda: (1<<500<<500<<500) + 0.0, "int too large to convert to float")
verify.fails(lambda: 0.0 + (1<<500<<500<<500), "int too large to convert to float")
verify.fails(lambda: (1<<500<<500<<500) - 0.0, "int too large to convert to float")
verify.fails(lambda: 0.0 - (1<<500<<500<<500), "int too large to convert to float")
verify.fails(lambda: (1<<500<<500<<500) * 1.0, "int too large to convert to float")
verify.fails(lambda: 1.0 * (1<<500<<500<<500), "int too large to convert to float")
verify.fails(lambda: (1<<500<<500<<500) / 1.0, "int too large to convert to float")
verify.fails(lambda: 1.0 / (1<<500<<500<<500), "int too large to convert to float")
verify.fails(lambda: (1<<500<<500<<500) // 1.0, "int too large to convert to float")
verify.fails(lambda: 1.0 // (1<<500<<500<<500), "int too large to convert to float")
verify.fails(lambda: (1<<500<<500<<500) % 1.0, "int too large to convert to float")
verify.fails(lambda: 1.0 % (1<<500<<500<<500), "int too large to convert to float")


# -- int function --
verify.eq(int(0.0), 0)
verify.eq(int(1.0), 1)
verify.eq(int(1.1), 1)
verify.eq(int(0.9), 0)
verify.eq(int(-1.1), -1.0)
verify.eq(int(-1.0), -1.0)
verify.eq(int(-0.9), 0.0)
verify.eq(int(1.23e+32), 123000000000000004979083645550592)
verify.eq(int(-1.23e-32), 0)
verify.eq(int(1.23e-32), 0)
verify.fails(lambda: int(float("+Inf")), "cannot convert float infinity to integer")
verify.fails(lambda: int(float("-Inf")), "cannot convert float infinity to integer")
verify.fails(lambda: int(float("NaN")), "cannot convert float NaN to integer")


# hash
# Check that equal float and int values have the same internal hash.
def checkhash():
  for a in [1.23e100, 1.23e10, 1.23e1, 1.23,
            1, 4294967295, 8589934591, 9223372036854775807]:
    for b in [a, -a, 1/a, -1/a]:
      f = float(b)
      i = int(b)
      if f == i:
        fh = {f: None}
        ih = {i: None}
        if fh != ih:
          verify.true(False, "{%v: None} != {%v: None}: hashes vary" % fh, ih)
checkhash()

# string formatting

# %d
verify.eq("%d" % 0, "0")
verify.eq("%d" % 0.0, "0")
verify.eq("%d" % 123, "123")
verify.eq("%d" % 123.0, "123")
verify.eq("%d" % 1.23e45, "1229999999999999973814869011019624571608236032")
# (see below for '%d' % NaN/Inf)
verify.eq("%d" % negzero, "0")
verify.fails(lambda: "%d" % float("NaN"), "cannot convert float NaN to integer")
verify.fails(lambda: "%d" % float("+Inf"), "cannot convert float infinity to integer")
verify.fails(lambda: "%d" % float("-Inf"), "cannot convert float infinity to integer")

# %e
verify.eq("%e" % 0, "0.000000e+00")
verify.eq("%e" % 0.0, "0.000000e+00")
verify.eq("%e" % 123, "1.230000e+02")
verify.eq("%e" % 123.0, "1.230000e+02")
verify.eq("%e" % 1.23e45, "1.230000e+45")
verify.eq("%e" % -1.23e-45, "-1.230000e-45")
verify.eq("%e" % nan, "nan")
verify.eq("%e" % inf, "+inf")
verify.eq("%e" % neginf, "-inf")
verify.eq("%e" % negzero, "-0.000000e+00")
verify.fails(lambda: "%e" % "123", "requires float, not str")
# %f
verify.eq("%f" % 0, "0.000000")
verify.eq("%f" % 0.0, "0.000000")
verify.eq("%f" % 123, "123.000000")
verify.eq("%f" % 123.0, "123.000000")
# Note: Starlark/Java emits 1230000000000000000000000000000000000000000000.000000. Why?
verify.eq("%f" % 1.23e45, "1229999999999999973814869011019624571608236032.000000")
verify.eq("%f" % -1.23e-45, "-0.000000")
verify.eq("%f" % nan, "nan")
verify.eq("%f" % inf, "+inf")
verify.eq("%f" % neginf, "-inf")
verify.eq("%f" % negzero, "-0.000000")
verify.fails(lambda: "%f" % "123", "requires float, not str")
# %g
verify.eq("%g" % 0, "0.0")
verify.eq("%g" % 0.0, "0.0")
verify.eq("%g" % 123, "123.0")
verify.eq("%g" % 123.0, "123.0")
verify.eq("%g" % 1.110, "1.11")
verify.eq("%g" % 1e5, "100000.0")
verify.eq("%g" % 1e6, "1e+06") # Note: threshold of scientific notation is 1e17 in Starlark/Java
verify.eq("%g" % 1.23e45, "1.23e+45")
verify.eq("%g" % -1.23e-45, "-1.23e-45")
verify.eq("%g" % nan, "nan")
verify.eq("%g" % inf, "+inf")
verify.eq("%g" % neginf, "-inf")
verify.eq("%g" % negzero, "-0.0")
# str uses %g
verify.eq(str(0.0), "0.0")
verify.eq(str(123.0), "123.0")
verify.eq(str(1.23e45), "1.23e+45")
verify.eq(str(-1.23e-45), "-1.23e-45")
verify.eq(str(nan), "nan")
verify.eq(str(inf), "+inf")
verify.eq(str(neginf), "-inf")
verify.eq(str(negzero), "-0.0")
verify.fails(lambda: "%g" % "123", "requires float, not str")

i0 = 1
f0 = 1.0
verify.eq(type(i0), "int")
verify.eq(type(f0), "float")

ops = {
    '+': lambda x, y: x + y,
    '-': lambda x, y: x - y,
    '*': lambda x, y: x * y,
    '/': lambda x, y: x / y,
    '//': lambda x, y: x // y,
    '%': lambda x, y: x % y,
}

# Check that if either argument is a float, so too is the result.
def checktypes():
  want = set("""
int + int = int
int + float = float
float + int = float
float + float = float
int - int = int
int - float = float
float - int = float
float - float = float
int * int = int
int * float = float
float * int = float
float * float = float
int / int = float
int / float = float
float / int = float
float / float = float
int // int = int
int // float = float
float // int = float
float // float = float
int % int = int
int % float = float
float % int = float
float % float = float
"""[1:].splitlines())
  for opname in ("+", "-", "*", "/", "%"):
    for x in [i0, f0]:
      for y in [i0, f0]:
        op = ops[opname]
        got = "%s %s %s = %s" % (type(x), opname, type(y), type(op(x, y)))
        verify.contains(want, got)
checktypes()
