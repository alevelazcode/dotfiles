"""Render the Materia orb (frame 0 of mako-materia.gif) as truecolor half-block ANSI art for fastfetch."""
import sys
from PIL import Image
import numpy as np
im = Image.open(sys.argv[1]); im.seek(0)
a = np.asarray(im.convert('RGB')).astype(float)
C = 240; R = 71                                  # orb (66-69 px) plus a thin halo
crop = Image.fromarray(a[C-R:C+R, C-R:C+R].astype('uint8')).resize((30, 30), Image.LANCZOS)
p = np.asarray(crop).astype(int)
yy, xx = np.mgrid[0:30, 0:30]
rr = np.hypot(xx - 14.5, yy - 14.5)
def cell(c, r):
    return None if r > 14.3 or c.max() < 14 else c
out = []
for y in range(0, 30, 2):
    line = ''
    for x in range(30):
        top, bot = cell(p[y, x], rr[y, x]), cell(p[y+1, x], rr[y+1, x])
        if top is None and bot is None: line += '\x1b[0m '
        elif bot is None: line += '\x1b[0m\x1b[38;2;%d;%d;%dm▀' % tuple(top)
        elif top is None: line += '\x1b[0m\x1b[38;2;%d;%d;%dm▄' % tuple(bot)
        else: line += '\x1b[38;2;%d;%d;%d;48;2;%d;%d;%dm▀' % (*top, *bot)
    out.append(line + '\x1b[0m')
open(sys.argv[2], 'w', encoding='utf-8', newline='\n').write('\n'.join(out) + '\n')
