# The people whom `alerts.star` notifies.

storage: list[Contact] = [
    Contact(name = "Ana", address = "ana@example.com"),
]

website: list[Contact] = [
    Contact(name = "Ben", address = "ben@example.com"),
    Contact(name = "Carla", address = "+1 555 0100", channel = "phone"),
]
