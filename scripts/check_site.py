#!/usr/bin/env python3
"""Check the site as a drawing rather than as text.

The pages are one hand-drawn scroll: a bough carrying the navigation, terrain
seams between chapters, a window on an easel, code on paper slips. That is a
design claim, so it is checked: every page has the same five entry points, the
stylesheet keeps the rules the pages depend on (no single-side bar bent round a
corner, custom scrollbars only where the standard properties cannot win, a page
that does not select itself), and every local file a page points at exists.

Usage: python3 scripts/check_site.py
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DOCS = ROOT / "docs"
PAGES = ["index.html", "docs.html", "guide.html", "api.html"]
CSS = DOCS / "styles" / "storybook.css"
LOGO = DOCS / "assets" / "logo.svg"
SCRIPT = DOCS / "scripts" / "storybook.js"

problems = []


def tags(text):
    """Every opening tag as one string, quote-aware: an attribute may hold a `>`."""
    out = []
    i = 0
    while True:
        start = text.find("<", i)
        if start < 0:
            return out
        if text.startswith("<!--", start):
            i = text.find("-->", start) + 3
            continue
        quote = None
        j = start + 1
        while j < len(text):
            ch = text[j]
            if quote:
                if ch == quote:
                    quote = None
            elif ch in "\"'":
                quote = ch
            elif ch == ">":
                break
            j += 1
        out.append(text[start : j + 1])
        i = j + 1


def block_after(css, opener):
    """The text between an at-rule's braces, matching nesting."""
    at = css.find(opener)
    if at < 0:
        return None, css
    open_at = css.find("{", at)
    depth = 0
    for index in range(open_at, len(css)):
        if css[index] == "{":
            depth += 1
        elif css[index] == "}":
            depth -= 1
            if depth == 0:
                return css[at : index + 1], css[:at] + css[index + 1 :]
    return None, css


def fail(where, message):
    problems.append(f"{where}: {message}")


def read(path):
    return path.read_text(encoding="utf-8")


def check_page(name):
    text = read(DOCS / name)
    where = f"docs/{name}"

    if '<html lang="en"' not in text:
        fail(where, "the page does not declare lang=\"en\"; English is the default, zh is chosen at runtime")
    if 'name="viewport"' not in text:
        fail(where, "no viewport meta")
    if 'rel="icon"' not in text or "assets/logo.svg" not in text:
        fail(where, "no favicon pointing at assets/logo.svg")
    if 'href="./styles/storybook.css"' not in text:
        fail(where, "does not load the site stylesheet")
    if 'src="./scripts/storybook.js"' not in text:
        fail(where, "does not load the site script")
    if not re.search(r"<title>[^<]{4,}</title>", text):
        fail(where, "no title")
    if len(re.findall(r"<h1\b", text)) != 1:
        fail(where, "wants exactly one h1")

    carried = re.findall(r'<a class="tag"[^>]*href="([^"]+)"', text)
    if sorted(carried) != ["./", "./api.html", "./docs.html", "./guide.html"]:
        fail(where, f"the bough carries {carried}, want ./ , ./docs.html, ./guide.html and ./api.html")
    if len(re.findall(r'class="tag"[^>]*aria-current="page"', text)) != 1:
        fail(where, "exactly one tag is the current page")

    if "https://github.com/moonbitstack/moonapp" not in text:
        fail(where, "no way back to the repository")

    for tag in tags(text):
        if "data-en=" in tag and "data-zh=" not in tag:
            fail(where, f"an English string with no Chinese beside it: {tag[:70]}")

    for ref in re.findall(r'(?:href|src)="([^"#][^"]*)"', text):
        if ref.startswith(("http://", "https://", "mailto:", "data:")):
            continue
        target = (DOCS / ref.lstrip("./")).resolve()
        if not target.exists():
            fail(where, f"points at a file that is not there: {ref}")

    for external in re.findall(r'(?:href|src)="(https?://[^"]+)"', text):
        host = external.split("/")[2]
        if host not in {"github.com", "mooncakes.io", "fonts.googleapis.com", "fonts.gstatic.com"}:
            fail(where, f"an outside resource that is not a link or a font: {external}")


def rules(css):
    """Every declaration block, without the at-rule it sits in."""
    out = []
    for match in re.finditer(r"([^{}]+)\{([^{}]*)\}", css):
        out.append((match.group(1).strip(), match.group(2)))
    return out


