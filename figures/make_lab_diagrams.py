"""Diagrams for the ten labs, drawn from the lab sources."""
from pathlib import Path

from svgkit import BLUE, GRAY, INK2, ORANGE, Svg

OUT = Path(__file__).resolve().parent / "labs"
OUT.mkdir(exist_ok=True)
OF = "#fdf3ec"


def chain(s, x, y, w, h, gap, items, hot=()):
    for i, (head, sub) in enumerate(items):
        xi = x + i * (w + gap)
        s.box(xi, y, w, h, head, sub=sub, color=ORANGE if i in hot else BLUE, fill=OF if i in hot else "#f3f6fb")
        if i:
            s.arrow(xi - gap, y + h / 2, xi - 3, y + h / 2)


def lab1():
    s = Svg(820, 300)
    ops = [("XNOR", "in0, in1"), ("OR", "in1, in3"), ("AND", "in2, in0"), ("XOR", "in3, in2")]
    for i, (h, sub) in enumerate(ops):
        s.box(20, 20 + i * 68, 120, 52, h, sub=sub)
    s.box(220, 50, 120, 60, "add", sub="XNOR + OR")
    s.box(220, 186, 120, 60, "add", sub="AND + XOR")
    for i in (0, 1):
        s.arrow(140, 46 + i * 68, 216, 80)
    for i in (2, 3):
        s.arrow(140, 46 + i * 68, 216, 216)
    s.box(420, 110, 150, 76, "compare", sub="one comparator", color=ORANGE, fill=OF)
    s.arrow(340, 80, 416, 135)
    s.arrow(340, 216, 416, 160)
    s.box(650, 70, 140, 56, "out_num0", sub="smaller sum")
    s.box(650, 170, 140, 56, "out_num1", sub="larger sum")
    s.arrow(570, 138, 646, 98)
    s.arrow(570, 158, 646, 198)
    s.save(OUT / "lab01.svg")


def lab2():
    s = Svg(760, 260)
    names = ["in0", "in1", "in2", "in3", "in4"]
    y0, gap = 40, 42
    for i, n in enumerate(names):
        s.text(40, y0 + i * gap, n, size=12, color=INK2)
        s.line(70, y0 + i * gap, 560, y0 + i * gap)
    # order of compare-and-swap pairs in lab02_Sort.sv, by wire after each step
    steps = [(0, 1), (2, 3), (1, 2), (3, 4), (0, 1), (2, 3), (1, 2), (3, 4), (0, 1), (2, 3)]
    for k, (a, b) in enumerate(steps):
        x = 110 + k * 45
        s.line(x, y0 + a * gap, x, y0 + b * gap, color=BLUE, width=2)
        s.dot(x, y0 + a * gap)
        s.dot(x, y0 + b * gap)
    s.box(600, y0 + 2 * gap - 26, 140, 52, "out_num", sub="middle value", color=ORANGE, fill=OF)
    s.arrow(560, y0 + 2 * gap, 596, y0 + 2 * gap)
    s.text(330, 245, "10 compare-and-swap steps on five 6-bit values", size=11, color=INK2)
    s.save(OUT / "lab02.svg")


def lab3():
    s = Svg(760, 200)
    s.box(20, 70, 110, 56, "s_in", sub="1 bit per cycle")
    for i in range(4):
        s.box(180 + i * 100, 70, 80, 56, f"bit {i}", color=ORANGE if i == 0 else BLUE, fill=OF if i == 0 else "#f3f6fb")
    s.arrow(130, 98, 176, 98)
    for i in range(3):
        s.arrow(260 + i * 100, 98, 276 + i * 100, 98)
    s.box(620, 70, 120, 56, "p_out", sub="all 4 bits")
    s.arrow(560, 98, 616, 98)
    s.text(380, 160, "on each valid cycle the new bit enters bit 0 and the older bits move up", size=11, color=INK2)
    s.save(OUT / "lab03.svg")

def lab4():
    s = Svg(820, 230)
    chain(s, 20, 70, 160, 70, 40, [("in_image", "18 pixels, 4 bits"), ("image buffer", "image[0..17]"),
                                    ("9 subtractors", "image[i] - image[i+9]"), ("out_diff", "9 values, one per cycle")], hot=(2,))
    s.text(410, 180, "first 3 x 3 image minus the second, streamed out by a counter", size=11, color=INK2)
    s.save(OUT / "lab04.svg")


def lab5():
    s = Svg(880, 360)
    s.circle(90, 180, 52, "IDLE")
    s.circle(320, 80, 52, "master 2", color=ORANGE, fill=OF)
    s.circle(320, 280, 52, "master 1")
    s.circle(560, 180, 52, "handshake")
    s.circle(790, 280, 46, "tmp", size=12)
    s.arrow(130, 147, 272, 98, label="in_valid_2", dx=-14, dy=-12)
    s.arrow(130, 213, 272, 262, label="only in_valid_1", dx=-18, dy=20)
    s.arrow(368, 98, 514, 158, label="valid and ready", dx=18, dy=-12)
    s.arrow(368, 262, 514, 202, label="valid and ready", dx=18, dy=22)
    s.arrow(508, 180, 146, 180, label="done", dy=-8)
    s.arrow(602, 210, 748, 262, label="both inputs came", dx=6, dy=-14)
    s.path("M 760 316 Q 560 380 368 300", label="serve master 1 next", lx=560, ly=352)
    s.save(OUT / "lab05.svg")

