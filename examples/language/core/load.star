# `load` runs another file and takes names from it. A file runs once, also when several `load` statements name it, and
# it runs before the code of this file. The host decides which file a name means. Here, the name is a path from the
# folder of this example.

load("core/regions.star", "regions", "zones_of")

# A name can get another name in this file.
load("core/regions.star", region_count = "count")

print(regions, region_count)
#> ["us-east", "eu-west"] 2
print(zones_of("eu-west"))
#> ["eu-westa", "eu-westb"]

# A loaded value is frozen: `regions.append("ap-south")` fails. A copy can change.
mine = list(regions)
mine.append("ap-south")
print(mine)
#> ["us-east", "eu-west", "ap-south"]
