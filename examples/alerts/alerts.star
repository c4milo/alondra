# The host defines `alert`, `Contact`, `Severity` and `Channel`, and it requires types.

load("contacts.star", "storage", "website")

def disk_alerts(volumes: list[str], severity: Severity, above: float) -> None:
    for volume in volumes:
        alert(
            name     = "%s disk is %s"
                % (volume, "full" if severity == "critical" else "filling up"),
            metric   = "disk." + volume,
            above    = above,
            severity = severity,
            notify   = storage,
        )

disk_alerts(["data", "logs"], severity = "warning", above = 0.8)
disk_alerts(["data"], severity = "critical", above = 0.95)

alert(
    name   = "slow website",
    metric = "web.seconds",
    above  = 2,
    notify = website,
    labels = {"team": "store"},
)

# The host calls this function for each contact of an alert that fires.
def message(contact: str, alert_name: str, value: float) -> str:
    return "Hello %s: %s (%g)" % (contact, alert_name, value)
