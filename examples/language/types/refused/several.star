# One run reports every type error, in the order of the file.

def url(host: str, port: int) -> str:
    return host + port

shop = url("shop.example", "443")

# `shop` still has the type `str`, so only the subtraction is wrong here.
print(shop.upper(), len(shop) - "1")
#> types/refused/several.star:4:17: unknown binary op: str + int
#> types/refused/several.star:6:28: url: for parameter port: got str, want int
#> types/refused/several.star:9:31: unknown binary op: int - str
