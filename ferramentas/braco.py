# O braço da medida da pressão, em camadas: a pele é cinza-clara e o jogo a tinge com a cor de cada pessoa.
import os
from PIL import Image, ImageDraw
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'arte', 'braco')
os.makedirs(A, exist_ok=True)
h = lambda s: tuple(int(s[i:i+2], 16) for i in (0, 2, 4)) + (255,)
W, H = 158, 52
INK, LUZ, MEIO, SOMBRA = h('2a2438'), h('ffffff'), h('e9e9ee'), h('bdb9c6')
def nova(): m = Image.new('RGBA', (W, H)); return m, ImageDraw.Draw(m)

def contorno(m): # um pixel de tinta em volta do que foi pintado
    p = m.load(); fora = []
    for y in range(H):
        for x in range(W):
            if p[x, y][3] == 0 and any(0 <= x+i < W and 0 <= y+j < H and p[x+i, y+j][3] and p[x+i, y+j] != INK for i, j in ((1,0),(-1,0),(0,1),(0,-1))): fora.append((x, y))
    for q in fora: p[q] = INK

# braço: ombro à esquerda, palma para cima à direita
cima = [(0, 9), (30, 8), (58, 11), (76, 15), (92, 14), (112, 18), (126, 20)]
baixo = [(126, 34), (112, 37), (94, 41), (78, 39), (58, 43), (30, 46), (0, 46)]
m, d = nova()
d.polygon(cima + baixo, fill=MEIO)
d.polygon([(124, 20), (134, 17), (142, 18), (142, 35), (134, 37), (124, 34)], fill=MEIO)           # palma
for y, fim in ((19, 152), (23, 155), (27, 155), (31, 152)): d.rectangle([140, y, fim, y + 2], fill=MEIO) # dedos
for y in (22, 26, 30): d.line([(141, y), (152, y)], fill=INK)
d.polygon([(126, 34), (134, 37), (143, 42), (140, 45), (130, 42)], fill=MEIO)                        # polegar
mancha = m.copy()
d.line([(0, 12), (30, 11), (58, 14), (76, 18), (92, 17), (112, 21), (128, 22)], fill=LUZ, width=3)
d.line([(0, 43), (30, 43), (58, 40), (78, 36), (94, 38), (112, 34), (128, 32)], fill=SOMBRA, width=4)
m.putalpha(mancha.getchannel('A'))  # luz e sombra não passam do contorno
d = ImageDraw.Draw(m)
d.line([(77, 21), (79, 26), (78, 31)], fill=SOMBRA)                                                   # dobra do cotovelo
d.line([(122, 24), (123, 30)], fill=SOMBRA); d.line([(131, 24), (136, 29)], fill=SOMBRA)
contorno(m); m.save(A + '/pele.png')

# manguito: três larguras, com a marca da artéria e a mangueira
for nome, x0, x1, cor, clara, escura in (('pequeno', 34, 58, '7d5a9c', 'a07fc0', '5d4180'), ('adulto', 28, 62, '4f86c6', '86b7e6', '3a639f'), ('grande', 21, 65, '3a9c96', '8fcbbd', '2b7377')):
    m, d = nova()
    d.rounded_rectangle([x0, 5, x1, 48], 3, fill=h(cor))
    d.rectangle([x0 + 2, 6, x1 - 2, 9], fill=h(clara)); d.rectangle([x0 + 2, 43, x1 - 2, 47], fill=h(escura))
    for x in range(x0 + 5, x1 - 2, 6): d.line([(x, 12), (x, 41)], fill=h(escura) if (x - x0) % 12 == 5 else h(clara))
    d.rectangle([x0 + 4, 20, x1 - 4, 31], fill=h('f7f7f2')); d.polygon([(x1 - 9, 22), (x1 - 5, 25), (x1 - 9, 28)], fill=h('d1495b')); d.line([(x0 + 7, 25), (x1 - 9, 25)], fill=h('d1495b'))
    contorno(m)
    d.line([(x0 + 8, 48), (x0 + 8, 51)], fill=INK, width=3)
    m.save(A + '/manguito_%s.png' % nome)

# campânula na dobra do cotovelo, com o tubo subindo
m, d = nova()
d.line([(80, 26), (84, 12), (94, 4), (108, 0)], fill=INK, width=5); d.line([(80, 26), (84, 12), (94, 4), (108, 0)], fill=h('9c2f45'), width=3)
d.ellipse([71, 20, 87, 34], fill=INK); d.ellipse([72, 21, 86, 33], fill=h('c9d0d6')); d.ellipse([75, 23, 83, 30], fill=h('f7f7f2')); d.point([(77, 25), (78, 24)], fill=LUZ)
m.save(A + '/estetoscopio.png')

# dois dedos seus no punho
m, d = nova()
for x in (108, 115):
    d.rounded_rectangle([x, 0, x + 6, 27], 3, fill=h('f3ece2')); d.rectangle([x + 4, 0, x + 6, 24], fill=h('cdc6ba')); d.rectangle([x + 1, 21, x + 4, 25], fill=h('ffffff'))
contorno(m); m.save(A + '/dedos.png')

# fita métrica em volta do braço
m, d = nova()
d.rectangle([44, 6, 51, 47], fill=h('f2c14e'))
for y in range(9, 46, 4): d.line([(44, y), (47 if y % 8 else 49, y)], fill=INK)
contorno(m); m.save(A + '/fita.png')
