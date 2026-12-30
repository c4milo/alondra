# 300 machines, each with a shell script. The words of the texts are random.
def machine(name, script, notes = ""):
    """Declares one machine.

    The script runs when the machine starts for the first time.
    """
    return {"name": name, "script": script, "notes": notes}

machines = []

# a and behind its its quick the bucket small a region balancer bucket balancer
machines.append(machine(
    name   = "server-0",
    script = """#!/bin/sh
set -eu
echo its runs its of and to logs quick the writes
echo service the of balancer to of to the behind bucket
echo one the of quick instance a region one its service
echo and behind behind writes writes the logs the of region
echo logs runs of region the writes to a bucket writes
echo small quick of region quick bucket one runs small the
echo of the its the to service of region and region
""",
    notes  = "service quick writes the runs one its runs the of service region of behind balancer and its writes writes its",
))

# the and one to a service region and and the one writes the its
machines.append(machine(
    name   = "server-1",
    script = """#!/bin/sh
set -eu
echo its quick its balancer logs behind to to the quick
echo logs region small balancer writes service behind service behind writes
echo service behind the the writes to service a bucket a
echo runs one logs instance service service bucket one of runs
echo service logs of balancer a instance and runs bucket bucket
echo runs small bucket its bucket service instance small the small
echo service one one one the runs the the of region
printf "%s\\n" "one region the a to bucket logs and"
""",
    notes  = "small service a quick writes small bucket the the logs the of of writes the to runs small logs and",
))

# one the its service small of balancer the behind runs and bucket runs the
machines.append(machine(
    name   = "server-2",
    script = """#!/bin/sh
set -eu
echo the bucket bucket the its of the small small and
echo one balancer the the quick instance instance quick region of
echo quick and service service behind its writes behind runs service
echo instance writes to behind quick runs behind its the behind
echo bucket its one behind balancer to one logs balancer a
echo and logs quick one one of the behind of the
echo small balancer instance bucket logs of the logs to writes
""",
    notes  = "instance writes the instance the the quick quick of runs the bucket instance bucket logs bucket region writes the the",
))

# the and to instance to the quick service writes bucket a runs a its
machines.append(machine(
    name   = "server-3",
    script = """#!/bin/sh
set -eu
echo the behind behind behind behind one quick and region one
echo to runs logs the logs and balancer its of instance
echo quick to the and one to runs small runs writes
echo service a logs region small to one of writes small
echo a the balancer behind runs behind service the instance region
echo balancer writes balancer bucket bucket writes balancer to of one
echo to region balancer a a to logs region of a
printf "%s\\n" "runs small runs to of of small of"
""",
    notes  = "service one to quick quick bucket small behind writes logs the service one balancer a writes region behind and instance",
))

# small logs instance of the quick the behind the the small logs logs bucket
machines.append(machine(
    name   = "server-4",
    script = """#!/bin/sh
set -eu
echo small the region logs and instance balancer behind to logs
echo writes runs its its runs of logs instance the instance
echo service to writes writes its balancer service runs quick to
echo the and to behind small behind of the and a
echo the behind service one and the behind bucket instance small
echo quick instance the to runs runs one to bucket to
echo writes instance behind runs and writes a small the the
""",
    notes  = "bucket of the behind writes writes its region logs small of balancer its to the the logs balancer and balancer",
))

# runs and the and its one writes region of instance the its quick behind
machines.append(machine(
    name   = "server-5",
    script = """#!/bin/sh
set -eu
echo a quick and the service of logs instance of its
echo the to to service bucket the of one the balancer
echo instance the quick a runs balancer logs and one its
echo service balancer the one runs of to behind behind and
echo writes a the a the instance balancer runs a runs
echo one runs the instance runs balancer quick the one one
echo to quick one behind the region a quick balancer runs
printf "%s\\n" "its service instance quick to small the balancer"
""",
    notes  = "the service a small bucket its service quick logs region writes the the quick runs the quick logs the a",
))

# region balancer bucket the the the service its the quick small bucket instance behind
machines.append(machine(
    name   = "server-6",
    script = """#!/bin/sh
set -eu
echo service logs the runs to to bucket writes the behind
echo one a the balancer small runs to its to behind
echo balancer runs to the balancer the logs quick a bucket
echo its of of one of to service behind quick behind
echo region instance writes instance quick its a the runs its
echo writes the a region a writes one the its the
echo and runs runs quick bucket instance the region runs of
""",
    notes  = "quick balancer a bucket its its the of service its one instance bucket writes bucket a and balancer to quick",
))

# service balancer quick writes to one its its a behind region service one quick
machines.append(machine(
    name   = "server-7",
    script = """#!/bin/sh
set -eu
echo a runs the to of region its the and one
echo the the the balancer the one region the small the
echo runs quick to small and its the to small one
echo service to to small instance small one quick runs the
echo to region region of behind runs service balancer and and
echo behind of small balancer of bucket small a bucket the
echo instance and and runs quick a the balancer region the
printf "%s\\n" "region the runs the one service quick and"
""",
    notes  = "quick service a bucket one small the one its logs the bucket a instance the the and bucket writes small",
))

# runs the its of the balancer logs the bucket its one and runs runs
machines.append(machine(
    name   = "server-8",
    script = """#!/bin/sh
set -eu
echo logs region and one behind balancer bucket balancer region runs
echo service and one of bucket the its the writes and
echo balancer small to the instance logs behind and of region
echo its runs the runs behind bucket service small the the
echo service behind small instance small region quick a runs quick
echo and to bucket its bucket the small region quick small
echo balancer small and the a region instance the runs region
""",
    notes  = "logs its instance quick the runs runs bucket of the region and behind instance behind region small instance instance instance",
))

# behind the quick runs the region region a behind region balancer to service the
machines.append(machine(
    name   = "server-9",
    script = """#!/bin/sh
set -eu
echo service to the writes balancer and one and bucket a
echo writes the bucket runs region bucket runs small a quick
echo region one of instance the of the region logs and
echo the quick and one instance its service and behind service
echo behind its region the of bucket small region small instance
echo and to service its small region balancer balancer and of
echo region and one its quick one bucket the quick of
printf "%s\\n" "behind region behind a and of one of"
""",
    notes  = "to behind service and behind behind logs of writes instance a behind its instance quick service small the and the",
))

# and to bucket bucket the one logs instance of behind balancer of small runs
machines.append(machine(
    name   = "server-10",
    script = """#!/bin/sh
set -eu
echo bucket writes quick the behind the bucket runs small behind
echo and one its logs one quick region logs quick one
echo the region quick the balancer one of bucket service one
echo writes of a behind quick its the the and writes
echo quick a balancer of and small region logs and a
echo small of instance and its behind the the of to
echo a quick one service runs of a bucket the instance
""",
    notes  = "the behind a runs the balancer behind of bucket quick one behind runs small small logs service instance a one",
))

# writes a logs a logs its runs the behind and writes its one quick
machines.append(machine(
    name   = "server-11",
    script = """#!/bin/sh
set -eu
echo the of balancer writes small of logs a bucket region
echo service region balancer runs to service to writes instance and
echo of balancer and of one balancer writes bucket a quick
echo the writes service of of and region bucket to small
echo the logs to behind balancer writes a logs writes behind
echo instance writes service to runs behind runs one writes instance
echo quick balancer a and runs instance and the of and
printf "%s\\n" "behind quick small service the instance the balancer"
""",
    notes  = "one small region runs writes and runs a region the to the quick to the a balancer region service the",
))

# runs logs small and behind of to and logs one bucket small and writes
machines.append(machine(
    name   = "server-12",
    script = """#!/bin/sh
set -eu
echo behind the runs its a the and region bucket to
echo behind the writes to the a runs region to balancer
echo to instance and logs its runs instance its of instance
echo the quick the behind balancer region its small to the
echo small logs runs the and service region instance bucket behind
echo bucket one logs service a balancer bucket service a one
echo quick service writes and writes small the the service runs
""",
    notes  = "writes small the its logs to and one service quick the and quick the writes its one instance region runs",
))

# behind region instance balancer balancer a the one the balancer the to of the
machines.append(machine(
    name   = "server-13",
    script = """#!/bin/sh
set -eu
echo the logs service balancer service service instance its quick region
echo the region runs quick to and the and its quick
echo logs and region the quick logs the one to writes
echo behind balancer its the service to small balancer small behind
echo logs to region balancer a service quick a writes its
echo a runs quick runs and small of writes service one
echo the to the behind to small a a runs its
printf "%s\\n" "its to instance the balancer behind and one"
""",
    notes  = "a behind its to the runs of bucket to region instance the of instance writes the small of the one",
))

# instance a bucket one service one the small the the service behind region small
machines.append(machine(
    name   = "server-14",
    script = """#!/bin/sh
set -eu
echo quick of a a the a the service service a
echo and writes behind and small bucket the the bucket quick
echo small a runs region the the writes instance one quick
echo the small small the a the service logs instance of
echo behind service logs writes small instance writes the of service
echo runs service instance service and one service small balancer the
echo one the balancer instance runs bucket balancer behind and bucket
""",
    notes  = "behind behind behind the and balancer balancer balancer balancer to runs region instance of runs the small quick and bucket",
))

# bucket of region quick behind instance the balancer to the region logs of and
machines.append(machine(
    name   = "server-15",
    script = """#!/bin/sh
set -eu
echo quick of quick quick bucket small logs the a to
echo the and the a to to its the logs the
echo runs and region a writes instance bucket one and logs
echo instance to the of small a runs of one behind
echo and logs service service the the small quick the to
echo writes one region one a instance behind its behind the
echo its balancer logs its its balancer and balancer bucket runs
printf "%s\\n" "the small bucket quick balancer one to a"
""",
    notes  = "small instance writes writes the runs runs region balancer writes small logs bucket logs the one balancer the the service",
))

# small its writes balancer of and service quick writes behind and service the the
machines.append(machine(
    name   = "server-16",
    script = """#!/bin/sh
set -eu
echo runs quick of writes a to its quick the a
echo region instance small a of bucket writes instance one to
echo quick the bucket the logs its region small service instance
echo runs the quick to behind of the logs bucket the
echo small behind one logs of to the logs behind and
echo to bucket behind behind its a of the its balancer
echo runs writes balancer region of writes of of runs bucket
""",
    notes  = "bucket region the behind a logs a the writes bucket behind service the logs behind writes one its and small",
))

# region of the small runs to bucket logs a to and behind writes one
machines.append(machine(
    name   = "server-17",
    script = """#!/bin/sh
set -eu
echo its the region instance writes the logs writes of the
echo the its writes service its instance and small the bucket
echo balancer the behind and runs of the the quick bucket
echo the writes balancer quick one of its service bucket behind
echo of one quick region quick small the instance and of
echo writes service the bucket writes its service one region region
echo the runs a the a runs the runs region balancer
printf "%s\\n" "of bucket a the one a the to"
""",
    notes  = "writes service bucket runs one quick behind of and runs a its small of quick of its bucket behind quick",
))

# runs its the instance the of of bucket writes of logs writes one the
machines.append(machine(
    name   = "server-18",
    script = """#!/bin/sh
set -eu
echo quick a balancer instance region writes to of a of
echo region small instance bucket of the one its instance a
echo one to quick the the region a bucket bucket region
echo balancer logs small bucket instance of writes quick the service
echo quick small the small to region its of bucket to
echo behind small runs and a to service writes and its
echo runs small logs a logs region behind region its the
""",
    notes  = "and the logs runs and writes balancer logs the the bucket instance to its the the runs region behind to",
))

# writes behind one writes region and the service to its to of quick region
machines.append(machine(
    name   = "server-19",
    script = """#!/bin/sh
set -eu
echo its small balancer quick a bucket to of runs instance
echo behind balancer to small to writes small the quick writes
echo runs the balancer and its behind the the runs the
echo region one instance runs to runs behind logs behind logs
echo the the its its service its its writes balancer the
echo a to region the small region quick bucket writes quick
echo its the bucket service the of instance one runs the
printf "%s\\n" "quick quick instance of a service one writes"
""",
    notes  = "one the service balancer of a runs bucket service of bucket behind service instance of one service runs a of",
))

# instance writes its and and behind runs bucket of writes small the a runs
machines.append(machine(
    name   = "server-20",
    script = """#!/bin/sh
set -eu
echo its bucket writes instance region runs service region the the
echo quick of one the the the the balancer the service
echo service the one region of of to runs logs writes
echo balancer writes service runs the behind instance region and logs
echo service instance service bucket small the service of runs one
echo instance instance and behind and a service service of quick
echo one of writes small region instance instance the one of
""",
    notes  = "small small the quick the logs quick and instance its of balancer small its to quick a behind and small",
))

# logs small the behind a quick instance a of one one region region the
machines.append(machine(
    name   = "server-21",
    script = """#!/bin/sh
set -eu
echo a service and small service a a to its one
echo balancer its logs the bucket balancer service region the behind
echo the one one behind quick writes small the and small
echo bucket one quick small quick one the the logs runs
echo a a behind its the balancer one logs bucket behind
echo its small balancer its quick and and runs a bucket
echo service runs small and behind behind service a and writes
printf "%s\\n" "quick writes service region the instance logs service"
""",
    notes  = "instance of the the its region writes logs logs of of service a and writes behind of bucket logs and",
))

# logs runs bucket instance the its small runs writes balancer logs quick of one
machines.append(machine(
    name   = "server-22",
    script = """#!/bin/sh
set -eu
echo one to its one small balancer the small bucket instance
echo quick bucket behind and writes to service the the bucket
echo service its service to behind its service bucket the a
echo the the a runs the region instance the the small
echo the small the and balancer instance logs to small the
echo quick small region to of to instance behind the of
echo region bucket to the the one the service the small
""",
    notes  = "writes small a quick behind and writes the quick small quick the its logs bucket the the service its one",
))

# to service small a to balancer runs behind writes behind writes bucket its bucket
machines.append(machine(
    name   = "server-23",
    script = """#!/bin/sh
set -eu
echo service of the and the quick the of to and
echo and instance writes region a its of logs behind a
echo to the of one to bucket behind the behind a
echo the to the the quick service a to runs writes
echo writes service of one and logs one runs region the
echo and balancer its small quick and of quick region behind
echo region the small a of region bucket writes and the
printf "%s\\n" "bucket bucket small bucket region writes the runs"
""",
    notes  = "logs one the its logs runs and to the the small and region quick quick runs to service to bucket",
))

# bucket the logs the to of bucket its of and instance small the service
machines.append(machine(
    name   = "server-24",
    script = """#!/bin/sh
set -eu
echo balancer of logs the balancer and quick runs runs and
echo and quick its instance behind the balancer instance the behind
echo bucket one service bucket small and its region to quick
echo balancer region of behind instance small the runs of small
echo logs logs a and its small and its region small
echo runs and writes balancer the a and balancer runs balancer
echo balancer behind the region region a behind the quick quick
""",
    notes  = "quick region and one quick of region logs the writes service runs service instance behind the the of bucket bucket",
))

# behind balancer and the service and and bucket service the one of runs its
machines.append(machine(
    name   = "server-25",
    script = """#!/bin/sh
set -eu
echo instance small its instance balancer writes behind the bucket small
echo the the writes writes writes to logs small logs to
echo balancer of service writes writes its runs logs instance and
echo balancer logs of region a the balancer and the of
echo a small service a small small and behind the the
echo the behind logs to to behind runs the logs behind
echo logs quick the of region instance logs the instance its
printf "%s\\n" "runs a the small bucket writes the region"
""",
    notes  = "runs bucket of its service runs one behind small logs its small runs balancer to logs its of the one",
))

# to logs service runs behind to the service and quick writes one the of
machines.append(machine(
    name   = "server-26",
    script = """#!/bin/sh
set -eu
echo quick region runs region region a small instance the the
echo region bucket behind the behind service one to service writes
echo writes the balancer one writes balancer to instance runs the
echo one bucket writes its the bucket small a and a
echo writes quick behind to small instance to runs the its
echo of and balancer small quick region a quick the and
echo writes the to small small logs logs a a and
""",
    notes  = "quick bucket logs runs writes writes quick one the balancer to a region logs writes the behind the one runs",
))

# a service instance small and instance writes the to region instance logs a the
machines.append(machine(
    name   = "server-27",
    script = """#!/bin/sh
set -eu
echo balancer to the instance instance bucket bucket one the the
echo bucket logs behind logs bucket the to region of of
echo one its instance the logs one the runs one the
echo balancer of runs small a small the behind service logs
echo one of logs bucket one behind balancer region the writes
echo balancer quick of its one runs balancer to small small
echo and balancer the quick behind to behind the a runs
printf "%s\\n" "the a region small runs the balancer and"
""",
    notes  = "the logs and quick the a a runs writes logs service small the writes to instance a the to instance",
))

# region to to service region one its region bucket runs instance a instance of
machines.append(machine(
    name   = "server-28",
    script = """#!/bin/sh
set -eu
echo and balancer behind balancer one to one of bucket of
echo to runs one bucket behind writes a bucket service behind
echo bucket quick the one one instance behind the of the
echo the quick behind one the the small the logs small
echo service one runs the one a small the to one
echo the the small instance the the small and of and
echo service runs the of bucket runs its runs to behind
""",
    notes  = "logs and quick writes logs the the small to region one of to small one bucket balancer and to instance",
))

# balancer and writes logs small balancer balancer instance the region writes one behind balancer
machines.append(machine(
    name   = "server-29",
    script = """#!/bin/sh
set -eu
echo behind small the behind a logs the behind writes bucket
echo service quick region the one and region behind a small
echo behind instance of and to small logs the a region
echo small to the balancer the behind one the its quick
echo instance and service quick bucket service the behind runs one
echo bucket the writes small and small behind the the the
echo the a its the bucket its to one one bucket
printf "%s\\n" "service quick instance the small quick writes instance"
""",
    notes  = "one the a one the of of the region writes runs region instance region the quick balancer its writes bucket",
))

# instance to service region its logs instance the small a one the service balancer
machines.append(machine(
    name   = "server-30",
    script = """#!/bin/sh
set -eu
echo its a instance one to logs a logs bucket to
echo runs the region to small to writes its behind logs
echo behind behind service to of small quick small the behind
echo the bucket one quick to and bucket bucket bucket of
echo behind bucket balancer logs a its quick of runs writes
echo bucket bucket of one quick region service of one one
echo and and the writes runs and quick of runs behind
""",
    notes  = "writes service of the service one to and its service writes writes of behind bucket a small a the quick",
))

# small balancer to logs instance behind to instance instance bucket the quick runs bucket
machines.append(machine(
    name   = "server-31",
    script = """#!/bin/sh
set -eu
echo service one and of the runs one its instance one
echo writes quick service quick the the runs its a writes
echo service region writes behind runs balancer the to to and
echo the behind and region the balancer the the small behind
echo the behind behind and quick small region a bucket the
echo service and service the region small instance the the and
echo quick the logs logs balancer service small behind one its
printf "%s\\n" "one service a logs the runs the its"
""",
    notes  = "a instance bucket instance instance quick bucket behind the small and balancer instance bucket logs small service small the its",
))

# small logs bucket service small behind balancer the behind service instance bucket logs balancer
machines.append(machine(
    name   = "server-32",
    script = """#!/bin/sh
set -eu
echo quick to behind of its a the writes behind the
echo service instance the its small runs the the small of
echo of bucket a the its bucket the service behind of
echo small quick the writes service the the behind to its
echo bucket its of region of its behind and a small
echo and one behind quick region service balancer service writes the
echo the its the behind balancer service region instance a the
""",
    notes  = "a quick behind balancer balancer a service small runs and a runs the of behind and quick the and the",
))

# quick balancer the the writes small the bucket of the quick logs writes service
machines.append(machine(
    name   = "server-33",
    script = """#!/bin/sh
set -eu
echo a balancer one one region a of instance logs one
echo behind balancer instance a one runs bucket logs its logs
echo runs the quick of balancer region service behind its bucket
echo one balancer behind a the the one instance of balancer
echo to one quick to instance the runs service the a
echo its quick instance quick the and a the logs and
echo the region service the logs runs the the logs the
printf "%s\\n" "logs logs logs one instance behind service bucket"
""",
    notes  = "of region service of the the and quick quick one to runs service balancer and instance runs the service region",
))

# runs the its of bucket quick service bucket its of the bucket behind the
machines.append(machine(
    name   = "server-34",
    script = """#!/bin/sh
set -eu
echo writes behind and the the of its its to one
echo a its region of the runs service small writes the
echo its writes one runs small region the logs logs a
echo the the the a region writes a quick the the
echo instance service runs a its instance instance the small its
echo small logs the small of small its a instance one
echo balancer the and one behind the of one service the
""",
    notes  = "the and its service to writes of service quick of writes bucket to the behind of its one runs quick",
))

# a service service its region writes logs the logs and the service its and
machines.append(machine(
    name   = "server-35",
    script = """#!/bin/sh
set -eu
echo the one bucket of and and to and region the
echo balancer logs instance the its the the bucket the its
echo one a balancer the its the a quick of bucket
echo the one service quick small service behind service to of
echo behind bucket small small the quick quick region balancer one
echo the of behind bucket instance of one behind the quick
echo behind instance logs region small the writes its the balancer
printf "%s\\n" "bucket runs logs and runs a the its"
""",
    notes  = "balancer and bucket its a the bucket the to logs service region to runs bucket one quick of a one",
))

# quick and and bucket region of logs one the a service writes behind writes
machines.append(machine(
    name   = "server-36",
    script = """#!/bin/sh
set -eu
echo instance a the one a bucket small runs to runs
echo bucket and instance to region service writes and region region
echo quick behind bucket one and writes the the of behind
echo one writes the of quick its the and bucket balancer
echo behind of logs the and service logs balancer the instance
echo region its the the the the region runs and to
echo balancer service balancer its region of region bucket balancer behind
""",
    notes  = "the the service the service quick balancer of and bucket bucket the small the quick and quick behind of bucket",
))

