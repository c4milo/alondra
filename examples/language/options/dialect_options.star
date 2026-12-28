# The host turned on two options of the dialect for this folder.

# `top_level_control` allows `if` and `for` outside a function.
for n in range(3):
    if n != 1:
        print("turn", n)
#> turn 0
#> turn 2

# `global_reassignment` allows a second value for a global variable.
total = 1
total = total + 1
total += 1
print(total)
#> 3
