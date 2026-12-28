# The position in the error is that of the wrong element, and not that of the list.

ports: list[int] = [80, 443, "8080"]
#> types/refused/element.star:3:30: an element: got str, want int
