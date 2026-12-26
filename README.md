![hugo-theme-skills](https://github.com/user-attachments/assets/c958db24-d854-4a84-a610-9c6b5e9d5929)

# hugo-theme-skills

[![Minimum Hugo Version](https://img.shields.io/static/v1?label=min-HUGO-version&message=%3E%3Dv0.115.0&color=blue&logo=hugo&style=for-the-badge)](https://github.com/gohugoio/hugo/releases/tag/v0.115.0)
[![License](https://img.shields.io/github/license/debuginn/hugo-theme-skills?style=for-the-badge)](https://github.com/debuginn/hugo-theme-skills/blob/main/LICENSE)
[![ExampleSite](https://img.shields.io/badge/ExampleSite-skills.debuginn.com-2b7bff?style=for-the-badge)](https://skills.debuginn.com)
[![Multilingual](https://img.shields.io/badge/i18n-EN%20%2F%20ZH-1f9d55?style=for-the-badge)](#i18n)
[![Telegram](https://img.shields.io/badge/Telegram-xdebuginn-2CA5E0?style=for-the-badge&logo=telegram&logoColor=white)](https://t.me/xdebuginn)
[![Deploy](https://img.shields.io/github/actions/workflow/status/debuginn/hugo-theme-skills/deploy.yml?style=for-the-badge&label=Deploy)](https://github.com/debuginn/hugo-theme-skills/actions/workflows/deploy.yml)

[中文文档](./README.zh.md)

**hugo-theme-skills** is a Hugo theme for building Skills & Tools portal sites with a terminal/CLI aesthetic:

- portal homepage with animated hero and tool card grid
- card flip UX for skill install instructions
- multilingual routing (EN / ZH)
- dark mode with flash-prevention
- auto-detect browser language and redirect

## Release versioning

Future public releases use `YYYYMMDD` followed by the short Git commit ID, for
example `20261226a1b2c3d`. The date is generated at release time, and the ID is
from the exact checked-out revision. Run `scripts/release-version.sh` from the
checkout to generate the version; create a new annotated tag for that commit
only after checks pass. Existing tags remain valid and must not be moved.

Website builds may provide `params.buildVersion` as the full date+commit value.
The footer renders only a compact info icon; hover, keyboard focus, or tap reveals
the Git short ID. No version badge or default visible version text is added.

Hugo/Go module consumers can pin the exact commit (Go will resolve it to a
valid pseudo-version). Existing semantic tags continue to resolve; the public
release identifier does not replace Hugo's compatibility minimum or Go's
module version syntax.

## Requirements

- Hugo `>= 0.115.0` (the example-site deployment uses `0.173.0`; Hugo 0.170.0+ no longer requires a separate extended edition)
- Go `>= 1.25.6` (for Hugo Module; matches `go.mod`)

## Install

### Hugo Module (recommended)

Initialize your site as a Hugo Module if you haven't already:

```bash
hugo mod init github.com/yourname/your-site
```

Add the theme to your `hugo.toml`:

```toml
[module]
  [[module.imports]]
    path = "github.com/debuginn/hugo-theme-skills"
```

Fetch the theme:

```bash
hugo mod get github.com/debuginn/hugo-theme-skills
hugo mod tidy
```

### Git Submodule

```bash
git submodule add https://github.com/debuginn/hugo-theme-skills themes/hugo-theme-skills
```

Then set `theme = "hugo-theme-skills"` in your `hugo.toml`.

## Quick Start

Minimum working directory structure:

```text
content/
  tools/
    my-tool.md
  zh/
    tools/
      my-tool.md
i18n/
  en.toml
  zh.toml
static/
  img/
    logo.png
hugo.toml
```

Example `hugo.toml`:

```toml
baseURL = "https://example.com/"
title = "My Skills & Tools"
defaultContentLanguage = "en"
defaultContentLanguageInSubdir = false

[module]
  [[module.imports]]
    path = "github.com/debuginn/hugo-theme-skills"

[languages]
  [languages.en]
    label = "English"
    locale = "en"
    weight = 1
    contentDir = "content"
    title = "My Skills & Tools"
    [languages.en.params]
      langHref = "/"
      langLabel = "EN"
      siteDescription = "A portal for my tools and skills."
  [languages.zh]
    label = "中文"
    locale = "zh-CN"
    weight = 2
    contentDir = "content/zh"
    title = "我的工具站"
    [languages.zh.params]
      langHref = "/zh/"
      langLabel = "中文"
      siteDescription = "我的工具与技能门户。"

[params]
  brandName = "YourBrand"
  logoImage = "/img/logo.png"
  ogImage = "/img/logo.png"
  blogURL = "https://your-blog.com/"
  githubURL = "https://github.com/yourname"
  copyright = "Open source, freely shared."
  installCmd = "/plugin marketplace add yourname/skills"
```

The configuration above uses the current language keys. With Hugo 0.115.0–0.157.x, use `languageName` in place of `label` and `languageCode` in place of `locale`. The legacy keys were removed in newer Hugo versions.

Run the example site locally against the checked-out theme:

```bash
HUGO_MODULE_REPLACEMENTS="github.com/debuginn/hugo-theme-skills -> $(pwd)" hugo server --source exampleSite
```

To run the compatibility smoke test with the Hugo binary on your PATH, use `scripts/check-hugo.sh` (or `scripts/check-hugo.sh legacy` on Hugo < 0.158.0). This verifies both language routes, the canvas templates, RSS and static assets against the local checkout.

## Content Model

Tools live in the `tools` section. Front matter keys:

| Key                  | Purpose                                                                                                                                                                                                           |
| -------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `toolType`           | Selects which controls partial and canvas assets to load                                                                                                                                                          |
| `toolCSS` / `toolJS` | Per-tool static asset paths                                                                                                                                                                                       |
| `installCode`        | If present, enables card flip and back-face install block                                                                                                                                                         |
| `buttons`            | Array controlling which buttons appear on the card. Values: `"open"`, `"install"`. Defaults to `["open"]` (plus `"install"` when `installCode` is set). Use `["install"]` for skill-only cards with no tool page. |
| `openLabel`          | Custom label for the open button; defaults to `"$ OpenTool"`                                                                                                                                                      |
| `githubRepo`         | GitHub URL; renders a circular GitHub icon link at the bottom-right of the card                                                                                                                                   |
| `tags`               | Tag array for categorization                                                                                                                                                                                      |
| `cardIcon`           | Custom inline SVG icon; falls back to a type-based default icon                                                                                                                                                   |

Example tool front matter (`content/tools/my-tool.md`):

```yaml
---
title: "My Tool"
slug: "my-tool"
desc: "One-line description shown on the card."
installCode: "# Install\n/plugin install my-tool"
buttons: ["open", "install"]
githubRepo: "https://github.com/yourname/repo"
tags: ["Tool", "Claude"]
weight: 1
---

Full description shown on the tool page.
```

## i18n

Skills expects translation files in `i18n/<lang>.toml`.

Two languages are supported out of the box:

- `en` (default, served at `/`)
- `zh` (served at `/zh/`)

Minimum `i18n/en.toml`:

```toml
[hero_title_prefix]
other = "Hugo"

[hero_title_accent]
other = "Theme Skills"

[hero_desc]
other = "A lightweight, clean, and elegant Hugo theme for showcasing skills and tools."

[nav_tools]
other = "Tools"

[open_tool]
other = "$ open tool"

[install_skill]
other = "Install Skill"
```

The theme ships 189 i18n keys. See [`i18n/en.toml`](./i18n/en.toml) and [`i18n/zh.toml`](./i18n/zh.toml) for the full list.

## Parameters

### `params`

| Key             | Purpose                                   |
| --------------- | ----------------------------------------- |
| `brandName`     | Brand name shown in the header and footer |
| `logoImage`     | Logo image path                           |
| `ogImage`       | Open Graph fallback image path            |
| `twitterHandle` | Twitter/X handle for SEO meta tags        |
| `blogURL`       | External blog link in the nav             |
| `githubURL`     | GitHub profile link                       |
| `twitterURL`    | Twitter/X profile link                    |
| `telegramURL`   | Telegram link                             |
| `wechatQR`      | WeChat QR code image path                 |
| `copyright`     | Copyright line in the footer              |
| `installCmd`    | Install command shown in the hero block   |

### `languages.<lang>.params`

| Key               | Purpose                                     |
| ----------------- | ------------------------------------------- |
| `langHref`        | Root path for this language (`/` or `/zh/`) |
| `langLabel`       | Label shown in the language switcher        |
| `brandName`       | Language-specific brand name override       |
| `siteDescription` | Meta description for this language          |

## Layout Flow

```
baseof.html          ← head, font preloads, theme-flash prevention IIFE
  header.html        ← sticky nav, language dropdown, theme toggle
  index.html         ← hero + animated orbits + tool card grid
  tools/single.html  ← split layout: left controls panel + right canvas preview
  footer.html        ← brand info, language selector
```

## Notes

- No build pipeline, no Node.js dependencies — pure Hugo with vanilla JS and CSS.
- Theme preference stored in `localStorage` under `debuginn_tools_theme`, applied via a blocking IIFE to prevent flash.
- Browser language is auto-detected on first visit; Chinese users are redirected to `/zh/`.
- A live demo is available at [skills.debuginn.com](https://skills.debuginn.com).
