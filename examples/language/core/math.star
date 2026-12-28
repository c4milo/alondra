# `math` has the functions and the names of the module in starlark-go. The host of this example defines it, and another
# host can leave it out.

print(math.pi, math.e)
#> 3.141592653589793 2.718281828459045
print(math.sqrt(2), math.pow(2, 0.5), math.hypot(3, 4))
#> 1.4142135623730951 1.4142135623730951 5.0

# `ceil` and `floor` give an integer. `round` gives a float, and rounds a half away from zero.
print(math.ceil(2.1), math.floor(-2.1), math.round(2.5), math.round(-2.5))
#> 3 -3 3.0 -3.0

# `log` takes a base as its second argument. Without one, it is the natural logarithm.
print(math.exp(1), math.log(10), math.log(1024, 2))
#> 2.718281828459045 2.302585092994046 10.0

# Angles are in radians.
print(math.degrees(math.pi), math.radians(180))
#> 180.0 3.141592653589793
print(math.sin(math.radians(30)), math.cos(0), math.atan2(1, 1))
#> 0.5 1.0 0.7853981633974483

# `mod` has the sign of the first number, `%` has the sign of the second, and `remainder` uses the nearest multiple.
print(math.mod(-7, 3), -7.0 % 3, math.remainder(-7, 3), math.fabs(-7))
#> -1.0 2.0 -1.0 7.0

# How many servers a load needs, with a fifth to spare.
def servers(requests, capacity):
    return math.ceil(requests * 1.2 / capacity)

print(servers(1000, 170))
#> 8