# region writes and runs balancer the service of service bucket runs region instance quick
machines.append(machine(
    name   = "server-37",
    script = """#!/bin/sh
set -eu
echo writes the to one to a service small a the
echo a and its service its service bucket the the of
echo writes its region instance quick and to and balancer one
echo balancer of quick logs quick bucket small the service its
echo and region balancer and and small the service runs a
echo to the writes region a of the a quick one
echo one balancer to a small service runs one writes small
printf "%s\\n" "instance to quick of its a the bucket"
""",
    notes  = "the the and logs a to small writes region writes runs a one bucket the behind writes behind balancer service",
))

# the behind service its a instance one bucket behind small small its small and
machines.append(machine(
    name   = "server-38",
    script = """#!/bin/sh
set -eu
echo and the service bucket a the quick balancer one logs
echo the instance one the and of and region quick of
echo small a and one region the to a a one
echo service a a small small instance service region bucket its
echo region the quick the service and region the logs the
echo small the of quick logs balancer the instance logs the
echo the one service one a region one balancer behind of
""",
    notes  = "runs the runs of one writes a bucket a the logs of region bucket runs bucket instance bucket the instance",
))

# the bucket behind logs bucket the and bucket the the behind the one the
machines.append(machine(
    name   = "server-39",
    script = """#!/bin/sh
set -eu
echo behind balancer the instance the balancer to balancer to and
echo instance service its runs the quick writes of to instance
echo instance to one quick instance logs the small the small
echo of the a the to writes the bucket to instance
echo balancer the the behind balancer of region its behind of
echo bucket a balancer the region the balancer runs of a
echo its behind bucket behind behind bucket to region instance instance
printf "%s\\n" "logs balancer of balancer the balancer a the"
""",
    notes  = "bucket of instance writes runs region instance logs to a writes instance quick small quick one logs the small balancer",
))

# logs service service behind bucket behind the instance service small a runs behind bucket
machines.append(machine(
    name   = "server-40",
    script = """#!/bin/sh
set -eu
echo logs region service service a balancer instance bucket one the
echo and one runs service logs region its small the service
echo a one one small runs the the to the writes
echo to one logs bucket to the its service bucket of
echo a runs the a runs a runs service runs region
echo quick the the behind to service the the the the
echo one small its behind bucket a and region and region
""",
    notes  = "the of behind region to small the runs and to runs quick bucket runs the balancer runs of behind small",
))

# of region service region instance the writes a behind service logs one one logs
machines.append(machine(
    name   = "server-41",
    script = """#!/bin/sh
set -eu
echo service quick balancer of a small the runs region service
echo a to of balancer small instance the to to service
echo balancer the logs logs the a region its service logs
echo service one bucket bucket writes bucket of behind quick the
echo quick one instance and the the balancer one logs of
echo logs quick behind balancer runs of behind behind a and
echo bucket instance balancer small quick behind its its region to
printf "%s\\n" "the to logs of of the service small"
""",
    notes  = "of the behind bucket small balancer service its bucket quick one of one region small and runs of balancer bucket",
))

# logs small of quick the the a writes service balancer the balancer writes the
machines.append(machine(
    name   = "server-42",
    script = """#!/bin/sh
set -eu
echo quick balancer one the writes of writes the service the
echo the logs runs a balancer of logs one writes service
echo behind runs logs the and quick instance the of and
echo region to and its the quick to behind region small
echo small a the and small quick writes the of runs
echo the of small writes logs balancer one of small writes
echo the writes region behind to service behind behind of service
""",
    notes  = "the and writes its balancer small to a small runs quick a logs behind balancer a small logs the instance",
))

# logs region and of runs the instance a quick the the service behind to
machines.append(machine(
    name   = "server-43",
    script = """#!/bin/sh
set -eu
echo small of runs region of and the bucket region small
echo one service one writes of service writes small one quick
echo and its writes of and small the one runs and
echo to small a quick writes behind the runs its runs
echo runs instance its to one bucket bucket of its one
echo one the small a region the logs bucket quick the
echo writes small small logs the to the writes service a
printf "%s\\n" "quick writes small service and of small writes"
""",
    notes  = "its the bucket a of quick balancer to of service logs logs the the bucket instance service one the region",
))

# runs behind instance quick a the the runs its its one bucket quick small
machines.append(machine(
    name   = "server-44",
    script = """#!/bin/sh
set -eu
echo instance the the balancer quick of the of the logs
echo balancer bucket instance bucket service one of the service bucket
echo one the to a balancer behind logs to and quick
echo of runs its bucket balancer quick and quick runs a
echo runs writes the one region quick service service and logs
echo small one behind service quick to the one a one
echo to the of its small the instance of behind behind
""",
    notes  = "behind service runs small balancer balancer quick instance the balancer its of behind its the and and instance logs to",
))

# service logs a instance service and behind small region logs small quick to the
machines.append(machine(
    name   = "server-45",
    script = """#!/bin/sh
set -eu
echo to logs region logs instance balancer behind writes runs its
echo to small its service logs balancer region balancer the quick
echo logs quick the balancer service one bucket and one balancer
echo writes balancer to one small instance balancer runs runs runs
echo behind the and small balancer balancer quick bucket and region
echo its a region instance runs instance runs instance the instance
echo balancer instance service quick behind small to region runs balancer
printf "%s\\n" "its region quick logs one and to logs"
""",
    notes  = "behind bucket writes a runs runs bucket of runs writes quick quick logs writes one one balancer behind small the",
))

# quick writes runs behind the instance its the one its writes instance one service
machines.append(machine(
    name   = "server-46",
    script = """#!/bin/sh
set -eu
echo bucket of writes the one region to of runs logs
echo logs logs of a instance writes a region the balancer
echo bucket its the writes a region small instance the logs
echo of a the bucket its the the behind instance service
echo the service balancer the to behind service and and to
echo its runs of bucket and instance balancer of small service
echo logs to bucket behind to a the logs a of
""",
    notes  = "service service bucket the region service the service instance small and writes runs region instance instance small the of runs",
))

# the its service instance balancer runs quick and a service balancer region its writes
machines.append(machine(
    name   = "server-47",
    script = """#!/bin/sh
set -eu
echo service balancer small bucket the bucket one to small the
echo region runs quick region writes the bucket bucket instance small
echo behind of to a instance the of the service instance
echo one the behind runs quick region runs the to service
echo behind behind small writes instance writes balancer runs region small
echo its to to writes balancer one to quick writes bucket
echo balancer balancer logs the service its bucket its a region
printf "%s\\n" "service its quick logs writes the a the"
""",
    notes  = "service one logs service the of the region quick small quick bucket region small writes region the small balancer the",
))

# of balancer writes quick behind bucket the runs writes the runs the runs balancer
machines.append(machine(
    name   = "server-48",
    script = """#!/bin/sh
set -eu
echo the and logs quick and and balancer balancer quick its
echo service to small the balancer bucket and small one small
echo and behind small region region and writes bucket its one
echo and bucket quick one quick writes the one instance service
echo region a behind bucket a a one its a small
echo quick small behind writes small and the small to the
echo the to its its behind of runs behind instance and
""",
    notes  = "the its the of quick runs balancer the the logs region its one a service its bucket runs and its",
))

# a to small service a region the service its and a and balancer and
machines.append(machine(
    name   = "server-49",
    script = """#!/bin/sh
set -eu
echo one runs logs service bucket service of a its region
echo small bucket writes the writes behind quick bucket logs the
echo instance behind writes service instance behind one balancer one one
echo and logs a balancer bucket the the the balancer bucket
echo the behind the balancer writes runs to service one and
echo the region of logs small and its behind the service
echo and region a one the the one logs writes quick
printf "%s\\n" "the of the a and bucket of of"
""",
    notes  = "quick logs service instance and quick service one one service balancer and runs a service the and the a of",
))

# behind balancer the one balancer the quick one service balancer writes logs small the
machines.append(machine(
    name   = "server-50",
    script = """#!/bin/sh
set -eu
echo region the its the quick its one service logs behind
echo of instance small balancer instance instance logs small instance to
echo of its its small the the bucket and a balancer
echo behind its instance a writes instance runs and one bucket
echo region writes its one its behind of and a one
echo bucket the region to and small small service to its
echo balancer behind one instance behind logs the the the one
""",
    notes  = "small and small its the of the of logs instance its writes the balancer the service the runs region service",
))

# instance runs region bucket one quick bucket the to one behind the logs of
machines.append(machine(
    name   = "server-51",
    script = """#!/bin/sh
set -eu
echo one of runs service one runs region and the its
echo instance behind bucket service small of small the the quick
echo region its writes the small of small of balancer of
echo region the instance balancer the one a balancer instance quick
echo writes the one service the behind one its runs balancer
echo runs one bucket the region the the one behind behind
echo balancer logs the writes quick to the logs the region
printf "%s\\n" "the small its balancer and one the service"
""",
    notes  = "the of the quick its of its logs balancer behind service quick service a one behind service region a behind",
))

# bucket behind the writes service the service service and its instance quick the small
machines.append(machine(
    name   = "server-52",
    script = """#!/bin/sh
set -eu
echo the bucket and quick small the writes writes to behind
echo the of logs and the and the of quick behind
echo behind of its and region of its one a of
echo to the one region quick small the the runs behind
echo a its logs its behind quick service the to writes
echo writes behind the a service the behind service one one
echo the and of writes service one logs runs to region
""",
    notes  = "to logs bucket the writes behind runs behind the logs quick behind quick region a and the small one the",
))

# of its the one instance one the a bucket balancer its region runs to
machines.append(machine(
    name   = "server-53",
    script = """#!/bin/sh
set -eu
echo the balancer a the balancer the the instance to runs
echo balancer and small writes region service its the instance of
echo the its the small a and a the region quick
echo bucket one and balancer behind and writes service a behind
echo runs its writes to its its a one instance the
echo the logs and service and the balancer writes quick a
echo writes of small and service instance small logs behind one
printf "%s\\n" "and its its logs of its writes the"
""",
    notes  = "one and quick its writes the quick a the the logs a the writes bucket bucket logs and logs instance",
))

# the the its its to logs instance bucket the a writes instance a behind
machines.append(machine(
    name   = "server-54",
    script = """#!/bin/sh
set -eu
echo balancer the the the service service quick and behind writes
echo one logs the one balancer logs runs its instance service
echo one balancer behind of small bucket to a small to
echo writes its of runs runs region service its small instance
echo bucket the small quick the small the a region instance
echo service a its the instance and the behind to to
echo small of bucket balancer a instance of writes and one
""",
    notes  = "the runs quick of the one its writes region region instance the its behind the the bucket of quick small",
))

# region the its region quick one of the service instance writes region balancer bucket
machines.append(machine(
    name   = "server-55",
    script = """#!/bin/sh
set -eu
echo quick one region region a runs small the instance small
echo service one the and the balancer bucket behind its behind
echo one runs of service the logs instance of bucket writes
echo small bucket small the of quick service region bucket a
echo one of the instance to behind its one balancer logs
echo to instance writes region region quick and a region small
echo the one the quick and writes one small bucket quick
printf "%s\\n" "bucket of bucket its one balancer a small"
""",
    notes  = "and quick the logs region to quick instance quick writes the balancer quick the the runs of the small writes",
))

# the service a the to small to instance quick one bucket the service small
machines.append(machine(
    name   = "server-56",
    script = """#!/bin/sh
set -eu
echo one behind logs balancer a small writes quick runs runs
echo runs the and its small the service balancer its its
echo the the quick quick instance behind and the of writes
echo and one a a behind instance its a region service
echo the small a one and region runs the quick of
echo quick the runs the service the balancer behind the behind
echo balancer the and bucket one its its instance writes to
""",
    notes  = "one runs runs one region balancer a balancer to of instance balancer quick service balancer runs instance the a the",
))

# instance runs runs bucket quick a its one of small the to one and
machines.append(machine(
    name   = "server-57",
    script = """#!/bin/sh
set -eu
echo runs the the a behind instance region instance one a
echo balancer its small writes logs a region behind writes region
echo service the a quick quick the its runs behind behind
echo instance small the the balancer and bucket writes balancer to
echo and service the quick writes runs and runs and service
echo logs service instance its one to its the writes the
echo the writes writes behind quick service small runs region small
printf "%s\\n" "and a bucket instance region runs small one"
""",
    notes  = "service quick the quick small the quick behind writes the one service region region writes to the and of of",
))

# to the the writes runs logs a of a of logs logs a balancer
machines.append(machine(
    name   = "server-58",
    script = """#!/bin/sh
set -eu
echo and region logs to region one its writes one service
echo behind quick the small bucket service service the balancer a
echo behind the the quick to of of bucket the balancer
echo the runs the behind balancer logs one small small the
echo balancer to logs service one and and writes a one
echo to small one the logs writes quick logs to instance
echo runs of balancer the quick of writes a logs and
""",
    notes  = "a region the service bucket of runs region quick behind the instance service one and behind small balancer balancer its",
))

# instance the the its to its quick instance the and behind the a region
machines.append(machine(
    name   = "server-59",
    script = """#!/bin/sh
set -eu
echo logs a the and small instance runs and one the
echo service writes of the logs of logs bucket logs a
echo its to logs one the writes bucket of its balancer
echo a runs bucket the one small one region quick to
echo to quick runs small runs behind bucket region writes one
echo writes service writes service balancer one writes writes its one
echo behind behind and the its its a the logs bucket
printf "%s\\n" "one region small and and service balancer region"
""",
    notes  = "the to runs and to and bucket the the a to to and the runs service and to small its",
))

# its behind of a the a the one service bucket behind the balancer quick
machines.append(machine(
    name   = "server-60",
    script = """#!/bin/sh
set -eu
echo service a instance the writes balancer logs behind the of
echo to bucket one small the quick and instance service the
echo of and quick and the of quick small balancer quick
echo behind writes small the region small and to runs and
echo writes bucket writes of to instance the balancer writes balancer
echo writes one one of a behind behind the quick balancer
echo region writes a the small the service bucket its quick
""",
    notes  = "the one the of its quick one one a its of logs runs region its runs bucket the bucket region",
))

# and quick the logs region region logs instance of quick one one runs service
machines.append(machine(
    name   = "server-61",
    script = """#!/bin/sh
set -eu
echo to runs logs runs instance the a the its and
echo writes region small writes bucket a its service the the
echo runs to quick logs service its its to the runs
echo quick service the behind region a behind the to one
echo and the small its a the region behind the runs
echo the behind service a service a service to a writes
echo bucket and quick a instance small to logs balancer the
printf "%s\\n" "writes the one and writes balancer the quick"
""",
    notes  = "one the instance the writes one the region instance a quick service and service logs the the one service one",
))

# its writes the quick the the the bucket one the writes quick quick the
machines.append(machine(
    name   = "server-62",
    script = """#!/bin/sh
set -eu
echo and its behind small a and balancer and balancer to
echo quick of runs one small the quick the and instance
echo its writes of a small to the bucket the of
echo the and logs the balancer small quick a instance balancer
echo instance bucket instance its service small runs one the and
echo balancer a service bucket quick its the and service a
echo logs its runs service bucket quick of its a the
""",
    notes  = "service its balancer instance service instance to the quick a one writes one logs region instance runs balancer its the",
))

# balancer of region of behind region writes the bucket the region bucket logs logs
machines.append(machine(
    name   = "server-63",
    script = """#!/bin/sh
set -eu
echo behind writes behind small one one bucket one instance the
echo to the logs the instance the logs one of quick
echo bucket a the bucket of the logs region of writes
echo bucket bucket and the runs runs behind of instance service
echo balancer region and region quick behind instance runs of service
echo one balancer the region its the instance its the to
echo one bucket the logs the runs writes logs a to
printf "%s\\n" "instance the behind the service the behind and"
""",
    notes  = "balancer quick balancer one to a the bucket to the runs bucket service service writes of logs the one region",
))

# its writes logs to the of runs balancer a the runs balancer to behind
machines.append(machine(
    name   = "server-64",
    script = """#!/bin/sh
set -eu
echo one bucket its logs its small the service a the
echo one to balancer a behind behind one one the runs
echo logs balancer a the a of region writes one of
echo its quick and bucket the the small of the behind
echo the one a its bucket the bucket region the the
echo one service service behind behind balancer quick writes writes service
echo small region the bucket to quick small to the runs
""",
    notes  = "writes to bucket instance the writes region the to the bucket a one region writes balancer behind balancer quick behind",
))

# of of runs logs the runs service writes small logs the behind of region
machines.append(machine(
    name   = "server-65",
    script = """#!/bin/sh
set -eu
echo a logs instance to quick behind to logs behind runs
echo bucket writes a of to logs one to instance a
echo logs one small the a the the its behind behind
echo behind the region balancer bucket and bucket region service writes
echo small to a bucket the runs logs the the quick
echo balancer bucket quick the one a logs bucket balancer balancer
echo of the instance its region of instance region logs the
printf "%s\\n" "behind region the a and the to writes"
""",
    notes  = "small writes of a one service bucket runs region logs region small behind a to quick quick bucket bucket of",
))

# its a small bucket runs a bucket of a a region a logs the
machines.append(machine(
    name   = "server-66",
    script = """#!/bin/sh
set -eu
echo quick runs writes a region balancer the logs small a
echo and balancer the small service service the logs writes runs
echo its writes bucket service service bucket the the the the
echo one small service its instance the of behind bucket of
echo of region the bucket bucket the logs runs its writes
echo a runs bucket logs runs one service region logs small
echo small of writes writes and runs the and a of
""",
    notes  = "balancer behind the logs bucket the logs bucket behind and small bucket one behind logs the the of runs writes",
))

# behind balancer a its the a bucket to writes small the instance the region
machines.append(machine(
    name   = "server-67",
    script = """#!/bin/sh
set -eu
echo behind logs one bucket one of the the behind region
echo a instance writes balancer runs runs behind the writes logs
echo runs its the the the instance of the and service
echo behind the its balancer its and the runs the quick
echo the bucket the runs to service balancer logs behind region
echo quick behind instance the its its balancer service the one
echo behind one logs a a instance the region runs small
printf "%s\\n" "runs behind and the runs small the instance"
""",
    notes  = "the region the runs and the and small its to logs runs quick service to balancer region small bucket the",
))

# a quick to the behind small instance a service instance writes one quick to
machines.append(machine(
    name   = "server-68",
    script = """#!/bin/sh
set -eu
echo one behind of service bucket instance the quick of region
echo service writes its bucket small to one the logs the
echo balancer one and region its bucket the the its region
echo its a writes region one small region to behind one
echo quick instance bucket the logs region service region to the
echo balancer the and small region balancer behind writes service service
echo logs the instance runs service balancer instance of quick quick
""",
    notes  = "to behind small writes the a balancer region one to its quick its bucket the writes and its of bucket",
))

# of region behind the its the logs logs to balancer to the runs its
machines.append(machine(
    name   = "server-69",
    script = """#!/bin/sh
set -eu
echo its logs bucket behind quick service the the region writes
echo the behind writes the behind runs instance and small behind
echo of the quick writes and a a instance the the
echo one of service quick bucket behind behind one region runs
echo quick and the the and region balancer runs service the
echo one and small of writes to small writes the writes
echo balancer small runs logs logs of to region behind the
printf "%s\\n" "and service its and region region to service"
""",
    notes  = "service a runs balancer logs balancer balancer service behind the behind the its writes quick and the small service its",
))

# its of small one runs region behind the and quick the a the the
machines.append(machine(
    name   = "server-70",
    script = """#!/bin/sh
set -eu
echo small quick instance logs to balancer balancer small the quick
echo quick bucket of to region the service instance its quick
echo balancer quick bucket the bucket the instance balancer quick a
echo quick one runs balancer the writes region bucket the service
echo to bucket region of behind region and of quick writes
echo to the to service balancer its instance service region a
echo to quick a quick one runs the the behind a
""",
    notes  = "instance instance service balancer quick its instance logs a writes logs runs of its service behind one region the the",
))

# bucket and bucket runs service region of its and a behind and one balancer
machines.append(machine(
    name   = "server-71",
    script = """#!/bin/sh
set -eu
echo logs the logs bucket instance and behind instance small of
echo region one quick and runs one instance writes small small
echo a small the of a instance writes service instance to
echo its behind the and its and the region runs and
echo logs bucket bucket the instance bucket service the and and
echo service the one its runs small writes writes its instance
echo the one region runs quick bucket the small one its
printf "%s\\n" "its logs region region the quick and service"
""",
    notes  = "runs and behind region region the behind of balancer the to the runs logs the a behind bucket the runs",
))

# balancer service bucket bucket small and behind service the instance a to and balancer
machines.append(machine(
    name   = "server-72",
    script = """#!/bin/sh
set -eu
echo a service and of of to and logs writes the
echo the bucket the writes one one the of runs the
echo instance one the the balancer bucket a runs the the
echo the bucket small a service the of behind region bucket
echo service to behind of logs logs writes behind its of
echo a to logs and behind behind small the instance instance
echo logs bucket quick service of the logs balancer balancer bucket
""",
    notes  = "region and logs bucket bucket one the region one logs its instance the balancer the writes bucket service writes the",
))

# small behind the a runs one service logs one logs a the the small
machines.append(machine(
    name   = "server-73",
    script = """#!/bin/sh
set -eu
echo and the quick instance small one one the small the
echo behind service one writes the to its quick balancer region
echo region the runs bucket and to logs the balancer runs
echo bucket quick small bucket service balancer region bucket its to
echo service its of runs behind and runs the bucket the
echo one and the bucket one a service runs its region
echo balancer quick bucket bucket one logs a bucket region runs
printf "%s\\n" "one service instance instance behind the writes runs"
""",
    notes  = "and the the a quick its the balancer instance writes balancer and to behind behind service instance runs a one",
))

# the of bucket region of the to of of the the its service one
machines.append(machine(
    name   = "server-74",
    script = """#!/bin/sh
set -eu
echo logs its to quick service the logs one and runs
echo to the small service one the the the region bucket
echo its behind bucket the instance its small a quick the
echo of writes the to to behind runs service small runs
echo region the balancer service instance writes service to instance one
echo and writes service service the logs writes and a region
echo quick and the the the writes behind bucket the service
""",
    notes  = "region bucket and to the behind quick bucket and of logs small the writes balancer service logs behind bucket quick",
))

