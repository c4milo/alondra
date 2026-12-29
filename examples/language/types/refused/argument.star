# The checker refuses this file before any of it runs, although nothing calls `restart`.

print("this line does not run")

def wait(seconds: int) -> None:
    print("wait", seconds)

def restart() -> None:
    wait("10")

#> types/refused/argument.star:9:10: wait: for parameter seconds: got str, want int
