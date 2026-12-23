#!/usr/bin/env bash
# Exercise the checkout, not a previously published module version.
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
hugo_bin="${HUGO_BIN:-hugo}"
variant="${1:-modern}"
tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT

mkdir -p "$tmp/site"
cp -R "$root/exampleSite/content" "$root/exampleSite/static" "$tmp/site/"
cp "$root/exampleSite/go.mod" "$root/exampleSite/go.sum" "$tmp/site/"
case "$variant" in
  modern)
    cp "$root/exampleSite/hugo.toml" "$tmp/site/hugo.toml"
    ;;
  legacy)
    # Hugo < 0.158 predates label and locale; use the equivalent old names.
    sed -E 's/^([[:space:]]*)label =/\1languageName =/; s/^([[:space:]]*)locale =/\1languageCode =/' \
      "$root/exampleSite/hugo.toml" > "$tmp/site/hugo.toml"
    ;;
  *)
    echo "Usage: $0 [modern|legacy]" >&2
    exit 2
    ;;
esac

# The real example contains a skill-only card; also render both canvas tools
# through the theme layout without publishing the temporary test content.
for content in content content/zh; do
  for tool in blog-cover wx-xhs-poster; do
    cat > "$tmp/site/$content/tools/compat-$tool.md" <<FIXTURE
---
title: "Compatibility fixture: $tool"
slug: "compat-$tool"
translationKey: "compat-$tool"
toolType: "$tool"
installCode: "/plugin install compat-test"
desc: "Temporary build-time smoke test."
---

Compatibility fixture.
FIXTURE
  done
done

export HUGO_MODULE_REPLACEMENTS="github.com/debuginn/hugo-theme-skills -> $root"
export HUGO_CACHEDIR="$tmp/cache"
"$hugo_bin" --source "$tmp/site" --minify --gc --panicOnWarning --destination "$tmp/public"

python3 - "$tmp/public" <<'PY'
from html.parser import HTMLParser
from pathlib import Path
import sys
import xml.etree.ElementTree as ET

public = Path(sys.argv[1])


class Page(HTMLParser):
    def __init__(self, path):
        super().__init__()
        self.nodes = []
        self.feed(path.read_text(encoding="utf-8"))

    def handle_starttag(self, tag, attrs):
        self.nodes.append((tag, dict(attrs)))

    def has(self, tag, key, value):
        return any(name == tag and attrs.get(key) == value for name, attrs in self.nodes)


for lang, prefix, other in (("en", "", "/zh/"), ("zh", "zh/", "/")):
    for route in ("", "tools/debuginn-skill-tool/"):
        page = Page(public / prefix / route / "index.html")
        assert page.has("html", "lang", lang), (lang, route, "language key")
        assert page.has("button", "data-lang-href", other + route), (lang, route, "header switch")
        assert page.has("button", "data-footer-lang-href", other + route), (lang, route, "footer switch")
        assert page.has("link", "href", "/css/portal.css"), (lang, route, "stylesheet")
    for tool, size in (("blog-cover", "1600"), ("wx-xhs-poster", "1080")):
        page = Page(public / prefix / "tools" / ("compat-" + tool) / "index.html")
        assert page.has("html", "lang", lang), (lang, tool, "language key")
        assert page.has("canvas", "id", "preview"), (lang, tool, "canvas")
        assert page.has("canvas", "width", size), (lang, tool, "canvas dimensions")
        assert page.has("button", "id", "downloadBtn"), (lang, tool, "download button")
        assert page.has("div", "id", "installSkillModal"), (lang, tool, "install dialog")

    rss = ET.parse(public / prefix / "index.xml").getroot()
    assert rss.findtext("./channel/language") == ("en" if lang == "en" else "zh-CN")

for file in ("llms.txt", "robots.txt", "sitemap.xml", "css/portal.css", "js/portal.js"):
    assert (public / file).stat().st_size > 0, file

print("OK: both locales, translated routes, both canvas layouts, RSS and static assets")
PY
