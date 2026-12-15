#!/usr/bin/env python3
"""Pan-tilt head control for Raspberry Pi Zero + 2x 28BYJ-48 / ULN2003.

Interactive:   python3 pan_tilt.py            (arrow keys, see help line)
Scripted:      python3 pan_tilt.py goto 45 -10
               python3 pan_tilt.py home       (drive back to 0/0)
               python3 pan_tilt.py zero       (declare current position 0/0)
As a module:   from pan_tilt import PanTilt; h = PanTilt(); h.goto(30, 5)

No endstops: position is dead-reckoned and saved to ~/.pan_tilt_pos.json.
Before first use, point the scope at your "zero" and run `zero`.
"""
import curses, json, os, sys, time
from gpiozero import DigitalOutputDevice

# ---- wiring (BCM numbers) -> ULN2003 IN1..IN4 ----
PAN_PINS  = (17, 18, 27, 22)
TILT_PINS = (5, 6, 13, 19)

# ---- mechanics (match pan_tilt.scad) ----
MOTOR_STEPS = 4075.7728          # 28BYJ-48 half-steps per output-shaft rev (64 * 63.684)
PAN_RATIO   = 76 / 10            # ring gear / pinion
TILT_RATIO  = 60                 # worm wheel teeth (single-start worm)
PAN_LIMITS  = (-170.0, 170.0)    # keep the tilt cable from winding up
TILT_LIMITS = (-30.0, 30.0)
PAN_INVERT  = False              # flip if a positive move turns the wrong way
TILT_INVERT = False
STEP_DELAY  = 0.0012             # s per half-step; raise to ~0.002 if motors stall

STATE_FILE = os.path.expanduser("~/.pan_tilt_pos.json")
HALF_STEP = [(1,0,0,0),(1,1,0,0),(0,1,0,0),(0,1,1,0),(0,0,1,0),(0,0,1,1),(0,0,0,1),(1,0,0,1)]


class Axis:
    def __init__(self, pins, ratio, limits, invert):
        self.coils = [DigitalOutputDevice(p) for p in pins]
        self.steps_per_deg = MOTOR_STEPS * ratio / 360.0
        self.limits, self.invert = limits, invert
        self.pos_steps, self.phase = 0, 0

    @property
    def deg(self):
        return self.pos_steps / self.steps_per_deg

    def target_steps(self, deg):
        lo, hi = self.limits
        return round(max(lo, min(hi, deg)) * self.steps_per_deg)

    def step(self, d):
        self.phase = (self.phase + (-d if self.invert else d)) % 8
        for c, v in zip(self.coils, HALF_STEP[self.phase]):
            c.value = v
        self.pos_steps += d

    def release(self):                  # worm self-locks tilt; pan holds by friction
        for c in self.coils:
            c.off()


class PanTilt:
    def __init__(self):
        self.pan = Axis(PAN_PINS, PAN_RATIO, PAN_LIMITS, PAN_INVERT)
        self.tilt = Axis(TILT_PINS, TILT_RATIO, TILT_LIMITS, TILT_INVERT)
        try:
            s = json.load(open(STATE_FILE))
            self.pan.pos_steps, self.tilt.pos_steps = s["pan"], s["tilt"]
        except (OSError, ValueError, KeyError):
            pass

    def save(self):
        json.dump({"pan": self.pan.pos_steps, "tilt": self.tilt.pos_steps}, open(STATE_FILE, "w"))

    def goto(self, pan_deg=None, tilt_deg=None):
        """Move both axes together (interleaved steps) to absolute angles."""
        tp = self.pan.target_steps(self.pan.deg if pan_deg is None else pan_deg)
        tt = self.tilt.target_steps(self.tilt.deg if tilt_deg is None else tilt_deg)
        try:
            while self.pan.pos_steps != tp or self.tilt.pos_steps != tt:
                if self.pan.pos_steps != tp:
                    self.pan.step(1 if tp > self.pan.pos_steps else -1)
                if self.tilt.pos_steps != tt:
                    self.tilt.step(1 if tt > self.tilt.pos_steps else -1)
                time.sleep(STEP_DELAY)
        finally:
            self.pan.release(); self.tilt.release(); self.save()

    def nudge(self, dpan=0.0, dtilt=0.0):
        self.goto(self.pan.deg + dpan, self.tilt.deg + dtilt)

    def zero(self):
        self.pan.pos_steps = self.tilt.pos_steps = 0
        self.save()


def interactive(stdscr, head):
    sizes = [0.05, 0.2, 1, 5, 20]
    i = 2
    curses.curs_set(0)
    while True:
        stdscr.erase()
        stdscr.addstr(0, 0, f"pan {head.pan.deg:8.2f}°   tilt {head.tilt.deg:7.2f}°   step {sizes[i]}°")
        stdscr.addstr(2, 0, "arrows move  +/- step size  z zero here  h home  q quit")
        stdscr.refresh()
        k = stdscr.getch()
        if k in (ord("q"), 27): break
        elif k == curses.KEY_LEFT:  head.nudge(dpan=-sizes[i])
        elif k == curses.KEY_RIGHT: head.nudge(dpan=sizes[i])
        elif k == curses.KEY_UP:    head.nudge(dtilt=sizes[i])
        elif k == curses.KEY_DOWN:  head.nudge(dtilt=-sizes[i])
        elif k in (ord("+"), ord("=")): i = min(i + 1, len(sizes) - 1)
        elif k == ord("-"): i = max(i - 1, 0)
        elif k == ord("z"): head.zero()
        elif k == ord("h"): head.goto(0, 0)


if __name__ == "__main__":
    head = PanTilt()
    a = sys.argv[1:]
    if not a:
        curses.wrapper(interactive, head)
    elif a[0] == "goto" and len(a) == 3:
        head.goto(float(a[1]), float(a[2]))
    elif a[0] == "home":
        head.goto(0, 0)
    elif a[0] == "zero":
        head.zero()
    else:
        print(__doc__); sys.exit(1)
    print(f"pan {head.pan.deg:.2f}°  tilt {head.tilt.deg:.2f}°")