# the behind runs the its region small bucket region of the instance of quick
machines.append(machine(
    name   = "server-75",
    script = """#!/bin/sh
set -eu
echo behind runs instance region its of behind behind bucket region
echo the of bucket the the the the runs service a
echo region of and a instance quick runs small of service
echo balancer its region to small balancer service a the writes
echo behind its instance writes bucket the and a to region
echo service service runs service the writes runs a runs its
echo instance a behind the of one bucket a a behind
printf "%s\\n" "its logs to a instance runs instance writes"
""",
    notes  = "the bucket the writes small the its region writes runs runs of runs one one behind region of instance region",
))

# writes instance of behind balancer a and small region instance behind one bucket balancer
machines.append(machine(
    name   = "server-76",
    script = """#!/bin/sh
set -eu
echo to a the writes of of behind writes to the
echo runs and bucket instance region its logs the balancer and
echo a region writes behind bucket the small the service a
echo one region quick one quick behind bucket writes of small
echo logs instance and instance to balancer writes its and quick
echo one of logs writes of its small logs bucket a
echo a a region small the quick the to runs balancer
""",
    notes  = "its small its instance instance quick logs to balancer behind region service bucket region the of one its the instance",
))

# and logs the writes region bucket region the and region its instance its its
machines.append(machine(
    name   = "server-77",
    script = """#!/bin/sh
set -eu
echo small the logs the balancer and writes the to quick
echo the instance small instance to the the service runs its
echo region to behind behind logs small small logs instance its
echo the of behind its one its behind one the small
echo region and a service runs to behind quick one bucket
echo behind the one and to a small balancer logs region
echo and instance balancer quick and logs runs service writes quick
printf "%s\\n" "service one the logs the one writes balancer"
""",
    notes  = "service one region and of service one the one the behind bucket the quick service a and region its and",
))

# small service the of the logs quick and bucket writes the runs the region
machines.append(machine(
    name   = "server-78",
    script = """#!/bin/sh
set -eu
echo region service balancer region its logs the small a a
echo its a to region balancer quick logs region small region
echo the and service and its a the logs its region
echo a balancer behind to region quick quick a writes bucket
echo region its behind its behind the runs balancer its to
echo to quick a runs balancer the logs and quick one
echo logs runs one one small one and the bucket balancer
""",
    notes  = "the its logs its the and behind the balancer service bucket logs quick and writes behind region quick one bucket",
))

# balancer one of logs logs the runs logs the runs the bucket the runs
machines.append(machine(
    name   = "server-79",
    script = """#!/bin/sh
set -eu
echo and instance quick its the the to service one service
echo small and the the quick service service logs the region
echo the a the the bucket service the logs the a
echo a runs service to behind the one behind one writes
echo the a small the region the instance balancer the service
echo a small quick a region logs logs small service bucket
echo the balancer quick balancer logs the bucket region instance the
printf "%s\\n" "balancer writes writes writes one bucket behind a"
""",
    notes  = "a service service region balancer service one writes behind behind logs logs to to behind a writes instance to of",
))

# to instance to behind quick region one quick one its region quick bucket instance
machines.append(machine(
    name   = "server-80",
    script = """#!/bin/sh
set -eu
echo instance instance logs the the a its balancer behind balancer
echo the a a instance its the and logs balancer quick
echo behind to logs to behind region the writes service instance
echo and its runs of writes small service its the the
echo small one of and one and behind a runs instance
echo region a writes its runs runs quick and runs to
echo the the of to runs writes behind small service region
""",
    notes  = "behind one instance of service small small bucket instance behind its small logs the runs of and of runs quick",
))

# the a of runs of bucket runs of and the a writes balancer runs
machines.append(machine(
    name   = "server-81",
    script = """#!/bin/sh
set -eu
echo service region small region one service logs logs one service
echo logs instance small the service and region a quick its
echo logs the region writes logs to the region instance a
echo instance bucket the writes quick quick instance a runs the
echo and instance region service quick the behind its the writes
echo region logs the balancer service runs the instance behind one
echo service its behind instance behind quick and instance small balancer
printf "%s\\n" "quick runs behind service writes balancer its runs"
""",
    notes  = "writes quick the runs instance region balancer quick runs runs writes a writes the bucket service writes logs of to",
))

# region the logs one bucket bucket behind to of writes behind instance logs small
machines.append(machine(
    name   = "server-82",
    script = """#!/bin/sh
set -eu
echo a quick bucket bucket a small behind writes quick instance
echo to the the balancer its behind bucket the logs small
echo logs logs region to service instance the of and behind
echo writes service the the a the runs and its the
echo its balancer service the the quick region one small a
echo logs its the runs balancer the small its region runs
echo to the writes to small bucket service the the to
""",
    notes  = "region runs and the one logs to the region quick small logs to logs of to to behind behind its",
))

# one logs instance balancer small to to the its the region balancer logs small
machines.append(machine(
    name   = "server-83",
    script = """#!/bin/sh
set -eu
echo instance a the the a balancer small runs its and
echo of the the its its service to of region the
echo instance instance a writes region the the quick quick and
echo of of of to balancer the its its its one
echo quick region its small balancer quick one region instance one
echo runs to quick and logs service to of instance logs
echo to bucket bucket of a bucket one service logs a
printf "%s\\n" "the its bucket the region to the one"
""",
    notes  = "behind a runs region writes the the to bucket balancer to a a region behind the the the balancer one",
))

# quick small the one and one service region the quick region its writes one
machines.append(machine(
    name   = "server-84",
    script = """#!/bin/sh
set -eu
echo one one balancer one to bucket the service instance logs
echo logs runs and bucket a the to writes region writes
echo a the region region writes bucket runs a and runs
echo bucket balancer balancer the one one its behind bucket instance
echo writes runs to the behind its and runs of region
echo the writes behind the behind the to runs region runs
echo its of region quick behind and a region region the
""",
    notes  = "one and to runs of balancer one the a and instance of runs runs to behind region runs logs one",
))

# instance balancer the region writes runs one logs to instance balancer region bucket behind
machines.append(machine(
    name   = "server-85",
    script = """#!/bin/sh
set -eu
echo instance a the instance a the behind the writes a
echo the region one and a its the and behind the
echo quick balancer of one service of its to one small
echo writes the behind one of a runs one the and
echo small small balancer the runs its region of and region
echo service quick service service the a instance service balancer the
echo small service a a the logs small service logs runs
printf "%s\\n" "runs quick the its one the writes quick"
""",
    notes  = "bucket region behind service runs of runs one instance small the balancer instance runs quick and to a quick a",
))

# region bucket and instance a the service quick its to small behind a service
machines.append(machine(
    name   = "server-86",
    script = """#!/bin/sh
set -eu
echo the instance instance the bucket bucket quick and instance writes
echo region and region one writes a instance the the small
echo the its its instance runs to bucket the region its
echo small region its to its small of the instance one
echo its the of the service quick service instance the small
echo behind behind small one instance the region region a behind
echo and small its quick the of service a the region
""",
    notes  = "instance instance behind writes to its logs bucket of quick balancer the one the the instance service the behind small",
))

# a the service a balancer instance region the behind writes instance of bucket of
machines.append(machine(
    name   = "server-87",
    script = """#!/bin/sh
set -eu
echo runs behind small balancer behind the one bucket the balancer
echo quick writes the region the the small logs bucket the
echo behind writes small region behind service of the bucket a
echo of behind a behind bucket logs the and balancer bucket
echo quick small to of its its runs and the runs
echo logs the writes service the the of logs the and
echo small its quick instance of instance behind runs its balancer
printf "%s\\n" "its bucket runs writes bucket service behind a"
""",
    notes  = "service writes the the a of to service its small of the logs writes writes a a balancer runs to",
))

# its service to a the quick instance and runs the behind region the logs
machines.append(machine(
    name   = "server-88",
    script = """#!/bin/sh
set -eu
echo the its logs to the balancer and behind the small
echo instance the service small bucket its writes small region quick
echo a the service the the bucket the region to a
echo and small region logs balancer the region to to instance
echo balancer service service to the the to to runs quick
echo region and one region its runs the quick balancer service
echo the region and the and the behind to runs the
""",
    notes  = "and one writes of the instance behind its one region behind bucket writes its bucket behind the a balancer a",
))

# region logs to its logs and its runs writes to and of bucket behind
machines.append(machine(
    name   = "server-89",
    script = """#!/bin/sh
set -eu
echo small its the writes runs of logs quick quick writes
echo the the the of of writes of logs balancer quick
echo balancer region the writes logs bucket small logs service writes
echo the its of its its logs one the service logs
echo behind service bucket small of region instance balancer one a
echo to behind service service writes and small one the the
echo service balancer writes the the logs small service instance the
printf "%s\\n" "its one a the runs writes its service"
""",
    notes  = "bucket and quick the region the balancer the logs the a a the a the small a its the to",
))

# the instance one the bucket to the of the logs bucket writes a a
machines.append(machine(
    name   = "server-90",
    script = """#!/bin/sh
set -eu
echo logs runs the of one its instance balancer behind the
echo instance of runs the one quick the small the bucket
echo to bucket and the quick quick small bucket to one
echo behind to behind of its a bucket instance its writes
echo instance balancer the writes instance small service the the of
echo of the of the and of of of and a
echo instance and service the the small its behind quick runs
""",
    notes  = "the writes logs small its quick behind quick the the and and of its service region quick writes behind balancer",
))

# its one small and the logs the region to the bucket region its quick
machines.append(machine(
    name   = "server-91",
    script = """#!/bin/sh
set -eu
echo one runs its bucket the quick the bucket of small
echo logs region bucket the balancer region one behind the one
echo balancer its the behind its a small quick balancer a
echo and bucket the instance its service and one behind the
echo logs its balancer the the the instance quick behind logs
echo to to one behind and of the runs the a
echo one to one the bucket and service small writes bucket
printf "%s\\n" "behind bucket runs to writes runs the small"
""",
    notes  = "the small of small service balancer the behind of behind behind balancer the a service its the of behind writes",
))

# the the the balancer the the instance runs service its its one to its
machines.append(machine(
    name   = "server-92",
    script = """#!/bin/sh
set -eu
echo balancer of the one writes bucket balancer service the small
echo small small the instance region a balancer the of of
echo one the instance the runs a to the region and
echo the and balancer logs to behind and bucket and small
echo bucket its a and instance balancer its quick writes the
echo the quick runs the writes one service the the logs
echo to to and of instance balancer to region instance bucket
""",
    notes  = "of runs logs behind the balancer its instance a service the the to behind to balancer bucket bucket of and",
))

# the region one runs of bucket region the quick the a its to its
machines.append(machine(
    name   = "server-93",
    script = """#!/bin/sh
set -eu
echo a and region to region the quick the small small
echo to balancer small the instance runs one and the quick
echo writes a quick the one the one instance its of
echo behind small balancer runs service writes and instance quick to
echo bucket behind the small writes balancer runs quick balancer logs
echo quick runs region bucket to balancer balancer runs logs runs
echo small and a and one of a runs the writes
printf "%s\\n" "balancer the one its writes quick the its"
""",
    notes  = "small service one instance service its quick bucket service to the the and the bucket logs balancer runs to its",
))

# writes runs behind to instance the balancer quick runs region runs the one bucket
machines.append(machine(
    name   = "server-94",
    script = """#!/bin/sh
set -eu
echo small of instance runs instance the instance of the behind
echo writes of of runs of logs behind one to its
echo a the bucket writes of small the behind region instance
echo and to quick balancer small writes logs a service behind
echo its its service small small its and balancer small the
echo and runs balancer region the the to instance behind the
echo one runs writes logs runs small region the its logs
""",
    notes  = "writes one to and small of service logs logs the and writes one region balancer the small runs runs the",
))

# a its small behind and one instance the writes the small and a balancer
machines.append(machine(
    name   = "server-95",
    script = """#!/bin/sh
set -eu
echo its behind of region quick logs small of the the
echo one the quick instance runs writes service one its the
echo the behind bucket logs the instance its small quick the
echo a the region balancer balancer logs the instance runs balancer
echo quick instance the to a the instance to its service
echo the to bucket service of the the and bucket a
echo logs region bucket balancer instance service of service writes of
printf "%s\\n" "balancer logs small the region region and service"
""",
    notes  = "its the one small its small service of instance of a logs small behind logs instance and the to small",
))

# writes one writes region the to of the a quick the service balancer to
machines.append(machine(
    name   = "server-96",
    script = """#!/bin/sh
set -eu
echo of balancer behind its logs writes quick balancer its quick
echo region service and one the writes runs the writes behind
echo logs the one region logs and and bucket bucket small
echo a small behind service of the logs of balancer the
echo writes instance runs the of service one runs runs bucket
echo of region balancer its the behind logs small small quick
echo and balancer writes service writes its logs the balancer and
""",
    notes  = "quick to balancer bucket to writes the and region the small of the the bucket a one the writes balancer",
))

# a logs the of one a a instance service writes instance the of bucket
machines.append(machine(
    name   = "server-97",
    script = """#!/bin/sh
set -eu
echo the and quick balancer balancer service of runs to the
echo the region behind and runs logs quick one the and
echo instance balancer a one its to of service writes of
echo region its its runs the of writes writes small the
echo its a logs the region service instance the service a
echo region region balancer to quick small service its quick region
echo the one its instance one the writes and service of
printf "%s\\n" "logs and the a instance to of the"
""",
    notes  = "logs writes one instance bucket its one writes to and service behind writes logs the logs bucket bucket runs its",
))

# quick balancer quick one a quick its small of quick region runs logs a
machines.append(machine(
    name   = "server-98",
    script = """#!/bin/sh
set -eu
echo logs balancer service its its bucket service runs logs the
echo small balancer writes quick logs region the quick the its
echo and balancer instance logs behind one its the and quick
echo writes to logs small logs instance one its and instance
echo bucket the of quick region service small logs logs logs
echo one of a writes logs balancer the bucket its small
echo logs the region runs region writes of balancer its a
""",
    notes  = "one region the its bucket instance small logs writes the the the region logs instance writes to the region balancer",
))

# runs balancer to the behind to region of small small service the the a
machines.append(machine(
    name   = "server-99",
    script = """#!/bin/sh
set -eu
echo behind the logs small the behind region bucket bucket of
echo quick the the the runs behind bucket runs its region
echo and bucket writes region the the region the behind region
echo region and behind the writes the the service service instance
echo region quick a logs region instance region its balancer service
echo small bucket its region region region writes its the logs
echo of the to the quick logs bucket instance region the
printf "%s\\n" "the the its small quick service the a"
""",
    notes  = "balancer region small the of instance the writes service its runs to one bucket instance of of balancer writes a",
))

# behind one runs of to its to quick runs service one its balancer its
machines.append(machine(
    name   = "server-100",
    script = """#!/bin/sh
set -eu
echo balancer the the of one its small writes behind of
echo and quick writes a the behind bucket behind bucket quick
echo of of the the balancer runs small instance small the
echo service to region and service small of of balancer small
echo service instance service to quick instance the runs bucket its
echo runs balancer of service to to runs to runs the
echo bucket writes its the of instance bucket its of the
""",
    notes  = "runs and logs logs to a to to region writes behind behind the a logs service instance one bucket the",
))

# and to to of behind quick quick a region small the region small the
machines.append(machine(
    name   = "server-101",
    script = """#!/bin/sh
set -eu
echo quick a a and and balancer small instance the region
echo quick quick runs runs behind the runs its the to
echo logs the and behind the the to the a balancer
echo logs the quick bucket one balancer the its the quick
echo and of behind region small of a the region to
echo its the service instance region the balancer the of logs
echo of and bucket the runs to to quick writes its
printf "%s\\n" "runs a one the behind small a of"
""",
    notes  = "service the behind its logs the small quick of one the quick one behind of region its service region the",
))

# and service the of instance a to one balancer one writes its its region
machines.append(machine(
    name   = "server-102",
    script = """#!/bin/sh
set -eu
echo and to of the of small service and and behind
echo runs behind region runs behind small region to writes writes
echo logs of the behind behind of balancer small balancer runs
echo of one the to instance logs writes the the one
echo writes and the the service writes logs the small of
echo and writes a logs instance its behind quick service runs
echo its and behind its a logs writes of service the
""",
    notes  = "service the its quick service bucket runs quick a of to one to runs balancer behind behind the runs the",
))

# one a the quick bucket writes the the logs small instance quick logs service
machines.append(machine(
    name   = "server-103",
    script = """#!/bin/sh
set -eu
echo behind of the logs to writes logs bucket service balancer
echo the logs region its one and instance the a writes
echo behind runs a balancer one quick runs service instance balancer
echo quick a the its region and its the small one
echo small bucket small region its runs the balancer instance the
echo balancer of the one instance behind instance runs service the
echo region behind runs the runs to instance writes small the
printf "%s\\n" "one service small quick behind behind runs and"
""",
    notes  = "a to its to a balancer behind region runs to small small bucket the to bucket small one writes writes",
))

# one runs service its balancer bucket balancer small runs small one a instance one
machines.append(machine(
    name   = "server-104",
    script = """#!/bin/sh
set -eu
echo runs service of of and runs instance its of instance
echo and and region a service one bucket service and instance
echo region small the to runs service bucket to to balancer
echo runs region the small instance to one instance and of
echo one instance bucket instance logs a bucket runs balancer one
echo bucket the the bucket runs the service small behind runs
echo the behind service the its one logs the bucket to
""",
    notes  = "service balancer and of logs a a runs balancer a bucket its service the service of the logs quick and",
))

# small to service the writes bucket bucket one its and the writes the bucket
machines.append(machine(
    name   = "server-105",
    script = """#!/bin/sh
set -eu
echo the service and behind service logs bucket of runs small
echo bucket service instance a quick a bucket a its to
echo the to logs bucket bucket region the runs logs of
echo its instance logs instance bucket the runs the of small
echo of small to and runs region region bucket of the
echo service to service logs its balancer of of a to
echo balancer instance region bucket writes balancer and quick region balancer
printf "%s\\n" "the bucket runs the the instance a bucket"
""",
    notes  = "service writes one the the of service the the region service writes logs to to the instance runs the a",
))

# logs the its writes behind runs region bucket and writes quick runs behind instance
machines.append(machine(
    name   = "server-106",
    script = """#!/bin/sh
set -eu
echo balancer service service and the behind the instance to balancer
echo small quick region region the the its a bucket a
echo small the to writes writes bucket behind balancer one one
echo writes runs runs writes writes one the the quick balancer
echo its logs the the behind the of a quick one
echo behind quick region small instance small a its quick logs
echo one instance of instance a region and small one its
""",
    notes  = "of behind behind the to to region and instance and quick a the runs quick the the runs region instance",
))

# region service its a region behind small region to instance the and and behind
machines.append(machine(
    name   = "server-107",
    script = """#!/bin/sh
set -eu
echo quick writes and balancer small balancer to writes and the
echo to behind small quick small service quick writes the instance
echo writes of its one runs the balancer the quick the
echo bucket small behind to quick small the quick quick writes
echo logs a to its logs logs a and behind bucket
echo logs region the the the its quick of runs of
echo of instance instance one service to to logs writes instance
printf "%s\\n" "behind of of small behind the runs its"
""",
    notes  = "one region the service a logs a a region one to small balancer the the service to and a bucket",
))

# instance small the behind region small service region of the the region of quick
machines.append(machine(
    name   = "server-108",
    script = """#!/bin/sh
set -eu
echo the and bucket and service service region writes service one
echo to balancer bucket writes the logs service bucket writes writes
echo quick quick the to region to logs region one the
echo behind instance logs the behind the runs behind and balancer
echo its the logs to and the balancer small quick balancer
echo runs instance writes the writes writes a the instance quick
echo bucket small logs runs to behind to logs region the
""",
    notes  = "of quick region balancer writes its the one logs small writes and to writes runs runs its and a runs",
))

# its one the quick the of its of region runs the a bucket and
machines.append(machine(
    name   = "server-109",
    script = """#!/bin/sh
set -eu
echo behind the small one the the of balancer the logs
echo of the behind instance behind a logs writes the the
echo behind writes one instance logs service runs the balancer quick
echo balancer quick instance behind runs and region writes a one
echo balancer of instance a to to region small and small
echo instance its and its quick behind the to region runs
echo the logs the one the and small the the and
printf "%s\\n" "its service one balancer region writes the and"
""",
    notes  = "region small bucket the balancer and small to bucket its service runs runs runs its the to region and to",
))

# service quick instance service to the writes of writes to behind instance small of
machines.append(machine(
    name   = "server-110",
    script = """#!/bin/sh
set -eu
echo service balancer and and one logs one one to and
echo service a instance small small bucket its of behind logs
echo bucket a small to region writes balancer balancer and to
echo to behind and one small of service to bucket writes
echo balancer its instance and writes and the behind its balancer
echo to the small one quick to quick its balancer of
echo balancer runs to its runs quick small the of a
""",
    notes  = "balancer bucket the to of a runs and small and behind quick a of of quick runs to and small",
))

# runs the the behind to quick of behind and and of of instance behind
machines.append(machine(
    name   = "server-111",
    script = """#!/bin/sh
set -eu
echo and its writes the service a the runs region balancer
echo the of region writes logs writes behind instance instance quick
echo of small service a the a writes bucket region behind
echo quick the the quick behind quick its behind and to
echo its one one quick writes region bucket balancer logs quick
echo a one of runs service to its quick of of
echo service runs runs small small the service service its logs
printf "%s\\n" "instance quick instance and and runs a to"
""",
    notes  = "service balancer the writes service to quick one runs region behind instance writes the to and instance logs the bucket",
))

# to logs region one to small logs the the behind balancer to of its
machines.append(machine(
    name   = "server-112",
    script = """#!/bin/sh
set -eu
echo of a the service and a the the writes service
echo its instance of a the the the small small the
echo one the of small one small writes the and of
echo bucket bucket quick the service service service to logs bucket
echo runs the its one bucket of to logs to to
echo small small instance and the to instance of service and
echo runs its bucket bucket service the of runs one one
""",
    notes  = "the service to runs and of the instance behind of of writes a behind balancer behind one quick of the",
))

