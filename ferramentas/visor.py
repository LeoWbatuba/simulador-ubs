# Os algarismos do visor da balança, de sete traços, e as unidades: 0123456789, kg m. Cada algarismo ocupa 8x13.
import os
from PIL import Image, ImageDraw
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'arte')
TINTA = (42, 50, 38, 255)
#       a cima, b direita alta, c direita baixa, d baixo, e esquerda baixa, f esquerda alta, g meio
TRACOS = {'a': (1, 0, 5, 1), 'b': (5, 1, 6, 5), 'c': (5, 7, 6, 11), 'd': (1, 11, 5, 12), 'e': (0, 7, 1, 11), 'f': (0, 1, 1, 5), 'g': (1, 5, 5, 6)}
ACESOS = ['abcdef', 'bc', 'abged', 'abgcd', 'fgbc', 'afgcd', 'afgedc', 'abc', 'abcdefg', 'abcdfg']
UNIDADES = {'kg': ['#...........', '#...........', '#..#..####..', '#.#..#..#...', '##...#..#...', '#.#...###...', '#..#....#...', '......##....'],
            'm': ['', '', '##.##.......', '#.#.#.......', '#.#.#.......', '#.#.#.......', '#.#.#.......', '']}
im = Image.new('RGBA', (11 * 8 + 28, 13), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
for n, quais in enumerate(ACESOS):
    for t in quais:
        x0, y0, x1, y1 = TRACOS[t]; d.rectangle((n * 8 + x0, y0, n * 8 + x1, y1), fill=TINTA)
d.rectangle((80, 11, 81, 12), fill=TINTA)
for k, nome in enumerate(('kg', 'm')):
    for y, linha in enumerate(UNIDADES[nome]):
        for x, c in enumerate(linha):
            if c == '#': im.putpixel((88 + k * 14 + 1 + x, 5 + y), TINTA)
im.save(A + '/visor.png')
