"""Architecture diagrams for each design, drawn from the SystemVerilog sources."""
from pathlib import Path

from svgkit import BLUE, GRAY, INK2, ORANGE, Svg

OUT = Path(__file__).resolve().parent


def hw1():
    s = Svg(900, 330)
    s.text(450, 22, "HW1: register file, 6-input sorting network, then opcode-selected operation", size=14, bold=True)
    x0, y0, gap = 150, 70, 36
    for i in range(6):
        y = y0 + i * gap
        s.text(80, y, f"value_{i}", size=12, color=INK2)
        s.line(115, y, 520, y, color=GRAY)
    stages = [[(0, 1), (2, 3), (4, 5)], [(1, 2), (3, 4)]] * 3
    for k, stage in enumerate(stages):
        x = x0 + k * 60
        for a, b in stage:
            s.line(x, y0 + a * gap, x, y0 + b * gap, color=BLUE, width=2)
            s.dot(x, y0 + a * gap)
            s.dot(x, y0 + b * gap)
    s.text(x0 + 150, y0 + 6 * gap - 6, "15 compare-and-swap cells in 6 levels (odd-even transposition)", size=11, color=INK2)
    s.box(545, 85, 190, 70, "opcode[4:3]", sub="order: sorted, reversed, raw")
    s.box(565, 175, 150, 70, "opcode[2:0]", sub="8 operations", color=ORANGE, fill="#fdf3ec")
    s.arrow(520, 160, 541, 125)
    s.arrow(640, 155, 640, 172)
    s.box(745, 175, 120, 70, "out_n", sub="9 bits")
    s.arrow(715, 210, 742, 210)
    s.save(OUT / "hw1_sorting_network.svg")


def hw2():
    s = Svg(940, 250)
    s.text(470, 22, "HW2: one digit per cycle, table lookups instead of multiply and modulo", size=14, bold=True)
    s.box(20, 90, 110, 60, "in_id", sub="6 bits / cycle")
    s.box(165, 90, 120, 60, "register", sub="in_tmp")
    s.box(320, 75, 170, 90, "weight lookup", sub="case on position", color=ORANGE, fill="#fdf3ec")
    s.text(405, 190, "0 gives 0, 9 gives count: skip the table", size=11, color=INK2)
    s.box(525, 90, 150, 60, "running sum", sub="units digit only, 4 bits")
    s.box(710, 75, 200, 90, "check digit", sub="(10 - sum) mod 10 vs last digit")
    s.arrow(130, 120, 162, 120)
    s.arrow(285, 120, 317, 120)
    s.arrow(490, 120, 522, 120)
    s.arrow(675, 120, 707, 120)
    s.text(810, 200, "out_legal_id at cycle 10", size=12, color=INK2)
    s.save(OUT / "hw2_datapath.svg")


def hw3():
    s = Svg(900, 360)
    s.text(450, 22, "HW3: four-state controller with a restock handshake", size=14, bold=True)
    s.circle(140, 180, 48, "S_idle")
    s.circle(380, 90, 48, "S_cal")
    s.circle(620, 90, 48, "S_sell")
    s.circle(380, 280, 48, "S_lack", color=ORANGE, fill="#fdf3ec")
    s.arrow(182, 158, 334, 104, label="in_valid, in stock", dy=-14)
    s.arrow(428, 90, 568, 90, label="price, change", dy=-12)
    s.path("M 600 136 C 560 240, 260 250, 186 198", label="sell, update stock", lx=470, ly=228)
    s.arrow(178, 210, 336, 266, label="in_valid, out of stock", dx=-40, dy=18)
    s.path("M 334 296 C 240 320, 140 290, 132 232", label="restocked", lx=200, ly=318)
    s.box(700, 230, 170, 90, "refrigerator / kitchen", sub="valid / ready handshake")
    s.arrow(430, 280, 696, 275, dash=True)
    s.text(565, 266, "valid_refri, valid_kitch", size=11, color=INK2)
    s.save(OUT / "hw3_fsm.svg")


def hw5():
    s = Svg(940, 270)
    s.text(470, 22, "HW5: three pipeline stages, each keeping only the fields the next one needs", size=14, bold=True)
    s.box(20, 90, 120, 70, "instruction", sub="32 bits")
    s.box(175, 70, 200, 110, "stage 1: decode", sub="opcode bit, 3-bit Rs / Rt / Rd")
    s.box(410, 70, 220, 110, "stage 2: compute", sub="addi, add, and, or, nor, sll, srl", color=ORANGE, fill="#fdf3ec")
    s.box(665, 70, 250, 110, "stage 3: write back", sub="6 registers, out_0 to out_5")
    s.arrow(140, 125, 172, 125)
    s.arrow(375, 125, 407, 125)
    s.arrow(630, 125, 662, 125)
    s.text(470, 220, "Dropping unused fields at each stage: area at cycle time 2.0 fell from 38,992 (version 3) to 30,979 (version 4)", size=12, color=INK2)
    s.save(OUT / "hw5_pipeline.svg")


def online():
    s = Svg(940, 270)
    s.text(470, 22, "Online test: bounded integer search, several grid points checked per cycle", size=14, bold=True)
    s.box(20, 90, 140, 70, "constraints", sub="a1, a2, b per row")
    s.box(195, 90, 160, 70, "S_bound", sub="find search bounds")
    s.box(390, 60, 260, 125, "", color=ORANGE, fill="#fdf3ec")
    s.text(520, 76, "S_check", size=13, bold=True)
    for i in range(4):
        for j in range(3):
            s.dot(445 + i * 50, 102 + j * 20, r=6, color=ORANGE)
    s.text(520, 170, "4 x values by 3 y values per cycle", size=11, color=INK2)
    s.box(685, 90, 230, 70, "out_max_value", sub="largest objective found")
    s.arrow(160, 125, 192, 125)
    s.arrow(355, 125, 387, 125)
    s.arrow(650, 125, 682, 125)
    s.text(470, 222, "More copies of x and y per cycle cut latency from 15,526 to 2,261 while the area grew", size=12, color=INK2)
    s.save(OUT / "online_test_search.svg")


hw1(); hw2(); hw3(); hw5(); online()
print("ok")
