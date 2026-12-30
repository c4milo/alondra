def resource(name, kind, tags = {}, **fields):
    return {"name": name, "kind": kind, "tags": dict(tags, owner = "platform"), "fields": fields}

resources = []

resources.append(resource(
    name  = "server-0",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8000],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8001],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8002],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-3",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8003],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-4",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8004],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-5",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8005],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-6",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8006],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-7",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8007],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-8",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8008],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-9",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8009],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-10",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8010],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-11",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8011],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-12",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8012],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-13",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8013],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-14",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8014],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-15",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8015],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-16",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8016],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-17",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8017],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-18",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8018],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-19",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8019],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-20",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8020],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-21",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8021],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-22",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8022],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-23",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8023],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-24",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8024],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-25",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8025],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-26",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8026],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-27",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8027],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-28",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8028],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-29",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8029],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-30",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8030],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-31",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8031],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-32",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8032],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-33",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8033],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-34",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8034],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-35",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8035],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-36",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8036],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-37",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8037],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-38",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8038],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-39",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8039],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-40",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8040],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-41",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8041],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-42",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8042],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-43",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8043],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-44",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8044],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-45",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8045],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-46",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8046],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-47",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8047],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-48",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8048],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-49",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8049],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-50",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8050],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-51",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8051],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-52",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8052],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-53",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8053],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-54",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8054],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-55",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8055],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-56",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8056],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-57",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8057],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-58",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8058],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-59",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8059],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-60",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8060],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-61",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8061],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-62",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8062],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-63",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8063],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-64",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8064],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-65",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8065],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-66",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8066],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-67",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8067],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-68",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8068],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-69",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8069],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-70",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8070],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-71",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8071],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-72",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8072],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-73",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8073],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-74",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8074],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-75",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8075],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-76",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8076],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-77",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8077],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-78",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8078],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-79",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8079],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-80",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8080],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-81",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8081],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-82",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8082],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-83",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8083],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-84",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8084],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-85",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8085],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-86",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8086],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-87",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8087],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-88",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8088],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-89",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8089],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-90",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8090],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-91",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8091],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-92",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8092],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-93",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8093],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-94",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8094],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-95",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8095],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-96",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8096],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-97",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8097],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-98",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8098],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-99",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8099],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-100",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8100],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-101",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8101],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-102",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8102],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-103",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8103],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-104",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8104],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-105",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8105],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-106",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8106],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-107",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8107],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-108",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8108],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-109",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8109],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-110",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8110],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-111",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8111],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-112",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8112],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-113",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8113],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-114",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8114],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-115",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8115],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-116",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8116],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-117",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8117],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-118",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8118],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-119",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8119],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-120",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8120],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-121",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8121],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-122",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8122],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-123",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8123],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-124",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8124],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-125",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8125],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-126",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8126],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-127",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8127],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-128",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8128],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-129",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8129],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-130",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8130],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-131",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8131],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-132",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8132],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-133",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8133],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-134",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8134],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-135",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8135],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-136",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8136],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-137",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8137],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-138",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8138],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-139",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8139],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-140",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8140],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-141",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8141],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-142",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8142],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-143",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8143],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-144",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8144],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-145",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8145],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-146",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8146],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-147",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8147],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-148",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8148],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-149",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8149],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-150",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8150],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-151",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8151],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-152",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8152],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-153",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8153],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-154",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8154],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-155",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8155],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-156",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8156],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-157",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8157],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-158",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8158],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-159",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8159],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-160",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8160],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-161",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8161],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-162",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8162],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-163",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8163],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-164",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8164],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-165",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8165],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-166",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8166],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-167",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8167],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-168",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8168],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-169",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8169],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-170",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8170],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-171",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8171],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-172",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8172],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-173",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8173],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-174",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8174],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-175",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8175],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-176",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8176],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-177",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8177],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-178",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8178],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-179",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8179],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-180",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8180],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-181",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8181],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-182",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8182],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-183",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8183],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-184",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8184],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-185",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8185],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-186",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8186],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-187",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8187],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-188",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8188],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-189",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8189],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-190",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8190],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-191",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8191],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-192",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8192],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-193",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8193],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-194",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8194],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-195",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8195],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-196",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8196],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-197",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8197],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-198",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8198],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-199",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8199],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-200",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8200],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-201",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8201],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-202",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8202],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-203",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8203],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-204",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8204],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-205",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8205],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-206",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8206],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-207",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8207],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-208",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8208],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-209",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8209],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-210",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8210],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-211",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8211],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-212",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8212],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-213",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8213],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-214",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8214],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-215",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8215],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-216",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8216],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-217",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8217],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-218",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8218],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-219",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8219],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-220",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8220],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-221",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8221],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-222",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8222],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-223",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8223],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-224",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8224],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-225",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8225],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-226",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8226],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-227",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8227],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-228",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8228],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-229",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8229],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-230",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8230],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-231",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8231],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-232",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8232],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-233",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8233],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-234",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8234],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-235",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8235],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-236",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8236],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-237",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8237],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-238",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8238],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-239",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8239],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-240",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8240],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-241",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8241],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-242",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8242],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-243",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8243],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-244",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8244],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-245",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8245],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-246",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8246],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-247",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8247],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-248",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8248],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-249",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8249],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-250",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8250],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-251",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8251],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-252",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8252],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-253",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8253],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-254",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8254],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-255",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8255],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-256",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8256],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-257",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8257],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-258",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8258],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-259",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8259],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-260",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8260],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-261",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8261],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-262",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8262],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-263",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8263],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-264",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8264],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-265",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8265],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-266",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8266],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-267",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8267],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-268",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8268],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-269",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8269],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-270",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8270],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-271",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8271],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-272",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8272],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-273",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8273],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-274",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8274],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-275",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8275],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-276",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8276],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-277",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8277],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-278",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8278],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-279",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8279],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-280",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8280],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-281",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8281],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-282",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8282],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-283",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8283],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-284",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8284],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-285",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8285],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-286",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8286],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-287",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8287],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-288",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8288],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-289",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8289],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-290",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8290],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-291",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8291],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-292",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8292],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-293",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8293],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-294",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8294],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-295",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8295],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-296",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8296],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-297",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8297],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-298",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8298],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-299",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8299],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-300",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8300],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-301",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8301],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-302",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8302],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-303",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8303],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-304",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8304],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-305",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8305],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-306",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8306],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-307",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8307],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-308",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8308],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-309",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8309],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-310",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8310],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-311",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8311],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-312",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8312],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-313",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8313],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-314",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8314],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-315",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8315],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-316",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8316],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-317",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8317],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-318",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8318],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-319",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8319],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-320",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8320],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-321",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8321],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-322",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8322],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-323",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8323],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-324",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8324],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-325",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8325],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-326",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8326],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-327",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8327],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-328",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8328],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-329",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8329],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-330",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8330],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-331",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8331],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-332",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8332],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-333",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8333],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-334",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8334],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-335",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8335],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-336",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8336],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-337",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8337],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-338",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8338],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-339",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8339],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-340",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8340],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-341",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8341],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-342",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8342],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-343",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8343],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-344",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8344],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-345",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8345],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-346",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8346],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-347",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8347],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-348",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8348],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-349",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8349],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-350",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8350],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-351",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8351],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-352",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8352],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-353",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8353],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-354",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8354],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-355",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8355],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-356",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8356],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-357",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8357],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-358",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8358],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-359",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8359],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-360",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8360],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-361",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8361],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-362",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8362],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-363",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8363],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-364",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8364],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-365",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8365],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-366",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8366],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-367",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8367],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-368",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8368],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-369",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8369],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-370",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8370],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-371",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8371],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-372",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8372],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-373",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8373],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-374",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8374],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-375",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8375],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-376",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8376],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-377",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8377],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-378",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8378],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-379",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8379],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-380",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8380],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-381",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8381],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-382",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8382],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-383",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8383],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-384",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8384],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-385",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8385],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-386",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8386],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-387",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8387],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-388",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8388],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-389",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8389],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-390",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8390],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-391",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8391],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-392",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8392],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-393",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8393],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-394",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8394],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-395",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8395],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-396",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8396],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-397",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8397],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-398",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8398],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-399",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8399],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-400",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8400],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-401",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8401],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-402",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8402],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-403",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8403],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-404",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8404],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-405",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8405],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-406",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8406],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-407",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8407],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-408",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8408],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-409",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8409],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-410",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8410],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-411",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8411],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-412",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8412],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-413",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8413],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-414",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8414],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-415",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8415],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-416",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8416],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-417",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8417],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-418",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8418],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-419",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8419],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-420",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8420],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-421",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8421],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-422",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8422],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-423",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8423],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-424",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8424],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-425",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8425],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-426",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8426],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-427",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8427],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-428",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8428],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-429",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8429],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-430",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8430],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-431",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8431],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-432",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8432],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-433",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8433],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-434",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8434],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-435",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8435],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-436",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8436],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-437",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8437],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-438",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8438],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-439",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8439],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-440",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8440],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-441",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8441],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-442",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8442],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-443",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8443],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-444",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8444],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-445",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8445],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-446",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8446],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-447",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8447],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-448",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8448],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-449",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8449],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-450",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8450],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-451",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8451],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-452",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8452],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-453",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8453],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-454",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8454],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-455",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8455],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-456",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8456],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-457",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8457],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-458",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8458],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-459",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8459],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-460",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8460],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-461",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8461],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-462",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8462],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-463",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8463],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-464",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8464],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-465",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8465],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-466",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8466],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-467",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8467],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-468",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8468],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-469",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8469],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-470",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8470],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-471",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8471],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-472",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8472],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-473",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8473],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-474",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8474],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-475",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8475],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-476",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8476],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-477",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8477],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-478",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8478],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-479",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8479],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-480",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8480],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-481",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8481],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-482",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8482],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-483",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8483],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-484",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8484],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-485",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8485],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-486",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8486],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-487",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8487],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-488",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8488],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-489",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8489],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-490",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8490],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-491",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8491],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-492",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8492],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-493",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8493],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-494",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8494],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-495",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8495],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-496",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8496],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-497",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8497],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-498",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8498],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-499",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8499],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-500",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8500],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-501",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8501],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-502",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8502],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-503",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8503],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-504",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8504],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-505",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8505],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-506",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8506],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-507",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8507],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-508",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8508],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-509",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8509],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-510",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8510],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-511",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8511],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-512",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8512],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-513",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8513],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-514",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8514],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-515",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8515],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-516",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8516],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-517",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8517],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-518",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8518],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-519",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8519],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-520",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8520],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-521",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8521],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-522",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8522],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-523",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8523],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-524",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8524],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-525",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8525],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-526",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8526],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-527",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8527],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-528",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8528],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-529",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8529],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-530",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8530],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-531",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8531],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-532",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8532],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-533",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8533],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-534",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8534],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-535",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8535],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-536",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8536],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-537",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8537],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-538",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8538],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-539",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8539],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-540",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8540],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-541",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8541],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-542",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8542],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-543",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8543],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-544",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8544],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-545",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8545],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-546",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8546],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-547",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8547],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-548",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8548],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-549",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8549],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-550",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8550],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-551",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8551],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-552",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8552],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-553",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8553],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-554",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8554],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-555",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8555],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-556",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8556],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-557",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8557],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-558",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8558],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-559",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8559],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-560",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8560],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-561",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8561],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-562",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8562],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-563",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8563],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-564",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8564],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-565",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8565],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-566",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8566],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-567",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8567],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-568",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8568],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-569",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8569],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-570",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8570],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-571",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8571],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-572",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8572],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-573",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8573],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-574",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8574],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-575",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8575],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-576",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8576],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-577",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8577],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-578",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8578],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-579",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8579],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-580",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8580],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-581",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8581],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-582",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8582],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-583",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8583],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-584",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8584],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-585",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8585],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-586",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8586],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-587",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8587],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-588",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8588],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-589",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8589],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-590",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8590],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-591",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8591],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-592",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8592],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-593",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8593],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-594",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8594],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-595",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8595],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-596",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8596],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-597",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8597],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-598",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8598],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-599",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8599],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-600",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8600],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-601",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8601],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-602",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8602],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-603",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8603],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-604",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8604],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-605",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8605],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-606",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8606],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-607",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8607],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-608",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8608],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-609",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8609],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-610",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8610],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-611",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8611],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-612",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8612],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-613",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8613],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-614",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8614],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-615",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8615],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-616",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8616],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-617",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8617],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-618",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8618],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-619",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8619],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-620",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8620],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-621",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8621],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-622",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8622],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-623",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8623],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-624",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8624],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-625",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8625],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-626",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8626],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-627",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8627],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-628",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8628],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-629",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8629],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-630",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8630],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-631",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8631],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-632",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8632],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-633",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8633],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-634",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8634],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-635",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8635],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-636",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8636],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-637",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8637],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-638",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8638],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-639",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8639],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-640",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8640],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-641",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8641],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-642",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8642],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-643",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8643],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-644",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8644],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-645",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8645],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-646",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8646],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-647",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8647],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-648",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8648],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-649",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8649],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-650",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8650],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-651",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8651],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-652",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8652],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-653",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8653],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-654",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8654],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-655",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8655],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-656",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8656],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-657",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8657],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-658",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8658],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-659",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8659],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-660",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8660],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-661",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8661],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-662",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8662],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-663",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8663],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-664",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8664],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-665",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8665],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-666",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8666],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-667",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8667],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-668",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8668],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-669",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8669],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-670",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8670],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-671",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8671],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-672",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8672],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-673",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8673],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-674",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8674],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-675",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8675],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-676",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8676],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-677",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8677],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-678",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8678],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-679",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8679],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-680",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8680],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-681",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8681],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-682",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8682],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-683",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8683],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-684",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8684],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-685",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8685],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-686",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8686],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-687",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8687],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-688",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8688],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-689",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8689],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-690",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8690],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-691",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8691],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-692",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8692],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-693",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8693],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-694",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8694],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-695",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8695],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-696",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8696],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-697",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8697],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-698",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8698],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-699",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8699],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-700",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8700],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-701",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8701],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-702",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8702],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-703",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8703],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-704",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8704],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-705",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8705],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-706",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8706],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-707",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8707],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-708",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8708],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-709",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8709],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-710",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8710],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-711",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8711],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-712",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8712],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-713",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8713],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-714",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8714],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-715",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8715],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-716",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8716],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-717",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8717],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-718",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8718],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-719",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8719],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-720",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8720],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-721",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8721],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-722",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8722],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-723",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8723],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-724",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8724],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-725",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8725],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-726",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8726],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-727",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8727],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-728",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8728],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-729",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8729],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-730",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8730],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-731",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8731],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-732",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8732],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-733",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8733],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-734",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8734],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-735",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8735],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-736",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8736],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-737",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8737],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-738",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8738],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-739",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8739],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-740",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8740],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-741",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8741],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-742",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8742],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-743",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8743],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-744",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8744],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-745",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8745],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-746",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8746],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-747",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8747],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-748",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8748],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-749",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8749],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-750",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8750],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-751",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8751],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-752",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8752],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-753",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8753],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-754",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8754],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-755",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8755],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-756",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8756],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-757",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8757],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-758",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8758],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-759",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8759],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-760",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8760],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-761",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8761],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-762",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8762],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-763",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8763],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-764",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8764],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-765",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8765],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-766",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8766],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-767",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8767],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-768",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8768],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-769",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8769],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-770",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8770],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-771",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8771],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-772",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8772],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-773",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8773],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-774",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8774],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-775",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8775],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-776",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8776],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-777",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8777],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-778",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8778],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-779",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8779],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-780",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8780],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-781",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8781],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-782",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8782],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-783",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8783],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-784",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8784],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-785",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8785],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-786",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8786],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-787",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8787],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-788",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8788],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-789",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8789],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-790",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8790],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-791",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8791],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-792",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8792],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-793",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8793],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-794",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8794],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-795",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8795],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-796",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8796],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-797",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8797],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-798",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8798],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-799",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8799],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-800",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8800],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-801",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8801],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-802",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8802],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-803",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8803],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-804",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8804],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-805",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8805],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-806",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8806],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-807",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8807],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-808",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8808],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-809",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8809],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-810",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8810],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-811",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8811],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-812",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8812],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-813",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8813],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-814",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8814],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-815",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8815],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-816",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8816],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-817",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8817],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-818",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8818],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-819",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8819],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-820",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8820],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-821",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8821],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-822",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8822],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-823",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8823],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-824",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8824],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-825",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8825],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-826",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8826],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-827",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8827],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-828",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8828],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-829",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8829],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-830",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8830],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-831",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8831],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-832",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8832],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-833",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8833],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-834",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8834],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-835",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8835],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-836",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8836],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-837",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8837],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-838",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8838],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-839",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8839],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-840",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8840],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-841",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8841],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-842",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8842],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-843",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8843],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-844",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8844],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-845",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8845],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-846",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8846],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-847",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8847],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-848",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8848],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-849",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8849],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-850",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8850],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-851",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8851],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-852",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8852],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-853",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8853],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-854",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8854],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-855",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8855],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-856",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8856],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-857",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8857],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-858",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8858],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-859",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8859],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-860",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8860],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-861",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8861],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-862",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8862],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-863",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8863],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-864",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8864],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-865",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8865],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-866",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8866],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-867",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8867],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-868",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8868],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-869",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8869],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-870",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8870],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-871",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8871],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-872",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8872],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-873",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8873],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-874",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8874],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-875",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8875],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-876",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8876],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-877",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8877],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-878",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8878],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-879",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8879],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-880",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8880],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-881",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8881],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-882",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8882],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-883",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8883],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-884",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8884],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-885",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8885],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-886",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8886],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-887",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8887],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-888",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8888],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-889",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8889],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-890",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8890],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-891",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8891],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-892",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8892],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-893",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8893],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-894",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8894],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-895",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8895],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-896",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8896],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-897",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8897],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-898",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8898],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-899",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8899],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-900",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8900],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-901",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8901],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-902",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8902],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-903",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8903],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-904",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8904],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-905",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8905],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-906",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8906],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-907",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8907],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-908",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8908],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-909",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8909],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-910",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8910],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-911",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8911],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-912",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8912],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-913",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8913],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-914",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8914],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-915",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8915],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-916",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8916],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-917",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8917],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-918",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8918],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-919",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8919],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-920",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8920],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-921",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8921],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-922",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8922],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-923",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8923],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-924",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8924],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-925",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8925],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-926",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8926],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-927",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8927],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-928",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8928],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-929",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8929],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-930",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8930],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-931",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8931],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-932",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8932],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-933",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8933],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-934",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8934],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-935",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8935],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-936",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8936],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-937",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8937],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-938",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8938],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-939",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8939],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-940",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8940],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-941",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8941],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-942",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8942],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-943",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8943],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-944",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8944],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-945",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8945],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-946",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8946],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-947",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8947],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-948",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8948],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-949",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8949],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-950",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8950],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-951",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8951],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-952",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8952],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-953",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8953],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-954",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8954],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-955",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8955],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-956",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8956],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-957",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8957],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-958",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8958],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-959",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8959],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-960",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8960],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-961",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8961],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-962",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8962],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-963",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8963],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-964",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8964],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-965",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8965],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-966",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8966],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-967",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8967],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-968",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8968],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-969",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8969],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-970",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8970],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-971",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8971],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-972",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8972],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-973",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8973],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-974",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8974],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-975",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8975],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-976",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8976],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-977",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8977],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-978",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8978],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-979",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8979],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-980",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8980],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-981",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8981],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-982",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8982],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-983",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8983],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-984",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 8984],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-985",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 8985],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-986",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 8986],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-987",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 8987],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-988",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 8988],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-989",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 8989],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-990",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 8990],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-991",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 8991],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-992",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 8992],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-993",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 8993],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-994",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 8994],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-995",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 8995],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-996",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 8996],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-997",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 8997],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-998",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 8998],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-999",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 8999],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1000",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9000],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1001",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9001],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1002",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9002],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1003",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9003],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1004",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9004],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1005",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9005],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1006",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9006],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1007",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9007],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1008",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9008],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1009",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9009],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1010",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9010],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1011",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9011],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1012",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9012],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1013",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9013],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1014",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9014],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1015",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9015],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1016",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9016],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1017",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9017],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1018",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9018],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1019",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9019],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1020",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9020],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1021",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9021],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1022",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9022],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1023",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9023],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1024",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9024],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1025",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9025],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1026",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9026],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1027",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9027],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1028",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9028],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1029",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9029],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1030",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9030],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1031",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9031],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1032",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9032],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1033",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9033],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1034",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9034],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1035",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9035],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1036",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9036],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1037",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9037],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1038",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9038],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1039",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9039],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1040",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9040],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1041",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9041],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1042",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9042],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1043",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9043],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1044",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9044],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1045",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9045],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1046",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9046],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1047",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9047],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1048",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9048],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1049",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9049],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1050",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9050],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1051",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9051],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1052",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9052],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1053",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9053],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1054",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9054],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1055",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9055],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1056",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9056],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1057",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9057],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1058",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9058],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1059",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9059],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1060",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9060],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1061",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9061],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1062",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9062],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1063",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9063],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1064",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9064],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1065",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9065],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1066",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9066],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1067",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9067],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1068",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9068],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1069",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9069],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1070",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9070],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1071",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9071],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1072",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9072],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1073",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9073],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1074",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9074],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1075",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9075],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1076",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9076],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1077",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9077],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1078",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9078],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1079",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9079],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1080",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9080],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1081",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9081],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1082",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9082],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1083",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9083],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1084",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9084],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1085",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9085],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1086",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9086],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1087",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9087],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1088",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9088],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1089",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9089],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1090",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9090],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1091",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9091],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1092",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9092],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1093",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9093],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1094",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9094],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1095",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9095],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1096",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9096],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1097",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9097],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1098",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9098],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1099",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9099],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1100",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9100],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1101",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9101],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1102",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9102],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1103",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9103],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1104",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9104],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1105",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9105],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1106",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9106],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1107",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9107],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1108",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9108],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1109",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9109],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1110",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9110],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1111",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9111],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1112",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9112],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1113",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9113],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1114",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9114],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1115",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9115],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1116",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9116],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1117",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9117],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1118",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9118],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1119",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9119],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1120",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9120],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1121",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9121],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1122",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9122],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1123",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9123],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1124",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9124],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1125",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9125],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1126",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9126],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1127",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9127],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1128",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9128],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1129",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9129],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1130",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9130],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1131",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9131],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1132",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9132],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1133",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9133],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1134",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9134],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1135",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9135],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1136",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9136],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1137",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9137],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1138",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9138],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1139",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9139],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1140",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9140],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1141",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9141],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1142",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9142],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1143",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9143],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1144",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9144],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1145",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9145],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1146",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9146],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1147",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9147],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1148",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9148],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1149",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9149],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1150",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9150],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1151",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9151],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1152",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9152],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1153",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9153],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1154",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9154],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1155",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9155],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1156",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9156],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1157",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9157],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1158",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9158],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1159",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9159],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1160",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9160],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1161",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9161],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1162",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9162],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1163",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9163],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1164",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9164],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1165",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9165],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1166",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9166],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1167",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9167],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1168",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9168],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1169",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9169],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1170",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9170],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1171",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9171],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1172",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9172],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1173",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9173],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1174",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9174],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1175",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9175],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1176",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9176],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1177",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9177],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1178",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9178],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1179",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9179],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1180",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9180],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1181",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9181],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1182",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9182],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1183",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9183],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1184",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9184],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1185",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9185],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1186",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9186],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1187",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9187],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1188",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9188],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1189",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9189],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1190",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9190],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1191",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9191],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1192",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9192],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1193",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9193],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1194",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9194],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1195",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9195],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1196",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9196],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1197",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9197],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1198",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9198],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1199",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9199],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1200",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9200],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1201",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9201],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1202",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9202],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1203",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9203],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1204",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9204],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1205",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9205],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1206",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9206],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1207",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9207],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1208",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9208],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1209",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9209],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1210",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9210],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1211",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9211],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1212",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9212],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1213",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9213],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1214",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9214],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1215",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9215],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1216",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9216],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1217",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9217],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1218",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9218],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1219",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9219],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1220",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9220],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1221",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9221],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1222",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9222],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1223",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9223],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1224",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9224],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1225",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9225],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1226",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9226],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1227",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9227],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1228",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9228],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1229",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9229],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1230",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9230],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1231",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9231],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1232",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9232],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1233",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9233],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1234",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9234],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1235",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9235],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1236",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9236],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1237",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9237],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1238",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9238],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1239",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9239],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1240",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9240],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1241",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9241],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1242",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9242],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1243",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9243],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1244",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9244],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1245",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9245],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1246",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9246],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1247",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9247],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1248",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9248],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1249",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9249],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1250",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9250],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1251",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9251],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1252",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9252],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1253",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9253],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1254",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9254],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1255",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9255],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1256",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9256],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1257",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9257],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1258",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9258],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1259",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9259],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1260",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9260],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1261",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9261],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1262",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9262],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1263",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9263],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1264",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9264],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1265",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9265],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1266",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9266],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1267",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9267],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1268",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9268],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1269",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9269],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1270",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9270],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1271",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9271],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1272",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9272],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1273",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9273],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1274",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9274],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1275",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9275],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1276",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9276],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1277",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9277],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1278",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9278],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1279",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9279],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1280",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9280],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1281",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9281],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1282",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9282],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1283",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9283],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1284",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9284],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1285",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9285],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1286",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9286],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1287",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9287],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1288",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9288],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1289",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9289],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1290",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9290],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1291",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9291],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1292",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9292],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1293",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9293],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1294",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9294],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1295",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9295],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1296",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9296],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1297",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9297],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1298",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9298],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1299",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9299],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1300",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9300],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1301",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9301],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1302",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9302],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1303",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9303],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1304",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9304],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1305",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9305],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1306",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9306],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1307",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9307],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1308",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9308],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1309",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9309],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1310",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9310],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1311",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9311],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1312",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9312],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1313",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9313],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1314",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9314],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1315",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9315],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1316",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9316],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1317",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9317],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1318",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9318],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1319",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9319],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1320",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9320],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1321",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9321],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1322",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9322],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1323",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9323],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1324",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9324],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1325",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9325],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1326",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9326],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1327",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9327],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1328",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9328],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1329",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9329],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1330",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9330],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1331",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9331],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1332",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9332],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1333",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9333],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1334",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9334],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1335",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9335],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1336",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9336],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1337",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9337],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1338",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9338],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1339",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9339],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1340",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9340],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1341",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9341],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1342",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9342],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1343",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9343],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1344",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9344],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1345",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9345],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1346",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9346],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1347",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9347],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1348",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9348],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1349",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9349],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1350",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9350],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1351",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9351],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1352",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9352],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1353",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9353],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1354",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9354],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1355",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9355],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1356",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9356],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1357",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9357],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1358",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9358],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1359",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9359],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1360",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9360],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1361",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9361],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1362",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9362],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1363",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9363],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1364",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9364],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1365",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9365],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1366",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9366],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1367",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9367],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1368",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9368],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1369",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9369],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1370",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9370],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1371",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9371],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1372",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9372],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1373",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9373],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1374",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9374],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1375",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9375],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1376",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9376],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1377",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9377],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1378",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9378],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1379",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9379],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1380",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9380],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1381",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9381],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1382",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9382],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1383",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9383],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1384",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9384],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1385",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9385],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1386",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9386],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1387",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9387],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1388",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9388],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1389",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9389],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1390",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9390],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1391",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9391],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1392",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9392],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1393",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9393],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1394",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9394],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1395",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9395],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1396",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9396],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1397",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9397],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1398",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9398],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1399",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9399],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1400",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9400],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1401",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9401],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1402",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9402],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1403",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9403],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1404",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9404],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1405",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9405],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1406",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9406],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1407",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9407],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1408",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9408],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1409",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9409],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1410",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9410],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1411",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9411],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1412",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9412],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1413",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9413],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1414",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9414],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1415",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9415],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1416",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9416],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1417",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9417],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1418",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9418],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1419",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9419],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1420",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9420],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1421",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9421],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1422",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9422],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1423",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9423],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1424",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9424],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1425",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9425],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1426",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9426],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1427",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9427],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1428",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9428],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1429",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9429],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1430",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9430],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1431",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9431],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1432",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9432],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1433",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9433],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1434",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9434],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1435",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9435],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1436",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9436],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1437",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9437],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1438",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9438],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1439",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9439],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1440",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9440],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1441",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9441],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1442",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9442],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1443",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9443],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1444",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9444],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1445",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9445],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1446",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9446],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1447",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9447],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1448",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9448],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1449",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9449],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1450",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9450],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1451",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9451],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1452",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9452],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1453",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9453],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1454",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9454],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1455",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9455],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1456",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9456],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1457",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9457],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1458",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9458],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1459",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9459],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1460",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9460],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1461",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9461],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1462",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9462],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1463",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9463],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1464",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9464],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1465",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9465],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1466",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9466],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1467",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9467],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1468",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9468],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1469",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9469],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1470",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9470],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1471",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9471],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1472",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9472],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1473",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9473],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1474",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9474],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1475",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9475],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1476",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9476],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1477",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9477],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1478",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9478],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1479",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9479],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1480",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9480],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1481",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9481],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1482",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9482],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1483",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9483],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1484",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9484],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1485",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9485],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1486",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9486],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1487",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9487],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1488",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9488],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1489",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9489],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1490",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9490],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1491",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9491],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1492",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9492],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1493",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9493],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1494",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9494],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1495",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9495],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1496",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9496],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1497",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9497],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1498",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9498],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1499",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9499],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1500",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9500],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1501",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9501],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1502",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9502],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1503",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9503],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1504",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9504],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1505",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9505],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1506",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9506],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1507",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9507],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1508",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9508],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1509",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9509],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1510",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9510],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1511",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9511],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1512",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9512],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1513",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9513],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1514",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9514],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1515",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9515],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1516",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9516],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1517",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9517],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1518",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9518],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1519",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9519],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1520",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9520],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1521",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9521],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1522",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9522],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1523",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9523],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1524",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9524],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1525",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9525],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1526",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9526],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1527",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9527],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1528",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9528],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1529",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9529],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1530",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9530],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1531",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9531],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1532",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9532],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1533",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9533],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1534",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9534],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1535",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9535],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1536",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9536],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1537",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9537],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1538",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9538],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1539",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9539],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1540",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9540],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1541",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9541],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1542",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9542],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1543",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9543],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1544",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9544],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1545",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9545],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1546",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9546],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1547",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9547],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1548",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9548],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1549",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9549],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1550",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9550],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1551",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9551],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1552",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9552],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1553",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9553],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1554",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9554],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1555",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9555],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1556",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9556],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1557",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9557],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1558",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9558],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1559",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9559],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1560",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9560],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1561",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9561],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1562",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9562],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1563",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9563],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1564",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9564],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1565",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9565],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1566",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9566],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1567",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9567],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1568",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9568],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1569",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9569],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1570",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9570],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1571",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9571],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1572",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9572],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1573",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9573],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1574",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9574],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1575",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9575],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1576",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9576],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1577",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9577],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1578",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9578],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1579",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9579],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1580",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9580],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1581",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9581],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1582",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9582],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1583",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9583],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1584",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9584],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1585",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9585],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1586",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9586],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1587",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9587],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1588",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9588],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1589",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9589],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1590",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9590],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1591",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9591],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1592",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9592],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1593",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9593],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1594",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9594],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1595",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9595],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1596",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9596],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1597",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9597],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1598",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9598],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1599",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9599],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1600",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9600],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1601",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9601],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1602",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9602],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1603",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9603],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1604",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9604],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1605",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9605],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1606",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9606],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1607",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9607],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1608",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9608],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1609",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9609],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1610",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9610],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1611",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9611],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1612",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9612],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1613",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9613],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1614",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9614],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1615",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9615],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1616",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9616],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1617",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9617],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1618",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9618],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1619",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9619],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1620",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9620],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1621",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9621],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1622",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9622],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1623",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9623],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1624",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9624],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1625",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9625],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1626",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9626],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1627",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9627],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1628",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9628],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1629",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9629],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1630",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9630],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1631",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9631],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1632",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9632],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1633",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9633],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1634",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9634],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1635",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9635],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1636",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9636],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1637",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9637],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1638",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9638],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1639",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9639],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1640",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9640],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1641",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9641],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1642",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9642],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1643",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9643],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1644",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9644],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1645",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9645],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1646",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9646],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1647",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9647],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1648",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9648],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1649",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9649],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1650",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9650],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1651",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9651],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1652",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9652],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1653",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9653],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1654",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9654],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1655",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9655],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1656",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9656],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1657",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9657],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1658",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9658],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1659",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9659],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1660",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9660],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1661",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9661],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1662",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9662],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1663",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9663],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1664",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9664],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1665",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9665],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1666",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9666],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1667",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9667],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1668",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9668],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1669",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9669],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1670",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9670],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1671",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9671],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1672",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9672],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1673",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9673],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1674",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9674],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1675",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9675],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1676",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9676],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1677",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9677],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1678",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9678],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1679",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9679],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1680",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9680],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1681",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9681],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1682",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9682],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1683",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9683],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1684",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9684],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1685",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9685],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1686",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9686],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1687",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9687],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1688",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9688],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1689",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9689],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1690",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9690],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1691",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9691],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1692",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9692],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1693",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9693],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1694",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9694],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1695",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9695],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1696",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9696],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1697",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9697],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1698",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9698],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1699",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9699],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1700",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9700],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1701",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9701],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1702",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9702],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1703",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9703],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1704",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9704],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1705",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9705],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1706",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9706],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1707",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9707],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1708",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9708],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1709",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9709],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1710",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9710],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1711",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9711],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1712",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9712],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1713",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9713],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1714",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9714],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1715",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9715],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1716",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9716],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1717",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9717],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1718",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9718],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1719",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9719],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1720",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9720],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1721",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9721],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1722",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9722],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1723",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9723],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1724",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9724],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1725",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9725],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1726",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9726],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1727",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9727],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1728",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9728],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1729",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9729],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1730",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9730],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1731",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9731],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1732",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9732],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1733",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9733],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1734",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9734],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1735",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9735],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1736",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9736],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1737",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9737],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1738",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9738],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1739",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9739],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1740",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9740],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1741",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9741],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1742",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9742],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1743",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9743],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1744",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9744],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1745",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9745],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1746",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9746],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1747",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9747],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1748",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9748],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1749",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9749],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1750",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9750],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1751",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9751],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1752",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9752],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1753",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9753],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1754",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9754],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1755",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9755],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1756",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9756],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1757",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9757],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1758",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9758],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1759",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9759],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1760",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9760],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1761",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9761],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1762",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9762],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1763",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9763],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1764",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9764],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1765",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9765],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1766",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9766],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1767",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9767],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1768",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9768],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1769",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9769],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1770",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9770],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1771",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9771],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1772",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9772],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1773",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9773],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1774",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9774],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1775",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9775],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1776",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9776],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1777",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9777],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1778",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9778],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1779",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9779],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1780",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9780],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1781",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9781],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1782",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9782],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1783",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9783],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1784",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9784],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1785",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9785],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1786",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9786],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1787",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9787],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1788",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9788],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1789",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9789],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1790",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9790],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1791",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9791],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1792",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9792],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1793",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9793],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1794",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9794],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1795",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9795],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1796",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9796],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1797",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9797],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1798",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9798],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1799",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9799],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1800",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9800],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1801",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9801],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1802",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9802],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1803",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9803],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1804",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9804],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1805",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9805],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1806",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9806],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1807",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9807],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1808",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9808],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1809",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9809],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1810",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9810],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1811",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9811],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1812",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9812],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1813",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9813],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1814",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9814],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1815",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9815],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1816",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9816],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1817",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9817],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1818",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9818],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1819",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9819],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1820",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9820],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1821",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9821],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1822",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9822],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1823",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9823],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1824",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9824],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1825",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9825],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1826",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9826],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1827",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9827],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1828",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9828],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1829",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9829],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1830",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9830],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1831",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9831],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1832",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9832],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1833",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9833],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1834",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9834],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1835",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9835],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1836",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9836],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1837",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9837],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1838",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9838],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1839",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9839],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1840",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9840],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1841",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9841],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1842",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9842],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1843",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9843],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1844",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9844],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1845",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9845],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1846",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9846],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1847",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9847],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1848",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9848],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1849",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9849],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1850",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9850],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1851",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9851],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1852",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9852],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1853",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9853],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1854",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9854],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1855",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9855],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1856",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9856],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1857",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9857],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1858",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9858],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1859",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9859],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1860",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9860],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1861",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9861],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1862",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9862],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1863",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9863],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1864",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9864],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1865",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9865],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1866",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9866],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1867",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9867],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1868",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9868],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1869",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9869],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1870",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9870],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1871",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9871],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1872",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9872],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1873",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9873],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1874",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9874],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1875",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9875],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1876",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9876],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1877",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9877],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1878",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9878],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1879",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9879],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1880",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9880],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1881",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9881],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1882",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9882],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1883",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9883],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1884",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9884],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1885",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9885],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1886",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9886],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1887",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9887],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1888",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9888],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1889",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9889],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1890",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9890],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1891",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9891],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1892",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9892],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1893",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9893],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1894",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9894],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1895",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9895],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1896",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9896],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1897",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9897],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1898",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9898],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1899",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9899],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1900",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9900],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1901",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9901],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1902",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9902],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1903",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9903],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1904",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9904],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1905",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9905],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1906",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9906],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1907",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9907],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1908",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9908],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1909",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9909],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1910",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9910],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1911",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9911],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1912",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9912],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1913",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9913],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1914",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9914],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1915",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9915],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1916",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9916],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1917",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9917],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1918",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9918],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1919",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9919],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1920",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9920],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1921",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9921],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1922",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9922],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1923",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9923],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1924",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9924],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1925",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9925],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1926",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9926],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1927",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9927],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1928",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9928],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1929",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9929],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1930",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9930],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1931",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9931],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1932",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9932],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1933",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9933],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1934",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9934],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1935",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9935],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1936",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9936],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1937",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9937],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1938",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9938],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1939",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9939],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1940",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9940],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1941",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9941],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1942",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9942],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1943",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9943],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1944",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9944],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1945",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9945],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1946",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9946],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1947",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9947],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1948",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9948],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1949",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9949],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1950",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9950],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1951",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9951],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1952",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9952],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1953",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9953],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1954",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9954],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1955",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9955],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1956",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9956],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1957",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9957],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1958",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9958],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1959",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9959],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1960",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9960],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1961",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9961],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1962",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9962],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1963",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9963],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1964",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9964],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1965",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9965],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1966",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9966],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1967",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9967],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1968",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9968],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1969",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9969],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1970",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9970],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1971",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9971],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1972",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9972],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1973",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9973],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1974",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9974],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1975",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9975],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1976",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9976],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1977",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9977],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1978",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9978],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1979",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9979],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1980",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9980],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1981",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9981],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1982",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9982],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1983",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9983],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1984",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 9984],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1985",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 9985],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1986",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 9986],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1987",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 9987],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1988",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 9988],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1989",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 9989],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1990",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 9990],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1991",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 9991],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1992",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 9992],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-1993",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 9993],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-1994",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 9994],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-1995",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 9995],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-1996",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 9996],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-1997",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 9997],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-1998",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 9998],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-1999",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 9999],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2000",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10000],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2001",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10001],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2002",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10002],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2003",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10003],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2004",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10004],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2005",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10005],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2006",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10006],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2007",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10007],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2008",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10008],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2009",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10009],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2010",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10010],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2011",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10011],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2012",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10012],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2013",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10013],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2014",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10014],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2015",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10015],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2016",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10016],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2017",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10017],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2018",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10018],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2019",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10019],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2020",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10020],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2021",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10021],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2022",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10022],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2023",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10023],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2024",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10024],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2025",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10025],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2026",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10026],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2027",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10027],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2028",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10028],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2029",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10029],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2030",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10030],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2031",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10031],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2032",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10032],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2033",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10033],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2034",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10034],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2035",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10035],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2036",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10036],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2037",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10037],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2038",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10038],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2039",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10039],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2040",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10040],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2041",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10041],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2042",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10042],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2043",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10043],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2044",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10044],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2045",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10045],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2046",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10046],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2047",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10047],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2048",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10048],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2049",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10049],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2050",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10050],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2051",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10051],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2052",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10052],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2053",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10053],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2054",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10054],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2055",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10055],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2056",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10056],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2057",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10057],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2058",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10058],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2059",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10059],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2060",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10060],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2061",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10061],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2062",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10062],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2063",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10063],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2064",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10064],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2065",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10065],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2066",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10066],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2067",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10067],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2068",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10068],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2069",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10069],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2070",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10070],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2071",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10071],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2072",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10072],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2073",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10073],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2074",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10074],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2075",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10075],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2076",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10076],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2077",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10077],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2078",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10078],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2079",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10079],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2080",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10080],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2081",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10081],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2082",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10082],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2083",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10083],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2084",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10084],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2085",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10085],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2086",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10086],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2087",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10087],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2088",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10088],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2089",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10089],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2090",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10090],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2091",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10091],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2092",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10092],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2093",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10093],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2094",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10094],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2095",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10095],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2096",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10096],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2097",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10097],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2098",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10098],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2099",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10099],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2100",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10100],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2101",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10101],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2102",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10102],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2103",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10103],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2104",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10104],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2105",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10105],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2106",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10106],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2107",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10107],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2108",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10108],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2109",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10109],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2110",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10110],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2111",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10111],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2112",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10112],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2113",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10113],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2114",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10114],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2115",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10115],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2116",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10116],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2117",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10117],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2118",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10118],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2119",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10119],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2120",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10120],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2121",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10121],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2122",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10122],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2123",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10123],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2124",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10124],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2125",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10125],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2126",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10126],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2127",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10127],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2128",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10128],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2129",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10129],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2130",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10130],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2131",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10131],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2132",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10132],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2133",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10133],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2134",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10134],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2135",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10135],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2136",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10136],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2137",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10137],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2138",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10138],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2139",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10139],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2140",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10140],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2141",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10141],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2142",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10142],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2143",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10143],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2144",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10144],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2145",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10145],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2146",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10146],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2147",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10147],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2148",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10148],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2149",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10149],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2150",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10150],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2151",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10151],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2152",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10152],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2153",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10153],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2154",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10154],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2155",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10155],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2156",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10156],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2157",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10157],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2158",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10158],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2159",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10159],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2160",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10160],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2161",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10161],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2162",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10162],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2163",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10163],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2164",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10164],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2165",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10165],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2166",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10166],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2167",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10167],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2168",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10168],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2169",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10169],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2170",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10170],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2171",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10171],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2172",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10172],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2173",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10173],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2174",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10174],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2175",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10175],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2176",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10176],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2177",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10177],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2178",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10178],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2179",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10179],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2180",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10180],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2181",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10181],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2182",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10182],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2183",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10183],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2184",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10184],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2185",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10185],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2186",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10186],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2187",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10187],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2188",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10188],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2189",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10189],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2190",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10190],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2191",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10191],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2192",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10192],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2193",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10193],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2194",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10194],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2195",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10195],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2196",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10196],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2197",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10197],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2198",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10198],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2199",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10199],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2200",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10200],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2201",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10201],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2202",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10202],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2203",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10203],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2204",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10204],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2205",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10205],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2206",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10206],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2207",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10207],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2208",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10208],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2209",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10209],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2210",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10210],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2211",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10211],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2212",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10212],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2213",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10213],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2214",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10214],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2215",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10215],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2216",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10216],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2217",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10217],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2218",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10218],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2219",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10219],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2220",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10220],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2221",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10221],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2222",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10222],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2223",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10223],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2224",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10224],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2225",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10225],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2226",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10226],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2227",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10227],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2228",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10228],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2229",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10229],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2230",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10230],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2231",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10231],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2232",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10232],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2233",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10233],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2234",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10234],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2235",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10235],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2236",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10236],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2237",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10237],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2238",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10238],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2239",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10239],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2240",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10240],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2241",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10241],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2242",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10242],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2243",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10243],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2244",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10244],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2245",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10245],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2246",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10246],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2247",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10247],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2248",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10248],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2249",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10249],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2250",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10250],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2251",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10251],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2252",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10252],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2253",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10253],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2254",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10254],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2255",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10255],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2256",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10256],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2257",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10257],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2258",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10258],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2259",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10259],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2260",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10260],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2261",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10261],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2262",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10262],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2263",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10263],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2264",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10264],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2265",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10265],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2266",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10266],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2267",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10267],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2268",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10268],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2269",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10269],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2270",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10270],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2271",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10271],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2272",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10272],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2273",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10273],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2274",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10274],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2275",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10275],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2276",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10276],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2277",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10277],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2278",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10278],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2279",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10279],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2280",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10280],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2281",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10281],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2282",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10282],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2283",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10283],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2284",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10284],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2285",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10285],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2286",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10286],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2287",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10287],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2288",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10288],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2289",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10289],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2290",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10290],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2291",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10291],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2292",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10292],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2293",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10293],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2294",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10294],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2295",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10295],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2296",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10296],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2297",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10297],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2298",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10298],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2299",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10299],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2300",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10300],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2301",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10301],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2302",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10302],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2303",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10303],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2304",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10304],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2305",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10305],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2306",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10306],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2307",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10307],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2308",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10308],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2309",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10309],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2310",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10310],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2311",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10311],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2312",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10312],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2313",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10313],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2314",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10314],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2315",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10315],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2316",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10316],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2317",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10317],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2318",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10318],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2319",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10319],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2320",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10320],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2321",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10321],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2322",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10322],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2323",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10323],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2324",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10324],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2325",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10325],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2326",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10326],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2327",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10327],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2328",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10328],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2329",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10329],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2330",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10330],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2331",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10331],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2332",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10332],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2333",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10333],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2334",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10334],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2335",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10335],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2336",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10336],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2337",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10337],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2338",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10338],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2339",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10339],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2340",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10340],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2341",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10341],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2342",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10342],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2343",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10343],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2344",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10344],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2345",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10345],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2346",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10346],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2347",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10347],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2348",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10348],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2349",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10349],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2350",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10350],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2351",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10351],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2352",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10352],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2353",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10353],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2354",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10354],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2355",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10355],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2356",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10356],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2357",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10357],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2358",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10358],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2359",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10359],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2360",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10360],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2361",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10361],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2362",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10362],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2363",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10363],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2364",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10364],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2365",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10365],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2366",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10366],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2367",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10367],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2368",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10368],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2369",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10369],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2370",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10370],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2371",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10371],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2372",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10372],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2373",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10373],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2374",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10374],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2375",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10375],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2376",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10376],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2377",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10377],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2378",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10378],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2379",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10379],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2380",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10380],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2381",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10381],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2382",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10382],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2383",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10383],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2384",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10384],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2385",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10385],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2386",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10386],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2387",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10387],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2388",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10388],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2389",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10389],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2390",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10390],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2391",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10391],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2392",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10392],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2393",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10393],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2394",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10394],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2395",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10395],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2396",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10396],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2397",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10397],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2398",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10398],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2399",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10399],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2400",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10400],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2401",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10401],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2402",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10402],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2403",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10403],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2404",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10404],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2405",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10405],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2406",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10406],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2407",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10407],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2408",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10408],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2409",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10409],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2410",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10410],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2411",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10411],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2412",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10412],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2413",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10413],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2414",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10414],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2415",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10415],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2416",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10416],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2417",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10417],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2418",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10418],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2419",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10419],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2420",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10420],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2421",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10421],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2422",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10422],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2423",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10423],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2424",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10424],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2425",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10425],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2426",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10426],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2427",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10427],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2428",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10428],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2429",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10429],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2430",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10430],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2431",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10431],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2432",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10432],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2433",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10433],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2434",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10434],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2435",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10435],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2436",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10436],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2437",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10437],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2438",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10438],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2439",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10439],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2440",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10440],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2441",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10441],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2442",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10442],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2443",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10443],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2444",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10444],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2445",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10445],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2446",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10446],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2447",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10447],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2448",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10448],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2449",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10449],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2450",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10450],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2451",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10451],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2452",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10452],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2453",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10453],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2454",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10454],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2455",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10455],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2456",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10456],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2457",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10457],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2458",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10458],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2459",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10459],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2460",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10460],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2461",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10461],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2462",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10462],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2463",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10463],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2464",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10464],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2465",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10465],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2466",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10466],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2467",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10467],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2468",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10468],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2469",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10469],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2470",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10470],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2471",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10471],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2472",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10472],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2473",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10473],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2474",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10474],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2475",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10475],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2476",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10476],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2477",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10477],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2478",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10478],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2479",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10479],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2480",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10480],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2481",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10481],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2482",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10482],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2483",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10483],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2484",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10484],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2485",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10485],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2486",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10486],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2487",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10487],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2488",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10488],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2489",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10489],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2490",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10490],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2491",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10491],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2492",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10492],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2493",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10493],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2494",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10494],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2495",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10495],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2496",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10496],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2497",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10497],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2498",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10498],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2499",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10499],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2500",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10500],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2501",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10501],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2502",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10502],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2503",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10503],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2504",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10504],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2505",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10505],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2506",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10506],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2507",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10507],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2508",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10508],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2509",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10509],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2510",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10510],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2511",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10511],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2512",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10512],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2513",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10513],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2514",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10514],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2515",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10515],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2516",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10516],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2517",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10517],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2518",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10518],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2519",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10519],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2520",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10520],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2521",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10521],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2522",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10522],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2523",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10523],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2524",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10524],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2525",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10525],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2526",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10526],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2527",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10527],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2528",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10528],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2529",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10529],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2530",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10530],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2531",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10531],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2532",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10532],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2533",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10533],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2534",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10534],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2535",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10535],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2536",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10536],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2537",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10537],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2538",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10538],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2539",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10539],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2540",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10540],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2541",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10541],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2542",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10542],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2543",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10543],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2544",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10544],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2545",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10545],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2546",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10546],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2547",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10547],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2548",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10548],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2549",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10549],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2550",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10550],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2551",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10551],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2552",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10552],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2553",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10553],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2554",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10554],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2555",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10555],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2556",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10556],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2557",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10557],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2558",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10558],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2559",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10559],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2560",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10560],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2561",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10561],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2562",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10562],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2563",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10563],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2564",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10564],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2565",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10565],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2566",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10566],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2567",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10567],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2568",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10568],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2569",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10569],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2570",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10570],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2571",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10571],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2572",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10572],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2573",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10573],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2574",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10574],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2575",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10575],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2576",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10576],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2577",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10577],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2578",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10578],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2579",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10579],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2580",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10580],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2581",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10581],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2582",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10582],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2583",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10583],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2584",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10584],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2585",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10585],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2586",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10586],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2587",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10587],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2588",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10588],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2589",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10589],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2590",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10590],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2591",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10591],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2592",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10592],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2593",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10593],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2594",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10594],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2595",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10595],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2596",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10596],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2597",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10597],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2598",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10598],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2599",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10599],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2600",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10600],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2601",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10601],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2602",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10602],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2603",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10603],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2604",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10604],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2605",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10605],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2606",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10606],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2607",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10607],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2608",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10608],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2609",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10609],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2610",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10610],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2611",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10611],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2612",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10612],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2613",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10613],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2614",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10614],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2615",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10615],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2616",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10616],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2617",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10617],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2618",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10618],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2619",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10619],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2620",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10620],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2621",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10621],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2622",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10622],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2623",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10623],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2624",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10624],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2625",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10625],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2626",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10626],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2627",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10627],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2628",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10628],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2629",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10629],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2630",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10630],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2631",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10631],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2632",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10632],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2633",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10633],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2634",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10634],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2635",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10635],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2636",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10636],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2637",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10637],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2638",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10638],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2639",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10639],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2640",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10640],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2641",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10641],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2642",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10642],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2643",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10643],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2644",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10644],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2645",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10645],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2646",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10646],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2647",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10647],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2648",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10648],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2649",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10649],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2650",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10650],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2651",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10651],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2652",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10652],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2653",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10653],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2654",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10654],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2655",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10655],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2656",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10656],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2657",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10657],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2658",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10658],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2659",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10659],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2660",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10660],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2661",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10661],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2662",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10662],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2663",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10663],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2664",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10664],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2665",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10665],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2666",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10666],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2667",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10667],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2668",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10668],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2669",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10669],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2670",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10670],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2671",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10671],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2672",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10672],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2673",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10673],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2674",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10674],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2675",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10675],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2676",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10676],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2677",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10677],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2678",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10678],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2679",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10679],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2680",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10680],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2681",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10681],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2682",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10682],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2683",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10683],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2684",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10684],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2685",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10685],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2686",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10686],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2687",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10687],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2688",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10688],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2689",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10689],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2690",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10690],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2691",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10691],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2692",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10692],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2693",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10693],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2694",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10694],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2695",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10695],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2696",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10696],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2697",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10697],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2698",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10698],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2699",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10699],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2700",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10700],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2701",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10701],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2702",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10702],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2703",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10703],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2704",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10704],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2705",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10705],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2706",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10706],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2707",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10707],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2708",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10708],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2709",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10709],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2710",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10710],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2711",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10711],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2712",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10712],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2713",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10713],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2714",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10714],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2715",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10715],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2716",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10716],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2717",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10717],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2718",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10718],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2719",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10719],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2720",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10720],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2721",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10721],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2722",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10722],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2723",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10723],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2724",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10724],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2725",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10725],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2726",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10726],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2727",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10727],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2728",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10728],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2729",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10729],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2730",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10730],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2731",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10731],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2732",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10732],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2733",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10733],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2734",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10734],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2735",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10735],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2736",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10736],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2737",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10737],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2738",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10738],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2739",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10739],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2740",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10740],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2741",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10741],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2742",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10742],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2743",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10743],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2744",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10744],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2745",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10745],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2746",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10746],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2747",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10747],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2748",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10748],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2749",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10749],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2750",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10750],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2751",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10751],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2752",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10752],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2753",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10753],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2754",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10754],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2755",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10755],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2756",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10756],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2757",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10757],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2758",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10758],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2759",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10759],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2760",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10760],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2761",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10761],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2762",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10762],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2763",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10763],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2764",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10764],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2765",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10765],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2766",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10766],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2767",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10767],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2768",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10768],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2769",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10769],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2770",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10770],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2771",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10771],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2772",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10772],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2773",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10773],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2774",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10774],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2775",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10775],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2776",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10776],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2777",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10777],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2778",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10778],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2779",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10779],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2780",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10780],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2781",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10781],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2782",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10782],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2783",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10783],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2784",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10784],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2785",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10785],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2786",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10786],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2787",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10787],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2788",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10788],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2789",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10789],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2790",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10790],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2791",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10791],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2792",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10792],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2793",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10793],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2794",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10794],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2795",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10795],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2796",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10796],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2797",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10797],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2798",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10798],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2799",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10799],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2800",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10800],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2801",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10801],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2802",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10802],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2803",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10803],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2804",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10804],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2805",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10805],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2806",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10806],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2807",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10807],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2808",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10808],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2809",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10809],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2810",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10810],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2811",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10811],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2812",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10812],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2813",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10813],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2814",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10814],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2815",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10815],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2816",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10816],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2817",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10817],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2818",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10818],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2819",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10819],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2820",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10820],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2821",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10821],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2822",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10822],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2823",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10823],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2824",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10824],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2825",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10825],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2826",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10826],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2827",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10827],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2828",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10828],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2829",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10829],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2830",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10830],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2831",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10831],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2832",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10832],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2833",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10833],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2834",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10834],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2835",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10835],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2836",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10836],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2837",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10837],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2838",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10838],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2839",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10839],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2840",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10840],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2841",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10841],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2842",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10842],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2843",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10843],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2844",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10844],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2845",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10845],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2846",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10846],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2847",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10847],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2848",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10848],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2849",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10849],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2850",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10850],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2851",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10851],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2852",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10852],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2853",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10853],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2854",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10854],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2855",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10855],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2856",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10856],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2857",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10857],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2858",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10858],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2859",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10859],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2860",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10860],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2861",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10861],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2862",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10862],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2863",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10863],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2864",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10864],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2865",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10865],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2866",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10866],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2867",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10867],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2868",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10868],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2869",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10869],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2870",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10870],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2871",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10871],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2872",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10872],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2873",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10873],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2874",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10874],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2875",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10875],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2876",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10876],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2877",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10877],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2878",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10878],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2879",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10879],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2880",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10880],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2881",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10881],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2882",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10882],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2883",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10883],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2884",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10884],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2885",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10885],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2886",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10886],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2887",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10887],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2888",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10888],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2889",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10889],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2890",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10890],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2891",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10891],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2892",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10892],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2893",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10893],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2894",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10894],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2895",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10895],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2896",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10896],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2897",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10897],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2898",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10898],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2899",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10899],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2900",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10900],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2901",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10901],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2902",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10902],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2903",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10903],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2904",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10904],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2905",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10905],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2906",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10906],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2907",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10907],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2908",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10908],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2909",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10909],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2910",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10910],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2911",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10911],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2912",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10912],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2913",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10913],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2914",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10914],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2915",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10915],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2916",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10916],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2917",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10917],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2918",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10918],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2919",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10919],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2920",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10920],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2921",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10921],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2922",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10922],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2923",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10923],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2924",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10924],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2925",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10925],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2926",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10926],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2927",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10927],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2928",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10928],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2929",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10929],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2930",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10930],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2931",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10931],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2932",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10932],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2933",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10933],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2934",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10934],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2935",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10935],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2936",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10936],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2937",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10937],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2938",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10938],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2939",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10939],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2940",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10940],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2941",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10941],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2942",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10942],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2943",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10943],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2944",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10944],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2945",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10945],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2946",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10946],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2947",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10947],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2948",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10948],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2949",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10949],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2950",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10950],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2951",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10951],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2952",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10952],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2953",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10953],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2954",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10954],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2955",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10955],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2956",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10956],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2957",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10957],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2958",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10958],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2959",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10959],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2960",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10960],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2961",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10961],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2962",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10962],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2963",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10963],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2964",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10964],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2965",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10965],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2966",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10966],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2967",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10967],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2968",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10968],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2969",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10969],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2970",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10970],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2971",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10971],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2972",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10972],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2973",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10973],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2974",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10974],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2975",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10975],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2976",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10976],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2977",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10977],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2978",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10978],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2979",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10979],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2980",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10980],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2981",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10981],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2982",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10982],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2983",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10983],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2984",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 9,
    ports = [80, 443, 10984],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2985",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 10,
    ports = [80, 443, 10985],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2986",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 11,
    ports = [80, 443, 10986],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2987",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 12,
    ports = [80, 443, 10987],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2988",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 13,
    ports = [80, 443, 10988],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2989",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 14,
    ports = [80, 443, 10989],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2990",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 15,
    ports = [80, 443, 10990],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2991",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 16,
    ports = [80, 443, 10991],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2992",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 1,
    ports = [80, 443, 10992],
    image = "debian-3",  # the base image
))

