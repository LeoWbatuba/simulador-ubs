# O mostrador do manômetro.
import math, os
from PIL import Image, ImageDraw
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'arte')
h = lambda s: tuple(int(s[i:i+2], 16) for i in (0, 2, 4)) + (255,)
N = 64; m = Image.new('RGBA', (N, N), h('f7f7f2')); d = ImageDraw.Draw(m); c = N / 2 - .5
p = lambda v, r: (c + math.cos(math.radians(135 + v / 300 * 270)) * r, c + math.sin(math.radians(135 + v / 300 * 270)) * r)
for v in range(0, 301, 20): d.line([p(v, 29), p(v, 20 if v % 100 == 0 else 24)], fill=h('2a2438'), width=2)
for v in range(95, 145, 3): d.ellipse([p(v, 16)[0] - 1, p(v, 16)[1] - 1, p(v, 16)[0] + 1, p(v, 16)[1] + 1], fill=h('5fa455'))
d.line([p(150, 5), p(0, 20)], fill=h('d1495b'), width=3); d.ellipse((c - 4, c - 4, c + 4, c + 4), fill=h('2a2438'))
m.save(A + '/mostrador.png')
