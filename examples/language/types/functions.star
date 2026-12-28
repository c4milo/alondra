# The types of functions, and of values that a loop can read.

# `typing.Callable[[A, B], R]` is a function that takes an A and a B and returns an R.
def apply(function: typing.Callable[[int], int], values: list[int]) -> list[int]:
    return [function(value) for value in values]

def double(x: int) -> int:
    return x * 2

print(apply(double, [1, 2]), apply(lambda x: x + 1, [1, 2]))
#> [2, 4] [2, 3]

# A function can return a function.
def make_adder(amount: int) -> typing.Callable[[int], int]:
    def add(x: int) -> int:
        return x + amount

    return add

add_ten = make_adder(10)
print(add_ten(5))
#> 15

# `typing.Iterable[T]` is any value that a loop can read: a list, a tuple, a set, or the keys of a dict.
def join_all(names: typing.Iterable[str]) -> str:
    return "+".join([name for name in names])

print(join_all(["a", "b"]), join_all(("c", "d")), join_all({"e": 1, "f": 2}))
#> a+b c+d e+f

# `typing.Never` is the result of a function that always fails. So `parse` needs no `return` after the last line.
def refuse(text: str) -> typing.Never:
    fail("not a size: " + text)

def parse(text: str) -> int:
    if text.endswith("k"):
        return int(text[:-1]) * 1024
    if text.isdigit():
        return int(text)
    refuse(text)

print(parse("4k"), parse("512"))
#> 4096 512
