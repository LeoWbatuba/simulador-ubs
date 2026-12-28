# Texturas da UBS em 3D: placas, porta de vidro, cartazes, guichê da farmácia, prateleiras. Grava arte/hall/*.png, a 80 pontos por metro.
import os, random
from PIL import Image, ImageDraw, ImageFont
RAIZ=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..')
g={}; f=open(os.path.join(RAIZ,'ferramentas','draw.py'),encoding='utf-8').read(); exec(f[:f.index('c=C(W,H)')],g)
P,C=g['P'],g['C']; random.seed(23); SAIDA=os.path.join(RAIZ,'arte','hall'); os.makedirs(SAIDA,exist_ok=True)
FONTE=lambda n: ImageFont.truetype(os.path.join(RAIZ,'arte','fonte.woff2'),n)
def texto(c,t,y,cor,n=16,x=None): # sem suavizar, para continuar ponto a ponto
    d=ImageDraw.Draw(c.i); d.fontmode='1'; l=d.textlength(t,font=FONTE(n)); d.text(((c.w-l)//2 if x is None else x,y),t,font=FONTE(n),fill=P[cor]); c.p=c.i.load()
def salvar(c,n): c.i.save(os.path.join(SAIDA,n+'.png'))
CORACAO=['.aa.aa.','aaaaaaa','aaaaaaa','.aaaaa.','..aaa..','...a...']; GOTA=['...a...','..aaa..','.aabaa.','.abaaa.','.aaaaa.','..aaa..']; SERINGA=['......aa','...bba..','..bwwb..','.bwwb...','.bbb....','a.......']
def grande(c,x,y,des,chave,k):
    for j,l in enumerate(des):
        for i,ch in enumerate(l):
            if ch in chave: c.r(x+i*k,y+j*k,k,k,chave[ch])
# placas sobre as portas: um símbolo grande, para reconhecer de longe, e o nome
UM=['.aa.','aaa.','.aa.','.aa.','.aa.','aaaa']; DOIS=['aaa.','...a','..aa','.aa.','aa..','aaaa']; CRUZ=['..aa..','..aa..','aaaaaa','aaaaaa','..aa..','..aa..']
PILULA=['..aaaa','.aaaaa','aabaaa','abbbaa','bbbbb.','bbbb..']; WC=['a...a.','a...a.','a.a.a.','a.a.a.','.a.a..','.a.a..']; FALA=['aaaaaa','a.aa.a','aaaaaa','aaaaaa','.aa...','.a....']
for nome,t,des in (('consultorio_1','CONSULTÓRIO 1',UM),('consultorio_2','CONSULTÓRIO 2',DOIS),('enfermagem','ENFERMAGEM',CRUZ),('vacinas','VACINAS',SERINGA),('banheiro','BANHEIRO',WC),('farmacia','FARMÁCIA',PILULA),('recepcao','RECEPÇÃO',FALA)):
    c=C(128,26); c.box(0,0,128,26,'teal',hi='dado3',lo='teal2'); c.box(2,2,24,22,'pap',o='teal2'); k=3 if len(des[0])<8 else 2
    grande(c,14-len(des[0])*k//2,13-len(des)*k//2,des,{'a':'teal2','b':'teal','w':'teal2'},k); d=ImageDraw.Draw(c.i); l=int(d.textlength(t,font=FONTE(16))); texto(c,t,6,'pap',x=27+(99-l)//2); salvar(c,'placa_'+nome)
# porta de vidro da entrada: folha de 1 m x 2,1 m
def folha(aberto):
    c=C(80,168); c.box(0,0,80,168,'gr2',hi='gr'); c.box(5,5,70,158,'sky'); c.r(6,6,68,50,'sky2')
    for x,y,w in ((12,20,24),(44,30,20)): c.r(x,y,w,5,'wh')
    for x,y,w,hh,k in ((6,78,26,48,'terra'),(34,66,22,60,'yel'),(57,84,17,42,'bluh')):
        c.r(x,y,w,hh,k); c.r(x,y,w,4,'terra2'); c.r(x+4,y+12,6,8,'scr'); c.r(x+w-10,y+12,6,8,'scr'); c.r(x+w//2-4,y+hh-16,8,16,'wd3')
    for x in range(6,74):
        k=(x*7)%6+(x*3)%5; c.r(x,122-k,1,12+k,'leaf2'); c.r(x,122-k,1,4,'leaf' if x%3 else 'leafh')
    c.r(6,132,68,30,'fl2'); c.r(6,132,68,2,'fl3'); c.r(6,146,68,1,'fl3')
    for a in range(40): c.px(16+a//2,70-a,'wh'); c.px(17+a//2,70-a,'wh')
    c.r(5,96,70,3,'gr'); c.r(66,84,5,30,'gr3'); c.r(67,85,1,28,'gr')
    if not aberto: c.box(16,38,48,22,'red',o='ink',hi='pk'); texto(c,'FECHADO',42,'wh',x=16)
    return c
salvar(folha(True),'vidro'); salvar(folha(False),'vidro_fechado')
# frente do balcão, 232x84
c=C(232,84); c.r(0,0,232,84,'teal'); c.r(0,0,232,2,'dado3'); c.r(0,78,232,6,'base')
for x in range(0,232,29): c.r(x,2,1,76,'teal2'); c.r(x+1,2,1,76,'dado2')
c.box(92,20,48,40,'pap',lo='gr'); c.r(112,26,8,28,'leaf2'); c.r(102,36,28,8,'leaf2'); c.r(112,26,2,28,'leaf'); c.r(102,36,28,2,'leaf'); salvar(c,'balcao')
# prontuários na estante atrás da recepção, 160x96
c=C(160,96); c.box(0,0,160,96,'gr3',hi='gr2'); 
for sy in (6,36,66):
    c.r(3,sy,154,26,'ink2'); x=4
    while x<152:
        w=random.choice([3,4,4,5]); hh=random.choice([20,22,23]); k=random.choice(['yel','yel2','pap','terra','wdh','bluh','dado3'])
        c.r(x,sy+26-hh,w,hh,k); c.r(x+w-1,sy+26-hh,1,hh,'ink2'); c.r(x,sy+30-hh,w-1,3,random.choice(['red','blu','wh','leaf'])); x+=w+random.choice([0,0,0,2])
    c.r(2,sy+26,156,3,'gr')
salvar(c,'prontuarios')
# televisão, 88x52
c=C(88,52); c.box(0,0,88,52,'ink'); c.r(3,3,82,44,'blu2'); c.r(3,3,82,12,'yel'); texto(c,'VACINE-SE',1,'ink2'); grande(c,10,20,SERINGA,{'a':'gr','b':'bluh','w':'wh'},3)
for y,w in ((22,38),(28,30),(34,36)): c.r(42,y,w,2,'wh')
c.r(42,40,24,4,'red'); c.px(82,49,'scr2'); salvar(c,'tv')
# guichê da farmácia, 240x104
c=C(240,104); c.box(0,0,240,104,'gr',hi='wh'); c.r(6,6,228,92,'scr')
for sy in (34,64,94):
    c.r(6,sy,228,3,'gr2'); x=9
    while x<222:
        w=random.choice([6,7,8,10]); hh=random.choice([10,14,17,20]); k=random.choice(['wh','red','blu','yel','teal','pk','pap','bluh','leaf']); c.box(x,sy-hh,w,hh,k); c.r(x+1,sy-hh+4,w-2,3,'gr2' if k in ('wh','pap') else 'wh'); x+=w+random.choice([1,1,2,6])
c.r(118,0,4,104,'gr'); c.r(121,0,1,104,'gr2'); salvar(c,'farmacia')
# cartazes 52x72
def cartaz(nome,cor,titulo,des,chave,cortit='wh'):
    c=C(52,72); c.box(0,0,52,72,'pap',lo='gr'); c.r(1,1,50,16,cor); texto(c,titulo,1,cortit); grande(c,12 if len(des[0])==7 else 10,22,des,chave,4)
    for y,w in ((50,38),(54,34),(58,38)): c.r(7,y,w,1,'gr2')
    c.r(12,63,28,5,cor); salvar(c,nome)
cartaz('cartaz_pressao','red','PRESSÃO',CORACAO,{'a':'red'}); cartaz('cartaz_vacina','blu','VACINA',SERINGA,{'a':'gr3','b':'blu2','w':'wh'}); cartaz('cartaz_glicemia','yel2','GLICOSE',GOTA,{'a':'red','b':'pk'}); cartaz('cartaz_dengue','leaf2','DENGUE',['a.....a','.a.a.a.','..aba..','aabbbaa','..aba..','.a.b.a.','a..b..a'],{'a':'ink','b':'gr3'})
# mural 104x64
c=C(104,64); c.box(0,0,104,64,'wd',hi='wdh',lo='wd2'); c.r(4,4,96,56,'wdh')
for x,y,w,hh,k in ((8,8,22,18,'pap'),(36,6,18,24,'sky2'),(60,9,20,15,'yel'),(8,34,30,18,'dado3'),(46,36,18,16,'pap'),(70,30,18,24,'pk'),(84,8,12,16,'pap')):
    c.r(x+1,y+1,w,hh,'wd2'); c.r(x,y,w,hh,k); c.r(x+w//2,y,2,2,'red')
    for l in range(y+5,y+hh-2,4): c.r(x+3,l,w-6-(l*3)%5,1,'gr2')
salvar(c,'mural')
# totem de senhas: tela, 36x28
c=C(36,28); c.box(0,0,36,28,'ink'); c.r(2,2,32,24,'scr'); texto(c,'SENHA',0,'scr2'); c.r(6,16,24,8,'teal'); c.r(10,19,16,2,'wh'); salvar(c,'senha')
# planta, 64x100, em dois planos cruzados
c=C(64,100); c.box(18,70,28,30,'terra',lo='terra2'); c.box(15,66,34,8,'terra',lo='terra2')
for a,(cx,cy,w,hh) in enumerate(((32,34,9,34),(18,40,8,26),(46,40,8,26),(10,52,8,16),(54,52,8,16),(26,22,7,20),(39,22,7,20))):
    for y in range(-hh,hh+1):
        for x in range(-w,w+1):
            if (x/w)**2+(y/hh)**2<=1 and cy+y<67: c.px(cx+x,cy+y,'leaf2' if x>w*.3 or y>hh*.6 else 'leafh' if x<-w*.4 else 'leaf')
    c.r(cx,max(0,cy-hh+4),1,min(hh*2-6,66-cy+hh-4),'leaf2')
salvar(c,'planta')
# relógio de parede 32x32
c=C(32,32)
for y in range(32):
    for x in range(32):
        d=((x-15.5)**2+(y-15.5)**2)**.5
        if d<=15.5: c.px(x,y,'ink' if d>13.6 else 'wh')
for x,y in ((15,3),(15,27),(3,15),(27,15)): c.r(x,y,2,2,'ink2')
salvar(c,'relogio')
# assento e encosto de plástico, 40x40
c=C(40,40); c.r(0,0,40,40,'blu'); c.r(0,0,40,3,'bluh'); c.r(0,36,40,4,'blu2'); c.r(6,12,28,2,'blu2'); c.r(6,18,28,2,'blu2'); c.r(6,24,28,2,'blu2'); salvar(c,'plastico')
# piso com a faixa-guia, 64x64
c=C(64,64); c.i.paste(Image.open(os.path.join(RAIZ,'arte','piso.png'))); c.p=c.i.load(); c.r(0,26,64,12,'dado'); c.r(0,26,64,1,'dado3'); c.r(0,37,64,1,'dado2'); salvar(c,'faixa')
# luminária 80x20
c=C(80,20); c.box(0,0,80,20,'gr',o='gr2'); c.r(3,3,74,6,'wh'); c.r(3,11,74,6,'wh'); salvar(c,'luminaria')
