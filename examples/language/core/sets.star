# A set holds each element once, in the order in which a file adds them. There is no literal for a
# set: `{1, 2}` is an error.

web = set(["ana", "ben", "ana", "carla"])
data = set(["carla", "dan"])
print(web, len(web), "ben" in web)
#> set(["ana", "ben", "carla"]) 3 True

# Union `|`, intersection `&`, difference `-` and symmetric difference `^`. Each operator has a method.
print(web | data)
#> set(["ana", "ben", "carla", "dan"])
print(web & data)
#> set(["carla"])
print(web - data)
#> set(["ana", "ben"])
print(web ^ data)
#> set(["ana", "ben", "dan"])
print(web.union(data) == web | data, web.intersection(data) == web & data)
#> True True
print(web.difference(data) == web - data, web.symmetric_difference(data) == web ^ data)
#> True True

# The methods take any iterable value, and the operators take only sets.
print(web.union(["eva"], ("fay",)))
#> set(["ana", "ben", "carla", "eva", "fay"])
print(set(["ana"]).issubset(web), web.issuperset(["ana", "ben"]))
#> True True

def change():
    names = set()
    names.add("ana")
    names.update(["ben", "carla"], ["dan"])
    names.remove("ben")
    # `remove` fails for an element that is not there, and `discard` does nothing.
    names.discard("zoe")
    print(names)
    print(names.pop(), names)
    names.clear()
    print(names)

change()
#> set(["ana", "carla", "dan"])
#> ana set(["carla", "dan"])
#> set([])

# A list without its repeated elements, in the same order.
print(list(set([3, 1, 3, 2, 1])))
#> [3, 1, 2]
