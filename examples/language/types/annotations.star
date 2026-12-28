# The host turned on type annotations for this folder. The checker reads the whole file before any of it runs.

# Parameters, results and variables can have a type.
def area(width: int, height: int = 1) -> int:
    return width * height

size: int = area(3, height = 4)
print(size)
#> 12

# The simple types.
nothing: None = None
is_on: bool = True
count: int = 3
ratio: float = 0.5
name: str = "lark"
raw: bytes = b"\x01"
steps: range = range(3)
server: struct = struct(host = "example.com", port = 443)

# Collections say what they hold.
names: list[str] = ["ana", "ben"]
ages: dict[str, int] = {"ana": 31, "ben": 27}
unique: set[int] = set([1, 2])
pair: tuple[str, int] = ("ana", 31)
scores: tuple[int, ...] = (7, 8, 9)
nested: dict[str, list[tuple[int, int]]] = {"path": [(0, 0), (3, 4)]}
print(nested["path"][1][0] + scores[2])
#> 12

# `A | B` takes either type. An `int` is not a `float`, so `scale` names both.
def scale(value: int | float, by: int | float = 2) -> int | float:
    return value * by

print(scale(3), scale(1.5))
#> 6 3.0

# `T | None` is for a value that can be missing.
def greet(who: str | None = None) -> str:
    return "hello, " + (who or "nobody")

print(greet("ana"), greet())
#> hello, ana hello, nobody

# `*` and `**` take the type of one element.
def tag(*names: str, **labels: int) -> str:
    return "%s %s" % (", ".join(names), labels)

print(tag("web", "live", tier = 1))
#> web, live {"tier": 1}

# A list without brackets says nothing about its elements, and neither does `typing.Any` about a value.
def show(values: list, note: typing.Any) -> None:
    print(len(values), note)

show([1, "two", None], note = {"any": "value"})
#> 3 {"any": "value"}
