"""Small helpers for box-and-arrow SVG diagrams: white background, system sans-serif, blue/orange/grays."""
from xml.sax.saxutils import escape

BLUE, ORANGE, INK, INK2, GRAY, LIGHT = "#257de0", "#d9661f", "#1f1f1f", "#555555", "#9a9a9a", "#f3f6fb"
FONT = "-apple-system, 'Segoe UI', Helvetica, Arial, sans-serif"


class Svg:
    def __init__(self, w, h):
        self.w, self.h, self.items = w, h, []

    def box(self, x, y, w, h, text, color=BLUE, fill=LIGHT, size=13, bold=False, sub=None):
        self.items.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="6" fill="{fill}" stroke="{color}" stroke-width="1.6"/>')
        lines = text.split("\n")
        subs = sub.split("\n") if sub else []
        n = len(lines) + len(subs)
        top = y + h / 2 - (n - 1) * (size + 3) / 2
        for i, line in enumerate(lines):
            self.text(x + w / 2, top + i * (size + 3), line, size=size, bold=bold)
        for j, line in enumerate(subs):
            self.text(x + w / 2, top + (len(lines) + j) * (size + 3), line, size=size - 2, color=INK2)

    def circle(self, cx, cy, r, text, color=BLUE, fill=LIGHT, size=13):
        self.items.append(f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="{fill}" stroke="{color}" stroke-width="1.6"/>')
        self.text(cx, cy, text, size=size, bold=True)

    def text(self, x, y, s, size=12, color=INK, bold=False, anchor="middle"):
        weight = ' font-weight="600"' if bold else ""
        self.items.append(f'<text x="{x}" y="{y}" font-size="{size}" fill="{color}" text-anchor="{anchor}" dominant-baseline="middle"{weight}>{escape(s)}</text>')

    def arrow(self, x1, y1, x2, y2, color=INK2, label=None, dx=0, dy=-9, dash=False, size=11):
        d = ' stroke-dasharray="5 4"' if dash else ""
        self.items.append(f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{color}" stroke-width="1.5" marker-end="url(#ah)"{d}/>')
        if label:
            self.text((x1 + x2) / 2 + dx, (y1 + y2) / 2 + dy, label, size=size, color=INK2)

    def path(self, d, color=INK2, label=None, lx=0, ly=0, dash=False, size=11):
        da = ' stroke-dasharray="5 4"' if dash else ""
        self.items.append(f'<path d="{d}" fill="none" stroke="{color}" stroke-width="1.5" marker-end="url(#ah)"{da}/>')
        if label:
            self.text(lx, ly, label, size=size, color=INK2)

    def line(self, x1, y1, x2, y2, color=GRAY, width=1.4):
        self.items.append(f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{color}" stroke-width="{width}"/>')

    def dot(self, x, y, r=4, color=BLUE):
        self.items.append(f'<circle cx="{x}" cy="{y}" r="{r}" fill="{color}"/>')

    def save(self, path):
        head = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{self.w}" height="{self.h}" viewBox="0 0 {self.w} {self.h}" font-family="{FONT}">'
                f'<defs><marker id="ah" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse">'
                f'<path d="M0,0 L10,5 L0,10 z" fill="{INK2}"/></marker></defs>'
                f'<rect width="100%" height="100%" fill="#ffffff"/>')
        with open(path, "w") as f:
            f.write(head + "".join(self.items) + "</svg>\n")
