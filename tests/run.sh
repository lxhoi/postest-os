#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT
# Compile the app's private models and views in the same file, replacing only its entry point.
sed '/^@main$/d' SocialPostingReminder.swift > "$scratch/TestApp.swift"
cat tests/PostingTests.swift >> "$scratch/TestApp.swift"
swiftc -module-cache-path "${TMPDIR:-/tmp}/postest-test-modules" -parse-as-library "$scratch/TestApp.swift" -o "$scratch/PostingTests"
"$scratch/PostingTests"
