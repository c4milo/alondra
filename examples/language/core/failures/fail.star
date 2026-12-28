# A failure ends the run. Its message has the position, and then each call that had not returned.

def check_port(port):
    if port < 1024:
        fail("port", port, "is reserved")
    return port

def site(name, port):
    return struct(name = name, port = check_port(port))

site("docs", 8080)
print("the first site is right")
site("shop", 80)
print("this line does not run")
#> the first site is right
#> core/failures/fail.star:5:13: fail: port 80 is reserved
#>   core/failures/fail.star:5:13: in check_port
#>   core/failures/fail.star:9:49: in site
#>   core/failures/fail.star:13:5: in <toplevel>
