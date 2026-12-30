#!/usr/bin/env bash
# The code and the versions of the README are those of the example and of package.blood.
set -euo pipefail
cd "$(dirname "$0")/.."
problems=0
complain() {
    echo "readme.sh: $*" >&2
    problems=1
}
shown=$(sed -n '/^```rust$/,/^```$/p' README.md | sed '1d;$d')
kept=$(sed -n '/^\/\/\/ The names of the devices/,/^}$/p' examples/trunk_names/main.blood)
[ -n "$shown" ] && [ "$shown" = "$kept" ] || complain "the code of the README is not that of examples/trunk_names/main.blood"
version=$(sed -n 's/^ *version: "\(.*\)"$/\1/p' package.blood)
grep -qF "bacnet-mstp.blood.git\", tag: \"v$version\"" README.md || complain "the README does not name v$version"
grep -q "^## $version" CHANGELOG.md || complain "the changelog has no section $version"
grep -qF "version: \"$version\"" examples/trunk_names/package.blood || complain "the example is not version $version"
for name in bacnet.blood serial.blood; do
    tags=$(grep -hoE "$name\.git\", tag: \"v[0-9.]+\"" package.blood examples/trunk_names/package.blood README.md | sort -u | wc -l)
    [ "$tags" -eq 1 ] || complain "$name has more than one tag in package.blood, the example and the README"
done
[ "$problems" -eq 0 ] && echo "ok: readme"
