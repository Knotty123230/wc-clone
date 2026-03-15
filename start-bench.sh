#/bin/bash

zig build-exe src/main.zig -O ReleaseFast -lc 

hyperfine --warmup 3 --runs 6  'LC_ALL=C wc sample.txt' './main sample.txt' --export-markdown results.md
