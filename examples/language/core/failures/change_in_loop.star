# A loop cannot change the list or the dict that it reads.

def remove_old(versions):
    for name in versions:
        if versions[name] < 3:
            versions.pop(name)

remove_old({"web": 2, "worker": 3})
#> core/failures/change_in_loop.star:6:25: cannot delete from hash table during iteration
#>   core/failures/change_in_loop.star:6:25: in remove_old
#>   core/failures/change_in_loop.star:8:11: in <toplevel>
