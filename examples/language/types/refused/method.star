# The checker knows the methods of each type.

def shout(text: str) -> str:
    return text.uper()

#> types/refused/method.star:4:16: str has no .uper field or method (did you mean .upper?)