# the small instance logs to one the and service the service one and of
machines.append(machine(
    name   = "server-113",
    script = """#!/bin/sh
set -eu
echo a instance its the one balancer runs runs writes and
echo of one a instance logs of runs its balancer the
echo a and quick small balancer the one bucket logs runs
echo service small balancer quick bucket region instance its logs of
echo the balancer the a to its balancer of runs the
echo of service the logs a balancer behind the region to
echo behind the the region writes region service and service its
printf "%s\\n" "runs balancer small the writes bucket the a"
""",
    notes  = "a the behind its bucket the the writes of and its the to the one a one instance and logs",
))

# the the and of logs small one to instance of of of bucket behind
machines.append(machine(
    name   = "server-114",
    script = """#!/bin/sh
set -eu
echo one the logs quick bucket a writes writes service to
echo instance instance its region behind quick of writes writes to
echo balancer bucket the its the small region bucket writes bucket
echo one balancer runs writes logs of behind the to writes
echo behind the runs of logs logs logs behind to service
echo behind writes behind small its balancer bucket logs balancer one
echo quick of bucket of quick small of instance the behind
""",
    notes  = "quick service balancer quick the and the quick bucket its quick writes and and quick quick instance balancer behind behind",
))

# instance and bucket bucket balancer bucket the writes its bucket quick its its writes
machines.append(machine(
    name   = "server-115",
    script = """#!/bin/sh
set -eu
echo balancer to of balancer service runs runs small small writes
echo logs of service writes of to the region logs service
echo one the a the bucket logs the region bucket behind
echo the of small the the the to the writes its
echo and its of instance its of of to one to
echo of logs its logs instance quick of to behind its
echo the the instance service of one its one to one
printf "%s\\n" "behind balancer logs quick small the small to"
""",
    notes  = "the writes one balancer balancer behind a logs a the the the instance bucket the its instance and one to",
))

# the bucket balancer region service its small its bucket balancer region the the one
machines.append(machine(
    name   = "server-116",
    script = """#!/bin/sh
set -eu
echo bucket a service runs instance service balancer instance the small
echo behind its bucket the behind writes writes one to to
echo of a bucket bucket logs and the a its quick
echo its the service service the service instance instance of one
echo behind bucket the the its the behind and balancer and
echo the region writes logs writes small logs a behind and
echo the one service region a behind and one balancer behind
""",
    notes  = "of of small bucket instance a service the to its region the bucket runs and to one the one small",
))

# and the behind small behind writes the balancer to small to region logs instance
machines.append(machine(
    name   = "server-117",
    script = """#!/bin/sh
set -eu
echo to quick runs the one to to one one quick
echo small small region instance balancer and balancer one to service
echo bucket balancer region small instance to runs a writes bucket
echo instance the behind its and behind small balancer writes service
echo quick instance quick the a balancer bucket the runs logs
echo the one region region quick logs to of one the
echo region the writes to logs to writes logs bucket the
printf "%s\\n" "the small of bucket the writes service region"
""",
    notes  = "small of behind region to runs instance bucket bucket writes behind and one and the instance one bucket quick to",
))

# its behind a the balancer the instance behind quick service instance bucket to balancer
machines.append(machine(
    name   = "server-118",
    script = """#!/bin/sh
set -eu
echo and service logs balancer the and runs a instance balancer
echo region balancer the runs a a and bucket instance behind
echo balancer behind its region writes balancer one region its the
echo instance of to runs balancer one the instance of the
echo balancer to logs service small the to small runs service
echo the service a to balancer to logs instance instance small
echo the runs and instance bucket small runs a one to
""",
    notes  = "service bucket and of to service behind small logs logs and logs the and the instance one bucket region to",
))

# a one of service one the behind the service the quick to the behind
machines.append(machine(
    name   = "server-119",
    script = """#!/bin/sh
set -eu
echo balancer balancer one a region of logs instance region the
echo behind the bucket behind writes logs behind of and writes
echo region one one the the balancer to quick the quick
echo logs writes balancer quick quick instance balancer service region runs
echo to behind of service writes logs runs instance small the
echo to region its the quick to one balancer of the
echo bucket service the bucket the balancer bucket the its bucket
printf "%s\\n" "instance small to the balancer its behind the"
""",
    notes  = "balancer writes writes the service of to a logs logs balancer quick a balancer instance logs runs of behind logs",
))

# small its its writes and to logs quick balancer and behind to runs a
machines.append(machine(
    name   = "server-120",
    script = """#!/bin/sh
set -eu
echo small bucket runs behind bucket region to runs to small
echo service runs bucket the balancer logs instance instance and behind
echo the the region of balancer writes the writes writes instance
echo runs balancer its a the writes quick and runs behind
echo writes logs logs to logs balancer runs the the and
echo its the the the writes the quick the bucket instance
echo runs region the the and to region region service writes
""",
    notes  = "its region to runs the the balancer to balancer writes and of its of of service bucket region small logs",
))

# the instance its the a instance logs the one of small a to the
machines.append(machine(
    name   = "server-121",
    script = """#!/bin/sh
set -eu
echo a of the runs the to region and a of
echo logs the logs bucket logs writes service and the the
echo the service writes behind small quick a service the its
echo small behind a the the balancer quick to writes logs
echo a the logs region runs one region instance to the
echo the region the quick logs runs balancer bucket instance and
echo the writes the logs runs the instance region a quick
printf "%s\\n" "the the of balancer to instance the to"
""",
    notes  = "behind of runs to and behind writes bucket the balancer logs quick bucket a region and the logs behind to",
))

# and quick behind writes the runs the bucket bucket the region instance of logs
machines.append(machine(
    name   = "server-122",
    script = """#!/bin/sh
set -eu
echo quick the balancer service of small writes a the runs
echo runs instance the service and region of region the to
echo behind writes region behind logs balancer behind service instance and
echo balancer one the quick its the balancer of bucket service
echo its a of region to and the and writes logs
echo instance runs writes its its to quick logs the its
echo instance the bucket the small the to of a one
""",
    notes  = "the of small its its its the region runs the service of balancer the the the region a runs bucket",
))

# to a runs behind bucket instance quick logs the its balancer runs behind small
machines.append(machine(
    name   = "server-123",
    script = """#!/bin/sh
set -eu
echo instance logs quick region behind bucket the the bucket small
echo one balancer the runs logs service one writes and the
echo small writes quick instance instance the instance to runs quick
echo its the and bucket runs logs and bucket balancer service
echo balancer the runs region service to its the instance small
echo of one service the the to one the small the
echo balancer one behind bucket service region small bucket and region
printf "%s\\n" "region region the one bucket behind bucket the"
""",
    notes  = "quick quick logs balancer of of service its instance a small instance to region balancer quick of its and balancer",
))

# logs one instance quick the small bucket runs a the the small quick and
machines.append(machine(
    name   = "server-124",
    script = """#!/bin/sh
set -eu
echo service runs quick bucket of quick service region region logs
echo a logs runs the the its bucket region writes one
echo writes runs the balancer runs behind logs quick small and
echo logs writes its of quick logs instance instance instance balancer
echo and small bucket region service one to the its its
echo instance small bucket runs bucket the and small of small
echo the the the a to the writes service instance its
""",
    notes  = "bucket one its and the a a runs balancer the the its and region the balancer the balancer the the",
))

# instance the to of behind the one the quick the service the instance writes
machines.append(machine(
    name   = "server-125",
    script = """#!/bin/sh
set -eu
echo logs logs balancer the instance service behind logs to instance
echo instance bucket balancer service region a balancer the one its
echo region its one quick runs to balancer a to the
echo balancer logs behind behind a logs to of writes the
echo logs its bucket behind bucket small region region the one
echo writes quick the one the instance balancer behind of the
echo the of bucket small logs bucket the small small small
printf "%s\\n" "the the its region the instance region to"
""",
    notes  = "the of the service quick quick and runs and a bucket quick service and logs behind to the the writes",
))

# instance runs region the region one and and runs its small its balancer of
machines.append(machine(
    name   = "server-126",
    script = """#!/bin/sh
set -eu
echo instance one behind bucket balancer a instance to bucket balancer
echo and the writes service region to quick instance the quick
echo one small to of its the a region a bucket
echo region one the writes behind service instance the its instance
echo to region writes region the logs balancer its quick of
echo quick the its the instance instance behind bucket its quick
echo balancer small the small bucket a logs region logs the
""",
    notes  = "writes instance quick service service to region to balancer the the service instance logs writes runs one of to its",
))

# to quick writes the and service behind and the its the of to the
machines.append(machine(
    name   = "server-127",
    script = """#!/bin/sh
set -eu
echo to one runs its a and region logs bucket writes
echo the logs bucket its writes and balancer region small small
echo bucket bucket service instance behind the the instance region balancer
echo balancer bucket a one runs and logs quick bucket and
echo a runs service balancer the and region balancer balancer bucket
echo logs runs bucket the service bucket a one logs to
echo of a the to its the quick one writes of
printf "%s\\n" "to and and runs its the of bucket"
""",
    notes  = "instance the one the of the to the the quick the balancer small service a the quick to the behind",
))

# service and runs small balancer the the quick a quick of runs logs quick
machines.append(machine(
    name   = "server-128",
    script = """#!/bin/sh
set -eu
echo the a logs of a the writes small to service
echo the to bucket region the its instance the one balancer
echo behind runs to of quick of runs behind its its
echo to a behind logs writes and region a bucket region
echo the of bucket service service and the instance bucket its
echo quick region a instance bucket one one small the balancer
echo small one the bucket and behind small quick quick the
""",
    notes  = "behind bucket one runs bucket to one one region and balancer service bucket runs instance behind logs the to logs",
))

# to service logs runs its runs and small service and service instance region behind
machines.append(machine(
    name   = "server-129",
    script = """#!/bin/sh
set -eu
echo runs service one region logs bucket the behind its its
echo instance and and the runs to bucket the instance of
echo bucket and the the writes bucket the the region to
echo the writes logs behind the small logs and and quick
echo balancer region the quick the its small its a writes
echo bucket of one a to and one a the logs
echo behind the the behind bucket service balancer the quick its
printf "%s\\n" "balancer the writes to logs quick instance the"
""",
    notes  = "service to runs its of to the to behind behind instance instance instance instance quick and of to quick its",
))

# one runs of instance its one balancer its small its region service and and
machines.append(machine(
    name   = "server-130",
    script = """#!/bin/sh
set -eu
echo quick balancer a of of small a its region bucket
echo quick its small service writes logs service runs of one
echo its one logs bucket to small a and quick quick
echo and small the region a bucket the instance its bucket
echo its small region the and to quick the behind service
echo runs the the the bucket balancer service behind balancer bucket
echo of to instance quick service logs of the balancer its
""",
    notes  = "runs runs one instance service quick instance runs bucket writes a service small the logs writes instance its its the",
))

# instance bucket bucket region of writes one small of logs bucket behind service region
machines.append(machine(
    name   = "server-131",
    script = """#!/bin/sh
set -eu
echo quick the region balancer the region the logs its of
echo to service small to quick runs the the service region
echo bucket of writes runs bucket its of the bucket behind
echo small bucket one the service region service quick balancer one
echo quick one and and instance the one service instance the
echo service region bucket quick its small and writes of logs
echo quick one bucket one the the bucket service writes the
printf "%s\\n" "of behind behind to instance bucket instance the"
""",
    notes  = "service to of logs the a a the instance to the service logs instance bucket and region balancer and quick",
))

# to and to behind its writes one the behind instance the and small a
machines.append(machine(
    name   = "server-132",
    script = """#!/bin/sh
set -eu
echo writes and behind logs and small the a its a
echo quick and the one to the a quick behind runs
echo one a the the service the the of and the
echo one the logs writes of instance the balancer to logs
echo the writes and one the logs runs region logs quick
echo runs of instance the behind the behind one region region
echo the a the runs writes and the region small bucket
""",
    notes  = "its a logs the region a and the the of writes and region one to writes balancer runs bucket service",
))

# runs its service to behind the runs one runs writes behind logs its runs
machines.append(machine(
    name   = "server-133",
    script = """#!/bin/sh
set -eu
echo the of small logs of runs of service the behind
echo and logs and balancer the logs logs and to region
echo the writes service service the one and one a balancer
echo service instance logs service balancer to of service behind to
echo behind and a and behind behind of runs the the
echo instance the behind instance small and and and behind and
echo the writes of behind one of the the small its
printf "%s\\n" "of logs its to region behind its writes"
""",
    notes  = "balancer to to runs its the a the writes the balancer region logs service the one the service to and",
))

# to quick quick behind instance service logs the service region the its service service
machines.append(machine(
    name   = "server-134",
    script = """#!/bin/sh
set -eu
echo bucket its of instance the logs the small the of
echo balancer logs the balancer one to balancer and behind the
echo to one logs balancer bucket one balancer small its runs
echo its runs to service region bucket the its service service
echo its of the behind of instance logs instance small and
echo small a of small small the balancer a one the
echo and region its runs and quick the balancer writes a
""",
    notes  = "balancer to instance the service its the of of bucket the its to small a of the and behind of",
))

# bucket of the of of of service of the the its runs behind behind
machines.append(machine(
    name   = "server-135",
    script = """#!/bin/sh
set -eu
echo one small behind quick the bucket writes one to and
echo to instance bucket its the bucket balancer writes balancer of
echo writes writes instance instance instance service the writes to the
echo the one to one its its its region bucket its
echo instance region service service instance its to region logs a
echo bucket bucket of a one writes a of logs service
echo the the behind of and balancer writes instance bucket runs
printf "%s\\n" "of behind quick service logs one instance and"
""",
    notes  = "service bucket logs bucket logs the writes small small instance its writes small and runs the balancer bucket instance balancer",
))

# and of instance logs its one the a a the one instance small of
machines.append(machine(
    name   = "server-136",
    script = """#!/bin/sh
set -eu
echo logs service the bucket runs small region region the and
echo bucket small of of instance and instance quick region service
echo region and instance instance the instance the service writes the
echo behind quick the and one to the bucket bucket bucket
echo runs logs and the of a writes the writes the
echo the the balancer one the instance a and to instance
echo instance one small logs one behind a the writes writes
""",
    notes  = "writes the its quick behind runs to writes of to balancer bucket balancer its writes a quick balancer its instance",
))

# behind the balancer the instance to one a balancer of instance instance logs runs
machines.append(machine(
    name   = "server-137",
    script = """#!/bin/sh
set -eu
echo logs writes region small behind a its service its runs
echo bucket the a the instance quick writes quick balancer runs
echo and balancer of and service instance runs writes the quick
echo writes its and one behind behind one the quick instance
echo service writes bucket of one the its the service its
echo logs region quick region one balancer the writes small balancer
echo of balancer logs of service writes the one a instance
printf "%s\\n" "quick service the of its one the one"
""",
    notes  = "balancer a the logs balancer the its the one logs instance its writes quick region quick runs to writes logs",
))

# instance logs of one region the of instance its one its its region the
machines.append(machine(
    name   = "server-138",
    script = """#!/bin/sh
set -eu
echo behind runs a runs the instance to the small a
echo the the one balancer region one of balancer small to
echo and a one the small the a writes writes balancer
echo its quick region runs small one the writes bucket runs
echo writes and instance runs one one runs quick quick of
echo logs the instance balancer the of balancer small and the
echo a a one a and one the writes its and
""",
    notes  = "balancer a small writes the and bucket to the runs writes runs one and to behind its of writes behind",
))

# region one runs writes quick instance writes the region logs quick service logs writes
machines.append(machine(
    name   = "server-139",
    script = """#!/bin/sh
set -eu
echo the writes logs bucket bucket to the logs bucket and
echo its behind one one a of balancer writes region balancer
echo the bucket service service service to of a logs region
echo and its quick and small logs region the writes its
echo region runs bucket runs instance service service and balancer small
echo to writes logs to small service runs and the region
echo one to instance behind small balancer a quick quick the
printf "%s\\n" "a service the of region the a and"
""",
    notes  = "bucket behind balancer the one quick service small the the runs its behind its quick instance writes the bucket instance",
))

# bucket region writes one region behind a balancer to instance to the service instance
machines.append(machine(
    name   = "server-140",
    script = """#!/bin/sh
set -eu
echo the the a writes logs the logs region the small
echo service quick behind writes logs the the bucket the bucket
echo writes of and runs quick of a behind of bucket
echo logs region the bucket small the runs of the runs
echo small to the writes behind writes quick a writes service
echo writes bucket and bucket the logs region and logs region
echo small writes service and small writes the region bucket the
""",
    notes  = "the instance and logs behind its region balancer its instance small its and the instance one one writes of logs",
))

# writes the region quick service service behind of writes logs writes quick service bucket
machines.append(machine(
    name   = "server-141",
    script = """#!/bin/sh
set -eu
echo balancer its bucket region small runs runs the a runs
echo small of the service runs region balancer the the runs
echo a logs runs one behind service the behind its instance
echo writes the to one a bucket logs runs of the
echo service the bucket balancer to region logs balancer one the
echo service writes a region logs instance balancer service quick behind
echo the a quick balancer region one instance logs writes one
printf "%s\\n" "region to region to small the a of"
""",
    notes  = "to one of region bucket service of the to logs small the its writes the and logs runs writes behind",
))

# logs a service runs and quick bucket of the small behind its of balancer
machines.append(machine(
    name   = "server-142",
    script = """#!/bin/sh
set -eu
echo its of the quick behind the behind and balancer region
echo instance one service bucket service logs instance quick its service
echo the the instance runs service a runs instance the the
echo instance its small the and to the behind behind its
echo the behind instance one balancer writes quick small small one
echo runs balancer instance logs bucket runs logs behind a bucket
echo runs bucket and one logs logs and of runs and
""",
    notes  = "a and the region the a a one the of bucket writes runs the logs small behind the of the",
))

# its logs the service the quick behind behind runs balancer of writes behind and
machines.append(machine(
    name   = "server-143",
    script = """#!/bin/sh
set -eu
echo the instance of service balancer quick of its bucket instance
echo behind small balancer logs the balancer instance balancer to instance
echo and logs the the bucket logs logs region the writes
echo of region of region runs region runs one the a
echo runs the runs behind quick logs logs to small bucket
echo one its of region the a and quick and to
echo the a the service runs and writes balancer of the
printf "%s\\n" "runs the bucket the to and one and"
""",
    notes  = "bucket to and of the small region of to to logs of small instance quick and small behind small quick",
))

# the bucket the to one the bucket bucket the and writes a instance instance
machines.append(machine(
    name   = "server-144",
    script = """#!/bin/sh
set -eu
echo small service to a service runs small quick service one
echo region service runs and bucket writes behind writes region small
echo balancer small to writes small writes one logs quick quick
echo runs quick logs quick bucket the its writes to and
echo balancer one logs quick behind the region quick one writes
echo behind small balancer small the logs small one to bucket
echo its of a one the instance small logs a instance
""",
    notes  = "the of logs small the and bucket instance to small region quick small small to and of balancer service its",
))

# its of the one balancer small and the and runs its the the its
machines.append(machine(
    name   = "server-145",
    script = """#!/bin/sh
set -eu
echo its its service writes small service to its service its
echo its region small balancer one one region logs region writes
echo of to bucket logs small runs balancer bucket a and
echo small one service region a instance balancer writes region a
echo quick one small service logs quick its region one to
echo instance balancer runs the quick its the the logs bucket
echo the quick writes behind small quick instance service logs writes
printf "%s\\n" "the a and writes balancer quick quick small"
""",
    notes  = "balancer balancer small region region small of writes the instance runs bucket the behind instance its the writes runs of",
))

# of balancer of behind small logs balancer quick small runs quick a region to
machines.append(machine(
    name   = "server-146",
    script = """#!/bin/sh
set -eu
echo logs its the behind quick small small instance balancer the
echo of of the region and service its logs writes region
echo bucket the to a its balancer runs bucket service runs
echo writes balancer to and and the runs quick its small
echo region logs runs behind service of the writes and its
echo runs behind behind to balancer region quick the writes writes
echo small writes quick behind to its one its region logs
""",
    notes  = "of instance one behind region the region one instance of instance balancer small quick balancer writes logs of the quick",
))

# service one a quick writes its logs runs of service the a balancer its
machines.append(machine(
    name   = "server-147",
    script = """#!/bin/sh
set -eu
echo logs region behind one region a instance logs small instance
echo writes and small instance logs runs balancer region to balancer
echo region region to the and quick region a one one
echo its behind logs runs and instance small to region logs
echo of of small and writes bucket the region runs balancer
echo service logs of logs the and region the service runs
echo region the small runs instance small runs behind runs small
printf "%s\\n" "the instance one to one a runs the"
""",
    notes  = "small and and of and a a runs region of its the of runs region bucket logs the runs its",
))

# its one bucket balancer region the logs balancer service logs region small and service
machines.append(machine(
    name   = "server-148",
    script = """#!/bin/sh
set -eu
echo runs a writes one instance to the service quick writes
echo behind and runs the behind and and service to behind
echo to bucket the runs to writes logs of region to
echo the runs small logs the one instance balancer writes the
echo a logs balancer one region service its small runs of
echo its region bucket logs the to and its the bucket
echo and balancer the region the writes behind to the bucket
""",
    notes  = "quick and quick quick writes small the and writes the the its and and its the service balancer of small",
))

# small writes writes runs runs balancer a balancer of the instance region the bucket
machines.append(machine(
    name   = "server-149",
    script = """#!/bin/sh
set -eu
echo logs the small service bucket behind logs logs one runs
echo quick a the its service behind balancer to the its
echo service to balancer the behind the a instance of of
echo balancer and the bucket instance its to behind a bucket
echo one bucket bucket runs small bucket its and small its
echo the service runs quick of a region quick behind quick
echo writes the one quick the a to one its balancer
printf "%s\\n" "the a the small one quick runs small"
""",
    notes  = "logs quick small runs small logs writes runs service bucket a service one of instance to the a a the",
))

