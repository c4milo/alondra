# The host defines `network`, `subnet`, `database` and `secret`, and the types `Network` and `Secret`.

def zones(network: Network, name: str, count: int) -> None:
    for i in range(count):
        subnet(name = "%s-%d" % (name, i + 1), network = network, range = "10.1.%d.0/24" % i)

# The provider picks the ID of the network later. Until then, `main` stands for it.
main = network(name = "main", range = "10.1.0.0/16")
zones(main, "main", count = 2)

# The file never sees the password.
database(name = "orders", network = main, password = secret(name = "orders-password"))
