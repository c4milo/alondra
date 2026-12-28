# The host requires types in this folder: each `def` gives the types of its parameters and of its result.

def total(prices: dict[str, float], names: list[str]) -> float:
    result = 0.0
    for name in names:
        # `prices.get(name)` can be None, so this code needs the second argument.
        result += prices.get(name, 0.0)
    return result

print(total({"fig": 0.5, "pear": 0.75}, ["fig", "pear", "kiwi"]))
#> 1.25

# Variables and the parameters of a `lambda` need no annotation. The checker finds their types.
by_length = sorted(["pear", "fig"], key = lambda name: len(name))
print(by_length)
#> ["fig", "pear"]
