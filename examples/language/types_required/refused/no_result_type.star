# `types/` accepts this function, and `types_required/` does not.

def area(width: int, height: int):
    return width * height

#> types_required/refused/no_result_type.star:3:1: area needs the type of its result, such as -> None
