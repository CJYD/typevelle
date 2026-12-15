#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
python3 -m unittest discover
out="$(mktemp -d)"
trap 'rm -f "$out/tests"; rmdir "$out"' EXIT
swiftc -swift-version 5 -parse-as-library desktop/{Studio,Editorial,Canvas,Storage,Words,Controls,Library,Keyframes,History,Study,Captions,Plan,TypeDetails,Transitions,Timing,Inspector,Script}.swift tests/StudioTests.swift -o "$out/tests"
"$out/tests" "$@"
