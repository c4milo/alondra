# The checker narrows the type of a variable after a test of its value.

# After the `if`, `port` cannot be None.
def address(host: str, port: int | None = None) -> str:
    if port == None:
        port = 443
    return host + ":" + str(port + 0)

print(address("example.com"), address("example.com", 80))
#> example.com:443 example.com:80

# When a branch ends with `return`, `fail` or `continue`, the code after it has only the other types.
def double(value: int | None) -> int:
    if value == None:
        return 0
    return value * 2

def total(values: list[int | None]) -> int:
    result = 0
    for value in values:
        if value == None:
            continue
        result += value
    return result

print(double(None), double(4), total([1, None, 2]))
#> 0 8 3

# `type` tells the members of a union apart.
def to_text(value: str | int | list[str]) -> str:
    if type(value) == "string":
        return value.upper()
    if type(value) == "list":
        return ", ".join(value)
    return "%d" % (value + 1)

print(to_text("a"), to_text(["b", "c"]), to_text(3))
#> A b, c 4

# `or`, `and` and the `if` of an expression or a comprehension work too.
def sort_all(names: list[str] | None = None) -> list[str]:
    names = names or []
    return sorted(names)

def longest(name: str | None, other: str) -> int:
    return max(len(name) if name != None else 0, len(other))

def known(names: list[str | None]) -> list[str]:
    return [name.lower() for name in names if name != None]

print(sort_all(), sort_all(["b", "a"]), longest(None, "abc"), known(["Ana", None]))
#> [] ["a", "b"] 3 ["ana"]

# A test can also narrow a field of a struct or an element of a tuple.
server = struct(host = "db", port = None)
pair = ("a", None)

print(server.port + 1 if server.port != None else 0, pair[1].upper() if pair[1] else "none")
#> 0 none
