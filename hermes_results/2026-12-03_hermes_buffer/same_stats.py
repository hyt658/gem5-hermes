#!/usr/bin/env python3
"""Compare every statistic of two runs, except host times and new statistics.

usage: same_stats.py OLD_DIR NEW_DIR
The new binary adds statistics that the old one lacks, so only statistics
present in both runs are compared. Host statistics differ from run to run.
"""

import os
import sys


def read(path):
    values = {}
    with open(os.path.join(path, "stats.txt")) as f:
        for line in f:
            parts = line.split()
            if len(parts) >= 2 and not parts[0].startswith("-"):
                values[parts[0]] = parts[1]
    return values


def main():
    old_dir, new_dir = sys.argv[1], sys.argv[2]
    old, new = read(old_dir), read(new_dir)
    name = os.path.basename(os.path.normpath(new_dir))
    common = [k for k in old if k in new and not k.startswith("host")]
    diffs = [k for k in common if old[k] != new[k]]
    if not common:
        print(f"{name}: FAIL, no statistics to compare")
        return 1
    if diffs:
        print(f"{name}: FAIL, {len(diffs)} of {len(common)} differ")
        for k in diffs[:20]:
            print(f"    {k} {old[k]} -> {new[k]}")
        return 1
    print(f"{name}: PASS, all {len(common)} common statistics identical")
    return 0


if __name__ == "__main__":
    sys.exit(main())