def lab6():
    s = Svg(860, 380)
    s.box(20, 20, 820, 210, "", color=GRAY, fill="#ffffff")
    s.text(430, 44, "pattern module (my testbench)", size=13, bold=True)
    s.box(40, 70, 200, 110, "stimulus", sub="mode 0 to 3\nfour 4-bit numbers")
    s.box(280, 70, 230, 110, "golden model", sub="smallest, largest,\nsum or difference\nof the two smallest", color=ORANGE, fill=OF)
    s.box(560, 60, 260, 150, "checks", sub="reset values\noutput 0 while out_valid is low\nlatency within 100 cycles\nanswer matches golden\nout_valid lasts one cycle")
    s.arrow(240, 125, 276, 125)
    s.arrow(510, 125, 556, 125)
    s.box(300, 285, 260, 70, "design under test")
    s.path("M 140 180 L 140 320 L 296 320", label="in_number, mode", lx=215, ly=310)
    s.path("M 560 320 L 690 320 L 690 214", label="out_valid, out_result", lx=625, ly=310)
    s.save(OUT / "lab06.svg")

def lab7():
    s = Svg(900, 300)
    chain(s, 20, 110, 130, 70, 30, [("inputs", "four 48-bit"), ("select", "max(in1, in2)\nmax(in3, in4)")])
    gx, gy = 370, 60
    for r in range(3):
        for c in range(3):
            s.box(gx + c * 72, gy + r * 58, 62, 46, f"a{c}·b{r}", size=11, color=ORANGE, fill=OF)
    s.text(gx + 103, gy + 182, "nine 16 x 16 products, registered", size=11, color=INK2)
    s.arrow(310, 145, gx - 4, 145)
    s.box(630, 110, 120, 70, "shift and add", sub="<< 0 to 64")
    s.arrow(gx + 210, 145, 626, 145)
    s.box(780, 110, 100, 70, "out", sub="96 bits")
    s.arrow(750, 145, 776, 145)
    s.text(450, 280, "four register stages: inputs, selected operands, partial products, result", size=11, color=INK2)
    s.save(OUT / "lab07.svg")


def lab8():
    s = Svg(900, 270)
    chain(s, 20, 70, 170, 80, 40, [("stage 1", "register in1 to in4, mode"), ("stage 2", "in1 x in2, in3 x in4"),
                                    ("stage 3", "pick by mode, register"), ("out_value", "27 bits")], hot=(1,))
    s.text(450, 182, "mode 0: in1 x in2", size=12, color=INK2)
    s.text(450, 202, "mode 1: in3 + in4", size=12, color=INK2)
    s.text(450, 222, "mode 2: (in1 x in2) x (in3 x in4)", size=12, color=INK2)
    s.text(450, 248, "mode travels down the pipeline beside the data", size=11, color=INK2)
    s.save(OUT / "lab08.svg")


def lab9():
    s = Svg(820, 260)
    s.box(20, 40, 360, 180, "", color=GRAY, fill="#ffffff")
    s.text(200, 60, "Zynq xc7z020", size=13, bold=True)
    s.box(40, 90, 140, 70, "ARM (PS)", sub="Python notebook")
    s.box(220, 90, 140, 70, "FIR in PL", sub="Vivado block design", color=ORANGE, fill=OF)
    s.arrow(180, 115, 216, 115)
    s.arrow(216, 140, 180, 140)
    s.box(470, 60, 320, 60, "software FIR", sub="SciPy on the ARM core")
    s.box(470, 150, 320, 60, "hardware FIR", sub="22.9x faster than SciPy", color=ORANGE, fill=OF)
    s.arrow(380, 110, 466, 90, dash=True)
    s.arrow(380, 150, 466, 180)
    s.save(OUT / "lab09.svg")


def lab10():
    s = Svg(900, 280)
    s.box(20, 40, 370, 200, "", color=GRAY, fill="#ffffff")
    s.box(510, 40, 370, 200, "", color=GRAY, fill="#ffffff")
    s.text(205, 60, "clk_1 domain", size=13, bold=True)
    s.text(695, 60, "clk_2 domain", size=13, bold=True)
    s.box(40, 100, 150, 90, "sender FSM", sub="wait input, wait idle, send")
    s.box(530, 100, 150, 90, "receiver FSM", sub="wait valid, output, wait low")
    s.box(360, 110, 180, 70, "handshake sync", sub="Handshake_syn", color=ORANGE, fill=OF)
    s.arrow(190, 145, 356, 145, label="8-bit data", dy=-12)
    s.arrow(540, 145, 526, 145)
    s.box(720, 110, 140, 70, "out_data", sub="high + low nibble")
    s.arrow(680, 145, 716, 145)
    s.text(450, 262, "data only crosses when both sides agree, so nothing is lost or read twice", size=11, color=INK2)
    s.save(OUT / "lab10.svg")


for f in (lab1, lab2, lab3, lab4, lab5, lab6, lab7, lab8, lab9, lab10):
    f()
print("ok")
