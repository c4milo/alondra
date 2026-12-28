# A comprehension makes a list or a dict from a loop. It can be outside a function.

print([n * n for n in range(5)])
#> [0, 1, 4, 9, 16]
print([n for n in range(10) if n % 2 == 0 if n > 3])
#> [4, 6, 8]

# The second `for` runs once for each turn of the first.
print([zone + str(n) for zone in ["a", "b"] for n in range(1, 3)])
#> ["a1", "a2", "b1", "b2"]
matrix = [[1, 2, 3], [4, 5, 6]]
print([cell for row in matrix for cell in row])
#> [1, 2, 3, 4, 5, 6]
print([[row[i] for row in matrix] for i in range(3)])
#> [[1, 4], [2, 5], [3, 6]]

# A dict comprehension has a key and a value.
sizes = {"small": 1, "large": 8}
print({name: gigabytes * 1024 for name, gigabytes in sizes.items()})
#> {"small": 1024, "large": 8192}
print({gigabytes: name for name, gigabytes in sizes.items()})
#> {1: "small", 8: "large"}

# There is no set comprehension, so give a list to `set`.
print(set([len(word) for word in ["fig", "pea", "plum"]]))
#> set([3, 4])

# The variables of a comprehension exist only inside it.
n = "outside"
print([n for n in range(2)], n)
#> [0, 1] outside
