#!/usr/bin/env python3
"""Render README.md as a standalone HTML page, with no dependencies beyond Python 3.

Covers the Markdown the README uses: headings, paragraphs, bullet lists, pipe
tables, fenced code, images, links, bold and inline code. Images keep their
relative paths, so the page must stay next to the Markdown file.

    python3 md2html.py README.md README.html
"""
import html
import re
import sys

CSS = """
:root { color-scheme: light dark; --fg: #222; --bg: #fff; --line: #ddd;
        --code: #f3f3f0; --link: #0b5cad; }
@media (prefers-color-scheme: dark) {
  :root { --fg: #ddd; --bg: #1b1b1b; --line: #3a3a3a; --code: #272727; --link: #7cb7f2; }
}
body { font: 16px/1.5 -apple-system, BlinkMacSystemFont, "Segoe UI", Helvetica, Arial,
       sans-serif; color: var(--fg); background: var(--bg); max-width: 60em;
       margin: 2em auto; padding: 0 1.2em; }
h1, h2, h3 { line-height: 1.25; margin: 1.6em 0 0.5em; }
h1 { font-size: 2em; margin-top: 0.4em; }
h2 { font-size: 1.5em; border-bottom: 1px solid var(--line); padding-bottom: 0.2em; }
h3 { font-size: 1.2em; }
p, ul, ol, pre, .scroll { margin: 0 0 1em; }
.scroll { overflow-x: auto; }
li { margin: 0.2em 0; }
a { color: var(--link); }
code, pre { font: 0.9em/1.45 ui-monospace, SFMono-Regular, Menlo, Consolas, monospace;
            background: var(--code); border-radius: 4px; }
code { padding: 0.1em 0.3em; }
pre { padding: 0.8em 1em; overflow-x: auto; }
pre code { padding: 0; background: none; font-size: 1em; }
table { border-collapse: collapse; width: 100%; font-size: 0.95em; }
th, td { text-align: left; padding: 0.35em 0.6em; border-bottom: 1px solid var(--line);
         vertical-align: top; }
th { border-bottom-width: 2px; }
img { max-width: 100%; height: auto; }
.figures { display: grid; grid-template-columns: repeat(auto-fit, minmax(min(100%, 20em), 1fr));
           gap: 0.8em; }
.figures img { width: 100%; max-height: 28em; object-fit: contain; border-radius: 4px; }
"""

PAGE = """<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{title}</title>
<style>{css}</style>
</head>
<body>
<!-- Generated from {source} by md2html.py. Edit the Markdown, not this file. -->
{body}
</body>
</html>
"""

IMAGE = re.compile(r"!\[([^\]]*)\]\(([^)\s]+)\)")
LINK = re.compile(r"\[([^\]]+)\]\(([^)\s]+)\)")
BULLET = re.compile(r"^(?:[-*]|\d+\.) ")


def slug(text):
    """GitHub-style heading id, so [Boxes](#boxes) style links keep working."""
    text = re.sub(r"[^\w\s-]", "", text.lower()).strip()
    return re.sub(r"\s+", "-", text)


def inline(text):
    codes = []

    def keep(m):
        codes.append("<code>%s</code>" % html.escape(m.group(1)))
        return "\0%d\0" % (len(codes) - 1)

    text = re.sub(r"`([^`]+)`", keep, text)
    text = html.escape(text, quote=False)
    text = IMAGE.sub(r'<img src="\2" alt="\1">', text)
    text = LINK.sub(r'<a href="\2">\1</a>', text)
    text = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", text)
    return re.sub(r"\0(\d+)\0", lambda m: codes[int(m.group(1))], text)


def table(rows):
    cells = [[c.strip() for c in r.strip().strip("|").split("|")] for r in rows]
    body = cells[2:] if len(cells) > 1 and all(re.match(r"^:?-+:?$", c) for c in cells[1]) else cells[1:]

    def row(cs, tag):
        return "<tr>%s</tr>" % "".join("<%s>%s</%s>" % (tag, inline(c), tag) for c in cs)

    return '<div class="scroll"><table>\n<thead>%s</thead>\n<tbody>\n%s\n</tbody>\n</table></div>' % (
        row(cells[0], "th"), "\n".join(row(r, "td") for r in body))


def render(md):
    lines = md.splitlines()
    out, title, i = [], "", 0
    while i < len(lines):
        line = lines[i]
        if not line.strip():
            i += 1
        elif line.startswith("```"):
            j = i + 1
            while j < len(lines) and not lines[j].startswith("```"):
                j += 1
            out.append("<pre><code>%s</code></pre>" % html.escape("\n".join(lines[i + 1:j])))
            i = j + 1
        elif re.match(r"#{1,6} ", line):
            level, text = line.index(" "), line[line.index(" ") + 1:]
            title = title or (text if level == 1 else "")
            out.append('<h%d id="%s">%s</h%d>' % (level, slug(text), inline(text), level))
            i += 1
        elif line.startswith("|"):
            j = i
            while j < len(lines) and lines[j].startswith("|"):
                j += 1
            out.append(table(lines[i:j]))
            i = j
        elif BULLET.match(line):
            items, j = [], i
            while j < len(lines) and lines[j].strip():
                if BULLET.match(lines[j]):
                    items.append(BULLET.sub("", lines[j]))
                elif lines[j].startswith("  "):
                    items[-1] += " " + lines[j].strip()
                else:
                    break
                j += 1
            tag = "ol" if line[0].isdigit() else "ul"
            out.append("<%s>\n%s\n</%s>" % (tag, "\n".join("<li>%s</li>" % inline(t) for t in items), tag))
            i = j
        else:
            j = i
            while (j < len(lines) and lines[j].strip() and not lines[j].startswith(("#", "```", "|"))
                   and not BULLET.match(lines[j])):
                j += 1
            block = [l.strip() for l in lines[i:j]]
            if all(IMAGE.fullmatch(l) for l in block):
                out.append('<p class="figures">\n%s\n</p>' % "\n".join(inline(l) for l in block))
            else:
                out.append("<p>%s</p>" % inline(" ".join(block)))
            i = j
    return title, "\n\n".join(out)


def main(src, dst):
    with open(src, encoding="utf-8") as f:
        title, body = render(f.read())
    with open(dst, "w", encoding="utf-8") as f:
        f.write(PAGE.format(title=html.escape(title or dst), css=CSS.strip("\n"), source=src, body=body))


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])
