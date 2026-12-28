# Parameters, results, and functions as values.

# A parameter with a default is optional. A call gives arguments by position or by name.
def site(name, region = "us-east", copies = 2):
    return "%s in %s, %d copies" % (name, region, copies)

print(site("shop"))
#> shop in us-east, 2 copies
print(site("shop", "eu-west"))
#> shop in eu-west, 2 copies
print(site("shop", copies = 5))
#> shop in us-east, 5 copies

# `*names` collects the other positional arguments in a tuple, and `**labels` the other named ones in a dict.
def deploy(target, *names, **labels):
    return (target, names, labels)

print(deploy("live", "web", "worker", team = "store", tier = 1))
#> ("live", ("web", "worker"), {"team": "store", "tier": 1})

# `*` and `**` also spread a list and a dict over the arguments of a call.
names = ["web", "worker"]
labels = {"team": "store"}
print(deploy("live", *names, **labels))
#> ("live", ("web", "worker"), {"team": "store"})

# A parameter after `*` can only be given by name.
def resize(disk, *, gigabytes):
    return "%s: %d GB" % (disk, gigabytes)

print(resize("data", gigabytes = 100))
#> data: 100 GB

# A function without `return` returns None.
def log(message):
    print("log:", message)

print(log("started"))
#> log: started
#> None

# A function is a value: a variable, an element or an argument can hold it.
def double(x):
    return x * 2

def apply(function, values):
    return [function(value) for value in values]

print(apply(double, [1, 2, 3]))
#> [2, 4, 6]
print(double, len, type(double), type(len))
#> <function double> <built-in function len> function builtin_function_or_method

# `lambda` makes a function from one expression.
print(apply(lambda x: x * x, [1, 2, 3]))
#> [1, 4, 9]

# An inner function sees the variables of the function around it, also after that function has returned.
def make_prefixer(prefix):
    def add(name):
        return prefix + "-" + name

    return add

staging = make_prefixer("staging")
print(staging("web"), staging("worker"))
#> staging-web staging-worker

# An assignment in an inner function makes a new variable there, and does not change the outer one. To share a count,
# change a list or a dict.
def make_counter():
    count = [0]

    def next_number():
        count[0] += 1
        return count[0]

    return next_number

def count_to_three():
    counter = make_counter()
    return [counter(), counter(), counter()]

print(count_to_three())
#> [1, 2, 3]

# A default is evaluated once, when `def` runs. So use None where a call needs a new list.
def with_tag(tag, tags = None):
    tags = list(tags or [])
    tags.append(tag)
    return tags

print(with_tag("a"), with_tag("b"), with_tag("c", ["x"]))
#> ["a"] ["b"] ["x", "c"]

# A string at the start of a function documents it. It has no effect when the function runs.
def half(x):
    """Returns half of the number, rounded down."""
    return x // 2

print(half(7))
#> 3
