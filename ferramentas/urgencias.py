# A sala de enfermagem, onde se atende quem passa mal na fila: o cenário, a maca, os aparelhos, a técnica e as quatro pessoas de docs/casos/urgencias.md.
# Usa as peças de corpos.py e avental.py, mas com a roupa do corpo. Grava em arte/urgencia/: <id>.png tem quadros de 288x200, na ordem de POSES, com a pessoa respirando na segunda linha.
# As colunas são: deitado, pernas altas, meio sentado, sentado, deitado de olhos fechados e virado de lado. "_pele" é a mesma folha só com as manchas da pele, e "_mascara", com a de oxigênio: o jogo põe uma por cima da outra.
import os, sys, math, random
from PIL import Image, ImageDraw
import corpos as K, avental as A
T,C=K.T,K.C; cores=K.R_['cores']
ARTE=os.path.join(K.AQUI,'..','arte','urgencia'); LW,LH=A.LW,A.LH
h=lambda s: tuple(int(s[i:i+2],16) for i in (0,2,4))+(255,)
GENTE={
 'paulo':dict(aparencia=dict(calca='39405a',sapato='2b2838',pele='a8714e'),calcado='bota',cabelo='curto',homem=True,barba=True,suor=True,roupa='camiseta',cor=cores('a8714e','2a1f22','d98a3c')),
 'bruna':dict(aparencia=dict(calca='4a5f8a',sapato='f0ede4',pele='e2c6b0'),calcado='tenis',cabelo='rabo',suor=True,sem_joias=True,roupa='camiseta',cor=cores('e2c6b0','6a3f2a','8f7fc0')),
 'antenor':dict(aparencia=dict(calca='5a5148',sapato='4a3428',pele='c08a62'),calcado='sapato',cabelo='calvo',homem=True,bigode=True,rugas=True,suor=True,roupa='polo',cor=cores('c08a62','c9c6c2','6f8f7a',v='e6e0cf')),
 'celeste':dict(aparencia=dict(calca='6a4a6f',sapato='4a3a34',pele='7a5140'),baixo='saia',saia=.6,calcado='sapatilha',cabelo='coque',rugas=True,roupa='cardiga',cor=cores('7a5140','b9b4b0','c98a9a',v='f3ece2')),
}
TECNICA=dict(aparencia=dict(calca='2f7f86',sapato='f0ede4'),calcado='tenis',cabelo='rabo',roupa='uniforme',cor=cores('b8835c','2f2024','4fa3a8',v='dff0ee'))
# graus do tronco acima da horizontal, e das pernas: 90 é esticada na maca, mais que isso é erguida sobre o apoio
POSES=dict(deitado=(12,90),pernas_altas=(8,114),meio_sentado=(52,90),sentado=(80,90))
def vestido(p):
    p=dict(p,bracos_nus=p.get('roupa') in ('camiseta','polo')); K.pintar(p); K.vestir(p,p['aparencia']); C['curta']=p.get('roupa') in ('camiseta','polo'); p['_k']={'largo':4,'magro':-3}.get(p.get('corpo','largo' if p.get('largo') else ''),0); return p
def giro_do_tronco(torso): return (90-torso,(48,131),(A.QUADRIL[0]+2,A.QUADRIL[1]-1),(LW,LH))
def figura(p,torso,pernas,sobe=0,dorme=False):
    p=vestido(p); im=A.deitado(p,torso,sobe=sobe,pernas=pernas)
    if dorme: # olhos fechados: a pálpebra por cima do olho
        T.giro=giro_do_tronco(torso); t=T(); t.R(58,32,64,36,'s'); t.L([(58,35),(64,35)],'o'); T.giro=None; im.alpha_composite(t.i,(0,0))
    return im
