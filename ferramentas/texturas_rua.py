# Texturas da rua em frente à UBS: chão, fachadas, letreiros e a porta de vidro que deixa ver o lado de fora. Grava arte/rua/*.png.
import os, random
from PIL import Image, ImageDraw, ImageFont
RAIZ=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..')
g={}; f=open(os.path.join(RAIZ,'ferramentas','draw.py')).read(); exec(f[:f.index('c=C(W,H)')],g)
P,C=g['P'],g['C']; random.seed(31); SAIDA=os.path.join(RAIZ,'arte','rua'); os.makedirs(SAIDA,exist_ok=True)
FONTE=lambda n: ImageFont.truetype(os.path.join(RAIZ,'arte','fonte.woff2'),n)
def texto(c,t,y,cor,n=32,x=None): # sem suavizar
    d=ImageDraw.Draw(c.i); d.fontmode='1'; l=d.textlength(t,font=FONTE(n)); d.text(((c.w-l)//2 if x is None else x,y),t,font=FONTE(n),fill=P[cor]); c.p=c.i.load()
def salvar(c,n): c.i.save(os.path.join(SAIDA,n+'.png'))
def cruz(c,x,y,k,cor): c.r(x+k,y,k,3*k,cor); c.r(x,y+k,3*k,k,cor)
# chão
c=C(64,64); c.r(0,0,64,64,'ink2')
for _ in range(150): c.px(random.randrange(64),random.randrange(64),random.choice(['ink','gr3','gr3']))
salvar(c,'asfalto')
c=C(64,64); c.r(0,0,64,64,'fl2')
for x in (0,32):
    for y in (0,32): c.r(x,y,31,31,random.choice(['fl','fl2','fl'])); c.r(x+31,y,1,32,'fl3'); c.r(x,y+31,32,1,'fl3')
for _ in range(40): c.px(random.randrange(64),random.randrange(64),'fl3')
salvar(c,'calcada')
# um andar de prédio com uma janela, 72x72 (3 m); a parede é branca para receber a cor de cada prédio
c=C(72,72); c.r(0,0,72,72,'pap'); c.r(0,68,72,4,'gr'); c.box(16,14,40,40,'sky',o='gr3'); c.r(17,40,38,13,'bluh'); c.r(35,14,2,40,'gr3'); c.r(12,54,48,4,'gr2')
for a in range(16): c.px(22+a//2,34-a,'wh'); c.px(42+a//2,38-a,'wh')
salvar(c,'andar')
# janelas da UBS: a da sala de espera é furada como a porta; a do consultório é fosca, para ninguém ver a consulta
def janela(w,hh,fosca):
    c=C(w,hh); c.box(0,0,w,hh,'gr2',hi='gr')
    for x0 in (5,w//2+2):
        for y in range(5,hh-5):
            for x in range(x0,x0+w//2-7): c.p[x,y]=P[('sky2','st','sky2','wh')[(x+y*3)%4 if (x*y)%3 else 0]] if fosca else (0,0,0,0)
        for a in range(18): c.px(x0+12+a//2,34-a,'wh'); c.px(x0+13+a//2,34-a,'wh')
    c.r(w//2-5,hh//2-6,2,12,'gr3'); return c
salvar(janela(136,92,False),'vidro_janela'); salvar(janela(112,80,True),'vidro_fosco')
# térreo do hospital: portas largas de vidro, 144x72 (6 m x 3 m)
c=C(144,72); c.r(0,0,144,72,'gr'); 
for x in (4,38,72,106): c.box(x,8,33,64,'bluh',o='gr3'); c.r(x+2,10,29,22,'sky'); c.r(x+15,44,3,12,'wh')
c.r(0,0,144,7,'red'); salvar(c,'porta_hospital')
# vitrine da farmácia, 216x72 (9 m x 3 m), com a porta no meio
c=C(216,72); c.r(0,0,216,72,'wh'); c.r(0,64,216,8,'leaf2')
for x0 in (6,130):
    c.box(x0,10,80,52,'scr',o='gr3')
    for sy in (28,44,60):
        c.r(x0+2,sy,76,2,'gr2'); x=x0+4
        while x<x0+70: w=random.choice([4,5,6]); a=random.choice([7,9,12]); c.r(x,sy-a,w,a,random.choice(['wh','red','blu','yel','teal','pk','leafh'])); x+=w+random.choice([1,2,3])
c.box(90,8,36,64,'sky',o='gr3'); c.r(107,8,2,64,'gr3'); c.r(103,38,2,12,'wh'); c.r(111,38,2,12,'wh'); salvar(c,'vitrine_farmacia')
# a mesma frente, com furo no lugar dos vidros e da porta, para a farmácia em que se entra
c=C(216,72); c.r(0,0,216,72,'wh'); c.r(0,64,216,8,'leaf2')
def furo(x0,y0,w,hh):
    c.r(x0,y0,w,hh,'gr3')
    for y in range(y0+1,y0+hh-1 if y0+hh<72 else 72):
        for x in range(x0+1,x0+w-1): c.p[x,y]=(0,0,0,0)
furo(6,10,80,52); furo(130,10,80,52); furo(90,8,36,64)
for x0 in (16,140):
    for a in range(20): c.px(x0+a//2,36-a,'wh')
salvar(c,'frente_farmacia')
# vitrine da padaria, 168x72 (7 m)
c=C(168,72); c.r(0,0,168,72,'wdh'); c.r(0,64,168,8,'wd2'); c.box(6,12,100,50,'scr',o='wd3')
for sy in (36,58):
    c.r(8,sy,96,2,'wd'); 
    for x in range(12,98,11): c.r(x,sy-6,8,6,random.choice(['yel2','wdh','yel'])); c.r(x+1,sy-7,6,1,'yel')
c.box(118,8,38,64,'sky',o='wd3'); c.r(148,38,3,12,'wh'); salvar(c,'vitrine_padaria')
# casa: porta e janela, 144x72 (6 m)
c=C(144,72); c.r(0,0,144,72,'pap'); c.r(0,62,144,10,'gr2'); c.box(96,12,30,60,'wd',o='wd3',hi='wdh'); c.r(100,18,22,18,'wd2'); c.r(100,42,22,22,'wd2'); c.r(119,40,3,3,'yel')
c.box(20,16,52,32,'sky',o='wd3'); c.r(45,16,2,32,'wd3'); c.r(16,48,60,4,'gr2'); salvar(c,'casa')
# letreiros
def letreiro(nome,w,t,fundo,lo,cor='wh',cr=None):
    c=C(w,36); c.box(0,0,w,36,fundo,o='ink',lo=lo); texto(c,t,1,cor)
    if cr:
        for x in (8,w-32): cruz(c,x,6,8,cr)
    salvar(c,'letreiro_'+nome)
letreiro('hospital',360,'HOSPITAL MUNICIPAL','wh','gr','blu2','red'); letreiro('farmacia',300,'FARMÁCIA CENTRAL','leaf2','leaf','wh','wh'); letreiro('padaria',160,'PADARIA','terra2','terra','yel'); letreiro('remedios',220,'MEDICAMENTOS','leaf2','leaf','wh'); letreiro('ubs',380,'UNIDADE BÁSICA DE SAÚDE','teal2','teal')
c=C(36,36); c.box(0,0,36,36,'wh'); cruz(c,6,6,8,'leaf2'); salvar(c,'cruz')
c=C(48,20); [c.r(x,0,8,20,'red' if x//8%2 else 'wh') for x in range(0,48,8)]; salvar(c,'zebrado')
c=C(96,36)
for x,y,w,a in ((8,20,80,12),(20,10,34,14),(48,5,28,20),(2,24,92,6)): c.r(x,y,w,a,'wh')
c.r(4,30,88,2,'sky2'); salvar(c,'nuvem')
# folha da porta da UBS: só a moldura e o puxador, o resto é furo
c=C(80,168); c.box(0,0,80,168,'gr2',hi='gr')
for y in range(6,162):
    for x in range(6,74): c.p[x,y]=(0,0,0,0)
c.r(5,96,70,3,'gr'); c.r(66,84,5,30,'gr3'); c.r(67,85,1,28,'gr')
for a in range(40): c.px(16+a//2,70-a,'wh'); c.px(17+a//2,70-a,'wh')
salvar(c,'vidro')
