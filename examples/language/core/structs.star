# `struct` is a function that the host defines. It groups values under names.

server = struct(host = "example.com", port = 443)
print(server)
#> struct(host = "example.com", port = 443)
print(server.host, server.port, type(server))
#> example.com 443 struct
print(server == struct(port = 443, host = "example.com"))
#> True

# A struct cannot change, so make a new one.
def with_port(old, port):
    return struct(host = old.host, port = port)

print(with_port(server, 8443))
#> struct(host = "example.com", port = 8443)

# These functions look at a value whose fields a file does not know.
print(hasattr(server, "port"), hasattr(server, "user"))
#> True False
print(getattr(server, "port"), getattr(server, "user", "nobody"))
#> 443 nobody
print(dir(server))
#> ["host", "port"]
print(dir({}))
#> ["clear", "get", "items", "keys", "pop", "popitem", "setdefault", "update", "values"]

# `type` gives the name of a type as a string.
print([type(x) for x in [None, True, 1, 1.5, "", b"", [], (), {}, set(), range(1), len]])
#> ["NoneType", "bool", "int", "float", "string", "bytes", "list", "tuple", "dict", "set", "range", "builtin_function_or_method"]

# A struct can hold functions, so a module can export one name with everything in it.
def _join(*parts):
    return "/".join(parts)

def _extension(path):
    return path.rpartition(".")[2]

paths = struct(join = _join, extension = _extension)
print(paths.join("photos", "lark.png"), paths.extension("lark.png"))
#> photos/lark.png png
