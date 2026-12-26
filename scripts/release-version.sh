#!/bin/sh
set -eu
root=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
stamp=$(date +%Y%m%d)
revision=$(git -C "$root" rev-parse --short=7 HEAD)
printf '%s%s\n' "$stamp" "$revision"