def mascara(torso):
    T.giro=giro_do_tronco(torso); t=T(); C.update(ms=h('bfe3e8'),msd=h('7fb4c4'),el=h('5f9a72')); t.P([(60,41),(72,38),(76,46),(70,55),(61,55)],'ms'); t.L([(72,38),(76,46),(70,55)],'msd'); t.L([(60,46),(44,44)],'el'); t.R(73,46,77,50,'msd'); T.giro=None
    im=t.i.copy(); a=im.getchannel('A').point(lambda v: 215 if v else 0); im.putalpha(a); return im
def manchas(im,pele,semente=3): # placas só onde há pele: rosto, pescoço, braços
    rng=random.Random(semente); px=im.load(); tons={h(pele[k]) for k in ('s','sl','sh','ch')}; onde=[(x,y) for x in range(0,LW,1) for y in range(LH) if px[x,y] in tons]; o=Image.new('RGBA',(LW,LH)); q=o.load(); d=Image.new('L',(LW,LH)); e=ImageDraw.Draw(d)
    for x,y in rng.sample(onde,15): r=rng.uniform(1.6,3.8); e.ellipse((x-r,y-r*.8,x+r,y+r*.8),fill=255)
    m=d.load()
    for x,y in onde:
        if m[x,y]:
            borda=any(not m[min(LW-1,max(0,x+a)),min(LH-1,max(0,y+b))] for a,b in ((1,0),(-1,0),(0,1),(0,-1))); q[x,y]=h('c23f3f') if borda else h('e8857a')
    return o
def folhas(n,p):
    l=list(POSES.values()); n_col=len(l)+2; f,g,m=[Image.new('RGBA',(LW*n_col,LH*2)) for _ in range(3)]
    for i in (0,1):
        for k in range(n_col): # depois das poses vêm o deitado de olhos fechados e o virado de lado, de costas para quem examina
            if k<len(l): tr,pe=l[k]; im=figura(p,tr,pe,i,False)
            elif k==len(l): tr,pe=12,90; im=figura(p,tr,pe,i,True)
            else: tr=12; im=A.de_lado_esquerdo(vestido(p),16,i)
            f.paste(im,(LW*k,LH*i)); g.paste(manchas(im,p['cor']),(LW*k,LH*i))
            if k<=len(l): m.paste(mascara(tr),(LW*k,LH*i-i))
    f.save(os.path.join(ARTE,n+'.png')); m.save(os.path.join(ARTE,n+'_mascara.png'))
    if n=='paulo': g.save(os.path.join(ARTE,n+'_pele.png'))
def rosto(n,p): # de frente, nas mesmas cinco colunas dos outros retratos, para Retrato.novo saber recortar
    K.pintar(p); import retratos as RT; f=Image.new('RGBA',(96*len(RT.QUADROS),150))
    for k,(e,b) in enumerate(RT.QUADROS): f.paste(K.frame(p,e,b),(96*k,0))
    f.save(os.path.join(ARTE,n+'_rosto.png'))
