# Dicts keep their entries in the order in which a file adds them.

ports = {"http": 80, "https": 443}
print(ports, ports["http"], len(ports), "https" in ports)
#> {"http": 80, "https": 443} 80 2 True

# `get` returns None, or its second argument, for a key that is not there. `ports["ssh"]` would fail.
print(ports.get("ssh"), ports.get("ssh", 22))
#> None 22
print(ports.keys(), ports.values(), ports.items())
#> ["http", "https"] [80, 443] [("http", 80), ("https", 443)]

# Other ways to make one.
print(dict(a = 1, b = 2), dict([("c", 3)], d = 4), {"a": 1} | {"a": 2, "b": 3})
#> {"a": 1, "b": 2} {"c": 3, "d": 4} {"a": 2, "b": 3}

def change():
    stock = {"fig": 3}
    stock["pear"] = 5
    stock["fig"] += 1
    stock.update({"plum": 1}, apple = 2)
    stock |= {"lime": 9}
    print(stock)
    print(stock.pop("plum"), stock.pop("kiwi", 0), stock.popitem(), stock)
    stock.clear()
    print(stock)

change()
#> {"fig": 4, "pear": 5, "plum": 1, "apple": 2, "lime": 9}
#> 1 0 ("fig", 4) {"pear": 5, "apple": 2, "lime": 9}
#> {}

# `setdefault` returns the value of a key, and adds it when it is not there.
def group_by_first_letter(words):
    groups = {}
    for word in words:
        groups.setdefault(word[0], []).append(word)
    return groups

print(group_by_first_letter(["apple", "fig", "avocado"]))
#> {"a": ["apple", "avocado"], "f": ["fig"]}

# A loop reads the keys. `items` gives the keys with their values.
def list_ports():
    for name in ports:
        print(name)
    for name, port in ports.items():
        print(name, port)

list_ports()
#> http
#> https
#> http 80
#> https 443

# A key must be hashable, such as a string, a number, or a tuple of these. A list or a dict cannot be a key.
grid = {(0, 0): "start", (3, 4): "end"}
print(grid[(3, 4)])
#> end
print({"a": 1, "b": 2} == {"b": 2, "a": 1})
#> True