# instance behind to logs a the balancer of writes small the behind of of
machines.append(machine(
    name   = "server-150",
    script = """#!/bin/sh
set -eu
echo runs the writes of region a the a behind the
echo balancer balancer balancer one instance bucket region the instance the
echo small one quick its writes region to of to its
echo its one region of its instance service a the writes
echo its to its its region to to the runs one
echo a quick balancer its one service runs the a region
echo service of writes to to service region its one small
""",
    notes  = "writes balancer the balancer a behind a a service service bucket runs the of small region and quick to the",
))

# the and and small the balancer runs of behind the logs the a small
machines.append(machine(
    name   = "server-151",
    script = """#!/bin/sh
set -eu
echo behind of service of region to to a the bucket
echo the one runs service small runs quick writes the the
echo bucket the its and quick one small quick its small
echo behind small logs small service region balancer region to and
echo small to the its and the quick to quick to
echo runs service one the the service region balancer one small
echo runs one instance of quick runs service a behind the
printf "%s\\n" "bucket behind of logs the the logs balancer"
""",
    notes  = "the to behind service balancer a the the writes runs instance one instance bucket a and the the its the",
))

# and and small the balancer service writes runs logs instance small quick service its
machines.append(machine(
    name   = "server-152",
    script = """#!/bin/sh
set -eu
echo bucket of writes region writes quick instance instance small and
echo balancer the balancer service behind and runs the of small
echo of the of the the of logs writes to a
echo to the quick behind its the bucket behind quick bucket
echo instance the balancer writes to small balancer one of small
echo the behind balancer balancer region the small and and a
echo small quick and instance logs bucket logs service a a
""",
    notes  = "instance its writes the its of logs the bucket runs one bucket one behind the and of and the service",
))

# one and the runs behind instance behind and and quick region its instance and
machines.append(machine(
    name   = "server-153",
    script = """#!/bin/sh
set -eu
echo writes behind of of the writes one writes of quick
echo and its quick its instance small and behind service and
echo and region a its the instance quick one the a
echo of quick balancer a the the and and small logs
echo to to bucket behind instance small of logs region the
echo service one to instance one a behind small writes quick
echo the a instance the the one the service its to
printf "%s\\n" "runs to behind a logs quick one its"
""",
    notes  = "the small to logs of service instance to the and writes one small the to behind the small its bucket",
))

# the and the the balancer its to writes to and and behind bucket runs
machines.append(machine(
    name   = "server-154",
    script = """#!/bin/sh
set -eu
echo of bucket logs its service runs one and region to
echo the balancer its runs one the writes runs one service
echo the and instance the of quick one instance small the
echo and small runs bucket instance writes balancer the one balancer
echo a and quick a its writes writes runs writes the
echo the a instance instance to logs the region the behind
echo instance service a quick balancer behind service the one runs
""",
    notes  = "quick its a and the balancer service the service logs the the the a and the writes writes a instance",
))

# instance logs bucket region and bucket logs the a writes quick bucket small runs
machines.append(machine(
    name   = "server-155",
    script = """#!/bin/sh
set -eu
echo behind small to to its the a quick logs bucket
echo and writes the region the and instance quick service the
echo and service the quick behind region and writes service the
echo its the instance and writes the logs behind runs service
echo runs service its of a service a of the quick
echo the logs region the one instance small to region the
echo writes the one behind to the the to quick the
printf "%s\\n" "runs the the service one bucket and its"
""",
    notes  = "of of its balancer the the one its the the instance balancer runs bucket behind quick logs to writes its",
))

# the runs of one the and writes behind small writes instance small the behind
machines.append(machine(
    name   = "server-156",
    script = """#!/bin/sh
set -eu
echo small to logs runs quick the writes quick runs behind
echo the a the service writes bucket the writes logs the
echo bucket quick balancer the logs and a writes quick and
echo its behind instance small a its bucket writes region small
echo one service and the instance of region runs the logs
echo the the its bucket bucket balancer and the instance runs
echo its and instance quick quick writes service the writes to
""",
    notes  = "a a region one region region quick the quick small runs logs the runs and one quick small logs service",
))

# and to small to the and runs of and instance the region the and
machines.append(machine(
    name   = "server-157",
    script = """#!/bin/sh
set -eu
echo quick behind runs logs to the writes the small behind
echo bucket service and and balancer to one one writes its
echo one balancer of quick the behind behind and service a
echo a region small behind region runs small its to to
echo the one the instance one the to and a bucket
echo to a one and region to one the logs the
echo small writes small runs instance service the its quick writes
printf "%s\\n" "region writes instance the instance runs its the"
""",
    notes  = "bucket to the its logs to runs to its to bucket the logs the the and bucket to the of",
))

# runs to instance and region small bucket and a the to of writes the
machines.append(machine(
    name   = "server-158",
    script = """#!/bin/sh
set -eu
echo balancer small the runs small to quick bucket balancer service
echo and the bucket the service of a bucket balancer to
echo small a quick one instance bucket region a writes quick
echo to logs quick of the instance one the small quick
echo one instance its the a writes service one writes the
echo quick runs bucket logs of balancer a logs service of
echo bucket bucket one small the of and the the one
""",
    notes  = "the one region behind balancer service its quick and behind the region the instance a the to region service instance",
))

# and writes to quick service logs the behind behind the bucket to service and
machines.append(machine(
    name   = "server-159",
    script = """#!/bin/sh
set -eu
echo the the the the writes instance small its the instance
echo instance balancer region region logs the region the bucket service
echo a one service region logs small the instance runs the
echo behind bucket to a quick bucket its bucket region the
echo to small behind its the runs the balancer a to
echo the region quick and one runs the behind writes quick
echo writes small the region small bucket the of small the
printf "%s\\n" "behind a and the small behind the logs"
""",
    notes  = "and small runs the the its runs bucket region a logs quick instance runs service the logs logs instance of",
))

# one runs one logs balancer region its behind writes instance region writes to quick
machines.append(machine(
    name   = "server-160",
    script = """#!/bin/sh
set -eu
echo behind behind behind the instance writes a bucket the writes
echo the region bucket its the region the quick small its
echo logs small balancer region quick balancer its of bucket behind
echo balancer to balancer the service one the the small writes
echo its the one bucket behind to instance instance service the
echo behind region service balancer to service runs behind a one
echo one its logs instance the logs quick a of behind
""",
    notes  = "region bucket bucket runs the quick quick the service quick region service its bucket a bucket runs runs quick quick",
))

# bucket one bucket a and a one instance the logs service region a behind
machines.append(machine(
    name   = "server-161",
    script = """#!/bin/sh
set -eu
echo a service writes of region runs instance service behind service
echo and writes the and region the writes its the and
echo runs the small balancer small writes to to small balancer
echo to balancer region and the behind runs the service the
echo logs balancer instance balancer writes a and quick of runs
echo bucket its bucket of to balancer logs balancer quick a
echo logs bucket instance to balancer writes logs instance instance small
printf "%s\\n" "a region bucket the writes of service to"
""",
    notes  = "quick instance the balancer the quick instance and and quick balancer service the behind service its runs to of of",
))

# one the quick region the the the service a small runs region to bucket
machines.append(machine(
    name   = "server-162",
    script = """#!/bin/sh
set -eu
echo one bucket bucket the balancer runs bucket the one writes
echo to of its and one and quick its one to
echo and writes service small to and and small region and
echo a bucket the small balancer service a bucket the and
echo region and service to bucket runs instance behind writes of
echo behind its logs runs small of runs the quick and
echo small logs behind one service of the logs balancer a
""",
    notes  = "writes region the small and the service balancer its behind runs to its writes behind runs to the the region",
))

# writes one small bucket its bucket logs one logs runs balancer one writes small
machines.append(machine(
    name   = "server-163",
    script = """#!/bin/sh
set -eu
echo region small behind bucket the behind bucket a runs balancer
echo a its logs small its bucket a quick bucket the
echo region behind the and region of behind the small region
echo the writes behind writes to behind the one of quick
echo quick balancer to small small writes the one its a
echo logs quick a and the one the the to a
echo and region to balancer writes the its balancer one quick
printf "%s\\n" "service region logs balancer instance bucket behind writes"
""",
    notes  = "balancer a balancer a the behind the the runs small bucket of logs its a of quick and bucket its",
))

# a small to the logs and of one the bucket of the instance logs
machines.append(machine(
    name   = "server-164",
    script = """#!/bin/sh
set -eu
echo service instance service balancer region logs to to one balancer
echo of a a to instance quick runs a small of
echo and its the quick small writes a a the writes
echo writes to a one writes its the the quick behind
echo one balancer a the small behind behind small of the
echo the the to its service the the its logs to
echo runs bucket runs region the runs one bucket the region
""",
    notes  = "one to writes writes logs balancer behind the instance and runs one to small quick its the balancer its instance",
))

# runs its service small small the of logs the logs the service logs a
machines.append(machine(
    name   = "server-165",
    script = """#!/bin/sh
set -eu
echo of one of one to logs runs a the bucket
echo region runs and small region region a its balancer and
echo runs a service to and service behind the behind small
echo the to its to the quick bucket and runs quick
echo runs to a a logs a the its region instance
echo and quick behind one one the service a bucket balancer
echo behind behind logs its the small bucket bucket the the
printf "%s\\n" "bucket of region runs and bucket one a"
""",
    notes  = "logs of runs and the quick and a the small of instance quick small the behind one instance balancer of",
))

# one its and runs behind behind bucket writes a runs the instance small instance
machines.append(machine(
    name   = "server-166",
    script = """#!/bin/sh
set -eu
echo to the its of one small runs writes region its
echo instance runs region instance to logs quick one one to
echo instance to bucket region small runs balancer bucket logs small
echo small writes small writes a bucket writes one the and
echo a its one service the runs balancer small of service
echo the one the behind its one to runs a a
echo its one instance and quick the service instance of service
""",
    notes  = "balancer the its balancer region to balancer bucket one its balancer bucket region one its and the service behind the",
))

# bucket and region the the logs to one logs small instance to the balancer
machines.append(machine(
    name   = "server-167",
    script = """#!/bin/sh
set -eu
echo the and bucket a logs quick logs its and behind
echo runs a service behind quick its balancer a the quick
echo balancer service a bucket runs and bucket one the a
echo quick and quick a its balancer a its the and
echo runs to a writes one runs region region one balancer
echo its to runs service instance a balancer one and one
echo quick bucket the region the one small its its balancer
printf "%s\\n" "balancer quick of logs service region region of"
""",
    notes  = "instance logs a the to bucket behind logs instance of writes one service the bucket balancer quick one service service",
))

# the small bucket the the region instance of the small of one to to
machines.append(machine(
    name   = "server-168",
    script = """#!/bin/sh
set -eu
echo its region quick balancer the balancer and the quick quick
echo to writes region behind the one its a quick its
echo bucket instance balancer the and runs logs service a service
echo bucket a the quick and and of of the balancer
echo bucket a service the instance bucket quick the and region
echo a bucket the runs the logs a the logs of
echo the the of balancer service and quick to bucket bucket
""",
    notes  = "one quick of the to region region of small service a logs quick service one the logs runs to quick",
))

# writes of the bucket a and writes of logs balancer instance writes its the
machines.append(machine(
    name   = "server-169",
    script = """#!/bin/sh
set -eu
echo behind small service logs region the to of instance the
echo the the a instance the one behind to bucket to
echo quick writes a and bucket its its to bucket the
echo of the the of writes writes the logs quick the
echo and a region instance the one to bucket the service
echo its region service region behind of to bucket of to
echo writes logs and to quick service to its balancer balancer
printf "%s\\n" "region to a behind writes its balancer balancer"
""",
    notes  = "its quick and small the its behind region its the the runs small behind small runs service and logs runs",
))

# bucket a small bucket bucket and small bucket small one behind service and small
machines.append(machine(
    name   = "server-170",
    script = """#!/bin/sh
set -eu
echo its region balancer quick writes bucket instance of the the
echo a the the runs bucket instance the behind logs runs
echo bucket quick and logs balancer to the and quick the
echo behind behind its to region the bucket service behind region
echo the the quick and writes balancer the service logs the
echo behind runs small its to region the behind service quick
echo the service the runs behind logs bucket bucket its to
""",
    notes  = "runs and to writes a the one a instance its to one behind the runs instance and behind the the",
))

# logs writes the bucket small small the instance a its a bucket behind instance
machines.append(machine(
    name   = "server-171",
    script = """#!/bin/sh
set -eu
echo and quick region balancer balancer small logs its to the
echo quick and quick the the behind quick its quick balancer
echo and quick service runs instance quick small logs small the
echo a logs writes runs behind service the the its quick
echo a instance small writes of of one and behind the
echo a instance runs of runs runs small the behind to
echo runs its one of region the bucket and of small
printf "%s\\n" "runs behind runs small logs logs and runs"
""",
    notes  = "the small its to quick to a bucket the and its runs behind logs balancer runs one its one runs",
))

# the its logs a runs service bucket logs its balancer region instance the of
machines.append(machine(
    name   = "server-172",
    script = """#!/bin/sh
set -eu
echo behind of a the the to writes the instance the
echo its balancer service bucket the and to quick region and
echo balancer behind one and service small quick the region instance
echo behind a to the its bucket one bucket one the
echo service the instance balancer and small the its a instance
echo logs the to the runs service instance a its small
echo runs a to runs quick logs quick balancer the to
""",
    notes  = "one its bucket runs bucket balancer writes runs of writes the a its instance its bucket behind small one behind",
))

# the service instance its balancer writes quick and its service a of writes a
machines.append(machine(
    name   = "server-173",
    script = """#!/bin/sh
set -eu
echo of to of service and writes the the a bucket
echo the one the bucket region small instance to small of
echo its balancer runs writes and quick writes and the one
echo of small of small writes and writes behind small instance
echo to and its runs a bucket a and the a
echo bucket its quick small the the the behind one the
echo the bucket service logs and instance writes to bucket service
printf "%s\\n" "small and balancer one small quick small region"
""",
    notes  = "the service balancer a balancer bucket the and the its quick its a quick the service region balancer the and",
))

# runs service quick the instance the service its region balancer bucket the region balancer
machines.append(machine(
    name   = "server-174",
    script = """#!/bin/sh
set -eu
echo its region one the quick one the behind quick quick
echo of small its small service one the the instance of
echo runs of quick bucket the balancer runs to logs logs
echo small to instance the small the runs region quick writes
echo bucket the its to its one to service instance quick
echo and small its behind one the logs the and balancer
echo instance runs the the the the logs and bucket a
""",
    notes  = "balancer service runs balancer logs small the region the small of writes of the behind logs to the region to",
))

# the region the the and behind the runs service of region writes instance and
machines.append(machine(
    name   = "server-175",
    script = """#!/bin/sh
set -eu
echo of to service bucket a region the small logs writes
echo the runs balancer to instance writes and its instance writes
echo service balancer quick of the the behind runs its bucket
echo the bucket runs logs bucket to its its bucket instance
echo and of writes balancer the its bucket region service behind
echo instance region its logs and behind its its one a
echo bucket to writes balancer the of to small region instance
printf "%s\\n" "and service the logs the quick runs runs"
""",
    notes  = "region behind region behind bucket its the of quick one region region service runs quick one the behind the one",
))

# runs runs the small instance to runs to and the the the balancer and
machines.append(machine(
    name   = "server-176",
    script = """#!/bin/sh
set -eu
echo and quick instance logs its the region and behind to
echo service balancer service a behind a to writes logs small
echo to the runs the a behind its to the its
echo and quick of instance and a quick the small writes
echo instance behind quick writes the runs a region of to
echo of quick quick its bucket the the writes logs small
echo instance and the and and bucket a instance the service
""",
    notes  = "and of the the writes region a logs runs instance behind to quick behind of behind the small logs to",
))

# to its the small balancer small runs the and region balancer the bucket a
machines.append(machine(
    name   = "server-177",
    script = """#!/bin/sh
set -eu
echo of balancer small instance small small service the runs one
echo writes one a small a balancer to balancer logs quick
echo writes writes small the the of instance writes behind instance
echo a runs writes behind the the the region the service
echo the the balancer instance the logs region a the and
echo the the region writes the the its to region instance
echo service region its logs of to of bucket behind balancer
printf "%s\\n" "the the the the the the its a"
""",
    notes  = "behind its instance the the logs behind behind logs bucket and a one of a its logs the its its",
))

# runs balancer the and its runs to region to the small service behind runs
machines.append(machine(
    name   = "server-178",
    script = """#!/bin/sh
set -eu
echo quick logs region writes of a balancer balancer quick small
echo instance the runs logs and small the behind the to
echo balancer runs the quick one logs the balancer behind behind
echo of of small one region small instance region quick of
echo instance balancer balancer service balancer bucket its the the region
echo region writes service logs logs runs small small quick writes
echo the the writes runs to and the of the small
""",
    notes  = "small instance behind the a writes instance small small bucket and service quick one small behind one quick and one",
))

# small runs and small runs bucket writes logs service instance to service and writes
machines.append(machine(
    name   = "server-179",
    script = """#!/bin/sh
set -eu
echo the writes bucket the balancer the the the to bucket
echo small behind of of logs region one instance quick instance
echo to the logs service to runs the of behind small
echo bucket its bucket small logs one small to balancer runs
echo the logs instance writes of the its bucket of behind
echo service small instance to its behind of the small quick
echo runs to the small of region to instance behind bucket
printf "%s\\n" "to balancer of writes logs writes to region"
""",
    notes  = "quick quick small behind quick instance the balancer instance its instance bucket and its behind one the the the service",
))

# its balancer quick the its runs bucket runs logs quick logs behind balancer the
machines.append(machine(
    name   = "server-180",
    script = """#!/bin/sh
set -eu
echo region a one the one and quick logs one its
echo bucket the quick quick balancer writes small service of one
echo bucket writes the small the runs runs logs the the
echo the balancer the small one region region one quick of
echo region bucket the instance the a bucket quick behind runs
echo one a small behind its a balancer writes service quick
echo small the behind one a a balancer to the one
""",
    notes  = "instance balancer and of the region balancer runs a bucket the region runs and to writes of quick region the",
))

# instance instance logs of instance instance and instance writes service instance balancer runs to
machines.append(machine(
    name   = "server-181",
    script = """#!/bin/sh
set -eu
echo the the writes one its quick to writes a behind
echo a the of bucket writes instance logs the its a
echo instance runs bucket to small balancer instance one behind balancer
echo and the logs small writes and its runs to the
echo the its the the the the the a behind the
echo a small its one logs its instance behind quick writes
echo balancer behind and to logs writes the writes runs to
printf "%s\\n" "balancer its quick the its and and to"
""",
    notes  = "quick and runs balancer a quick bucket writes bucket its quick bucket instance quick quick and quick behind service to",
))

# one the a writes writes runs runs logs the its runs a to balancer
machines.append(machine(
    name   = "server-182",
    script = """#!/bin/sh
set -eu
echo balancer writes and writes service its balancer small a service
echo of instance the the the runs region region quick a
echo instance the writes logs a quick logs behind and a
echo runs the service runs of to the the balancer instance
echo to behind small the the quick its one quick its
echo its to bucket bucket of the its its behind its
echo a service of the one logs the its behind its
""",
    notes  = "quick one service instance balancer service to to service behind service the of its the logs quick instance to and",
))

# a one one to balancer a behind one the quick region instance a one
machines.append(machine(
    name   = "server-183",
    script = """#!/bin/sh
set -eu
echo to the writes service writes the of the service and
echo bucket instance a of one instance behind logs one its
echo quick balancer the behind to region behind the writes the
echo runs behind its of the balancer writes balancer balancer bucket
echo quick the and one small writes quick behind instance the
echo and balancer behind a behind the logs bucket behind instance
echo runs behind the region its the to its one service
printf "%s\\n" "the instance the region service quick balancer one"
""",
    notes  = "region writes runs region to instance the behind region its behind runs a logs and logs its region its small",
))

# the quick service the of of service a runs service behind runs its region
machines.append(machine(
    name   = "server-184",
    script = """#!/bin/sh
set -eu
echo bucket region writes behind bucket runs runs quick bucket bucket
echo service and and one bucket the service logs runs of
echo region writes a and of behind service its a instance
echo behind one small instance its the the the of writes
echo the logs and region writes one the the to bucket
echo balancer the service and region the behind region runs quick
echo the service writes and logs bucket the the region the
""",
    notes  = "the behind runs to small behind the of of the the its to quick small its balancer the balancer runs",
))

# runs the one the bucket of of its service logs the behind logs runs
machines.append(machine(
    name   = "server-185",
    script = """#!/bin/sh
set -eu
echo balancer to logs to instance the balancer service bucket its
echo the small one and the logs runs service a behind
echo of writes bucket quick runs the runs the the service
echo to one and region to its balancer the of logs
echo service the one region region region instance a of quick
echo balancer service its and runs logs bucket a region bucket
echo region writes of its one writes quick to instance the
printf "%s\\n" "the small the instance and runs of service"
""",
    notes  = "one runs its logs and instance bucket one of bucket region to quick one the logs its the behind bucket",
))

# bucket instance the a instance service the logs writes logs service quick a runs
machines.append(machine(
    name   = "server-186",
    script = """#!/bin/sh
set -eu
echo one writes and region bucket to balancer writes behind region
echo bucket region the the the balancer balancer behind bucket quick
echo region instance quick of runs small writes to of balancer
echo the of one region instance quick and logs one its
echo small to to runs bucket region one quick of region
echo bucket balancer the the balancer region and quick instance service
echo region behind balancer runs logs of behind one balancer and
""",
    notes  = "the writes one its of runs the to the the a the a a a a runs service a balancer",
))

# its quick writes the runs service and service its of service and one balancer
machines.append(machine(
    name   = "server-187",
    script = """#!/bin/sh
set -eu
echo of writes the a of region a service the behind
echo the the balancer to the a a to the instance
echo one behind the runs the runs its bucket small of
echo and behind the to a region the the service instance
echo instance one balancer quick logs the of behind the the
echo to to runs one small the logs logs runs its
echo balancer runs logs a to logs balancer runs logs runs
printf "%s\\n" "a and logs behind the instance its writes"
""",
    notes  = "logs runs a service one one logs region a balancer to a of a region instance logs behind bucket service",
))