resources.append(resource(
    name  = "server-2993",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 2,
    ports = [80, 443, 10993],
    image = "debian-4",  # the base image
))

resources.append(resource(
    name  = "server-2994",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 3,
    ports = [80, 443, 10994],
    image = "debian-5",  # the base image
))

resources.append(resource(
    name  = "server-2995",
    kind  = "machine",
    tags  = {"zone": "us-east-0", "tier": "web"},
    cpus  = 4,
    ports = [80, 443, 10995],
    image = "debian-6",  # the base image
))

resources.append(resource(
    name  = "server-2996",
    kind  = "machine",
    tags  = {"zone": "us-east-1", "tier": "web"},
    cpus  = 5,
    ports = [80, 443, 10996],
    image = "debian-0",  # the base image
))

resources.append(resource(
    name  = "server-2997",
    kind  = "machine",
    tags  = {"zone": "us-east-2", "tier": "web"},
    cpus  = 6,
    ports = [80, 443, 10997],
    image = "debian-1",  # the base image
))

resources.append(resource(
    name  = "server-2998",
    kind  = "machine",
    tags  = {"zone": "us-east-3", "tier": "web"},
    cpus  = 7,
    ports = [80, 443, 10998],
    image = "debian-2",  # the base image
))

resources.append(resource(
    name  = "server-2999",
    kind  = "machine",
    tags  = {"zone": "us-east-4", "tier": "web"},
    cpus  = 8,
    ports = [80, 443, 10999],
    image = "debian-3",  # the base image
))
