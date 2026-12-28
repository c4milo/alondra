# A global variable gets one value. `options/dialect_options.star` shows the option that allows more.

region = "us-east"
region = "eu-west"
#> core/failures/reassigned_global.star:4:1: cannot reassign global region declared at core/failures/reassigned_global.star:3:1
