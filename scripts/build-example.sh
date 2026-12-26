#!/bin/sh
set -eu
root=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"
export BUILD_VERSION_DATE=$(date +%Y%m%d)
export HUGO_PARAMS_BUILDVERSION="$BUILD_VERSION_DATE$(git rev-parse --short=7 HEAD)"
export HUGO_MODULE_REPLACEMENTS="github.com/debuginn/hugo-theme-skills -> $root"
hugo --source exampleSite --minify --gc "$@"
scripts/write-build-version.sh exampleSite/public
