# Lists, which can change, and tuples and ranges, which cannot.

fruits = ["fig", "apple", "pear"]
print(fruits[0], fruits[-1], len(fruits), "fig" in fruits, "plum" not in fruits)
#> fig pear 3 True True

# A slice is a new list. `x[start:stop:step]` leaves out the element at `stop`.
print(fruits[1:], fruits[:2], fruits[::2], fruits[::-1])
#> ["apple", "pear"] ["fig", "apple"] ["fig", "pear"] ["pear", "apple", "fig"]
print([1, 2] + [3], [0] * 3)
#> [1, 2, 3] [0, 0, 0]

# These methods change the list. `pop` also returns the element that it removes. `index` changes nothing and returns a
# position.
def change():
    items = ["a", "b"]
    items.append("c")
    items.extend(["d", "e"])
    items.insert(0, "start")
    print(items)
    items.remove("b")
    print(items.pop(), items.pop(0), items)
    items[0] = "z"
    items += ["y"]
    print(items, items.index("c"))
    items.clear()
    print(items)

change()
#> ["start", "a", "b", "c", "d", "e"]
#> e start ["a", "c", "d"]
#> ["z", "c", "d", "y"] 1
#> []

# Two names can hold the same list, and `list` makes a copy.
first = [1, 2]
second = first
copy = list(first)
first.append(3)
print(second, copy)
#> [1, 2, 3] [1, 2]

# `sorted` returns a new list. `key` gives the value to compare, and elements with equal keys keep their order.
print(sorted(fruits), sorted(fruits, reverse = True))
#> ["apple", "fig", "pear"] ["pear", "fig", "apple"]
print(sorted(fruits, key = len))
#> ["fig", "pear", "apple"]
print(sorted(["b", "A", "c"], key = lambda text: text.lower()))
#> ["A", "b", "c"]
print(reversed(fruits), min(fruits), max(fruits, key = len))
#> ["pear", "apple", "fig"] apple apple

# A tuple has a fixed number of elements. One element needs a comma.
point = (3, 4)
print(point, (5,), (), point + (5,), tuple([1, 2]))
#> (3, 4) (5,) () (3, 4, 5) (1, 2)

# An assignment can take a list or a tuple apart, also inside another one.
x, y = point
(name, [low, high]) = ("ports", [1024, 2048])
print(x, y, name, low, high)
#> 3 4 ports 1024 2048

def swap(a, b):
    a, b = b, a
    return a, b

print(swap(1, 2))
#> (2, 1)

# `range(stop)` starts at 0. `range(start, stop, step)` leaves out `stop`. A range computes its elements and does not
# store them.
print(list(range(4)), list(range(2, 5)), list(range(10, 0, -3)))
#> [0, 1, 2, 3] [2, 3, 4] [10, 7, 4, 1]
print(range(5), len(range(0, 100, 7)), 21 in range(0, 100, 7), range(10)[2:4])
#> range(5) 15 True range(2, 4)

# `enumerate` numbers the elements, and `zip` stops with the shortest one.
print(enumerate(["a", "b"]), enumerate(["a", "b"], 1))
#> [(0, "a"), (1, "b")] [(1, "a"), (2, "b")]
print(zip(["a", "b", "c"], [1, 2]))
#> [("a", 1), ("b", 2)]
