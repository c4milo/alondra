# The values of a file cannot change after the file has run.

load("core/regions.star", "regions")

regions.append("ap-south")
#> core/failures/frozen.star:5:15: cannot append to frozen list
#>   core/failures/frozen.star:5:15: in <toplevel>
