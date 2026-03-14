#/bin/bash

zig build-exe src/main.zig -O ReleaseFast -lc -mstrip

hyperfine --warmup 3 --runs 6  'LC_ALL=C wc /home/knotty/Work/zig/wc-clone/sample.txt' './zig-out/bin/wc_clone /home/knotty/Work/zig/wc-clone/sample.txt' --export-markdown results.md
