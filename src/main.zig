const std = @import("std");
const fs = std.fs;
const log = std.log;
const io = std.io;

const wc_clone = @import("wc_clone");

pub fn main() !void {
    const allocator = std.heap.page_allocator;
    const arena_allocator = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena_allocator.deinit();
    var args_iterator = try std.process.ArgIterator.initWithAllocator(allocator);
    defer args_iterator.deinit();

    _ = args_iterator.next();
    var list: std.ArrayList([]const u8) = .empty;
    defer list.deinit(allocator);

    while (args_iterator.next()) |arg| {
        try list.append(allocator, arg);
    }

    if (list.items.len < 1) {
        log.err("usage: wc {s}", .{"path to file"});
        return;
    }

    const path = list.items[0];

    const file = try fs.cwd().openFile(path, .{});

    var count_info = try countInfo(file);
    count_info.addPath(path);
    count_info.print();
}

fn countInfo(file: std.fs.File) !CountInfo {
    var count_lines: usize = 0;
    var count_words: usize = 0;
    var buff: [1024]u8 = undefined;

    var reader = file.reader(&buff);
    const stdout: *std.Io.Reader = &reader.interface;

    // Змінюємо логіку на відстеження того, чи ми всередині слова
    var in_word = false;
    const stats = try file.stat();
    const bytes_count = stats.size;

    while (true) {
        const byte = stdout.takeByte() catch |err| switch (err) {
            error.EndOfStream => break,
            else => return err,
        };

        // Окремо рахуємо рядки
        if (byte == '\n') {
            count_lines += 1;
        }

        switch (byte) {
            ' ', '\n', '\t', '\r' => {
                in_word = false;
            },
            else => {
                if (!in_word) {
                    in_word = true;
                    count_words += 1;
                }
            },
        }
    }

    return CountInfo.init(count_lines, count_words, bytes_count);
}

pub fn isAlphanumeric(c: u21) bool {
    return switch (c) {
        '0'...'9', 'A'...'Z', 'a'...'z' => true,
        else => false,
    };
}

const CountInfo = struct {
    count_lines: usize,
    path: []const u8,
    count_words: usize,
    bytes_count: usize,

    pub fn init(count_lines: usize, count_words: usize, bytes_count: usize) CountInfo {
        return CountInfo{ .count_lines = count_lines, .count_words = count_words, .path = undefined, .bytes_count = bytes_count };
    }

    pub fn addPath(self: *CountInfo, path: []const u8) void {
        self.path = path;
    }

    pub fn print(self: CountInfo) void {
        std.debug.print("-------------------------------------------------------\n", .{});
        std.debug.print("count lines: {d}\n", .{self.count_lines});
        std.debug.print("count words: {d}\n", .{self.count_words});
        std.debug.print("count bytes {d}\n", .{self.bytes_count});
        std.debug.print("path to file: {s}\n", .{self.path});
        std.debug.print("-------------------------------------------------------", .{});
    }
};
