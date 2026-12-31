# `regex.search` gives a match and not its text, or None when it finds nothing.
def digits(name: str) -> str:
    return regex.search("[0-9]+", name)

#> types/refused/regex.star:3:24: the result of digits: got Match | None, want str
