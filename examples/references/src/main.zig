//! Reads the resources that `network.star` declares, and then prints the steps that create them. A subnet needs the ID
//! of its network, which exists only after the network does. A database needs a password, which the file must not see.
//! The file passes both on as handles.
const std = @import("std");
const alondra = @import("alondra");

const Io = std.Io;
const Allocator = std.mem.Allocator;

const source_bytes_max = 1 << 20;
const resources_max = 64;
const file_name = "network.star";

/// The name of a secret. A real host reads the text of the secret by this name when it creates the database.
const Secret = struct { name: []const u8 };

const Network = struct { name: []const u8, range: []const u8 };
const Subnet = struct { name: []const u8, network: alondra.Handle(Network), range: []const u8 };
const Database = struct { name: []const u8, network: alondra.Handle(Network), password: alondra.Handle(Secret) };

const Resource = union(enum) { network: Network, subnet: Subnet, database: Database };

/// What the file declares. A handle holds an index into one of the lists.
const Plan = struct {
    resources: [resources_max]Resource = undefined,
    resources_len: u32 = 0,
    secrets: [resources_max]Secret = undefined,
    secrets_len: u32 = 0,

    fn add(plan: *Plan, evaluator: *alondra.Evaluator, resource: Resource) alondra.Error!u32 {
        if (plan.resources_len == resources_max) return evaluator.fail("more than {d} resources", .{resources_max});
        defer plan.resources_len += 1;
        plan.resources[plan.resources_len] = resource;
        return plan.resources_len;
    }

    fn add_network(plan: *Plan, evaluator: *alondra.Evaluator, network: Network) alondra.Error!alondra.Handle(Network) {
        return .{ .index = try plan.add(evaluator, .{ .network = network }) };
    }

    fn add_subnet(plan: *Plan, evaluator: *alondra.Evaluator, subnet: Subnet) alondra.Error!void {
        _ = try plan.add(evaluator, .{ .subnet = subnet });
    }

    fn add_database(plan: *Plan, evaluator: *alondra.Evaluator, database: Database) alondra.Error!void {
        _ = try plan.add(evaluator, .{ .database = database });
    }

    fn add_secret(plan: *Plan, evaluator: *alondra.Evaluator, secret: Secret) alondra.Error!alondra.Handle(Secret) {
        if (plan.secrets_len == resources_max) return evaluator.fail("more than {d} secrets", .{resources_max});
        defer plan.secrets_len += 1;
        plan.secrets[plan.secrets_len] = secret;
        return .{ .index = plan.secrets_len };
    }

    fn define(plan: *Plan, evaluator: *alondra.Evaluator) alondra.Error!void {
        try evaluator.define_type(alondra.Handle(Network));
        try evaluator.define_type(alondra.Handle(Secret));
        try evaluator.define_function("network", plan, add_network);
        try evaluator.define_function("subnet", plan, add_subnet);
        try evaluator.define_function("database", plan, add_database);
        try evaluator.define_function("secret", plan, add_secret);
    }

    /// Prints a step for each resource. A file can pass on only a handle that it has, so a network always comes before
    /// what needs it.
    fn create(plan: *const Plan, output: *Io.Writer) !void {
        // The ID of each network, as a provider would pick it.
        var ids: [resources_max]u32 = undefined;
        var next_id: u32 = 100;
        for (plan.resources[0..plan.resources_len], 0..) |resource, index| switch (resource) {
            .network => |network| {
                ids[index] = next_id;
                next_id += 1;
                try output.print("create network {s} with {s}: its ID is net-{d}\n", .{ network.name, network.range, ids[index] });
            },
            .subnet => |subnet| try output.print("create subnet {s} with {s} in net-{d}\n", .{ subnet.name, subnet.range, ids[subnet.network.index] }),
            .database => |database| try output.print("create database {s} in net-{d} with the secret {s}\n", .{
                database.name, ids[database.network.index], plan.secrets[database.password.index].name,
            }),
        };
    }
};

const Result = enum { passed, failed };

/// Runs the source as `network.star` and writes the steps. When the run fails, it writes the failure.
fn run(gpa: Allocator, source: []const u8, output: *Io.Writer) !Result {
    var evaluator: alondra.Evaluator = undefined;
    try evaluator.init(gpa, .{ .heap_bytes = 4 << 20, .dialect = .{ .types = .required } });
    defer evaluator.deinit(gpa);
    var plan: Plan = .{};
    try plan.define(&evaluator);
    _ = evaluator.evaluate(file_name, source) catch {
        try output.print("{f}", .{evaluator.failure});
        return .failed;
    };
    try plan.create(output);
    return .passed;
}

fn read_file(io: Io, arena: Allocator) ![]const u8 {
    return Io.Dir.cwd().readFileAlloc(io, file_name, arena, .limited(source_bytes_max));
}

pub fn main(init: std.process.Init) !void {
    var buffer: [4096]u8 = undefined;
    var stdout = Io.File.stdout().writer(init.io, &buffer);
    const result = try run(init.gpa, try read_file(init.io, init.arena.allocator()), &stdout.interface);
    try stdout.interface.flush();
    if (result == .failed) std.process.exit(1);
}

/// Runs `source`, or the file of the example when it is null.
fn expect_output(source: ?[]const u8, expected: []const u8) !void {
    var arena: std.heap.ArenaAllocator = .init(std.testing.allocator);
    defer arena.deinit();
    var output: Io.Writer.Allocating = .init(arena.allocator());
    _ = try run(std.testing.allocator, source orelse try read_file(std.testing.io, arena.allocator()), &output.writer);
    try std.testing.expectEqualStrings(expected, output.written());
}

test "each resource gets the ID of its network" {
    try expect_output(null,
        \\create network main with 10.1.0.0/16: its ID is net-100
        \\create subnet main-1 with 10.1.0.0/24 in net-100
        \\create subnet main-2 with 10.1.1.0/24 in net-100
        \\create database orders in net-100 with the secret orders-password
        \\
    );
}

test "the checker refuses a wrong use of a handle" {
    try expect_output(
        \\main = network(name = "main", range = "10.1.0.0/16")
        \\password = secret(name = "orders-password")
        \\print("the password is " + password)
        \\print(main.id)
        \\subnet(name = "a", network = password, range = "10.1.0.0/24")
    ,
        \\network.star:3:26: unknown binary op: str + Secret
        \\network.star:4:11: Network has no .id field or method
        \\network.star:5:30: subnet: for parameter network: got Secret, want Network
        \\
    );
}
