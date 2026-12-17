#!/usr/bin/env python3
"""Cross-section of the tilt axle stack -> images/axle_stack.png (to scale, mm).
Values mirror scad/pan_tilt.scad (arm_in, arm_t, brg_t, cheek_in, cheek_t, sector, spacer_len, axle_tube)."""
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle
arm_in, arm_t, brg_t, cheek_in, cheek_t = 42, 12, 7, 28, 8
sector_t, sector_y0 = 6, -28            # sector -28..-22 against the -y cheek
spacer = (arm_in + arm_t - brg_t) - (cheek_in + cheek_t)      # 11
tube = 2*cheek_in - 6                                          # 50
rod_r, rod_half = 4, 65                                        # M8 x 130
fig, ax = plt.subplots(figsize=(14, 5.6), dpi=150)
def box(y0, y1, r_out, r_in, col, label=None, ec="k"):
    for s in (1, -1):
        ax.add_patch(Rectangle((y0, s*r_in if s>0 else -r_out), y1-y0, r_out-r_in, fc=col, ec=ec, lw=0.6))
def part(y0, y1, r_out, r_in, col, name, dy=0):
    box(y0, y1, r_out, r_in, col)
    ax.text((y0+y1)/2, r_out+1.2+dy, name, ha="center", va="bottom", fontsize=7.5)
for s in (1, -1):          # mirror the stack about y = 0 (the -y side carries the sector)
    ya = s*arm_in
    a0, a1 = sorted((s*arm_in, s*(arm_in+arm_t)))
    b0, b1 = sorted((s*(arm_in+arm_t-brg_t), s*(arm_in+arm_t)))
    c0, c1 = sorted((s*cheek_in, s*(cheek_in+cheek_t)))
    p0, p1 = sorted((s*(cheek_in+cheek_t), s*(cheek_in+cheek_t+spacer)))
    w0, w1 = sorted((s*(arm_in+arm_t), s*(arm_in+arm_t+1.6)))
    n0, n1 = sorted((s*(arm_in+arm_t+1.6), s*(arm_in+arm_t+1.6+8)))
    d0, d1 = sorted((s*(arm_in+arm_t+9.6), s*(arm_in+arm_t+12)))
    mid = s*(arm_in + arm_t - brg_t)
    i0, i1 = sorted((s*arm_in, mid)); o0, o1 = sorted((mid, s*(arm_in+arm_t)))
    box(i0, i1, 16, 7.5, "#2a9d8f")      # arm, inner 5 mm: Ø15 relief
    box(o0, o1, 16, 11.07, "#2a9d8f")    # arm, outer 7 mm: bearing seat Ø22.15
    box(b0, b1, 11.07, 6, "#9aa5b1"); box(b0, b1, 6, 4, "#d5dbe1")   # bearing: outer ring / inner race
    box(c0, c1, 16, 4, "#e9c46a")                                     # cradle cheek
    box(p0, p1, 6, 4, "#f4a261")                                      # spacer
    box(w0, w1, 8, 4, "#bbbbbb")                                      # washer
    box(n0, n1, 6.5, 4, "#8d99ae"); box(d0, d1, 5.75, 4, "#8d99ae")   # nyloc nut + dome
box(sector_y0, sector_y0+sector_t, 16, 4, "#90be6d")                 # worm-wheel sector (hub)
box(-cheek_in+sector_t, cheek_in, 6, 4, "#f4a261")                    # axle tube (sector inner face -> +y cheek)
ax.add_patch(Rectangle((-rod_half, -rod_r), 2*rod_half, 2*rod_r, fc="#555", ec="k", lw=0.6, zorder=0))  # rod
ax.axhline(0, color="r", lw=0.4, ls="-."); ax.text(rod_half+3, 0, "axle axis", color="r", fontsize=7, va="center")
# labels
lab = [(arm_in+arm_t/2, "fork arm\n12", 22), ((arm_in+arm_t-brg_t/2), "608\nbearing", -22),
       (cheek_in+cheek_t/2, "cheek\n8", 22), (cheek_in+cheek_t+spacer/2, "spacer\n11", -22),
       (0, "axle tube 50 (sector face → +y cheek)", 12.5), (sector_y0+sector_t/2, "sector\n6", 22),
       (-(cheek_in+cheek_t/2), "cheek\n8", -22), (-(cheek_in+cheek_t+spacer/2), "spacer\n11", 22),
       (-(arm_in+arm_t-brg_t/2), "608\nbearing", 22), (-(arm_in+arm_t/2), "fork arm\n12", -22),
       (arm_in+arm_t+5.5, "M8 washer\n+ nyloc", -16), (-(arm_in+arm_t+5.5), "M8 washer\n+ nyloc", 16)]
for y, t, yy in lab: ax.text(y, yy, t, ha="center", va="center", fontsize=7.5)
ax.annotate("", (-rod_half, -32), (rod_half, -32), arrowprops=dict(arrowstyle="<->", lw=0.6))
ax.text(0, -34.5, "M8 rod 130 (Ø8)", ha="center", fontsize=8)
ax.text(0, 31, "Tilt axle stack – cross-section through the axle, to scale (mm). Nothing sits inside the arms; the washer + nyloc are on the outer ends only.", ha="center", fontsize=9, weight="bold")
ax.set_xlim(-72, 76); ax.set_ylim(-37, 34); ax.set_aspect("equal"); ax.axis("off")
fig.savefig(__file__.rsplit("/tools/",1)[0] + "/images/axle_stack.png", bbox_inches="tight")
