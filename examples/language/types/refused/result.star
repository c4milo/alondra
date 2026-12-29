# Each way through a function must return its type. Here, an unknown size has no `return`.

def gigabytes(size: str) -> int:
    if size == "small":
        return 1
    if size == "large":
        return 8

#> types/refused/result.star:3:1: gigabytes can end without a return, and its result is int