def check_css():
    css = read(CSS)
    guarded, _ = block_after(css, "@supports not selector(::-webkit-scrollbar)")
    guarded = guarded or ""

    for selector, body in rules(css):
        if "border-radius" in body and re.search(r"border-(?:left|top)\s*:", body):
            fail("storybook.css", f"a single-side bar bent around a corner in: {selector[:60]}")
        if body in guarded:
            continue
        for prop in ("scrollbar-width", "scrollbar-color"):
            if re.search(rf"{prop}\s*:", body):
                fail("storybook.css", f"{prop} outside the @supports guard in: {selector[:60]}")

    # The standard properties may only live in the block that means they are the only option.
    guarded, outside = block_after(css, "@supports not selector(::-webkit-scrollbar)")
    if guarded is None:
        fail("storybook.css", "no @supports not selector(::-webkit-scrollbar) block")
    elif re.search(r"scrollbar-(?:width|color)\s*:", outside):
        fail("storybook.css", "standard scrollbar properties also appear outside the guard")

    if not re.search(r"@supports selector\(::-webkit-scrollbar\)", css):
        fail("storybook.css", "the custom scrollbars are not declared")

    for need, why in [
        ("font-variant-ligatures: no-contextual", "ligatures are not turned off, so `=>` may read as `⇒`"),
        ("user-select: none", "the page does not refuse selection"),
        ("-webkit-user-drag: none", "images and links can still be dragged off as ghosts"),
        ("prefers-reduced-motion", "no respect for a reader who asked for less motion"),
        ("minmax(0, 1fr)", "grid columns can be pushed wide by a long line of code"),
    ]:
        if need not in css:
            fail("storybook.css", why)

    if not re.search(r"pre,\s*code,\s*input,\s*textarea[^{]*\{[^}]*user-select:\s*text", css):
        fail("storybook.css", "code and fields are not selectable")

    declared = set(re.findall(r"(--[a-z0-9-]+)\s*:", css))
    used = set(re.findall(r"var\((--[a-z0-9-]+)", css))
    missing = sorted(used - declared)
    if missing:
        fail("storybook.css", f"uses tokens nobody defines: {', '.join(missing)}")

    imports = re.findall(r"@import url\(['\"]?(https?://[^'\")]+)", css)
    for url in imports:
        if url.split("/")[2] != "fonts.googleapis.com":
            fail("storybook.css", f"imports something that is not a font: {url}")


def check_stage():
    """The window stage: the flight is drawn, and the four names land on it."""
    html = read(DOCS / "index.html")
    script = read(SCRIPT)
    css = read(CSS)

    flights = re.findall(r'data-flight="([^"]+)"', html)
    steps = re.findall(r'<button class="step"[^>]*data-step="([^"]+)"', html)
    if sorted(flights) != sorted(steps):
        fail("docs/index.html", f"steps {sorted(steps)} do not sit on the drawn treads {sorted(flights)}")
    if flights and len(flights) != 4:
        fail("docs/index.html", f"a flight of {len(flights)} steps: four desktops were asked for")
    for key in steps:
        if not re.search(rf'\.step\[data-step="{key}"\]\s*\{{[^}}]*--l:[^}}]*--t:', css):
            fail("storybook.css", f"the {key} step has no position on its tread")
    for need, where, why in [
        (".flight-art", css, "the flight is not drawn, only stacked"),
        (".st-front", css, "the front face of a step is not painted"),
        ("cat-ink-tail", html, "the cat's tail is not part of its silhouette"),
        (".cat-eyes.is-shut", css, "the cat has no way to close its eyes"),
    ]:
        if need not in where:
            fail("docs/index.html", why)
    for need, why in [
        ("function wireCat", "nothing schedules the cat's blink"),
        ("wireCat();", "the blink is defined but never started"),
    ]:
        if need not in script:
            fail("scripts/storybook.js", why)


def check_logo():
    text = read(LOGO)
    if 'xmlns="http://www.w3.org/2000/svg"' not in text:
        fail("assets/logo.svg", "no xmlns, so it will not draw on its own")
    if "viewBox" not in text:
        fail("assets/logo.svg", "no viewBox, so it cannot scale")
    if "<title>" not in text:
        fail("assets/logo.svg", "no title for a reader who cannot see it")
    if len(re.findall(r"<path\b", text)) < 2:
        fail("assets/logo.svg", "fewer than two paths: this is not a drawing")
    if re.search(r"<rect\b[^>]*width=\"(?:100%|128)\"", text):
        fail("assets/logo.svg", "a rectangle is the whole mark: that is the box a mark replaces")
    if LOGO.stat().st_size > 24_000:
        fail("assets/logo.svg", "heavier than a mark should be")
    for colour in re.findall(r"#[0-9a-fA-F]{6}", text):
        if colour.lower() not in {
            "#5d8230", "#b3d47a", "#edbe6d",
        }:
            fail("assets/logo.svg", f"a colour from outside the mark's palette: {colour}")


def main():
    for path in [CSS, LOGO, SCRIPT]:
        if not path.exists():
            fail(path.name, "missing")
    if problems:
        for line in problems:
            print(line)
        return 1

    for page in PAGES:
        check_page(page)
    check_css()
    check_stage()
    check_logo()

    if problems:
        for line in problems:
            print(line)
        print(f"{len(problems)} problems in the site")
        return 1

    print(f"{len(PAGES)} pages, {len(rules(read(CSS)))} rules, and the mark: all as designed")
    return 0


if __name__ == "__main__":
    sys.exit(main())
