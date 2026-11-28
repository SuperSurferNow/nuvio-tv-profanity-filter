#!/usr/bin/env bash
# Kept for older instructions: same as `tv-app/build.sh tizen [output-dir]`.
exec "$(dirname "${BASH_SOURCE[0]}")/build.sh" tizen "$@"