# the to runs small bucket and its the balancer behind the bucket behind logs
machines.append(machine(
    name   = "server-188",
    script = """#!/bin/sh
set -eu
echo runs instance bucket bucket small logs balancer logs runs small
echo logs small the balancer region the logs of behind the
echo instance logs small one region instance small small the instance
echo a one to to logs runs bucket the the service
echo writes and the to its and one the instance small
echo of balancer instance writes one writes quick logs writes the
echo the quick quick a a balancer runs region and quick
""",
    notes  = "bucket small instance the of of its writes behind and bucket behind its behind and small bucket service of service",
))

# the a service runs one bucket bucket quick its quick to a quick service
machines.append(machine(
    name   = "server-189",
    script = """#!/bin/sh
set -eu
echo behind quick the balancer one behind and the of balancer
echo to balancer a region its runs small its to instance
echo a logs logs the behind runs to the one writes
echo to the writes quick quick and logs small small balancer
echo runs the of writes small and small logs small logs
echo runs quick its runs bucket and the quick of its
echo the instance writes one service to to instance and the
printf "%s\\n" "quick its its bucket quick of one behind"
""",
    notes  = "service service small small logs one the writes writes runs service and of region small one of region the of",
))

# balancer the instance runs balancer of quick small the service region and small one
machines.append(machine(
    name   = "server-190",
    script = """#!/bin/sh
set -eu
echo behind instance its writes a service one behind the behind
echo small the of small writes its quick region instance balancer
echo the behind a a of instance logs the to the
echo one instance the and its balancer small logs the and
echo runs instance a of to the small runs one the
echo the quick logs to of bucket writes runs one to
echo behind its writes the the its the to its of
""",
    notes  = "one and behind a quick balancer the one service small its to bucket writes behind behind instance region writes its",
))

# balancer and balancer to the bucket the service bucket small its of the balancer
machines.append(machine(
    name   = "server-191",
    script = """#!/bin/sh
set -eu
echo small the writes balancer balancer instance balancer to service writes
echo writes logs small one a runs writes of service the
echo the the balancer bucket bucket service small of the small
echo and the the the logs its region and logs service
echo runs region logs the one quick behind and the behind
echo the and runs its logs the bucket one writes its
echo bucket of and the behind logs instance the of of
printf "%s\\n" "a instance writes behind the to quick balancer"
""",
    notes  = "balancer small of one behind of writes to balancer runs balancer runs a runs the the to quick the behind",
))

# instance logs balancer quick of its a runs the service and writes instance of
machines.append(machine(
    name   = "server-192",
    script = """#!/bin/sh
set -eu
echo bucket of the of logs small balancer behind runs the
echo quick bucket instance writes runs one logs logs to one
echo the writes logs behind small the bucket its balancer and
echo logs and the instance of the the one bucket runs
echo and service the logs the one region behind bucket its
echo instance the to behind of its its balancer to runs
echo one of the the and behind writes the to writes
""",
    notes  = "runs one and quick logs to one instance a small region quick writes logs a one the logs quick and",
))

# behind region one small small of its the quick to and a of quick
machines.append(machine(
    name   = "server-193",
    script = """#!/bin/sh
set -eu
echo the of the the to the bucket the behind service
echo instance a a quick runs service logs quick of to
echo and to the instance region the runs quick to and
echo of small behind a region logs small a service service
echo one runs small and balancer the small one bucket the
echo to writes instance a service and bucket logs a of
echo and behind quick region logs region behind service logs of
printf "%s\\n" "and service writes its the service quick the"
""",
    notes  = "region service the small bucket a one region small to to a one and small writes quick to service the",
))

# instance behind runs runs one instance of runs balancer to writes writes small the
machines.append(machine(
    name   = "server-194",
    script = """#!/bin/sh
set -eu
echo service the balancer one and the logs bucket its quick
echo logs its runs small quick bucket logs bucket runs behind
echo instance logs runs of the and the one a the
echo the bucket logs instance balancer of and service logs one
echo runs behind runs the bucket of writes region its region
echo the region its runs its a quick and balancer instance
echo runs a the and and quick writes the region behind
""",
    notes  = "balancer instance the one bucket behind its the the balancer bucket balancer behind to behind and a behind behind to",
))

# region quick small behind of of balancer its its the behind service of instance
machines.append(machine(
    name   = "server-195",
    script = """#!/bin/sh
set -eu
echo logs service and bucket instance of bucket region region quick
echo instance bucket logs to balancer balancer the behind logs small
echo small of behind small a service logs instance small one
echo the bucket the the the writes instance to the quick
echo one to the writes instance the quick the writes balancer
echo quick behind the balancer behind service instance service logs runs
echo the one instance and to to balancer of service to
printf "%s\\n" "a and and the bucket small of logs"
""",
    notes  = "writes its one balancer runs region behind of its instance of quick and behind writes one the region its a",
))

# quick service region service instance one one small its behind to bucket and logs
machines.append(machine(
    name   = "server-196",
    script = """#!/bin/sh
set -eu
echo writes logs to of runs writes bucket balancer the region
echo of quick the and its writes its the a the
echo of the a bucket quick quick the logs and a
echo balancer balancer logs bucket the logs the region quick the
echo one the region writes the logs and writes balancer service
echo quick the of its to service quick of service of
echo of its one service service its logs balancer bucket a
""",
    notes  = "service quick runs logs region of logs writes service the service the service logs bucket bucket balancer writes runs the",
))

# bucket to service a its one quick instance and its writes and bucket bucket
machines.append(machine(
    name   = "server-197",
    script = """#!/bin/sh
set -eu
echo logs service its its the a the balancer behind of
echo bucket and runs the the balancer region the balancer service
echo bucket quick the region the balancer runs small small and
echo quick runs quick behind small one balancer small a one
echo bucket quick its its logs quick quick a of bucket
echo bucket the the region service and its the and small
echo one the and one its writes logs a logs instance
printf "%s\\n" "logs and service region and the behind behind"
""",
    notes  = "instance a bucket of the behind bucket instance and behind of balancer behind service region of logs the writes balancer",
))

# instance runs the runs logs its quick balancer runs bucket a balancer the the
machines.append(machine(
    name   = "server-198",
    script = """#!/bin/sh
set -eu
echo the instance one balancer the of instance its and region
echo its to and region instance bucket a balancer its writes
echo of and a the instance of instance its quick to
echo its one balancer logs the to and balancer service logs
echo to runs service behind region writes one behind and runs
echo logs bucket the and the and instance its bucket small
echo a its to runs the the runs logs one and
""",
    notes  = "balancer the small behind writes and bucket the region bucket runs writes to quick bucket small the region instance small",
))

# the to the instance runs of of writes runs writes logs balancer its the
machines.append(machine(
    name   = "server-199",
    script = """#!/bin/sh
set -eu
echo instance the of to logs behind the to a quick
echo writes logs logs and the one the region instance the
echo balancer instance logs behind of behind of small one the
echo logs the logs one the small and the of balancer
echo runs bucket writes instance writes runs its a behind the
echo a balancer region the a the balancer small the one
echo runs runs quick a behind the the behind runs small
printf "%s\\n" "and runs runs of its small small the"
""",
    notes  = "and logs behind logs quick a instance bucket balancer the bucket the region region and the region region one runs",
))

# to region quick small quick small logs instance bucket and region writes behind service
machines.append(machine(
    name   = "server-200",
    script = """#!/bin/sh
set -eu
echo the the service region balancer instance to quick quick of
echo one of to a the one runs the a runs
echo of of and balancer balancer of and instance balancer the
echo to to logs the writes small writes writes the the
echo one behind the logs behind region balancer the a instance
echo runs the the runs writes runs its bucket the its
echo to region of to behind the a of the the
""",
    notes  = "of of and to small the region region writes a a the behind and of small writes the the logs",
))

# the instance writes writes the to a the one one quick quick and and
machines.append(machine(
    name   = "server-201",
    script = """#!/bin/sh
set -eu
echo and service writes quick to service a small small one
echo service the region its behind a the instance of instance
echo the service the behind logs service bucket a and runs
echo logs instance service balancer quick and balancer of of one
echo its the one region bucket one to one the the
echo behind service region small quick writes the one the instance
echo writes balancer quick a instance one region small one bucket
printf "%s\\n" "the and the writes bucket small small to"
""",
    notes  = "bucket one runs quick of instance the service instance to small runs bucket its its of instance quick a logs",
))

# to instance instance of one balancer quick instance writes the and the and to
machines.append(machine(
    name   = "server-202",
    script = """#!/bin/sh
set -eu
echo to logs bucket the its writes its quick writes a
echo service service of a to writes of service logs the
echo instance the the of of service service behind the the
echo the and the writes a quick logs the instance writes
echo writes the quick bucket behind and and behind instance a
echo small of runs balancer its quick its the balancer one
echo balancer service to of bucket balancer a quick and logs
""",
    notes  = "quick instance quick the small logs writes its writes to bucket to to one quick behind the the writes of",
))

# the quick writes the service one balancer writes a instance the the region the
machines.append(machine(
    name   = "server-203",
    script = """#!/bin/sh
set -eu
echo runs logs runs behind logs instance its runs of to
echo to logs writes to the behind balancer writes a quick
echo small of to runs a instance bucket of region and
echo to behind the balancer small service balancer quick small runs
echo runs to writes bucket behind service the to and and
echo the instance its instance service the runs the to bucket
echo instance quick quick behind its runs its of to logs
printf "%s\\n" "and logs to to instance one logs the"
""",
    notes  = "quick and and balancer bucket of the the bucket a small a behind service its runs of small of bucket",
))

# runs its quick its quick and service the region of instance its the instance
machines.append(machine(
    name   = "server-204",
    script = """#!/bin/sh
set -eu
echo the of to writes the bucket region bucket instance region
echo bucket of small one writes a region quick balancer to
echo the small service of and a runs one of the
echo region instance of bucket the behind of the region a
echo logs balancer quick its behind balancer runs the the bucket
echo logs the of its to a behind logs writes quick
echo small the logs instance quick of a one behind behind
""",
    notes  = "and bucket region balancer service region quick logs its the the the its one service writes instance to region and",
))

# quick service to logs the the of a behind bucket the the quick small
machines.append(machine(
    name   = "server-205",
    script = """#!/bin/sh
set -eu
echo the the instance small bucket region one service a the
echo the the runs the and a its balancer instance runs
echo runs region instance region one one behind bucket the the
echo small instance balancer a balancer and balancer region a writes
echo runs and quick balancer balancer the runs its runs the
echo a and small runs and and quick a a the
echo instance writes to the and the the a one small
printf "%s\\n" "and its behind one its a the instance"
""",
    notes  = "of logs behind behind logs one balancer balancer logs its the bucket the a the logs behind writes one its",
))

# runs quick service small the service and region the runs the balancer the quick
machines.append(machine(
    name   = "server-206",
    script = """#!/bin/sh
set -eu
echo bucket the writes the a one quick bucket its service
echo behind bucket and one service and runs logs behind the
echo instance service balancer the of runs of behind instance one
echo writes a bucket runs bucket one region logs runs the
echo to behind to instance bucket service service the behind its
echo of small behind the to writes runs logs quick bucket
echo instance one balancer bucket a behind to balancer region runs
""",
    notes  = "and to writes small the one the and to its logs service and of writes bucket of bucket one service",
))

# the to bucket and its the instance service bucket balancer behind a small the
machines.append(machine(
    name   = "server-207",
    script = """#!/bin/sh
set -eu
echo logs the small its small the a small the one
echo service runs the behind the runs writes instance of region
echo a balancer the to a balancer a behind service bucket
echo runs runs writes behind region its balancer bucket region the
echo small small service region behind logs the runs balancer the
echo balancer to the its the balancer the one logs and
echo bucket the bucket logs its writes of balancer balancer runs
printf "%s\\n" "balancer quick to to region its the quick"
""",
    notes  = "behind a quick bucket to writes bucket logs runs writes and to region instance instance the of small of runs",
))

# to its its runs quick and the service the a of bucket balancer small
machines.append(machine(
    name   = "server-208",
    script = """#!/bin/sh
set -eu
echo region behind quick instance of behind the writes a small
echo small small the small instance instance the behind the of
echo writes one service a balancer writes to region the balancer
echo service behind the instance region behind bucket writes the balancer
echo bucket quick its behind runs behind of the region behind
echo instance behind one balancer runs of the of small quick
echo the one a a behind of to of of logs
""",
    notes  = "of behind region the instance service behind the writes bucket service of the runs region and balancer its a one",
))

# runs instance the balancer behind the service small logs runs small to and a
machines.append(machine(
    name   = "server-209",
    script = """#!/bin/sh
set -eu
echo a quick of runs logs the instance to the writes
echo runs runs behind one small behind the one writes small
echo logs to region to service a writes one the its
echo balancer to the bucket writes writes the to bucket logs
echo service service logs a logs behind instance region to quick
echo the service writes the runs its one behind the and
echo balancer region small of writes of a and its logs
printf "%s\\n" "instance region to one quick a and region"
""",
    notes  = "to runs of small balancer small writes a the logs small quick the logs instance quick writes instance a balancer",
))

# small service a to writes the region the balancer a instance balancer balancer the
machines.append(machine(
    name   = "server-210",
    script = """#!/bin/sh
set -eu
echo service the runs behind the the the behind the writes
echo and the region instance to service one of writes instance
echo instance and to region runs small a bucket the of
echo of one behind to behind and bucket the small balancer
echo logs quick logs the the region of the region the
echo bucket quick one the its its the the service to
echo to a a the behind region the small small the
""",
    notes  = "the to service the quick the logs the the of of and runs logs the the the the and its",
))

# service quick service the the the balancer service instance to to the and of
machines.append(machine(
    name   = "server-211",
    script = """#!/bin/sh
set -eu
echo small runs a service a the small a region region
echo the the one the the instance a instance its a
echo service instance the to quick the and runs its a
echo its behind one the instance writes bucket balancer balancer its
echo behind the writes writes to a region the region logs
echo behind the to region the writes of the the writes
echo behind the of and service of balancer of quick the
printf "%s\\n" "bucket balancer logs balancer small region region of"
""",
    notes  = "of a and a a region and behind its one small service one the behind service service its the a",
))

# one region behind the region and a quick bucket writes region its the small
machines.append(machine(
    name   = "server-212",
    script = """#!/bin/sh
set -eu
echo and the the runs and bucket service to bucket the
echo behind runs small a one region quick bucket logs the
echo the one runs its of a to writes to quick
echo a small instance of bucket behind instance service a behind
echo region balancer and the to small quick region the bucket
echo and and instance its bucket behind balancer balancer of its
echo runs one one logs region logs and runs and the
""",
    notes  = "region instance to a of logs the balancer and and a logs region service the a the of runs balancer",
))

# the the the the behind small and quick behind balancer writes runs logs instance
machines.append(machine(
    name   = "server-213",
    script = """#!/bin/sh
set -eu
echo runs logs region region writes and of balancer the a
echo bucket the of service its bucket region its its region
echo the runs the one bucket logs runs logs to one
echo one logs region behind small writes a of instance the
echo the behind of quick instance small bucket behind to logs
echo of runs of small and small runs small region instance
echo quick a the quick balancer to of writes quick and
printf "%s\\n" "region a its of a behind of the"
""",
    notes  = "one service logs of logs region behind of region a its behind writes the runs behind quick instance logs the",
))

# its writes logs a and one runs small the quick logs service and service
machines.append(machine(
    name   = "server-214",
    script = """#!/bin/sh
set -eu
echo the the balancer one bucket region service the service instance
echo the one to of its logs the the a writes
echo quick service balancer logs the and the and logs and
echo to to the small to a one balancer the to
echo region logs to balancer logs one bucket the and bucket
echo service instance quick runs runs small instance instance a the
echo region its balancer to service quick of the quick its
""",
    notes  = "bucket the region service bucket region to a region a one region writes and one to instance and its balancer",
))

# region instance runs logs service behind region quick to quick bucket quick of quick
machines.append(machine(
    name   = "server-215",
    script = """#!/bin/sh
set -eu
echo writes instance writes the the logs small behind a writes
echo logs bucket logs logs a service writes the bucket of
echo a its quick bucket behind runs the bucket to behind
echo one instance its to the one bucket to logs and
echo one logs to the writes behind balancer and behind and
echo balancer to runs service a writes service behind bucket and
echo balancer bucket runs balancer small bucket bucket balancer instance runs
printf "%s\\n" "writes to balancer logs the small the logs"
""",
    notes  = "bucket service its the the runs one runs writes balancer small small the instance quick one the of region writes",
))

# bucket quick behind logs balancer service a the the a of behind bucket small
machines.append(machine(
    name   = "server-216",
    script = """#!/bin/sh
set -eu
echo to runs quick instance the instance service the the balancer
echo the and bucket a small logs balancer one its behind
echo of the a runs instance of service one behind the
echo one small instance the service of its region to balancer
echo behind small one and writes the instance the of to
echo one one the and instance the balancer quick service bucket
echo and runs quick service runs writes one writes a small
""",
    notes  = "one behind a the quick to the one the a the bucket the the runs and the the and behind",
))

# its to writes and a service quick logs behind region behind the of region
machines.append(machine(
    name   = "server-217",
    script = """#!/bin/sh
set -eu
echo and one instance its its behind bucket small small instance
echo small to its service region bucket small instance instance service
echo instance quick of service the one the service its to
echo the the its runs bucket behind bucket bucket one a
echo bucket a and region to balancer runs the quick small
echo the and writes region the behind instance logs instance behind
echo quick balancer bucket bucket its and instance writes one service
printf "%s\\n" "of logs one of instance the instance region"
""",
    notes  = "the of quick region bucket of and a instance the quick region logs writes runs the small bucket service instance",
))

# and one small balancer the service its the its the behind to service bucket
machines.append(machine(
    name   = "server-218",
    script = """#!/bin/sh
set -eu
echo its instance a its its quick behind runs of runs
echo bucket bucket behind the balancer of the logs behind its
echo the to balancer small bucket one small writes region bucket
echo balancer instance behind small quick behind its the service quick
echo bucket a one its to runs small the the balancer
echo runs the bucket the service balancer small the balancer and
echo and runs a service quick the quick quick behind the
""",
    notes  = "service its its of its bucket region quick region quick a logs a the of the a service one of",
))

# its quick of the behind the balancer and a bucket the service runs runs
machines.append(machine(
    name   = "server-219",
    script = """#!/bin/sh
set -eu
echo a the bucket to of small balancer one small its
echo behind of the region the small runs service small service
echo small balancer service writes balancer service service quick region bucket
echo small bucket one quick to quick of the service of
echo region the runs the service its the runs one a
echo bucket logs to the balancer region quick the the region
echo logs and region logs to the balancer service one behind
printf "%s\\n" "runs to of to logs quick its bucket"
""",
    notes  = "small the one and the small bucket small balancer one logs its behind the the writes the instance writes the",
))

# to balancer quick behind a runs balancer region and behind a writes logs writes
machines.append(machine(
    name   = "server-220",
    script = """#!/bin/sh
set -eu
echo balancer one the one balancer behind small quick its the
echo a bucket its the a logs to the behind the
echo one and writes to service the quick the quick of
echo bucket runs behind of its its its logs one behind
echo the behind quick runs logs the logs small one its
echo runs bucket small the a the balancer writes to logs
echo region of service runs balancer balancer the bucket small quick
""",
    notes  = "the and a small runs quick one runs a region of bucket the of the bucket the one small the",
))

# runs instance quick the behind a a one writes quick writes instance writes to
machines.append(machine(
    name   = "server-221",
    script = """#!/bin/sh
set -eu
echo writes service balancer its behind the service behind its small
echo one its writes behind of service to the quick its
echo the small logs runs a writes bucket small quick service
echo the a the to and to to and runs instance
echo the its behind small balancer the the one region a
echo instance bucket region instance its one behind behind the region
echo logs to of instance balancer instance bucket runs one the
printf "%s\\n" "to instance one bucket instance its region behind"
""",
    notes  = "a balancer small the one of logs quick of of a writes behind the a behind instance quick bucket balancer",
))

# logs service one bucket the a behind instance to the instance service its logs
machines.append(machine(
    name   = "server-222",
    script = """#!/bin/sh
set -eu
echo bucket runs the service writes to and runs small its
echo the instance and writes its service quick a the its
echo one of the quick logs one of balancer service balancer
echo balancer service of runs of balancer small bucket and runs
echo instance behind one logs a one the bucket service and
echo writes region behind of one runs the logs balancer its
echo region runs its to behind small writes to writes one
""",
    notes  = "logs the small one of quick writes of the the a to a balancer quick logs the service a runs",
))

# service the logs quick a service the the writes region the the its its
machines.append(machine(
    name   = "server-223",
    script = """#!/bin/sh
set -eu
echo runs a small quick the its the of writes runs
echo service region to balancer and the instance instance and region
echo service its the logs one bucket instance one one balancer
echo balancer instance instance the instance writes balancer the logs and
echo its the its runs bucket to a one bucket the
echo its quick the of to one of its region small
echo region the behind one a logs quick logs logs a
printf "%s\\n" "service to its logs its the quick runs"
""",
    notes  = "the logs service runs service one its instance its small small behind behind the small its region region the and",
))

# instance runs balancer logs region instance the region its writes to service of region
machines.append(machine(
    name   = "server-224",
    script = """#!/bin/sh
set -eu
echo logs bucket region runs logs instance writes logs of a
echo a small one service to the of behind the the
echo small a a one behind quick small service its behind
echo a region region the of to bucket the balancer of
echo runs balancer region instance behind logs behind the one one
echo quick small region the of bucket one instance runs of
echo logs small the the region a balancer to a logs
""",
    notes  = "the one small a the instance the quick runs a its and logs small writes quick instance quick the the",
))