# ---------------------------------------------------------------- o cenário
SW,SH=704,190 # mais largo que a tela, para as telas compridas
def sala():
    im=Image.new('RGBA',(SW,SH),h('dfeceb')); d=ImageDraw.Draw(im); r=random.Random(5); CHAO=146
    for y in range(58,CHAO,13): # azulejo até o meio da parede
        for x in range(-8 if (y//13)%2 else 0,SW,26): d.rectangle((x,y,x+25,y+12),fill=h(r.choice(['c9e2df','cfe6e3','c4dedb'])),outline=h('b3d0cd'))
    d.rectangle((0,54,SW,58),fill=h('3f9c8f')); d.line((0,53,SW,53),fill=h('6fc3b5'))
    d.rectangle((0,CHAO,SW,SH),fill=h('b7b1a6')); d.rectangle((0,CHAO-4,SW,CHAO),fill=h('8f8a80')); d.line((0,CHAO-5,SW,CHAO-5),fill=h('d8d3c8'))
    for k,y in enumerate((CHAO+9,CHAO+22,CHAO+38)): d.line((0,y,SW,y),fill=h('a59f94'))
    for x in range(-200,SW+200,64): d.line((x+ (x-SW//2)//3,SH,x,CHAO),fill=h('a59f94'))
    # janela
    d.rectangle((52,8,130,48),fill=h('6a7590')); d.rectangle((55,11,127,45),fill=h('a9d3e6')); d.rectangle((55,30,127,45),fill=h('c6e4ee')); d.polygon([(55,45),(55,38),(72,33),(90,40),(108,34),(127,41),(127,45)],fill=h('7fb27a')); d.line((91,11,91,45),fill=h('6a7590'),width=3); d.rectangle((48,48,134,51),fill=h('8f8a80'))
    # armário de vidro
    d.rectangle((560,6,650,CHAO-5),fill=h('eef2f2'),outline=h('2a2438')); d.rectangle((565,11,603,70),fill=h('b9d9dd'),outline=h('6a7590')); d.rectangle((607,11,645,70),fill=h('b9d9dd'),outline=h('6a7590'))
    for y in (30,49,68):
        d.line((566,y,602,y),fill=h('6a7590')); d.line((608,y,644,y),fill=h('6a7590'))
        for x0 in (567,609):
            x=x0
            while x<x0+30: w=r.choice([4,5,7]); a=r.randint(7,14); d.rectangle((x,y-a,x+w-1,y-1),fill=h(r.choice(['d98a3c','f3ece2','6f8fb5','8f7fc0','5fa455','d1495b']))); x+=w+1
    for x0 in (565,607): d.rectangle((x0,76,x0+38,CHAO-10),fill=h('dfe6ea'),outline=h('8f98a8')); d.rectangle((x0+(33 if x0==565 else 2),98,x0+(35 if x0==565 else 4),108),fill=h('6a7590'))
    # cartaz e relógio
    d.rectangle((474,14,512,50),fill=h('fffefa'),outline=h('6a7590')); d.rectangle((477,17,509,24),fill=h('d1495b')); [d.line((479,y,506-(y%3)*4,y),fill=h('8f98a8')) for y in (29,33,37,41,45)]
    d.ellipse((524,10,548,34),fill=h('fffefa'),outline=h('2a2438'),width=2)
    # tomada de oxigênio e régua na parede, atrás da maca
    d.rectangle((168,34,232,46),fill=h('f3f1ea'),outline=h('6a7590')); [d.ellipse((x,37,x+6,43),fill=h(c)) for x,c in ((176,'5fa455'),(194,'f2c14e'),(212,'6a7590'))]
    im.save(os.path.join(ARTE,'sala.png'))
def maca(): # vista de lado; a cabeceira sobe com a pessoa
    for nome,ang in (('maca',0),('maca_alta',52)):
        im=Image.new('RGBA',(300,110)); d=ImageDraw.Draw(im); y=44; O=h('2a2438')
        for x in (52,248): d.line((x,y+10,x,96),fill=O,width=6); d.line((x,y+10,x,95),fill=h('98a3b3'),width=4); d.ellipse((x-6,92,x+6,104),fill=h('4a4458'),outline=O); d.ellipse((x-2,96,x+2,100),fill=h('98a3b3'))
        d.line((52,80,248,80),fill=O,width=5); d.line((52,80,248,80),fill=h('98a3b3'),width=3); d.rectangle((96,70,204,78),fill=h('c9d2dc'),outline=O)
        xq=136 if ang else 12
        d.rounded_rectangle((xq,y,288,y+12),3,fill=h('5b9fa2'),outline=O); d.line((xq+4,y+2,284,y+2),fill=h('7fbdb9')); d.rectangle((xq,y+10,288,y+14),fill=h('98a3b3'),outline=O)
        if ang:
            a=math.radians(ang); L=128; p=lambda s,t: (138-s*math.cos(a)-t*math.sin(a),y+6-s*math.sin(a)+t*math.cos(a)); d.polygon([p(0,-6),p(L,-6),p(L,6),p(0,6)],fill=h('5b9fa2'),outline=O); d.line([p(4,-4),p(L-4,-4)],fill=h('7fbdb9'))
        im.save(os.path.join(ARTE,nome+'.png'))
def coisas():
    O=h('2a2438')
    im=Image.new('RGBA',(40,150)); d=ImageDraw.Draw(im) # suporte com o soro
    d.line((20,10,20,140),fill=O,width=4); d.line((20,10,20,140),fill=h('c9d2dc'),width=2); d.line((8,10,32,10),fill=O,width=3); d.line((6,146,34,146),fill=O,width=4); d.line((20,140,20,146),fill=O,width=4)
    im.save(os.path.join(ARTE,'suporte.png')); im=Image.new('RGBA',(18,40)); d=ImageDraw.Draw(im); d.rounded_rectangle((2,2,15,28),3,fill=h('d9f0f4'),outline=O); d.rectangle((4,10,13,26),fill=h('a9d8e6')); d.line((8,0,8,2),fill=O); d.rectangle((7,29,10,36),fill=h('eef7fa'),outline=O); im.save(os.path.join(ARTE,'soro.png'))
    im=Image.new('RGBA',(34,104)); d=ImageDraw.Draw(im); d.rounded_rectangle((4,18,30,100),9,fill=h('5fa455'),outline=O); d.rectangle((8,28,12,92),fill=h('93c866')); d.rectangle((12,8,22,19),fill=h('98a3b3'),outline=O); d.ellipse((19,3,31,15),fill=h('fffefa'),outline=O); d.line((25,9,28,6),fill=h('d1495b')); d.rectangle((13,46,28,60),fill=h('fffefa')); ImageDraw.Draw(im).text((15,47),'O2',fill=O); im.save(os.path.join(ARTE,'oxigenio.png'))
    im=Image.new('RGBA',(76,86)); d=ImageDraw.Draw(im) # carrinho de urgência
    d.rectangle((4,10,72,72),fill=h('d1495b'),outline=O); d.rectangle((4,4,72,11),fill=h('eef2f2'),outline=O)
    for y in (16,34,52): d.rectangle((8,y,68,y+15),fill=h('e06a74'),outline=h('8a2a3c')); d.rectangle((30,y+6,46,y+9),fill=h('f3f4f6'))
    for x in (14,62): d.ellipse((x-6,72,x+6,84),fill=h('4a4458'),outline=O)
    im.save(os.path.join(ARTE,'carrinho.png'))
    im=Image.new('RGBA',(26,40)); d=ImageDraw.Draw(im); d.line((13,0,13,8),fill=O) # oxímetro no dedo e seu fio são desenhados no jogo; aqui, o apoio das pernas
    im=Image.new('RGBA',(84,34)); d=ImageDraw.Draw(im); d.polygon([(2,32),(82,32),(82,4),(74,2)],fill=h('8f7fc0'),outline=O); d.line([(8,29),(74,5)],fill=h('b3a6d9')); im.save(os.path.join(ARTE,'apoio.png'))
def corpo_da_tecnica(): # em pé, de frente, e com o braço estendido para a maca
    p=vestido(TECNICA); f=Image.new('RGBA',(K.CW*2,K.CH)); reto=[(2,0,0),(-2,0,0)]
    for k,b in enumerate((False,True)): f.paste(K.de_frente(p,K.frame(p,'neutro',b,pe=0),111,reto),(K.CW*k,0))
    f.save(os.path.join(ARTE,'tecnica.png'))
if __name__=='__main__':
    os.makedirs(ARTE,exist_ok=True); so=sys.argv[1:]
    for n,p in GENTE.items():
        if not so or n in so: folhas(n,p); rosto(n,p)
    if not so or 'sala' in so: sala(); maca(); coisas(); corpo_da_tecnica(); rosto('tecnica',TECNICA)
