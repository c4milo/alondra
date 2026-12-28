# Integers of any size, and floats.

print(7 + 2, 7 - 2, 7 * 2, -7)
#> 9 5 14 -7

# `/` always gives a float. `//` rounds down, and `%` gives the remainder, with the sign of the divisor.
print(7 / 2, 7 // 2, 7 % 2)
#> 3.5 3 1
print(-7 // 2, -7 % 2, 7 % -2)
#> -4 1 -1

# An integer does not overflow. It can have up to 32,768 bits, and `<<` shifts by at most 512.
print(1 << 100)
#> 1267650600228229401496703205376
print(99999999999 * 99999999999)
#> 9999999999800000000001

# Hexadecimal, octal and binary literals.
print(0xff, 0o755, 0b1010)
#> 255 493 10

# Bits: and, or, exclusive or, not, and the shifts.
print(6 & 3, 6 | 3, 6 ^ 3, ~6, 1 << 4, 256 >> 4)
#> 2 7 5 -7 16 16

# A float has a point or an exponent. An integer and a float together give a float.
print(1.5, 1e3, .5, 1 + 0.5, 3.0, 1e100)
#> 1.5 1000.0 0.5 1.5 3.0 1e+100
print(float("inf"), float("-inf"), float("nan"))
#> +inf -inf nan
print(7.5 // 2, 7.5 % 2, 0.1 + 0.2)
#> 3.0 1.5 0.30000000000000004

# `int` truncates a float toward zero. It reads text in a base from 2 to 36. Base 0 takes the base from the prefix.
print(int(3.9), int(-3.9), int("42"), int("ff", 16), int("0b101", 0), int(True))
#> 3 -3 42 255 5 1
print(float(3), float("2.5"), str(42) + "!")
#> 3.0 2.5 42!

print(abs(-3), abs(-2.5), min(3, 1, 2), max([3, 1, 2]))
#> 3 2.5 1 3

# An augmented assignment, such as `+=`, updates a variable.
def total(values):
    result = 0
    for value in values:
        result += value
    result *= 10
    result -= 1
    result //= 2
    return result

print(total([1, 2, 3]))
#> 29

# `math.round` gives a float, as math.star shows. This function gives an integer.
def round_to_int(x):
    return int(x + 0.5) if x >= 0 else int(x - 0.5)

print(round_to_int(2.5), round_to_int(2.4), round_to_int(-2.6))
#> 3 2 -3
