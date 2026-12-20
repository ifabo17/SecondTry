#!/usr/bin/env bash
# Bundles pure Shared modules (rewriting script.Parent requires) and runs the offline economy tests.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
luau="${LUAU:-luau}"
out="$(mktemp -d)/bundle.luau"
{
  echo "__mods = {}"
  for m in UpgradeDefinitions MachineDefinitions EconomyRules SaveMigration; do
    echo "do local cache; __mods.$m = function() if cache == nil then cache = (function()"
    sed -E 's/require\(script\.Parent\.([A-Za-z]+)\)/__mods.\1()/g; /^--!strict/d' "$root/src/ReplicatedStorage/Shared/$m.lua"
    echo "end)() end return cache end end"
  done
  cat "$root/tests/economy_spec.luau"
} > "$out"
"$luau" "$out"
