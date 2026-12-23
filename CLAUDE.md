# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Development Commands

Run these commands from the repository root, using the checked-out theme rather than the previous module version:

```bash
export HUGO_MODULE_REPLACEMENTS="github.com/debuginn/hugo-theme-skills -> $(pwd)"
hugo server --source exampleSite      # Start dev server at localhost:1313
hugo server --source exampleSite -D   # Include draft content
hugo --source exampleSite             # Build static output to exampleSite/public/
scripts/check-hugo.sh                  # Compatibility smoke test
```

No build pipeline, no Node.js dependencies — pure Hugo + vanilla JS/CSS.

## Architecture Overview

This is a Hugo theme (`hugo-theme-skills`) for hosting interactive Canvas-based tool portals with a terminal/CLI aesthetic. Minimum Hugo theme version: 0.115.0 (use legacy language config keys before Hugo 0.158.0); current example-site deployment: 0.173.0.

### Content Model

Tools live in the `tools` section. Front matter keys that drive behavior:

| Key | Purpose |
|-----|---------|
| `toolType` | Selects which controls partial and canvas JS/CSS to load (`wx-xhs-poster`, `blog-cover`) |
| `toolCSS` / `toolJS` | Per-tool static asset paths |
| `installCode` | If present, enables card flip and back-face install block |
| `buttons` | Array controlling which buttons appear on the card front. Values: `"open"`, `"install"`. Defaults to `["open"]` (+ `"install"` when `installCode` is set). Use `["install"]` for skill-only cards with no tool page. |
| `openLabel` | Custom label for the open button; defaults to `"$ OpenTool"` |
| `githubRepo` | GitHub URL; when set, renders a circular GitHub icon link at the bottom-right of the card |
| `tags` | Tag array for categorization |
| `cardIcon` | Custom SVG icon; falls back to type-based icon |

### Layout Flow

```
baseof.html          ← head, font preloads, theme-flash prevention IIFE
  header.html        ← sticky nav, language dropdown, theme toggle
  index.html         ← hero + animated orbits + tool card grid (portal view)
  tools/single.html  ← split layout: left controls panel + right canvas preview
  footer.html        ← brand info, language selector
```

Tool controls are injected via partials:
- `partials/tool-controls-wx-xhs-poster.html`
- `partials/tool-controls-blog-cover.html`

### JavaScript Architecture

No frameworks. Three files in `static/js/`:

- **portal.js** — theme switching (`localStorage` key: `debuginn_tools_theme`), language dropdowns, mobile menu, card flip, install modal, copy-to-clipboard
- **wx-xhs-poster.js** — Canvas 2D poster generator; state persisted to `debuginn_wx_xhs_poster_state`
- **blog-cover.js** — Canvas 2D blog cover generator; state persisted to `debuginn_blog_cover_state`

Theme is stored as `data-theme` attribute on `<html>`. A blocking IIFE in `baseof.html` applies the theme before render to prevent flash.

### CSS Architecture

Three files in `static/css/`, each scoped to its domain:

- **portal.css** — full theme; CSS variables under `:root` / `:root[data-theme="dark"]`; components include topbar, hero orbits, card flip (CSS 3D), modals, responsive breakpoints (960px)
- **wx-xhs-poster.css** — poster tool panels, scheme grids, color picker modal
- **blog-cover.css** — blog cover tool panels, color swatches, range sliders

### Multilingual Setup

Two languages: `en` (default, no subdir) and `zh` (at `/zh/`). Content lives in:
- `exampleSite/content/tools/` → English
- `exampleSite/content/zh/tools/` → Chinese

Translation strings: `i18n/en.toml` and `i18n/zh.toml` (189 keys). Template usage: `{{ i18n "key" }}`.

The language switcher in header/footer navigates using `data-lang-href` / `data-footer-lang-href` attributes bound by `portal.js`, preserving the current page path.
