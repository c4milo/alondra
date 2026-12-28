# `load.star` takes names from this file.

regions = ["us-east", "eu-west"]
count = len(regions)

# Another file cannot load a name that starts with `_`.
_zones = ["a", "b"]

def zones_of(region):
    return [region + zone for zone in _zones]
