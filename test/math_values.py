#!/usr/bin/env python3
"""Writes test/math_values.txt: calls of the functions of `math` with the float nearest to each exact result.

Usage: python3 test/math_values.py <calls of each function> > test/math_values.txt

It needs mpmath. Each line has the name of a function, its arguments, and the result. The floats are in hexadecimal.
"""

import math
import random
import struct
import sys

import mpmath
from mpmath import mpf

mpmath.mp.prec = 300
random.seed(1)


def nearest(exact):
    """The float nearest to a number, also below the smallest normal float, where `float(exact)` can round twice."""
    if exact == 0:
        return 0.0
    exponent = max(mpmath.frexp(exact)[1] - 53, -1074)
    whole = int(mpmath.nint(mpmath.ldexp(exact, -exponent)))
    try:
        return math.ldexp(whole, exponent) if whole else math.copysign(0.0, exact)
    except OverflowError:
        return math.copysign(math.inf, exact)


def anywhere():
    """A finite float with any exponent."""
    while True:
        number = struct.unpack("<d", struct.pack("<Q", random.getrandbits(64)))[0]
        if math.isfinite(number):
            return number


def up_to(limit):
    return lambda: random.uniform(-limit, limit)


def near_zero():
    return random.uniform(-1, 1) * 2.0 ** random.randint(-60, 0)


def one_of(*sources):
    return lambda: random.choice(sources)()


def positive(source):
    return lambda: abs(source())


angle = one_of(anywhere, up_to(10), near_zero)
ratio = one_of(up_to(1), near_zero)
point = one_of(anywhere, up_to(5))

FUNCTIONS = {
    "acos": (mpmath.acos, ratio),
    "acosh": (mpmath.acosh, lambda: 1 + abs(angle())),
    "asin": (mpmath.asin, ratio),
    "asinh": (mpmath.asinh, angle),
    "atan": (mpmath.atan, angle),
    "atan2": (mpmath.atan2, point, point),
    "atanh": (mpmath.atanh, ratio),
    "cos": (mpmath.cos, angle),
    "cosh": (mpmath.cosh, one_of(up_to(711), up_to(2))),
    "degrees": (lambda x: x * 180 / mpmath.mp.pi, up_to(1000)),
    "exp": (mpmath.exp, one_of(up_to(750), ratio)),
    "gamma": (mpmath.gamma, one_of(up_to(172), up_to(4), near_zero)),
    "hypot": (mpmath.hypot, point, point),
    "log": (mpmath.log, positive(one_of(anywhere, up_to(3)))),
    "pow": (mpmath.power, positive(up_to(50)), up_to(100)),
    "radians": (lambda x: x * mpmath.mp.pi / 180, up_to(1000)),
    "sin": (mpmath.sin, angle),
    "sinh": (mpmath.sinh, one_of(up_to(711), up_to(2), near_zero)),
    "tan": (mpmath.tan, angle),
    "tanh": (mpmath.tanh, one_of(up_to(25), near_zero)),
}
# Python's functions for these are exact.
EXACT = {"mod": math.fmod, "remainder": math.remainder}
# Each power lies in the middle between two floats, where the smallest error of a calculation shows.
HALFWAY = [(40.0, 23.0), (-36.0, 17.0), (-12.0, 34.0), (-24.0, 34.0)]


def write(name, arguments, result):
    print(name, *(number.hex() for number in (*arguments, result)))


for name, (function, *sources) in FUNCTIONS.items():
    for _ in range(int(sys.argv[1])):
        arguments = [source() for source in sources]
        write(name, arguments, nearest(function(*map(mpf, arguments))))
for name, function in EXACT.items():
    for _ in range(int(sys.argv[1])):
        arguments = (anywhere(), anywhere())
        write(name, arguments, function(*arguments))
for arguments in HALFWAY:
    write("pow", arguments, nearest(mpmath.power(*map(mpf, arguments))))
