# Desenha a UBS vista de cima: fundo (piso e parede), móveis separados e personagens.
# Grava arte/ubs/*.png e dados/unidade.json, com posição, base (para a ordem de desenho) e área sólida.
import json, os, random, re
from PIL import Image
RAIZ = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
fonte = open(os.path.join(RAIZ, 'ferramentas', 'draw.py')).read()
g = {}
exec(fonte[:fonte.index('c=C(W,H)')], g)                                   # paleta e tela C
P, C = g['P'], g['C']
random.seed(11)
W, H, PAREDE = 640, 352, 62
SAIDA = os.path.join(RAIZ, 'arte', 'ubs')
moveis = []

def guardar(c, nome): c.i.save(os.path.join(SAIDA, nome + '.png'))
def movel(nome, x, y, base, solido=None): moveis.append(dict(nome=nome, x=x, y=y, base=base, solido=solido))

# ---------- fundo
c = C(W, H)
for y in range(PAREDE, H):
    for x in range(W):
        t = ((x // 16) + ((y - PAREDE) // 16)) % 2
        c.px(x, y, 'fl' if t else 'fl2')
        if x % 16 == 0 or (y - PAREDE) % 16 == 0: c.px(x, y, 'fl2' if t else 'fl3')
for _ in range(1300): c.px(random.randrange(W), random.randrange(PAREDE + 2, H), random.choice(['flh', 'fl3', 'flh']))
# faixa-guia do corredor
for x in range(12, W - 12): 
    for y, k in ((104, 'dado3'), (105, 'dado'), (106, 'dado'), (107, 'dado2')): c.px(x, y, k)
# parede do fundo
c.r(0, 0, W, PAREDE, 'wall'); c.r(0, 0, W, 5, 'ink2'); c.r(0, 5, W, 2, 'wall2')
c.r(0, 33, W, 1, 'dado3'); c.r(0, 34, W, 24, 'dado'); c.r(0, 34, W, 1, 'dado2')
for x in range(0, W, 16): c.r(x, 36, 1, 22, 'dado2')
c.r(0, 57, W, 1, 'dado2'); c.r(0, 58, W, 4, 'base'); c.r(0, 58, W, 1, 'dado3'); c.r(0, 62, W, 3, 'fl3')

def porta(x):
    c.shade(x + 2, 62, 34, 5)
    c.box(x, 14, 36, 49, 'wd2'); c.box(x + 3, 17, 30, 46, 'wd', hi='wdh'); c.r(x + 4, 18, 1, 44, 'wdh'); c.r(x + 31, 18, 1, 44, 'wd2')
    c.box(x + 9, 21, 18, 12, 'sky', hi='sky2'); c.m(x + 11, 23, ['..a', '.a.', 'a..'], {'a': 'wh'})
    c.r(x + 8, 39, 20, 1, 'wd2'); c.r(x + 8, 39, 1, 17, 'wd2'); c.r(x + 27, 39, 1, 17, 'wdh'); c.r(x + 8, 56, 20, 1, 'wdh')
    c.box(x + 27, 36, 4, 5, 'yel', lo='yel2')
def placa(x, k='teal', w=60): c.box(x, 5, w, 10, k, hi='dado3' if k == 'teal' else None)
def cartaz(x, k, desenho, chave):
    c.box(x, 18, 18, 22, 'pap', lo='gr'); c.r(x + 1, 19, 16, 3, k); c.m(x + 5, 25, desenho, chave)
    c.r(x + 3, 35, 12, 1, 'gr2'); c.r(x + 3, 37, 8, 1, 'gr2')

CORACAO = ['.aa.aa.', 'aaaaaaa', 'aaaaaaa', '.aaaaa.', '..aaa..', '...a...']
SERINGA = ['......aa', '...bba..', '..bwwb..', '.bwwb...', '.bbb....', 'a.......']
GOTA = ['...a...', '..aaa..', '.aabaa.', '.abaaa.', '.aaaaa.', '..aaa..']
PORTAS = [('Consultório 1', 24), ('Consultório 2', 120), ('Enfermagem', 216), ('Vacinas', 312), ('Banheiro', 580)]
for _, x in PORTAS: porta(x); placa(x - 12)
cartaz(82, 'red', CORACAO, {'a': 'red'}); cartaz(178, 'blu', SERINGA, {'a': 'gr3', 'b': 'blu2', 'w': 'wh'})
cartaz(274, 'yel', GOTA, {'a': 'red', 'b': 'pk'})
# mural de avisos
c.box(360, 17, 40, 25, 'wd', o='ink', hi='wdh'); c.r(362, 19, 36, 21, 'wdh')
for x, y, w, h_, k in ((364, 21, 9, 8, 'pap'), (376, 20, 8, 10, 'sky2'), (387, 22, 9, 7, 'yel'), (365, 32, 12, 6, 'dado3'), (381, 33, 7, 5, 'pap'), (390, 32, 6, 7, 'pk')):
    c.r(x, y, w, h_, k); c.px(x + w // 2, y, 'red'); c.r(x + 1, y + 3, w - 3, 1, 'gr2')
# farmácia: guichê aberto com prateleiras
placa(436); c.shade(414, 62, 112, 6)
c.box(412, 16, 112, 30, 'gr', hi='wh'); c.box(415, 19, 106, 26, 'scr')
for sy in (28, 37):
    c.r(416, sy, 104, 1, 'gr2'); x = 418
    while x < 514:
        w = random.choice([3, 4, 5]); hh = random.choice([4, 5, 6]); k = random.choice(['wh', 'red', 'blu', 'yel', 'teal', 'pk', 'pap', 'bluh'])
        c.r(x, sy - hh, w, hh, k); c.r(x, sy - hh + 2, w, 1, 'gr2' if k in ('wh', 'pap') else 'wh'); x += w + random.choice([1, 1, 2, 5])
c.box(408, 44, 120, 8, 'wdh', hi='wh', lo='wd2'); c.box(410, 51, 116, 14, 'wd', hi='wdh', lo='wd2')
for x in (438, 467, 496): c.r(x, 53, 1, 10, 'wd2')
# bebedouro e álcool em gel entre a farmácia e o banheiro
c.shade(548, 62, 20, 5); c.box(546, 34, 20, 31, 'st', hi='wh'); c.box(548, 30, 16, 8, 'gr', hi='wh'); c.r(551, 33, 10, 2, 'gr3'); c.r(555, 26, 2, 5, 'gr2'); c.r(557, 26, 3, 1, 'gr2'); c.r(550, 45, 12, 1, 'gr2'); c.r(550, 48, 12, 1, 'gr2')
# paredes laterais e de baixo, com a entrada de vidro no meio
c.r(0, PAREDE, 6, H, 'ink2'); c.r(6, PAREDE, 2, H, 'wall2'); c.r(W - 6, PAREDE, 6, H, 'ink2'); c.r(W - 8, PAREDE, 2, H, 'wall2')
for a, b in ((0, 276), (364, W)):
    c.r(a, H - 16, b - a, 16, 'ink2'); c.r(a, H - 18, b - a, 2, 'wall'); c.r(a, H - 16, b - a, 1, 'ink')
c.r(276, H - 14, 88, 14, 'fl3')
for x in range(276, 364, 8): c.r(x, H - 14, 1, 14, 'shad')
for x in (276, 361): c.r(x, H - 26, 3, 26, 'ink'); c.r(x + 1, H - 25, 1, 24, 'gr2')
c.box(292, H - 36, 56, 17, 'teal2', hi='teal'); 
for x in range(296, 344, 4): c.r(x, H - 32, 1, 9, 'teal')
# luz da entrada no piso
claro = {P['fl']: 'flh', P['fl2']: 'fl', P['fl3']: 'fl2'}
for y in range(236, H - 36):
    rec = (H - 36 - y) // 3
    for x in range(284 + rec, 356 - rec):
        if (x - 284) % 36 < 32 and c.p[x, y] in claro: c.p[x, y] = P[claro[c.p[x, y]]]
# sombras fixas dos móveis
c.shade(50, 206, 150, 12)
for y in (178, 226, 274): c.shade(404, y + 14, 178, 6)
guardar(c, 'fundo')

# ---------- móveis
b = C(148, 60)                                                             # balcão da recepção
b.box(0, 14, 148, 14, 'wdh', hi='wh', lo='wd2'); b.box(2, 27, 144, 32, 'teal', hi='dado3', lo='teal2')
for x in range(18, 144, 18): b.r(x, 29, 1, 28, 'teal2')
b.box(50, 33, 48, 16, 'pap', lo='gr'); b.r(72, 36, 4, 10, 'leaf2'); b.r(69, 39, 10, 4, 'leaf2')
b.box(14, 0, 26, 18, 'gr', hi='wh', lo='gr2'); b.box(17, 3, 20, 11, 'gr2'); b.box(22, 17, 10, 4, 'gr2')
b.box(104, 10, 15, 9, 'pap', lo='gr'); b.r(106, 13, 10, 1, 'gr2'); b.r(106, 15, 7, 1, 'gr2')
b.box(124, 7, 8, 11, 'dado3', hi='wh'); b.r(126, 4, 3, 3, 'gr3')
guardar(b, 'balcao'); movel('balcao', 48, 156, 214, [48, 184, 148, 32])

a = C(176, 28)                                                             # fileira de cadeiras
for k in range(8):
    x = k * 22; a.box(x, 0, 20, 14, 'blu', hi='bluh', lo='blu2'); a.r(x + 3, 4, 14, 1, 'blu2'); a.box(x, 13, 20, 8, 'blu2', hi='blu'); 
a.r(4, 21, 168, 2, 'gr3')
for x in (6, 60, 114, 166): a.r(x, 21, 3, 7, 'ink'); a.r(x + 1, 22, 1, 5, 'gr2')
guardar(a, 'cadeiras')
for y in (170, 218, 266): movel('cadeiras', 402, y, y + 12, [402, y + 10, 176, 18])

p = C(30, 44)                                                              # planta
p.box(6, 26, 18, 17, 'terra', lo='terra2'); p.r(5, 26, 20, 3, 'terra'); p.r(5, 29, 20, 1, 'terra2')
for cx, cy, r in ((15, 14, 9), (8, 19, 7), (22, 19, 7), (15, 6, 6)):
    for y in range(-r, r + 1):
        for x in range(-r, r + 1):
            d = x * x + y * y
            if d <= r * r: p.px(cx + x, cy + y, 'leaf2' if d > r * r * .72 or y > r * .3 else 'leaf' if x + y > -r * .4 else 'leafh')
for x, y in ((12, 12), (18, 16), (7, 17), (23, 17), (15, 6)): p.r(x, y, 1, 4, 'leaf2')
guardar(p, 'planta')
for x, y in ((12, 286), (598, 286), (598, 132)): movel('planta', x, y, y + 42, [x + 5, y + 34, 20, 9])

t = C(24, 46)                                                              # totem de senhas
t.box(3, 0, 18, 26, 'blu2', hi='blu'); t.box(6, 4, 12, 9, 'scr'); t.r(8, 7, 8, 1, 'scr2'); t.r(8, 9, 5, 1, 'bluh'); t.box(8, 16, 8, 4, 'ink2'); t.r(9, 18, 6, 5, 'pap')
t.box(8, 25, 8, 16, 'gr2', hi='gr'); t.box(2, 40, 20, 5, 'gr3', hi='gr'); guardar(t, 'totem'); movel('totem', 214, 172, 216, [215, 208, 22, 9])

m = C(44, 34)                                                              # cantinho das crianças
m.box(0, 8, 44, 25, 'puh', hi='pk', lo='pu'); m.box(16, 6, 16, 13, 'yel', hi='pap', lo='yel2'); m.r(18, 18, 2, 6, 'yel2'); m.r(28, 18, 2, 6, 'yel2')
for x, y, k in ((4, 22, 'red'), (10, 25, 'blu'), (6, 14, 'leaf'), (35, 24, 'terra')): m.box(x, y, 6, 6, k)
m.box(20, 3, 6, 6, 'pk'); guardar(m, 'criancas'); movel('criancas', 340, 128, 150, [354, 138, 20, 12])

# ---------- personagens: colunas parado, passo, parado, passo; linhas de frente, de costas, de lado
def pessoa(pele, cabelo, roupa, papel, vista, passo):
    s, s2, sh = pele; hr, hr2 = cabelo; r, r2, rh = roupa; o = C(24, 40); y0 = 1 if passo % 2 else 0
    leg, leg2 = ('blu2', 'ink2') if papel == 'medico' else ('ink2', 'ink')
    e, d = {0: (0, 0), 1: (3, 0), 2: (0, 0), 3: (0, 3)}[passo]
    if vista == 'lado':
        for dx, lev, k in ((-3 if passo == 1 else 3 if passo == 3 else 0, 0, leg2), (3 if passo == 1 else -3 if passo == 3 else 0, 0, leg)):
            o.box(9 + dx, 29, 6, 9, k); o.r(9 + dx, 36, 8, 3, 'ink'); o.r(10 + dx, 36, 5, 1, 'gr3')
    else:
        for x, lev in ((6, e), (12, d)): o.box(x, 29, 6, 9 - lev, leg); o.r(x, 36 - lev, 6, 3, 'ink'); o.r(x + 1, 36 - lev, 3, 1, 'gr3')
    y = 18 + y0
    if vista == 'lado':
        o.box(6, y, 12, 13, r, hi=rh, lo=r2); o.r(7, y + 2, 3, 9, r2)
        br = {0: 0, 1: -2, 2: 0, 3: 2}[passo]
        if papel == 'medico': o.r(15, y + 1, 2, 11, 'teal'); o.r(12, y, 2, 6, 'ink2')
        o.box(10 + br, y + 2, 5, 10, r, hi=rh, lo=r2); o.r(11 + br, y + 10, 3, 2, s)
    else:
        o.box(4, y, 16, 13, r, hi=rh, lo=r2); be, bd = (1 if passo == 1 else 0), (1 if passo == 3 else 0)
        o.box(2, y + 1 - be, 4, 11, r, hi=rh); o.box(18, y + 1 - bd, 4, 11, r2, hi=r); o.r(3, y + 9 - be, 2, 2, s); o.r(19, y + 9 - bd, 2, 2, s2); o.r(15, y + 2, 3, 9, r2)
        if papel == 'medico' and vista == 'frente':
            o.r(10, y + 1, 4, 11, 'teal'); o.r(10, y + 1, 1, 11, 'gr'); o.r(13, y + 1, 1, 11, 'gr2'); o.r(8, y + 1, 1, 5, 'ink2'); o.r(15, y + 1, 1, 4, 'ink2'); o.r(8, y + 6, 2, 2, 'gr3'); o.r(5, y + 7, 3, 3, 'gr')
        if papel == 'medico' and vista == 'costas': o.r(11, y + 6, 1, 6, 'gr2'); o.r(8, y, 8, 1, 'ink2')
        if vista == 'frente': o.r(10, y, 4, 2, s2)
    y = 3 + y0
    o.box(4, y, 16, 15, s)
    for xx, yy in ((4, y + 13), (5, y + 14), (18, y + 14), (19, y + 13)): o.p[xx, yy] = (0, 0, 0, 0)
    o.r(5, y + 13, 2, 1, 'ink'); o.r(17, y + 13, 2, 1, 'ink'); o.r(5, y + 1, 14, 1, sh)
    if vista == 'frente':
        o.r(17, y + 3, 2, 11, s2); o.r(7, y + 13, 10, 1, s2); o.r(3, y + 8, 2, 3, s); o.r(19, y + 8, 2, 3, s2)
        for x in (8, 14): o.r(x, y + 7, 2, 3, 'ink'); o.px(x, y + 7, 'wh')
        o.r(11, y + 9, 2, 1, s2); o.r(10, y + 11, 4, 1, 'red2')
        o.r(4, y - 2, 16, 6, 'ink'); o.r(5, y - 1, 14, 5, hr); o.r(6, y - 1, 8, 1, hr2); o.r(5, y + 4, 3, 2, hr); o.r(16, y + 4, 3, 2, hr); o.r(6, y + 1, 4, 1, hr2)
    elif vista == 'costas':
        o.r(4, y - 2, 16, 14, 'ink'); o.r(5, y - 1, 14, 12, hr); o.r(6, y, 8, 1, hr2); o.r(7, y + 3, 5, 1, hr2); o.r(9, y + 7, 7, 1, hr2); o.r(3, y + 7, 2, 3, s); o.r(19, y + 7, 2, 3, s2)
    else:
        o.r(19, y + 8, 2, 2, s); o.r(15, y + 7, 2, 3, 'ink'); o.px(16, y + 7, 'wh'); o.r(15, y + 11, 3, 1, 'red2'); o.r(8, y + 13, 9, 1, s2)
        o.r(4, y - 2, 16, 6, 'ink'); o.r(5, y - 1, 14, 5, hr); o.r(4, y + 3, 8, 7, 'ink'); o.r(5, y + 3, 6, 6, hr); o.r(9, y + 7, 3, 3, s); o.r(9, y - 1, 8, 1, hr2); o.r(6, y + 2, 5, 1, hr2)
    return o.i
A, B, D = ('sd', 'sd2', 'sdh'), ('sk', 'sk2', 'skh'), ('skh', 'sk', 'wall')
folha = Image.new('RGBA', (96, 120))
for l, v in enumerate(('frente', 'costas', 'lado')):
    for k in range(4): folha.paste(pessoa(A, ('hair', 'hair2'), ('wh', 'gr', 'wh'), 'medico', v, k), (24 * k, 40 * l))
folha.save(os.path.join(SAIDA, 'medico.png'))
P.update({k: g['h'](v) for k, v in dict(ms='b47350', ms2='8f5440', msh='cf9068', mh='33222a', mh2='5b3d42', vs='c08a62', vs2='9a6848', vsh='d6a379', vh='5d5a60', vh2='8d8a90', vb='7fa9d4', vb2='5f88b5', vbh='a3c6e6',
                                         ls='7f4f38', ls2='63392a', lsh='99664a', lh='d9d6d2', lh2='f3f1ee', lb='9a5a5f', lb2='7a4349', lbh='b87a7c', lv='3f6f73').items()})
# As cores de quem espera saem do retrato de cada um; aqui ficam só o cabelo e a roupa.
_f = open(os.path.join(RAIZ, 'ferramentas', 'retratos.py')).read(); _i = _f.index('PESSOAS'); _e = {}
exec(_f[_i:_f.index('\nQUADROS=')], _e)
NOVOS = {n: p for n, p in _e['PESSOAS'].items() if n not in ('marlene', 'valdir', 'lourdes')}
P.update({'%s_%s' % (n, k): g['h'](v) for n, p in NOVOS.items() for k, v in p['cor'].items()})
def feitio(n, o): # cabelo, barba e roupa de quem espera, em miniatura
    p = NOVOS[n]; k = lambda c: n + '_' + c; cab = p.get('cabelo', 'coque')
    if cab == 'coque': o.box(8, 1, 8, 9, k('h'), hi=k('hl')); [o.px(x, y, k('hl')) for x, y in ((9, 3), (13, 4), (11, 6))]
    if cab in ('chanel', 'solto'):
        fim = 21 if cab == 'chanel' else 30
        for x in (2, 19): o.box(x, 11, 3, fim - 8, k('h'), hi=k('hl'))
        if cab == 'solto': o.r(3, 28, 1, 4, k('hx')); o.r(20, 28, 1, 4, k('hx'))
    if cab == 'trancas':
        for x in (3, 18): o.box(x, 13, 3, 17, k('h')); [o.px(x + 1, y, k('hl')) for y in range(15, 29, 3)]; o.px(x + 1, 29, 'yel')
    if cab == 'rabo': o.box(19, 8, 4, 15, k('h'), hi=k('hl'))
    if cab == 'raspado': o.r(5, 14, 14, 4, k('s')); o.r(5, 14, 1, 2, k('h')); o.r(18, 14, 1, 2, k('h'))
    if cab == 'calvo': o.r(5, 9, 14, 9, k('s')); o.r(6, 10, 8, 1, k('sl')); o.r(4, 14, 2, 6, k('h')); o.r(18, 14, 2, 6, k('h'))
    if cab == 'bone': o.r(4, 4, 16, 7, 'ink'); o.r(5, 5, 14, 5, k('cap')); o.r(10, 6, 4, 2, 'wh'); o.r(3, 10, 18, 2, 'ink'); o.r(4, 10, 16, 1, k('capd'))
    if cab == 'lenco': o.r(4, 5, 16, 7, 'ink'); o.r(5, 6, 14, 5, k('lk')); [o.px(x, y, k('fl')) for x, y in ((7, 7), (11, 9), (15, 7))]; o.box(19, 10, 4, 3, k('lk'))
    if p.get('barba'): o.r(5, 21, 14, 3, k('h')); o.r(5, 19, 1, 2, k('h')); o.r(18, 19, 1, 2, k('h')); o.r(10, 22, 4, 1, k('lip'))
    if p.get('bigode'): o.r(9, 21, 6, 1, k('h'))
    if p.get('oculos'):
        for x in (7, 13): o.r(x, 17, 4, 1, 'ink2'); o.r(x, 21, 4, 1, 'ink2')
    if p.get('febre'): o.r(5, 20, 3, 1, k('ch')); o.r(16, 20, 3, 1, k('ch'))
    roupa = p.get('roupa')
    if roupa == 'time': [o.r(x, 28, 2, 9, k('v')) for x in (6, 11, 16)]
    if roupa == 'xadrez': [o.r(x, 28, 1, 9, k('v')) for x in (6, 10, 14, 18)]; [o.r(5, y, 14, 1, k('v')) for y in (30, 34)]
    if roupa == 'cardiga': o.r(10, 28, 4, 9, k('v'))
    if roupa == 'polo': o.r(9, 27, 2, 2, k('v')); o.r(13, 27, 2, 2, k('v')); o.r(14, 31, 3, 2, 'wh')
    if p.get('manchas'): [o.px(x, y, 'wh') for x, y in ((6, 29), (9, 33), (15, 30), (17, 34), (12, 35))]
    if p.get('mao_no_rosto'): o.box(2, 19, 5, 6, k('s')); o.box(1, 24, 5, 10, k('b'))
def detalhe(nome, im): # o que distingue cada paciente dos demais
    o = C(24, 44); o.i.paste(im, (0, 4)); o.p = o.i.load()
    if nome == 'espera_marlene': o.box(8, 3, 8, 7, 'mh', hi='mh2')
    if nome == 'espera_valdir': o.r(9, 21, 6, 1, 'vh'); o.r(5, 15, 1, 3, 'vh2'); o.r(18, 15, 1, 3, 'vh2')
    if nome == 'espera_lourdes':
        o.box(8, 3, 8, 7, 'lh', hi='lh2'); o.r(9, 27, 6, 9, 'lv'); o.px(10, 29, 'pk'); o.px(13, 31, 'pk'); o.px(10, 33, 'pk')
        for x in (7, 13): o.r(x, 17, 4, 1, 'ink2')
    if nome[7:] in NOVOS: feitio(nome[7:], o)
    return o.i
for nome, cor in dict(recepcao=(B, ('terra2', 'terra'), ('dado', 'dado2', 'dado3')), espera_marlene=(('ms', 'ms2', 'msh'), ('mh', 'mh2'), ('pu', 'pu2', 'puh')),
                      espera_valdir=(('vs', 'vs2', 'vsh'), ('vh', 'vh2'), ('vb', 'vb2', 'vbh')), espera_lourdes=(('ls', 'ls2', 'lsh'), ('lh', 'lh2'), ('lb', 'lb2', 'lbh')),
                      **{'espera_' + n: tuple(tuple(n + '_' + c for c in t) for t in (('s', 'sh', 'sl'), ('h', 'hl'), ('b', 'bd', 'bl'))) for n in NOVOS}).items():
    im = pessoa(*cor, 'civil', 'frente', 0)
    if nome.startswith('espera'): # sentada: pernas mais curtas
        s = Image.new('RGBA', (24, 40)); s.paste(im.crop((0, 0, 24, 31)), (0, 4)); s.paste(im.crop((0, 33, 24, 39)), (0, 34), im.crop((0, 33, 24, 39))); im = detalhe(nome, s)
    im.save(os.path.join(SAIDA, nome + '.png'))
movel('recepcao', 112, 140, 183)
lugares = [dict(nome=n, x=x + 18, y=62) for n, x in PORTAS] + [dict(nome='Farmácia', x=467, y=66), dict(nome='Recepção', x=122, y=216), dict(nome='Saída', x=320, y=330)]
placas = [dict(texto=n, x=x + 18, y=10) for n, x in PORTAS] + [dict(texto='Farmácia', x=466, y=10)]
json.dump(dict(largura=W, altura=H, solidos=[[0, 0, W, 66], [0, 0, 9, H], [W - 9, 0, 9, H], [0, H - 20, W, 20]], moveis=moveis, lugares=lugares, placas=placas),
          open(os.path.join(RAIZ, 'dados', 'unidade.json'), 'w'), ensure_ascii=False, indent=1)
