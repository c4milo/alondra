# A list can change, so it cannot be a key. A tuple can: `{(0, 1): "start"}`.

grid = {[0, 1]: "start"}
#> core/failures/unhashable_key.star:3:15: unhashable type: list
#>   core/failures/unhashable_key.star:3:15: in <toplevel>
