# The checker infers the types of variables, of the fields of a struct, and of the results of built-in functions.

sites = [
    struct(name = "shop", port = 443, tags = ["live"]),
    struct(name = "docs", port = 8080, tags = []),
]

# Each `port` is an `int`, so `sum_ports` can add them.
def sum_ports() -> int:
    total = 0
    for site in sites:
        total += site.port
    return total

print(sum_ports())
#> 8523

# `items` gives pairs of a string and an integer, and `sorted` a list of the same pairs.
stock: dict[str, int] = {"pear": 5, "fig": 3}
for_sale = [name.title() for name, count in sorted(stock.items()) if count > 1]
print(for_sale)
#> ["Fig", "Pear"]

# An empty dict needs no annotation. The checker finds its type from the code that fills it.
def count_words(text: str) -> dict[str, int]:
    counts = {}
    for word in text.split():
        counts[word] = counts.get(word, 0) + 1
    return counts

print(count_words("the lark and the owl"))
#> {"the": 2, "lark": 1, "and": 1, "owl": 1}
