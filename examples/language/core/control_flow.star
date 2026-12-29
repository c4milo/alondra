# Conditions, loops and the operators that choose a value.

def describe(count):
    if count == 0:
        return "empty"
    elif count < 10:
        return "small"
    else:
        return "large"

print(describe(0), describe(3), describe(50))
#> empty small large

# An expression can choose between two values.
def plural(count):
    return "%d file%s" % (count, "" if count == 1 else "s")

print(plural(1), "and", plural(2))
#> 1 file and 2 files

# `if` and `for` statements must be inside a function, unless the host allows them at the top level.
def first_free_port(used, start, end):
    for port in range(start, end):
        if port in used:
            continue
        return port
    return None

print(first_free_port([8000, 8001], 8000, 8010))
#> 8002
print(first_free_port([8000, 8001], 8000, 8002))
#> None

def find_section(lines, name):
    found = []
    is_inside = False
    for line in lines:
        if line == "[%s]" % name:
            is_inside = True
        elif line.startswith("["):
            if is_inside:
                break
        elif is_inside:
            found.append(line)
    return found

print(find_section(["[web]", "port", "host", "[mail]", "relay"], "web"))
#> ["port", "host"]

# `pass` does nothing. A block needs at least one statement.
def ignore(_event):
    pass

print(ignore("start"))
#> None

# These values are false: None, False, zero, and an empty string, bytes value or collection.
print([bool(x) for x in [None, False, 0, 0.0, "", b"", (), [], {}, set(), range(0)]])
#> [False, False, False, False, False, False, False, False, False, False, False]

# `and` and `or` return one of their operands. They evaluate the second one only when the first does not decide the
# result.
print("" or "default", "name" and 3, not "name")
#> default 3 False
settings = {}
print("port" in settings and settings["port"] > 1024)
#> False

# `any` and `all` test each element.
ports = [80, 443, 8080]
print(any([port > 1024 for port in ports]), all([port > 1024 for port in ports]))
#> True False

# Comparisons order numbers, strings, bytes, lists and tuples. They do not chain, so join them with `and`.
print(1 < 2 and 2 < 3, "abc" < "abd", [1, 2] < [1, 3], (1, "b") >= (1, "a"))
#> True True True True
print(1 == 1.0, "1" == 1, [1, 2] != [2, 1])
#> True False True
