# A function must take what its caller gives.

def apply(function: typing.Callable[[int], str], value: int) -> str:
    return function(value)

def shout(text: str) -> str:
    return text.upper()

apply(shout, 3)
#> types/refused/function.star:9:7: apply: for parameter function: got typing.Callable[[str], str], want typing.Callable[[int], str]
