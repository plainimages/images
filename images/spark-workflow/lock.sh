#!/usr/bin/env bash
# Regenerate uv.lock for the pinned upstream commit with overrides.txt applied.
# Starts from upstream's own uv.lock so only the overridden packages (and whatever
# they drag along) move; everything else stays exactly as upstream locked it.
#
# Usage: ./lock.sh [extra uv lock args, e.g. --upgrade-package pillow]
set -euo pipefail
cd "$(dirname "$0")"

vars=$(docker buildx bake -f vars.hcl -f backend/docker-bake.hcl 2>/dev/null | jq -r '.target | to_entries[0].value.args')
repo=$(jq -r .UPSTREAM_REPO <<<"$vars")
tag=$(jq -r .UPSTREAM_TAG <<<"$vars")
commit=$(jq -r .UPSTREAM_COMMIT <<<"$vars")

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

git -c advice.detachedHead=false clone --quiet --depth 1 --branch "$tag" "$repo" "$work/src"
test "$(git -C "$work/src" rev-parse HEAD)" = "$commit"

uv run --quiet --no-project --with tomlkit patch.py "$work/src/pyproject.toml" overrides.txt
(cd "$work/src" && uv lock "$@")
cp "$work/src/uv.lock" uv.lock
echo "uv.lock updated for $tag ($commit)"