# the region service instance runs a service of balancer a behind service logs to
machines.append(machine(
    name   = "server-225",
    script = """#!/bin/sh
set -eu
echo to balancer a small small bucket behind to instance quick
echo small instance and the to small region behind runs of
echo quick bucket runs the quick runs a and service the
echo the its the region region bucket instance instance instance region
echo the logs and the the to and writes a to
echo the service its logs bucket of service writes bucket a
echo its behind one small behind one instance quick service balancer
printf "%s\\n" "its service runs a a region of quick"
""",
    notes  = "logs the quick bucket writes runs of small its the quick the the service its instance behind to the runs",
))

# to writes service behind runs a the one logs a a its balancer to
machines.append(machine(
    name   = "server-226",
    script = """#!/bin/sh
set -eu
echo to of of region instance the a service of balancer
echo its writes region a its the the service balancer and
echo region and logs of logs to the balancer behind and
echo instance the balancer to runs the one its a quick
echo instance of of its writes one behind writes its runs
echo behind runs the the one bucket small runs runs small
echo to runs bucket small logs quick writes the behind its
""",
    notes  = "small writes its region one small the the instance small a behind one behind bucket small of bucket service runs",
))

# its instance its the one small the logs the quick bucket service of of
machines.append(machine(
    name   = "server-227",
    script = """#!/bin/sh
set -eu
echo to the instance and the writes runs balancer bucket of
echo region one the service instance the runs one a behind
echo balancer bucket the balancer to writes the runs the quick
echo a the instance service logs small behind logs runs balancer
echo writes balancer balancer balancer one quick the region a to
echo small instance to balancer balancer the a and and and
echo the balancer the runs of one behind the to writes
printf "%s\\n" "its of one quick the the the the"
""",
    notes  = "quick and balancer the of region writes the to of the small small logs service its writes writes service the",
))

# the quick of writes the of writes balancer a balancer region bucket bucket balancer
machines.append(machine(
    name   = "server-228",
    script = """#!/bin/sh
set -eu
echo one balancer of the and one instance of service region
echo its one a the logs writes behind writes of region
echo service runs the writes region instance instance to the to
echo region region logs its service one quick bucket of and
echo logs of small of service one writes runs runs behind
echo runs the quick logs small behind the the bucket runs
echo the instance the writes behind bucket the logs region bucket
""",
    notes  = "instance balancer one region the bucket writes runs the and to to small and service the small its logs the",
))

# runs writes one service quick the writes quick a behind logs balancer the the
machines.append(machine(
    name   = "server-229",
    script = """#!/bin/sh
set -eu
echo of instance quick balancer and to the quick balancer behind
echo writes one its the bucket service and bucket instance its
echo behind the service service balancer one the service service of
echo balancer instance bucket instance behind writes of logs quick one
echo of instance behind bucket of the service small runs the
echo balancer the quick a balancer to instance the balancer small
echo one small one a service instance region small a to
printf "%s\\n" "writes balancer behind service and small writes and"
""",
    notes  = "and small the to bucket the a runs the behind balancer small small instance runs small a service one a",
))

# the region behind logs behind the logs instance one bucket behind bucket region quick
machines.append(machine(
    name   = "server-230",
    script = """#!/bin/sh
set -eu
echo balancer one writes balancer quick its the quick runs the
echo and to of small logs small small quick runs bucket
echo behind one service region of instance balancer the runs balancer
echo a region runs the small instance the behind writes region
echo of behind logs the runs to to service the bucket
echo the region quick its quick behind and one its the
echo and a quick service a small writes small small service
""",
    notes  = "small and bucket its writes the bucket writes instance small runs a behind the to quick writes quick runs a",
))

# its to one to of one a of to one to quick service a
machines.append(machine(
    name   = "server-231",
    script = """#!/bin/sh
set -eu
echo balancer to to and to bucket a of quick and
echo and runs a writes service service region one its its
echo runs bucket the service instance to writes quick small and
echo small logs the writes the logs the to its runs
echo writes balancer quick of balancer to instance the service instance
echo logs logs the one one of of the service writes
echo to the the service bucket region bucket the small bucket
printf "%s\\n" "a the small instance region behind and service"
""",
    notes  = "service and instance one service behind region instance the and quick writes a bucket its balancer quick quick runs and",
))

# service the writes the of bucket a of to the one of the balancer
machines.append(machine(
    name   = "server-232",
    script = """#!/bin/sh
set -eu
echo quick bucket quick to and small the of a one
echo runs runs quick to bucket small to behind to instance
echo bucket quick writes instance bucket a the quick of a
echo behind instance bucket writes to quick quick its a service
echo its logs behind small its one to one service its
echo the the and logs of quick instance behind and runs
echo bucket its balancer runs a instance service a the its
""",
    notes  = "behind a a balancer writes instance one small a behind instance balancer a the one quick the runs region and",
))

# logs the instance logs behind the behind writes behind balancer behind one one of
machines.append(machine(
    name   = "server-233",
    script = """#!/bin/sh
set -eu
echo behind small of bucket the balancer and a the of
echo region logs region small of bucket of quick region writes
echo logs one bucket the its its the runs the one
echo service service the instance balancer to bucket a writes of
echo bucket behind behind of to service and the to to
echo region the the the behind service small a of bucket
echo small of balancer the balancer quick region runs the its
printf "%s\\n" "and one and bucket service the of to"
""",
    notes  = "the behind the of and the behind of balancer and a service bucket behind of its runs instance and a",
))

# small one region a the of the small of a logs region instance a
machines.append(machine(
    name   = "server-234",
    script = """#!/bin/sh
set -eu
echo service small of its one the quick writes instance service
echo region service to a to its and and the the
echo small bucket quick region service its logs logs the runs
echo to instance region to of and writes region logs quick
echo balancer quick behind writes service instance one balancer the to
echo logs balancer the writes behind region writes and quick of
echo small of instance and the runs the bucket writes writes
""",
    notes  = "runs writes the the region logs a quick quick region instance the small quick its region instance region bucket quick",
))

# bucket behind small of one behind bucket one runs and to one writes of
machines.append(machine(
    name   = "server-235",
    script = """#!/bin/sh
set -eu
echo its service to to balancer a one balancer runs the
echo of the runs its and runs its behind the quick
echo a and logs its instance bucket a a instance service
echo region the balancer writes small the to and service runs
echo and and the the writes its a behind instance of
echo one of quick to runs instance the instance the one
echo of balancer writes logs behind logs its its of quick
printf "%s\\n" "the behind a service its logs logs one"
""",
    notes  = "the behind of its logs runs small the a its logs instance quick instance behind the runs service balancer logs",
))

# one to region runs service of one region the a runs to instance logs
machines.append(machine(
    name   = "server-236",
    script = """#!/bin/sh
set -eu
echo balancer region small one a quick the service writes instance
echo one quick balancer service the service region writes of writes
echo to runs behind quick writes behind instance runs one bucket
echo quick bucket and its of small and quick instance bucket
echo balancer writes service bucket behind writes the the instance logs
echo a instance a writes the quick runs quick the small
echo of of its behind its bucket region balancer instance the
""",
    notes  = "runs and a instance the writes the its region and the and its balancer and its quick bucket quick of",
))

# its bucket runs service its instance logs service its balancer logs one logs to
machines.append(machine(
    name   = "server-237",
    script = """#!/bin/sh
set -eu
echo writes one to to writes one service the runs balancer
echo balancer to one the its instance instance balancer of the
echo small behind the region balancer and runs writes the the
echo the region service of and service runs service runs a
echo runs region a logs writes the behind the quick instance
echo behind runs its logs and quick instance to quick the
echo writes of the logs quick the writes its the the
printf "%s\\n" "its the bucket small quick region balancer the"
""",
    notes  = "region a a region the runs instance quick its bucket small logs logs the logs its its quick instance its",
))

# service bucket bucket the small the writes bucket the bucket instance the behind behind
machines.append(machine(
    name   = "server-238",
    script = """#!/bin/sh
set -eu
echo the region balancer behind small bucket balancer the the logs
echo writes of small region and instance quick the the region
echo service service behind to of to runs logs service region
echo region its service behind the one logs one quick behind
echo behind bucket quick the of instance the its small one
echo the bucket runs service bucket balancer and region behind runs
echo quick and quick region runs runs of behind region instance
""",
    notes  = "instance its quick logs the logs the small runs of the the quick the instance and quick one runs its",
))

# service one service and region bucket to service and instance to runs instance runs
machines.append(machine(
    name   = "server-239",
    script = """#!/bin/sh
set -eu
echo the quick one logs the and runs small to a
echo service region the of its logs to instance service bucket
echo behind logs behind a the runs the behind instance instance
echo balancer small to a runs behind the and service the
echo the instance behind quick bucket small one a the behind
echo service service balancer a the the the runs quick behind
echo writes region quick one to of a logs instance region
printf "%s\\n" "region logs logs to to its quick a"
""",
    notes  = "a quick balancer of logs of one runs logs the the quick the of the bucket behind of region instance",
))

# one balancer service the one its behind the one service small the instance logs
machines.append(machine(
    name   = "server-240",
    script = """#!/bin/sh
set -eu
echo and the quick instance runs small of runs bucket writes
echo small the runs the bucket of behind the of quick
echo behind region and quick quick balancer the writes its writes
echo one of one service bucket of logs and the of
echo and the bucket writes the behind a behind quick writes
echo a behind small runs behind runs a of balancer instance
echo one a of small the balancer to service service behind
""",
    notes  = "the runs writes logs one small runs and and instance small the service runs the one logs writes balancer the",
))

# and logs a bucket the the bucket region one the logs the balancer balancer
machines.append(machine(
    name   = "server-241",
    script = """#!/bin/sh
set -eu
echo quick one of small behind balancer its to one a
echo one logs balancer writes balancer bucket small behind balancer writes
echo logs its one one and instance logs instance balancer its
echo service the behind writes to region one small instance bucket
echo instance service of bucket a writes the bucket service to
echo one the small region bucket to a small instance runs
echo its a its quick to of the logs one small
printf "%s\\n" "behind its its instance balancer one one and"
""",
    notes  = "to the balancer small the instance writes one the region small of bucket writes of the and a and of",
))

# its instance small the its to the quick behind one one bucket and region
machines.append(machine(
    name   = "server-242",
    script = """#!/bin/sh
set -eu
echo and of behind a logs the logs logs region a
echo balancer service small runs bucket quick region the one and
echo the writes bucket bucket small the writes and service small
echo logs logs small small small a of the writes runs
echo one behind the writes one quick the instance small balancer
echo service service service balancer the behind service writes one logs
echo the small its one logs runs behind its instance logs
""",
    notes  = "a instance to region region instance instance of its and the balancer writes quick runs region its its bucket its",
))

# behind instance balancer region of balancer bucket service balancer service the to runs bucket
machines.append(machine(
    name   = "server-243",
    script = """#!/bin/sh
set -eu
echo instance the the to one logs of small behind service
echo service the balancer the logs to of to behind small
echo and region balancer its region bucket and bucket logs runs
echo service to bucket small writes the bucket behind instance behind
echo a balancer runs behind behind its of its the a
echo the a one the small writes service of balancer the
echo and region and the quick quick and writes one behind
printf "%s\\n" "balancer balancer quick and runs behind one to"
""",
    notes  = "quick the writes the region the its a instance instance and runs service the bucket the to to bucket logs",
))

# of region quick the logs bucket to balancer region quick bucket small behind and
machines.append(machine(
    name   = "server-244",
    script = """#!/bin/sh
set -eu
echo logs bucket to the the instance instance region and and
echo its logs a the the the one bucket instance small
echo its one and a writes one region bucket quick balancer
echo behind a service the service quick balancer one instance writes
echo the quick writes writes instance to behind service balancer its
echo logs one region bucket behind its behind and and of
echo behind the behind balancer to to small service instance small
""",
    notes  = "quick runs and of the the runs small behind of small a writes runs service runs the to one quick",
))

# quick bucket to of behind a balancer the the writes one balancer one to
machines.append(machine(
    name   = "server-245",
    script = """#!/bin/sh
set -eu
echo region to one small logs region quick and behind the
echo instance the its bucket to writes instance service writes its
echo writes and runs a of the to instance to behind
echo runs balancer bucket the its the and the the one
echo the to its writes bucket one the one a runs
echo balancer the and region writes a small logs writes bucket
echo and writes writes bucket of of runs service its and
printf "%s\\n" "small the bucket the its writes runs its"
""",
    notes  = "balancer the balancer one runs a to one service instance its quick the small the the the its region one",
))

# its one service service region and service balancer logs the behind service balancer of
machines.append(machine(
    name   = "server-246",
    script = """#!/bin/sh
set -eu
echo behind of region quick instance small bucket of logs and
echo its small a balancer to small to bucket region small
echo a runs and quick bucket and quick the the instance
echo the small behind of and instance instance quick runs one
echo of the quick one balancer quick to a behind instance
echo the region the runs region writes writes one the runs
echo behind its the one writes its the region balancer writes
""",
    notes  = "its the bucket region one service quick to the of of its to behind region region the one the region",
))

# its one of the service balancer the bucket one balancer quick instance of the
machines.append(machine(
    name   = "server-247",
    script = """#!/bin/sh
set -eu
echo region to its the to writes to bucket logs the
echo the runs logs writes the quick the small logs balancer
echo instance bucket service region balancer a of bucket balancer region
echo instance the of to to and and behind of to
echo behind small the logs a of writes behind behind writes
echo bucket and the balancer small logs the runs its region
echo writes one balancer writes bucket its behind to the small
printf "%s\\n" "of bucket the runs to bucket and service"
""",
    notes  = "the the instance and writes the region a of bucket small of one and instance balancer quick bucket instance and",
))

# bucket of bucket small its quick service its logs service logs a balancer and
machines.append(machine(
    name   = "server-248",
    script = """#!/bin/sh
set -eu
echo logs small the instance the the behind bucket a region
echo of one quick balancer to its small its instance a
echo runs bucket of to bucket to to to and and
echo balancer the bucket the the bucket and a balancer the
echo the logs writes the the one writes the the a
echo and a instance the the behind one behind runs one
echo behind the to behind writes region of and one service
""",
    notes  = "quick the quick a instance region small quick of to instance behind one and behind one a writes writes and",
))

# writes the and region writes logs the balancer one and the bucket region a
machines.append(machine(
    name   = "server-249",
    script = """#!/bin/sh
set -eu
echo the and region logs a one instance the the writes
echo quick instance the the service the the its and writes
echo service bucket the region runs instance one and logs bucket
echo the small region of region balancer its one balancer the
echo instance region to runs to its quick the bucket writes
echo service and bucket the a runs logs behind a writes
echo to balancer runs small the the bucket runs runs region
printf "%s\\n" "small service its one a logs a behind"
""",
    notes  = "region the the its a quick one service quick small behind to small region a small balancer writes of of",
))

# region the and bucket one one behind the of bucket one service behind the
machines.append(machine(
    name   = "server-250",
    script = """#!/bin/sh
set -eu
echo and the of one writes one service one writes the
echo service instance runs bucket region runs its and writes runs
echo to region to behind service balancer to bucket behind balancer
echo small its writes its region bucket the of small balancer
echo balancer logs one quick of region behind the behind writes
echo a region bucket a writes the region to the the
echo instance service and service of to one service runs the
""",
    notes  = "the a bucket its balancer the logs and its its region one runs instance writes balancer logs the its the",
))

# logs and its and instance quick region its instance quick a one writes behind
machines.append(machine(
    name   = "server-251",
    script = """#!/bin/sh
set -eu
echo of runs instance logs the logs bucket a writes the
echo small instance a service bucket writes writes the instance a
echo behind a balancer logs the region instance a runs a
echo and to instance small instance a service one quick of
echo bucket its the logs instance region one a bucket bucket
echo region instance and balancer instance the one logs one and
echo logs region quick to the the and quick writes the
printf "%s\\n" "to writes and the instance instance to region"
""",
    notes  = "quick bucket writes bucket a instance one region and quick quick bucket service quick its balancer small the of one",
))

# a quick a the logs and quick writes region region a to runs bucket
machines.append(machine(
    name   = "server-252",
    script = """#!/bin/sh
set -eu
echo quick behind and the region balancer service writes service balancer
echo the its runs logs instance its writes its a region
echo behind behind one the behind the behind and one of
echo runs its behind the quick balancer one its the runs
echo its and region and and and region service logs a
echo region balancer quick writes a balancer the to logs to
echo behind region balancer small of bucket to balancer runs the
""",
    notes  = "of service to to its to runs instance logs bucket logs a the region logs small the one a region",
))

# logs one and its service the its behind the the small a bucket balancer
machines.append(machine(
    name   = "server-253",
    script = """#!/bin/sh
set -eu
echo a to service of of the bucket to to behind
echo the behind quick behind the service writes quick the bucket
echo quick its the service of the instance small writes instance
echo behind balancer service to the region of its balancer the
echo the bucket to instance quick and a the of quick
echo to behind balancer and small runs one logs logs bucket
echo service region the a to bucket runs the its instance
printf "%s\\n" "runs the and runs instance the the one"
""",
    notes  = "and and its writes runs small the one small service and the quick the writes bucket service instance and region",
))

# behind service one bucket runs region of service behind writes small instance and quick
machines.append(machine(
    name   = "server-254",
    script = """#!/bin/sh
set -eu
echo one bucket bucket the small bucket to behind quick and
echo one one of balancer to and service region logs writes
echo balancer service the of runs region runs the region small
echo instance its the and and and the one its balancer
echo the balancer and region the a one the one balancer
echo small service region and runs region a the service service
echo to a to of bucket its instance its small one
""",
    notes  = "its of writes bucket writes balancer a logs service behind the to the the one service of behind logs the",
))

# balancer region writes and region quick one small of logs and the its the
machines.append(machine(
    name   = "server-255",
    script = """#!/bin/sh
set -eu
echo writes balancer the writes of instance a quick logs runs
echo writes to balancer balancer its and bucket small of quick
echo quick of one quick to logs and small balancer the
echo instance small the runs small region of one the small
echo runs service the quick one logs of writes balancer instance
echo quick and bucket of behind the small and a instance
echo one region the a a writes its the and bucket
printf "%s\\n" "behind the of writes the service bucket runs"
""",
    notes  = "the the service behind logs instance the one behind the region instance region logs balancer writes the the instance the",
))

# logs small the instance quick the runs instance quick one its instance instance the
machines.append(machine(
    name   = "server-256",
    script = """#!/bin/sh
set -eu
echo region region one behind the the the service behind writes
echo balancer service service of of runs writes of its and
echo the region runs bucket a to its the quick region
echo service writes behind and of the behind of instance service
echo balancer quick to the the balancer writes the bucket the
echo behind logs writes one the a instance one to its
echo a its behind balancer region quick runs bucket the logs
""",
    notes  = "the the the the logs logs balancer small runs and the behind instance bucket behind balancer one a its the",
))

# the writes small and behind balancer the region the instance logs service its to
machines.append(machine(
    name   = "server-257",
    script = """#!/bin/sh
set -eu
echo the of logs small behind behind small service small runs
echo service runs instance runs behind service the service of its
echo of of the to instance one quick balancer runs small
echo the instance runs a quick balancer a the of runs
echo the of logs balancer the behind to runs instance and
echo logs the runs balancer and instance a the one balancer
echo quick the to runs instance instance logs region of the
printf "%s\\n" "its behind region the and service quick the"
""",
    notes  = "its logs of the of region the the the runs logs logs small a of to of and the logs",
))

# and of quick instance of balancer the region runs the quick quick the service
machines.append(machine(
    name   = "server-258",
    script = """#!/bin/sh
set -eu
echo to logs bucket instance of writes quick service of balancer
echo service of behind and of the behind the the of
echo one region writes and one the balancer the balancer the
echo of the runs and small balancer and balancer one runs
echo a the instance bucket to region its the quick the
echo instance balancer small logs the instance runs writes runs the
echo its quick a the to a writes service its the
""",
    notes  = "the the the small to the and and one region balancer one runs service quick service service bucket of the",
))

# quick its its bucket bucket bucket service bucket a region the behind runs service
machines.append(machine(
    name   = "server-259",
    script = """#!/bin/sh
set -eu
echo to its runs small quick service runs instance of logs
echo small instance the the and runs service its one to
echo the to bucket writes of to one writes behind the
echo one instance its a writes balancer quick small the logs
echo service bucket balancer quick instance small writes service of region
echo a behind the logs the and balancer behind its of
echo behind service the of service its its small writes small
printf "%s\\n" "logs logs runs bucket bucket of behind balancer"
""",
    notes  = "balancer one to logs the small the runs of the instance writes to writes behind region small balancer of runs",
))

# the of the writes its of the logs small service one runs of its
machines.append(machine(
    name   = "server-260",
    script = """#!/bin/sh
set -eu
echo bucket the instance service the service of service quick bucket
echo region region small bucket bucket one instance logs one a
echo runs runs small instance one runs its the its quick
echo to quick balancer bucket small behind and the one of
echo runs writes instance behind behind to writes behind service instance
echo the the behind one quick writes runs one of region
echo the behind writes small instance instance logs behind its logs
""",
    notes  = "region a logs instance runs writes of its one logs one a writes behind a region of small region region",
))

# the the region region and balancer small a runs one logs balancer one the
machines.append(machine(
    name   = "server-261",
    script = """#!/bin/sh
set -eu
echo region balancer its one one of its region a a
echo instance logs to small runs runs the a runs quick
echo its the of writes the and the logs balancer quick
echo the a its instance the and and logs of writes
echo of bucket a balancer one logs quick balancer the service
echo the behind and runs bucket one the the balancer writes
echo the behind and the bucket balancer quick quick of bucket
printf "%s\\n" "small its and the one region the the"
""",
    notes  = "runs one its bucket runs logs writes instance quick quick region runs region one instance the the service writes the",
))

# of bucket the to small behind logs bucket the of the small the small
machines.append(machine(
    name   = "server-262",
    script = """#!/bin/sh
set -eu
echo balancer behind region runs region writes balancer region balancer behind
echo writes the behind small runs runs region the one region
echo to bucket behind small writes runs and to logs one
echo quick instance bucket writes region of the region behind instance
echo service one a the the quick the runs the bucket
echo instance of small and to logs one the writes balancer
echo runs a small one to balancer to runs writes runs
""",
    notes  = "service bucket of logs of writes to the balancer logs behind writes logs instance small instance a instance instance balancer",
))

