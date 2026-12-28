# A wrong name gets a suggestion when a close one exists.

server = struct(host = "example.com", port = 443)
print(server.prot)
#> types/refused/field.star:4:13: struct has no .prot field or method (did you mean .port?)
