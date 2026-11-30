const std = @import("std");
const ip2proxy = @import("ip2proxy");

const px12_path = "test/testdata/ip2proxy-px12-sample.ipv6.bin";

test "PX12 IPv4 records" {
    var threaded: std.Io.Threaded = .init(std.testing.allocator, .{});
    defer threaded.deinit();
    var db = try ip2proxy.Database.open(threaded.io(), px12_path);
    defer db.deinit();

    const res = try db.lookup("1.1.233.182");
    try std.testing.expectEqual(ip2proxy.ProxyStatus.proxy, res.is_proxy);
    try std.testing.expectEqualStrings("RES", res.proxy_type.?);
    try std.testing.expectEqualStrings("TH", res.country_code.?);
    try std.testing.expectEqualStrings("Wang Saphung", res.city.?);
    try std.testing.expectEqualStrings("23969", res.asn.?);
    try std.testing.expectEqualStrings("42", res.fraud_score.?);

    const vpn = try db.lookup("2.58.13.235");
    try std.testing.expectEqual(ip2proxy.ProxyStatus.proxy, vpn.is_proxy);
    try std.testing.expectEqualStrings("VPN", vpn.proxy_type.?);
    try std.testing.expectEqualStrings("IT", vpn.country_code.?);
    try std.testing.expectEqualStrings("Milan", vpn.city.?);
    try std.testing.expectEqualStrings("ExpressVPN", vpn.provider.?);
    try std.testing.expectEqualStrings("99", vpn.fraud_score.?);

    const tor = try db.lookup("23.154.177.8");
    try std.testing.expectEqual(ip2proxy.ProxyStatus.proxy, tor.is_proxy);
    try std.testing.expectEqualStrings("TOR", tor.proxy_type.?);
    try std.testing.expectEqualStrings("US", tor.country_code.?);
    try std.testing.expectEqualStrings("Tor", tor.provider.?);
    try std.testing.expectEqualStrings("SPAM", tor.threat.?);
}

test "PX12 IPv6 record" {
    var threaded: std.Io.Threaded = .init(std.testing.allocator, .{});
    defer threaded.deinit();
    var db = try ip2proxy.Database.open(threaded.io(), px12_path);
    defer db.deinit();

    const record = try db.lookup("2001:470:555::1");
    try std.testing.expectEqual(ip2proxy.ProxyStatus.data_center, record.is_proxy);
    try std.testing.expectEqualStrings("DCH", record.proxy_type.?);
    try std.testing.expectEqualStrings("US", record.country_code.?);
    try std.testing.expectEqualStrings("Plains", record.city.?);
    try std.testing.expectEqualStrings("3", record.fraud_score.?);
}

test "metadata and runtime field access" {
    var threaded: std.Io.Threaded = .init(std.testing.allocator, .{});
    defer threaded.deinit();
    var db = try ip2proxy.Database.open(threaded.io(), px12_path);
    defer db.deinit();

    const meta = db.metadata();
    try std.testing.expectEqual(@as(u8, 12), meta.package);
    try std.testing.expectEqual(@as(u16, 2026), meta.year);
    try std.testing.expectEqual(@as(u8, 10), meta.month);
    try std.testing.expectEqual(@as(u8, 28), meta.day);
    try std.testing.expect(db.supportsIpv4());
    try std.testing.expect(db.supportsIpv6());

    const record = try db.lookup("2.58.13.235");
    try std.testing.expectEqualStrings("VPN", record.get(.proxy_type).?);
    try std.testing.expectEqualStrings("Milan", record.get(.city).?);
}

test "invalid input" {
    var threaded: std.Io.Threaded = .init(std.testing.allocator, .{});
    defer threaded.deinit();
    var db = try ip2proxy.Database.open(threaded.io(), px12_path);
    defer db.deinit();

    try std.testing.expectError(ip2proxy.Error.InvalidAddress, db.lookup("not an ip"));
}
