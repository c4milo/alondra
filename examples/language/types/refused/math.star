# The functions of `math` give a float, except `ceil` and `floor`. A float is not an integer.
def columns(count: int) -> int:
    return math.sqrt(count)

#> types/refused/math.star:3:21: the result of columns: got float, want int
