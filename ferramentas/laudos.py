# O que o laboratório manda: o timbre da folha e a folha dobrada que fica na bandeja, em cima da mesa.
# Grava em arte/laudos/. O texto de cada folha vem de gerador/laudos.py, e é escrito pelo jogo.
import os
from PIL import Image, ImageDraw
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'arte', 'laudos'); os.makedirs(D, exist_ok=True)
INK = (42, 36, 56, 255)
def h(c): return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) + (255,)
def contornar(im):
    o = im.copy(); a = im.load(); q = o.load(); W, H = im.size
    for y in range(H):
        for x in range(W):
            if a[x, y][3] == 0 and any(0 <= x + i < W and 0 <= y + j < H and a[x + i, y + j][3] for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))): q[x, y] = INK
    return o
def timbre(): # um microscópio e dois tubos na estante
    im = Image.new('RGBA', (34, 28)); d = ImageDraw.Draw(im)
    d.rectangle((2, 23, 17, 26), fill=h('4f9d92')); d.rectangle((3, 24, 16, 24), fill=h('8fcbbd')) # a base
    d.polygon([(12, 7), (16, 9), (16, 19), (14, 23), (11, 23), (13, 18), (13, 11), (10, 9)], fill=h('8fcbbd')) # o braço
    d.polygon([(5, 1), (10, 3), (8, 14), (4, 13)], fill=h('dfe6ea')); d.line((6, 3, 5, 12), fill=h('fffdf4')); d.rectangle((4, 13, 7, 15), fill=h('98a3b3')) # o tubo
    d.rectangle((2, 18, 11, 19), fill=h('98a3b3')) # a mesinha
    for x, c, c2 in ((21, 'd9584f', 'a83a3f'), (27, 'f5c44e', 'c98a2b')):
        d.rectangle((x, 4, x + 3, 6), fill=h('6b4f96')); d.rectangle((x, 7, x + 3, 22), fill=h('e9f3f7')); d.rectangle((x, 13, x + 3, 22), fill=h(c)); d.line((x + 3, 13, x + 3, 22), fill=h(c2)); d.line((x, 8, x, 12), fill=h('fffdf4'))
    d.rectangle((19, 17, 32, 18), fill=h('b9784a')); d.rectangle((19, 23, 32, 25), fill=h('b9784a')); d.line((19, 23, 32, 23), fill=h('d9a06a'))
    contornar(im).save(D + '/timbre.png')
def folha(): # vista de cima, na bandeja: linhas demais para ler de longe
    im = Image.new('RGBA', (40, 52), h('fffefa')); d = ImageDraw.Draw(im); d.rectangle((0, 0, 39, 51), outline=h('98a3b3'))
    d.rectangle((3, 3, 9, 9), fill=h('8fcbbd')); d.line((12, 4, 32, 4), fill=h('9c4f3f')); d.line((12, 7, 26, 7), fill=h('98a3b3')); d.line((3, 12, 36, 12), fill=h('9c4f3f'))
    for i, y in enumerate(range(16, 46, 4)): d.line((3, y, 3 + (11, 14, 9, 13)[i % 4], y), fill=h('5a6478')); d.line((20, y, 20 + (5, 4, 6)[i % 3], y), fill=h('2a2438')); d.line((29, y, 35, y), fill=h('b9c2cc'))
    im.save(D + '/folha.png')
if __name__ == '__main__': timbre(); folha()
