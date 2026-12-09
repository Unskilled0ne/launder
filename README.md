> **Moved.** This guard is now `launder` in [appsec-gates](https://github.com/Unskilled0ne/appsec-gates), alongside the other application-security guards and an AST scanner. This repository is archived.

# launder

**User rich-text sanitized by an allowlist (nh3 / ammonia) — stored XSS proven blocked both ways in CI.**

Comments and bios that allow *some* formatting (bold, links) can't just be
escaped — escaping would render the tags as visible text. Rendering them raw
stores an XSS: `<script>`, inline `onerror=` handlers and `javascript:` URLs run
in the next reader's browser. `launder` keeps safe tags and attributes and drops
everything else, using **[nh3](https://pypi.org/project/nh3/)** (Python bindings
for Rust's ammonia) — a real HTML-sanitizing engine, not a regex — and proves
both directions on every push.

```
render_unsafe("<b>hi</b><script>…</script><img onerror=…><a href=javascript:…>")
    ─► every vector present                                   → STORED XSS (the risk)
render_safe(  same input)
    ─► <script>, onerror, javascript: all removed; <b> kept   → SAFE
render_safe("<a href=https://example.com>home</a>")
    ─► link preserved with its https href                     → OK
```

## How it works

[`launder.py`](launder.py) calls `nh3.clean` with an explicit allowlist:

- **tags** — `p b i em strong a ul ol li br code` only; unknown tags
  (`<script>`, `<img>`, `<iframe>`, …) are stripped.
- **attributes** — only `href`/`title` on `<a>`; event handlers like `onerror`
  are never on the list, so they're dropped.
- **url_schemes** — `http https mailto`; a `javascript:` href is removed.

Because nh3 parses the HTML the way a browser does, it isn't fooled by the
casing/nesting tricks that defeat regex filters.

## Run it

Requires Docker. The suite installs the pinned `nh3` and runs against the real
engine; no host ports are published.

```bash
bash tests/run_sanitize.sh
```

Expected tail:

```
 launder html sanitization: 10 passed, 0 failed
```

## Layout

```
launder.py            render_safe (nh3 allowlist clean) + render_unsafe (the demo)
requirements.txt      nh3 pinned
tests/test_launder.py the two-way proof (raw stores XSS, then sanitized; legit formatting survives)
tests/run_sanitize.sh runs it in a pinned Python image against real nh3
.github/workflows/    CI: the sanitization proof + shellcheck
```

## Limits (what this does and does not prove)

- **Sanitize rich text; escape plain text.** If a field has no formatting, don't
  run a sanitizer — contextually escape it (see the companion `escapement`
  repo). Sanitizing is for when you must allow a *subset* of HTML.
- **Keep the allowlist tight and context-aware.** Allowing `style`, `class` or
  arbitrary `href` schemes reopens holes (CSS exfiltration, `data:` URLs).
  Review every tag/attribute you add.
- **Defense in depth still applies.** Serve a Content-Security-Policy (see the
  companion `lintel` repo) so that even a sanitizer miss has reduced impact, and
  set `rel="noopener"` on links (nh3 does this here).
- **`render_unsafe` is a teaching device** that must never ship.

## License

MIT — see [LICENSE](LICENSE).
