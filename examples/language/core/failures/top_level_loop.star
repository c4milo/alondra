# `options/dialect_options.star` shows the option that allows this loop.

for zone in ["a", "b"]:
    print(zone)
#> core/failures/top_level_loop.star:3:1: for loop not within a function