# instance runs logs one to balancer quick behind behind and the and of logs
machines.append(machine(
    name   = "server-263",
    script = """#!/bin/sh
set -eu
echo writes its instance runs behind runs behind the bucket a
echo service balancer writes the the a logs one writes bucket
echo runs quick quick of bucket the balancer runs the behind
echo one the and behind bucket runs service service small bucket
echo behind the and instance instance of quick service runs balancer
echo small the of behind logs writes runs service balancer bucket
echo runs quick service logs the bucket to logs and small
printf "%s\\n" "region and service its bucket logs balancer and"
""",
    notes  = "logs region and instance the runs to the behind small quick runs small service balancer quick the instance the the",
))

# and bucket a its and the the the a balancer the behind to to
machines.append(machine(
    name   = "server-264",
    script = """#!/bin/sh
set -eu
echo its instance the the one to bucket writes of runs
echo behind and bucket its one bucket behind quick runs the
echo its one runs to logs quick logs service to a
echo bucket one balancer small writes instance quick bucket its a
echo the the quick its writes its behind of the balancer
echo service a and service the service to its logs region
echo service and runs instance the the the writes bucket small
""",
    notes  = "the service of a balancer the logs logs of writes one quick one its balancer bucket its and writes the",
))

# the the small the of instance of to quick a one quick service logs
machines.append(machine(
    name   = "server-265",
    script = """#!/bin/sh
set -eu
echo one writes runs of the behind one the and to
echo the one region balancer the a to and quick the
echo balancer a small its balancer of balancer bucket bucket quick
echo a logs behind runs small runs region writes its one
echo the behind behind bucket to a a writes logs one
echo one the region region writes the the balancer to region
echo its small quick to one quick logs service writes instance
printf "%s\\n" "of the writes of region small the small"
""",
    notes  = "region runs region and service the service the to of writes small of one balancer balancer the instance bucket of",
))

# a one service region a small small runs the one runs one runs quick
machines.append(machine(
    name   = "server-266",
    script = """#!/bin/sh
set -eu
echo region small quick to quick and quick its instance of
echo the small region behind writes balancer small runs balancer behind
echo quick the region balancer the balancer bucket writes a service
echo instance logs the runs logs to writes service one one
echo its region logs a behind quick the service a instance
echo quick quick logs runs writes one logs behind bucket instance
echo logs and the service quick the a the balancer bucket
""",
    notes  = "small bucket the one bucket logs instance the service service balancer writes one runs writes logs of quick its of",
))

# logs the quick its its writes region logs and the of the behind the
machines.append(machine(
    name   = "server-267",
    script = """#!/bin/sh
set -eu
echo small region region to balancer service its the logs the
echo its bucket small its writes logs quick region balancer the
echo bucket instance to its its writes the runs runs one
echo region a and and of writes the region runs balancer
echo its to to writes to the its quick balancer region
echo behind instance runs of runs its bucket region writes service
echo logs a the runs balancer the balancer balancer the a
printf "%s\\n" "its writes of the to a service logs"
""",
    notes  = "one and quick a the the runs the behind the to a logs balancer and instance of the one the",
))

# small writes the bucket region quick balancer a the behind behind the service writes
machines.append(machine(
    name   = "server-268",
    script = """#!/bin/sh
set -eu
echo logs quick balancer region the quick the logs and service
echo a the behind instance the writes logs a balancer bucket
echo to and instance bucket the a and small small service
echo to and region to balancer the bucket its a its
echo the logs of logs small of and quick writes a
echo to logs runs service of the the runs the quick
echo balancer instance behind region runs behind behind behind the quick
""",
    notes  = "instance quick the of its small a service quick of the writes the instance behind instance one a logs instance",
))

# a logs logs bucket the one the of region of its behind region the
machines.append(machine(
    name   = "server-269",
    script = """#!/bin/sh
set -eu
echo region the service the small of region bucket to behind
echo a and the small balancer region of one the the
echo logs and and one writes behind region bucket runs region
echo the runs the service the balancer writes logs behind service
echo runs writes its bucket logs service its the logs runs
echo its behind writes one logs of service logs the and
echo the instance one instance small the the service logs its
printf "%s\\n" "runs the of and to writes of the"
""",
    notes  = "behind instance the the and writes bucket balancer the one service the to the bucket small the writes the behind",
))

# the the the to one runs the bucket region bucket region instance the bucket
machines.append(machine(
    name   = "server-270",
    script = """#!/bin/sh
set -eu
echo runs service one bucket small the the small region of
echo the service logs the runs to runs bucket writes quick
echo service writes the service quick runs bucket the to the
echo runs to its its quick small behind balancer a quick
echo runs the to of the balancer runs of logs the
echo of one balancer service writes behind its to balancer its
echo a quick region small logs one and a of region
""",
    notes  = "region its instance balancer small small one region instance region and runs runs and behind region its its to service",
))

# region bucket of logs runs writes a its runs logs its its to logs
machines.append(machine(
    name   = "server-271",
    script = """#!/bin/sh
set -eu
echo one region the instance and region runs behind small to
echo the instance the instance of runs and small runs balancer
echo behind writes to quick a the service behind quick region
echo logs the service balancer logs region and small a balancer
echo of and one behind bucket and one one bucket and
echo one service balancer the its to region the behind one
echo one a a the the balancer the instance one to
printf "%s\\n" "logs to quick region and a bucket the"
""",
    notes  = "quick writes its of the service writes of to the and service logs behind region to small writes quick small",
))

# balancer a the writes balancer one and small a quick to bucket bucket and
machines.append(machine(
    name   = "server-272",
    script = """#!/bin/sh
set -eu
echo behind bucket the the the region its writes the service
echo a runs quick instance and instance the balancer quick one
echo to the to of behind of quick writes quick its
echo quick instance bucket quick balancer bucket service the quick to
echo to bucket instance the the service region balancer small logs
echo and service instance runs of a runs balancer writes small
echo the writes to and of balancer behind service logs the
""",
    notes  = "small of bucket one instance quick its one runs runs region small bucket behind one and the region bucket instance",
))

# quick balancer a runs one region balancer writes the the its behind of its
machines.append(machine(
    name   = "server-273",
    script = """#!/bin/sh
set -eu
echo one of balancer and quick writes service writes small and
echo quick balancer its the small small small writes the of
echo service region its region the region its service runs balancer
echo behind writes the one one bucket balancer the writes runs
echo quick region its region bucket its a logs small instance
echo region small quick and its writes bucket behind of balancer
echo runs logs and small balancer runs the the instance quick
printf "%s\\n" "to to runs a its region and instance"
""",
    notes  = "the its balancer the the service the of of balancer of quick balancer region the balancer the its writes region",
))

# one to region small bucket one the the balancer to logs balancer instance one
machines.append(machine(
    name   = "server-274",
    script = """#!/bin/sh
set -eu
echo the service service logs quick service runs its behind one
echo balancer the of its its region behind writes of bucket
echo the writes the to runs and logs the region a
echo quick the to and logs and its of its quick
echo the the instance instance behind writes behind small writes of
echo bucket the bucket balancer a and region runs one bucket
echo the the behind small its its its bucket balancer instance
""",
    notes  = "a writes a quick quick behind behind behind its instance runs one the of a instance service quick a bucket",
))

# writes small logs a a region to of instance and the logs of the
machines.append(machine(
    name   = "server-275",
    script = """#!/bin/sh
set -eu
echo a small runs behind quick of runs the and to
echo logs balancer instance one its small of its of and
echo balancer the the runs and the behind balancer quick logs
echo a quick logs one the and runs the a quick
echo quick service instance logs the runs and balancer logs a
echo its a instance logs instance the balancer balancer bucket of
echo bucket quick of instance to and to behind bucket a
printf "%s\\n" "of the a logs the quick balancer and"
""",
    notes  = "runs bucket the region its to balancer the runs quick the one of runs its to of the its quick",
))

# runs behind the balancer to the instance a of behind and the the the
machines.append(machine(
    name   = "server-276",
    script = """#!/bin/sh
set -eu
echo writes bucket of quick runs logs one the of service
echo quick small small runs quick behind the of a instance
echo instance region bucket small to quick behind the region the
echo a runs behind to the to the its the small
echo instance writes writes runs behind its and of a to
echo behind runs the writes a logs the runs logs small
echo of balancer logs small the the one writes runs the
""",
    notes  = "balancer writes one its runs balancer the balancer small writes and of the instance region the of and its quick",
))

# balancer and a and writes its instance small the instance a service balancer service
machines.append(machine(
    name   = "server-277",
    script = """#!/bin/sh
set -eu
echo balancer the quick of the balancer the of a balancer
echo its small small instance writes the one balancer to the
echo region balancer balancer small the region writes the its and
echo the behind to quick instance quick writes one service instance
echo the the a runs balancer and a behind of the
echo one service its of balancer runs service its small region
echo balancer a the bucket region writes small quick runs small
printf "%s\\n" "bucket the to its behind and to small"
""",
    notes  = "instance the region the the bucket and its service its balancer runs the service the service and logs instance service",
))

# of region behind to logs writes writes a quick runs and and runs writes
machines.append(machine(
    name   = "server-278",
    script = """#!/bin/sh
set -eu
echo instance a runs a logs the service region the region
echo a bucket bucket to a its writes the region one
echo runs to behind quick balancer runs the one writes service
echo the logs the writes bucket one the balancer runs service
echo the writes the instance the writes the small a bucket
echo balancer its instance instance the to logs logs region region
echo a behind runs of instance to one the small its
""",
    notes  = "a one behind bucket bucket the balancer of the and its a to balancer the instance runs quick region the",
))

# to runs behind logs the instance balancer one writes one service behind behind the
machines.append(machine(
    name   = "server-279",
    script = """#!/bin/sh
set -eu
echo to region the balancer a bucket and to the writes
echo the the of balancer quick to of bucket runs runs
echo one logs to to and of quick behind quick service
echo quick the and and region logs the and runs instance
echo one one and its service and one of balancer its
echo of the one instance runs bucket its the quick small
echo region the a balancer behind of writes the and behind
printf "%s\\n" "service instance a the balancer writes runs the"
""",
    notes  = "region service writes a its one and the of its small a the quick logs its and the of writes",
))

# instance runs of its writes of the bucket region of small the runs to
machines.append(machine(
    name   = "server-280",
    script = """#!/bin/sh
set -eu
echo of a bucket runs balancer one service balancer the the
echo service and its bucket to bucket a service a one
echo region bucket region a behind logs behind the the the
echo to one of region bucket bucket the behind the region
echo balancer instance small service small logs runs balancer service small
echo quick instance the instance the behind of region quick the
echo quick one the the balancer to balancer its the runs
""",
    notes  = "behind bucket small writes runs instance to a and and runs to of runs one one its the and instance",
))

# one logs the instance instance writes the region the the instance of logs region
machines.append(machine(
    name   = "server-281",
    script = """#!/bin/sh
set -eu
echo runs logs a one a the of one service service
echo service runs a quick quick logs instance bucket quick bucket
echo service its the a the quick bucket writes behind balancer
echo instance the service logs balancer the balancer balancer a the
echo bucket its quick the bucket behind small instance quick the
echo behind of small quick balancer behind writes instance logs behind
echo behind of runs the runs the its quick the service
printf "%s\\n" "instance to bucket the quick logs logs of"
""",
    notes  = "region runs a runs the the the small balancer to runs service behind one to behind writes and balancer the",
))

# bucket small the logs balancer of a the quick the region balancer bucket one
machines.append(machine(
    name   = "server-282",
    script = """#!/bin/sh
set -eu
echo instance small the runs quick the of one a the
echo bucket instance bucket one quick the the quick balancer region
echo its writes small balancer runs the the balancer to and
echo of service the the of region the service the quick
echo the the to logs behind runs small one and to
echo logs its one one behind quick a balancer the its
echo service one runs quick the the of and behind instance
""",
    notes  = "bucket to a quick service small instance small the and the of one service bucket service instance and the its",
))

# bucket writes logs service to runs one of of and the balancer the and
machines.append(machine(
    name   = "server-283",
    script = """#!/bin/sh
set -eu
echo to writes the to a the small bucket and one
echo logs runs its writes instance a to behind one to
echo the of bucket the small small a small bucket bucket
echo service behind the the service balancer small behind instance instance
echo to quick the writes behind writes behind small to a
echo of balancer quick service the one the quick region bucket
echo behind instance the behind runs quick the the the logs
printf "%s\\n" "small and instance of one bucket behind the"
""",
    notes  = "writes its logs small to the the small one its one bucket a and region region its a to service",
))

# the service a the service quick small balancer writes writes runs its the instance
machines.append(machine(
    name   = "server-284",
    script = """#!/bin/sh
set -eu
echo and to writes instance small runs balancer a runs of
echo bucket the to small writes region balancer its the quick
echo of small the service to bucket behind to behind quick
echo small its the logs its bucket behind the the the
echo the the service and behind behind writes logs instance behind
echo instance the service small bucket the the the the quick
echo a service its instance of bucket to the of and
""",
    notes  = "instance and service its the runs bucket the of region behind logs of service runs bucket bucket its runs one",
))

# its the a its service bucket service the region the logs instance balancer its
machines.append(machine(
    name   = "server-285",
    script = """#!/bin/sh
set -eu
echo one runs behind service quick region balancer its writes one
echo one instance writes behind region region and one a one
echo service logs of runs balancer instance region small region and
echo region of the its balancer instance service its runs service
echo logs the one writes balancer the the the logs instance
echo instance instance the small of the and logs and bucket
echo of writes behind and balancer its service its the service
printf "%s\\n" "behind a region region to bucket writes the"
""",
    notes  = "writes instance behind one the of and instance balancer of bucket small region to the region bucket its logs service",
))

# the bucket writes the balancer bucket the balancer region service instance the quick the
machines.append(machine(
    name   = "server-286",
    script = """#!/bin/sh
set -eu
echo balancer balancer quick the service of of small the service
echo of behind of the balancer bucket instance writes balancer one
echo region runs writes writes of the runs of service writes
echo logs a bucket bucket behind balancer quick region its instance
echo to to behind small instance and its its writes writes
echo logs the bucket of small bucket instance to and service
echo bucket balancer writes region the small runs region the balancer
""",
    notes  = "and of its writes behind behind of the the service runs of quick of balancer a balancer small behind quick",
))

# the to logs service writes one a writes the writes logs the writes bucket
machines.append(machine(
    name   = "server-287",
    script = """#!/bin/sh
set -eu
echo region of the behind instance bucket small logs instance one
echo balancer balancer a behind quick the one runs the balancer
echo a instance of region and one the region the small
echo bucket the its runs a the and and quick small
echo its behind runs its logs of behind service its its
echo one bucket a its balancer its region a logs logs
echo of logs one its small the the writes runs of
printf "%s\\n" "bucket of behind writes a small quick runs"
""",
    notes  = "the behind bucket of writes region writes a logs its bucket small runs bucket behind writes service service balancer the",
))

# and instance of service of quick runs bucket the balancer runs balancer small the
machines.append(machine(
    name   = "server-288",
    script = """#!/bin/sh
set -eu
echo small and to the of small small quick one balancer
echo one small the the of quick quick small writes runs
echo to its behind and region of the service the service
echo the instance a quick region the its service the its
echo to the region to its a runs small a instance
echo the behind the the runs the a to one logs
echo a its small small balancer one of logs balancer logs
""",
    notes  = "its quick the quick service and instance to the quick the its the bucket bucket the the service runs small",
))

# region bucket behind and balancer logs runs its bucket its instance bucket logs instance
machines.append(machine(
    name   = "server-289",
    script = """#!/bin/sh
set -eu
echo logs small the of balancer bucket balancer the its the
echo instance instance small small quick service a its bucket its
echo region instance region writes its quick quick instance bucket small
echo bucket runs of balancer and the the quick the behind
echo small bucket bucket one one a the bucket bucket instance
echo of instance region behind quick quick runs behind region the
echo runs small small runs quick a to instance runs balancer
printf "%s\\n" "and a writes the service instance runs its"
""",
    notes  = "one a balancer service writes the balancer service logs to logs behind one its a writes a the the small",
))

# behind its region of instance quick small to bucket balancer writes quick of its
machines.append(machine(
    name   = "server-290",
    script = """#!/bin/sh
set -eu
echo small quick service to small its region small the instance
echo the service service of the instance the bucket its balancer
echo logs the one runs one one logs bucket service and
echo logs of logs instance the quick instance region bucket the
echo the the the writes balancer small instance its the its
echo small service quick behind its one logs a a writes
echo bucket and and runs instance writes logs service region bucket
""",
    notes  = "quick region service logs its the instance quick the small region writes the behind small the region behind runs behind",
))

# instance service the to service the region region region bucket behind region instance region
machines.append(machine(
    name   = "server-291",
    script = """#!/bin/sh
set -eu
echo writes region runs balancer and writes writes to writes region
echo logs of small of to its bucket service and a
echo service and a the small quick runs instance the writes
echo logs region behind balancer quick the one logs the its
echo the its writes its runs service writes its instance runs
echo the the a one small a one quick instance runs
echo and to writes runs instance instance small bucket bucket logs
printf "%s\\n" "and writes service the balancer the to service"
""",
    notes  = "and region the writes behind a logs instance runs the one the of logs region its a one of a",
))

# the writes quick service instance its and small the its its one service the
machines.append(machine(
    name   = "server-292",
    script = """#!/bin/sh
set -eu
echo one of a to and region its quick one one
echo the behind writes one runs service small instance a and
echo behind service small instance region writes quick region behind the
echo balancer small writes small small a a a service the
echo quick small a writes service region the quick runs small
echo instance to behind bucket the region bucket region small a
echo and the quick runs one to to behind of and
""",
    notes  = "service one the instance quick behind the a runs the instance the the its instance behind small instance and logs",
))

# of region instance small quick one logs region writes service of the balancer quick
machines.append(machine(
    name   = "server-293",
    script = """#!/bin/sh
set -eu
echo to of runs bucket runs region its quick service its
echo quick bucket the of and balancer small balancer balancer balancer
echo and one behind writes quick a behind balancer the a
echo one service to to and one logs and writes balancer
echo small balancer region and small one region of quick logs
echo region the writes the and to writes bucket bucket small
echo the service to behind writes the its quick a the
printf "%s\\n" "of quick behind behind logs to balancer its"
""",
    notes  = "balancer small of writes the a balancer quick quick its to writes of behind writes behind runs logs the the",
))

# and behind logs the to logs of balancer bucket the the one and runs
machines.append(machine(
    name   = "server-294",
    script = """#!/bin/sh
set -eu
echo balancer runs one its writes to quick quick logs its
echo small region writes region and to runs small region instance
echo the and one small service writes the runs instance a
echo its service of service and region small and balancer instance
echo the to runs region writes its of one its runs
echo region one of a bucket balancer to the to region
echo instance one runs instance balancer its behind a the instance
""",
    notes  = "a a quick quick balancer service to to of service one its the region writes a logs its one its",
))

# region and and and the to to instance behind writes runs a of of
machines.append(machine(
    name   = "server-295",
    script = """#!/bin/sh
set -eu
echo and logs and balancer the small instance balancer the its
echo region the the writes the small writes of region logs
echo the small behind the instance service to the balancer a
echo its the balancer the bucket service runs instance small behind
echo logs small one instance one the region its the behind
echo logs balancer bucket the the small writes behind instance logs
echo its instance writes runs behind quick quick its one the
printf "%s\\n" "behind one region instance its behind balancer instance"
""",
    notes  = "behind to to its and to to small small writes the its region instance one behind the writes instance the",
))

# one a writes the a logs a bucket logs a its the logs small
machines.append(machine(
    name   = "server-296",
    script = """#!/bin/sh
set -eu
echo quick region bucket region logs quick writes balancer the a
echo writes region writes its the a behind one balancer and
echo of to runs service the quick region service a the
echo region the behind small its logs a bucket one service
echo a logs of its behind of logs one service its
echo a the a small balancer balancer quick its bucket a
echo service instance service quick service the logs balancer instance small
""",
    notes  = "region its a writes the service its runs behind region logs writes behind service the one the its and the",
))

# to bucket its the of writes bucket the writes instance instance to logs the
machines.append(machine(
    name   = "server-297",
    script = """#!/bin/sh
set -eu
echo of the of the a region behind small its of
echo behind bucket bucket one quick service the runs service instance
echo to service to its small the the a the small
echo service logs writes to runs service to to logs instance
echo logs to the the a its of instance and quick
echo runs service runs logs of region a small logs small
echo the logs the region quick instance its the runs quick
printf "%s\\n" "behind of of writes quick small region bucket"
""",
    notes  = "writes the the quick one the service the region the region logs the a and behind small behind service region",
))

# to small region the and the instance to service region service small runs its
machines.append(machine(
    name   = "server-298",
    script = """#!/bin/sh
set -eu
echo and the bucket quick one the writes balancer one to
echo behind one and small a quick of the writes runs
echo of bucket quick one quick its balancer writes the small
echo balancer bucket small balancer balancer of the runs bucket and
echo bucket region the behind its to balancer balancer region bucket
echo the a behind service logs bucket small the small its
echo bucket logs one instance of writes the logs balancer quick
""",
    notes  = "bucket its of balancer balancer the the and quick quick writes service the logs a region and bucket the logs",
))

# one behind logs the of behind region and region its quick instance its logs
machines.append(machine(
    name   = "server-299",
    script = """#!/bin/sh
set -eu
echo behind and behind to region the and the service quick
echo one region small region the instance a balancer the region
echo bucket and logs bucket quick the the its small quick
echo small balancer of a logs and logs balancer the the
echo a the the the of quick balancer behind the service
echo and the balancer small its logs behind the balancer bucket
echo runs bucket balancer instance and a the bucket logs one
printf "%s\\n" "the service one quick behind quick to runs"
""",
    notes  = "balancer instance one one behind balancer region one behind the instance instance one small the to the the to the",
))
