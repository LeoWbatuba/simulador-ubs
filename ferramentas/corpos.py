# Corpo inteiro de quem anda, espera ou se consulta na UBS, em desenho: de frente, de costas e de lado; sentado, levantando, em pé e andando.
# Cada pessoa é montada por peças: tronco e cabeça (as mesmas cores e roupas de retratos.py), roupa de baixo, calçado e tipo físico.
# O jeito de andar vem do caso (campo "andar", também o de cada retorno): comprimento do passo e perna que dói viram quadros próprios.
# Grava arte/corpos/<nome>.png, com quadros de 144x276, e arte/corpos/corpos.json, que diz onde está cada caminhada.
import os, sys, math, json, runpy
from PIL import Image, ImageDraw, ImageChops
AQUI=os.path.dirname(os.path.abspath(__file__))
R_=runpy.run_path(os.path.join(AQUI,'retratos.py')); C,frame,pintar,PESSOAS=R_['C'],R_['frame'],R_['pintar'],R_['PESSOAS']; bracos_soltos=R_['bracos_soltos']
ARTE=os.path.join(AQUI,'..','arte','corpos'); CASOS=os.path.join(AQUI,'..','dados'); W,H=96,150
# quem trabalha na UBS
EQUIPE={'recepcao':dict(cachos=True,aparencia=dict(calca='2b2838',sapato='2b2838'),roupa='uniforme',cor=dict(s='8a5a42',sl='a8745a',sh='6b4332',sd='52332a',ch='9c5f50',h='2b2026',hl='574049',hd='1e161b',g='574049',b='3f9c8f',bl='6fc3b5',bd='2d7569',bo='1d4f48',lip='a04a4c',lipd='6e2f33')),
 'farmaceutica': dict(aparencia=dict(calca='39405a',sapato='f7f7f2'),cabelo='rabo',oculos=True,roupa='cardiga',cor=dict(s='e8bfa0',sl='f5d6bc',sh='c4937a',sd='9f6f5c',ch='dd9384',h='4a2f28',hl='79503f',hd='33201c',g='6a463a',b='f3f4f6',bl='ffffff',bd='c5ccd6',bo='6a7590',v='3a9c96',lip='b5615c',lipd='854441',ocu='2a2438')),
 'farmaceutico': dict(aparencia=dict(calca='39405a',sapato='2b2838'),cabelo='curto',homem=True,barba=True,roupa='cardiga',cor=dict(s='8a5a42',sl='a8745a',sh='6b4332',sd='52332a',ch='9c5f50',h='2b2026',hl='574049',hd='1e161b',g='574049',b='f3f4f6',bl='ffffff',bd='c5ccd6',bo='6a7590',v='5fa455',lip='8a4a42',lipd='5a2f2b'))}
# quem passa na rua; nenhum deles é paciente. As velocidades em "andar" são as de PEDESTRES, em scripts/rua.gd
PEDESTRES={
 'rua_1': dict(aparencia=dict(calca='3f5a86',sapato='2b2838'),andar=[0.85],cabelo='cheio',homem=True,roupa='polo',cor=dict(s='b8835c',sl='cf9d75',sh='936347',sd='754c38',ch='bb765c',h='33262a',hl='57434a',hd='231a1e',g='57434a',b='4f86c6',bl='86b7e6',bd='3a639f',bo='28406a',v='f7f7f2',lip='99594a',lipd='6b3a33')),
 'rua_2': dict(aparencia=dict(calca='39405a',sapato='2b2838'),andar=[0.9],cabelo='solto',cor=dict(s='6f4433',sl='8a5a44',sh='54322a',sd='3f2520',ch='85493c',h='2c2027',hl='54404b',hd='1f161b',g='54404b',hx='2c2027',b='f2c14e',bl='f7d98a',bd='d1933f',bo='7d5a1d',lip='8a3f43',lipd='5a2629')),
 'rua_3': dict(aparencia=dict(calca='4d4a3f',sapato='2b2838'),andar=[1.15, 0.9],cabelo='bone',homem=True,roupa='moletom',cor=dict(s='d9946c',sl='eab48c',sh='b3704f',sd='8d5440',ch='d8705a',h='6b4a35',hl='8d6a4c',hd='4d3526',g='8d6a4c',b='5fa455',bl='93c866',bd='3f7a4c',bo='28502f',cap='d1495b',capd='a3344e',lip='a8604f',lipd='7a4338')),
 'rua_4': dict(aparencia=dict(calca='2f3550',sapato='2b2838'),andar=[0.95, 1.1],cabelo='chanel',roupa='social',cor=dict(s='e8bfa0',sl='f5d6bc',sh='c4937a',sd='9f6f5c',ch='dd9384',h='7a3b2a',hl='a05a40',hd='54261c',g='a05a40',b='7d5a9c',bl='a07fc0',bd='5d4180',bo='3b2a55',lip='b5615c',lipd='854441')),
 'rua_5': dict(aparencia=dict(calca='6a7590',sapato='2b2838'),andar=[0.8],cabelo='raspado',homem=True,barba=True,roupa='camiseta',cor=dict(s='7b5140',sl='946655',sh='5f3d32',sd='482d26',ch='80564a',h='2c2027',hl='4a3a42',hd='1f161b',g='4a3a42',b='d1495b',bl='e58fa0',bd='a3344e',bo='5f1d28',lip='7a3d3c',lipd='54272a')),
}
ANDADOR=dict(aparencia=dict(calca='39405a',sapato='b8835c'),baixo='bermuda',calcado='descalco',cabelo='curto',homem=True,roupa='camiseta',cor=dict(s='b8835c',sl='cf9d75',sh='936347',sd='754c38',ch='bb765c',h='33262a',hl='57434a',hd='231a1e',g='57434a',b='f2c14e',bl='f7d98a',bd='d1933f',bo='7d5a1d',lip='99594a',lipd='6b3a33'))
CURTOS=('curto','cheio','raspado','calvo','bone','palha','franja')
def contorno(im,cor): # um ponto em volta do que está pintado
    a=im.getchannel('A').point(lambda v: 255 if v else 0); w,h=im.size; m=Image.new('L',(w,h))
    for dx,dy in ((0,1),(1,0),(0,-1),(-1,0)): q=Image.new('L',(w,h)); q.paste(a,(dx,dy)); m=ImageChops.lighter(m,q)
    o=Image.new('RGBA',(w,h)); o.paste(cor,(0,0),ImageChops.subtract(m,a)); return o
def girado(q): # a mesma peça, deitada: cada ponto roda em torno de um lugar do corpo antes de virar desenho
    if not T.giro: return tuple(q)
    a,(px,py),(dx,dy),_=T.giro; c,s=math.cos(math.radians(a)),math.sin(math.radians(a)); x,y=q[0]-px,q[1]-py; return (dx+x*c+y*s,dy-x*s+y*c)
def nova(tam=None): return Image.new('RGBA',T.giro[3] if T.giro else tam or (W,H))
class T: # uma peça: pinta sem contorno e depois ganha um, de um ponto
    giro=None # (graus contra o relógio, ponto do corpo, onde ele fica, tamanho do quadro)
    def __init__(s,tam=None): s.i=nova(tam); s.d=ImageDraw.Draw(s.i)
    def P(s,pts,c): s.d.polygon([girado(q) for q in pts],fill=C[c])
    def L(s,pts,c,w=1): s.d.line([girado(q) for q in pts],fill=C[c],width=w)
    def E(s,x0,y0,x1,y1,c):
        if T.giro: s.d.polygon([girado(((x0+x1)/2+(x1-x0)/2*math.cos(k*math.pi/12),(y0+y1)/2+(y1-y0)/2*math.sin(k*math.pi/12))) for k in range(24)],fill=C[c])
        else: s.d.ellipse((x0,y0,x1,y1),fill=C[c])
    def R(s,x0,y0,x1,y1,c):
        if T.giro: s.d.polygon([girado(q) for q in ((x0,y0),(x1,y0),(x1,y1),(x0,y1))],fill=C[c])
        else: s.d.rectangle((x0,y0,x1,y1),fill=C[c])
    def em(s,tela,borda='o'): tela.alpha_composite(contorno(s.i,C[borda])); tela.alpha_composite(s.i)
class Risco: # os detalhes que vão direto na tela (óculos, brinco, suor), também girados
    def __init__(s,tela): s.d=ImageDraw.Draw(tela)
    def line(s,pts,fill,width=1): s.d.line([girado(q) for q in pts],fill=fill,width=width)
    def polygon(s,pts,fill): s.d.polygon([girado(q) for q in pts],fill=fill)
    def ellipse(s,b,fill): s.polygon([((b[0]+b[2])/2+(b[2]-b[0])/2*math.cos(k*math.pi/12),(b[1]+b[3])/2+(b[3]-b[1])/2*math.sin(k*math.pi/12)) for k in range(24)],fill) if T.giro else s.d.ellipse(b,fill=fill)
    def rectangle(s,b,fill): s.polygon([(b[0],b[1]),(b[2],b[1]),(b[2],b[3]),(b[0],b[3])],fill) if T.giro else s.d.rectangle(b,fill=fill)
    def rounded_rectangle(s,b,r,outline):
        if T.giro: s.line([(b[0]+1,b[1]),(b[2]-1,b[1]),(b[2],b[1]+1),(b[2],b[3]-1),(b[2]-1,b[3]),(b[0]+1,b[3]),(b[0],b[3]-1),(b[0],b[1]+1),(b[0]+1,b[1])],outline)
        else: s.d.rounded_rectangle(b,r,outline=outline)
def estampa(p,t):
    r=p.get('roupa'); px=t.i.load(); pano={C[c] for c in ('b','bl','bd')}
    for y in range(74,134):
        for x in range(W):
            if px[x,y] in pano:
                if r=='xadrez' and ((x-12)%10<2 or (y-82)%9==0): px[x,y]=C['v']
                if r=='time' and (x-18)%14<6 and y>76: px[x,y]=C['v']
    if p.get('colete'): # de lado e de costas, o colete cobre o tronco
        troca={C['b']:C['v'],C['bl']:C['v'],C['bd']:C['vd']}
        for y in range(68,134):
            for x in range(W):
                if px[x,y] in troca: px[x,y]=troca[px[x,y]]
    if r=='estampada': # as mesmas folhas da frente
        for i in range(46):
            x,y,c=(i*37+11)%84+5,(i*23+7)%56+72,C[('v','fl','x1','x2')[i%4]]
            for a,b_ in ((0,0),(1,0),(0,1),(1,1),(2,1),(-1,0),(1,-1),(0,2)):
                if 0<=x+a<96 and y+b_<134 and px[x+a,y+b_] in pano: px[x+a,y+b_]=c
    if p.get('manchas'):
        for x,y,k in ((34,88,4),(58,98,3),(44,112,4),(62,120,3)): t.E(x,y,x+k,y+k-1,'w')
def costas(p,passo=0,sentado=False,um_braco=False): # um_braco: deitado de lado, o de baixo não se vê
    tela=nova(); d=Risco(tela); cab=p.get('cabelo','coque')
    bracos_soltos(d,0 if sentado else passo)
    if sentado or um_braco: # os antebraços estão no colo
        for x in (0,1)[:1 if um_braco else 2]: d.polygon([(95-a if x else a,b) for a,b in (((0,96),(9,104),(21,109)) if um_braco else ((0,108),(9,116),(21,121)))+((21,150),(0,150))],fill=(0,0,0,0))
        tela.alpha_composite(contorno(tela,C['o']))
    t=T(); t.P([(40,65),(25,71),(17,78),(15,91),(20,108),(21,133),(75,133),(76,108),(81,91),(79,78),(71,71),(56,65)],'b')
    t.P([(66,70),(71,71),(79,78),(81,91),(76,108),(75,133),(66,133),(68,100)],'bd'); t.P([(25,71),(18,78),(16,90),(22,88),(32,73)],'bl')
    t.L([(48,84),(47,104),(48,122)],'bd'); t.L([(30,94),(36,100)],'bd'); estampa(p,t); t.em(tela)
    t=T(); t.R(41,54,55,67,'sh'); t.R(41,56,46,67,'s'); t.em(tela)
    if p.get('roupa') in ('social','uniforme','xadrez','polo'): t=T(); t.P([(36,66),(40,62),(56,62),(60,66),(56,70),(40,70)],'v' if p.get('roupa')=='polo' else 'bl'); t.em(tela,'bo')
    if p.get('roupa')=='moletom': t=T(); t.P([(33,66),(40,62),(56,62),(63,66),(60,82),(48,90),(36,82)],'bl'); t.L([(48,66),(48,86)],'b'); t.em(tela,'bo')
    for x in (26,66): t=T(); t.E(x+1,34,x+4,41,'sh' if x>50 else 's'); t.em(tela)
    t=T(); t.P([(32,24),(36,16),(48,13),(60,16),(64,24),(65,38),(61,50),(54,57),(42,57),(35,50),(31,38)],'sh'); t.P([(33,40),(37,50),(43,56),(48,56),(48,40)],'s'); t.em(tela) # nuca
    t=T()
    if cab=='calvo':
        t.P([(32,26),(36,16),(48,13),(60,16),(64,26),(65,32),(31,32)],'s'); t.L([(38,18),(46,16)],'sl',2); t.P([(30,29),(38,32),(48,33),(58,32),(66,29),(66,40),(61,50),(52,53),(44,53),(35,50),(30,40)],'h'); t.P([(58,32),(66,29),(66,40),(61,50),(56,52)],'hd')
    elif cab=='raspado': t.P([(31,32),(33,20),(40,13),(48,12),(56,13),(63,20),(65,32),(63,42),(56,48),(40,48),(33,42)],'h'); t.P([(56,13),(63,20),(65,32),(63,42),(56,48)],'hd'); [t.R(38+a*5,17+(a%2)*4,38+a*5,17+(a%2)*4,'hl') for a in range(5)]
    elif cab in CURTOS:
        t.P([(28,34),(29,20),(36,11),(48,8),(60,11),(67,20),(68,34),(65,46),(57,52),(39,52),(31,46)],'h'); t.P([(60,11),(67,20),(68,34),(65,46),(57,52),(58,30)],'hd')
        for a in range(4): t.L([(36+a*7,13-(a in (1,2))*2),(35+a*7,24)],'hl')
    elif cab=='chanel': t.P([(24,30),(31,14),(48,7),(65,14),(72,30),(73,55),(65,61),(31,61),(23,55)],'h'); t.P([(62,13),(72,30),(73,55),(65,61),(60,61)],'hd'); [t.L([(44-a*5,12+a*2),(33-a*2,30),(29+a*2,52)],'hl') for a in range(3)]
    elif cab=='solto':
        t.P([(24,30),(31,14),(48,7),(65,14),(72,30),(77,70),(78,96),(62,99),(48,97),(34,99),(18,96),(19,70)],'h'); t.P([(65,14),(72,30),(77,70),(78,96),(68,98),(66,50)],'hd'); t.P([(19,84),(34,86),(48,84),(62,86),(77,84),(78,96),(62,99),(48,97),(34,99),(18,96)],'hx')
        for x in (28,38,50): t.L([(x+4,20),(x,50),(x-2,82)],'hl')
    elif cab=='trancas':
        t.E(26,9,70,53,'h')
        for k in range(8):
            for x in (26,34,42,50,58,66): t.E(x,30+k*8,x+6,38+k*8,'h'); t.L([(x+1,33+k*8),(x+4,35+k*8)],'hl')
        for x in (26,34,42,50,58,66): t.R(x+2,95,x+4,97,'gold')
    elif cab=='lenco':
        t.E(27,10,69,52,'h'); t.P([(26,32),(29,18),(38,10),(48,8),(58,10),(67,18),(70,32),(58,40),(48,42),(38,40)],'lk'); t.P([(60,11),(67,18),(70,32),(60,39)],'lkd')
        for x,y in ((36,14),(44,11),(53,13),(61,19),(33,24),(48,24),(56,30),(40,32)): t.R(x,y,x+1,y+1,'fl')
    else:
        t.E(26,9,70,53,'h'); t.P([(60,12),(68,22),(70,34),(66,46),(56,52),(60,32)],'hd')
        for a in range(4): t.L([(38+a*6,12-(a in (1,2))*1),(33+a*9,30),(40+a*5,48)],'hl')
        if p.get('cachos'): [t.E(x-3,y,x+3,y+6,'h') for x,y in ((37,6),(41,3),(48,2),(55,3),(59,6),(28,18),(25,27),(26,38),(68,18),(71,27),(70,38),(34,48),(62,48),(48,52))]
    t.em(tela)
    if cab in ('coque',): t=T(); t.E(39,1,57,14,'h'); t.L([(43,5),(48,3),(53,5)],'hl'); t.L([(42,9),(48,7),(54,9)],'hl'); t.em(tela)
    if cab=='rabo': t=T(); t.P([(44,18),(52,18),(56,36),(55,62),(48,76),(42,62),(41,36)],'h'); t.L([(46,24),(44,44),(47,68)],'hl'); t.R(43,17,53,21,'lip'); t.em(tela)
    if cab=='bone':
        t=T(); t.P([(28,28),(29,15),(38,7),(48,6),(58,7),(67,15),(68,28)],'cap'); t.P([(58,7),(67,15),(68,28),(60,28)],'capd'); t.E(41,20,55,34,'h'); t.L([(41,28),(55,28)],'capd',2); t.em(tela)
    if cab=='palha':
        t=T(); t.E(14,14,82,30,'cap'); t.P([(34,24),(62,24),(66,29),(30,29)],'capd'); t.em(tela); t=T(); t.P([(33,22),(34,10),(40,4),(56,4),(62,10),(63,22)],'cap'); t.P([(55,4),(62,10),(63,22),(57,22)],'capd'); t.R(33,15,63,20,'fita'); t.em(tela)
    if p.get('turbante'): t=T(); t.P([(34,14),(31,6),(37,1),(48,-1),(59,1),(65,6),(62,14),(48,18)],'lk'); t.P([(52,-1),(59,1),(65,6),(62,14),(54,16),(58,6)],'lkd'); t.L([(34,10),(44,6),(62,9)],'fl'); t.em(tela)
    elif cab=='lenco': t=T(); t.P([(40,38),(56,38),(54,46),(42,46)],'lk'); t.P([(44,45),(36,58),(42,60),(48,47)],'lkd'); t.P([(50,45),(60,57),(54,60),(47,47)],'lk'); t.em(tela)
    return tela
def braco(p,angulo,cot=0): # de lado, preso no ombro; o cotovelo dobra um pouco e mais quando o braço vai à frente; cot: quanto a mais ele fica dobrado
    a=math.radians(angulo); f=a+math.radians(10+cot+max(angulo,0)*.7); o=(46,80); c=(o[0]+27*math.sin(a),o[1]+27*math.cos(a)); m=(c[0]+26*math.sin(f),c[1]+26*math.cos(f))
    t=T(); mao=(m[0]+5*math.sin(f),m[1]+5*math.cos(f)); t.E(mao[0]-5,mao[1]-6,mao[0]+5,mao[1]+6,'s')
    membro(t,o,c,7.5,6.8,'b','bd','bl'); t.E(o[0]-7,o[1]-8,o[0]+7,o[1]+6,'b'); t.E(c[0]-6.5,c[1]-6.5,c[0]+6.5,c[1]+6.5,'b'); nu=p.get('roupa')=='avental' or p.get('bracos_nus'); membro(t,c,m,6.6,5.4,*(('s','sh','sl') if nu else ('b','bd','bl')))
    if nu: t.E(c[0]-6.5,c[1]-6.5,c[0]+6.5,c[1]+6.5,'s') if p.get('bracos_nus') else None; membro(t,o,corta(o,c,.86 if p.get('bracos_nus') else 1.02),7.6,7.6,'b','bd','bl'); return t
    n=(math.cos(f),-math.sin(f)); t.L([(m[0]-5*n[0],m[1]-5*n[1]),(m[0]+5*n[0],m[1]+5*n[1])],'bo'); return t
def membro(t,a,b,ra,rb,cor,sombra,luz=None): # uma peça comprida que afina: sombra atrás, luz na frente
    d=math.hypot(b[0]-a[0],b[1]-a[1]) or 1; n=((b[1]-a[1])/d,-(b[0]-a[0])/d); g=lambda q,r: (q[0]+n[0]*r,q[1]+n[1]*r)
    t.P([g(a,-ra),g(a,ra),g(b,rb),g(b,-rb)],cor); t.P([g(a,-ra),g(a,-ra*.35),g(b,-rb*.3),g(b,-rb)],sombra)
    if luz: t.L([g(a,ra*.62),g(b,rb*.62)],luz)
def braco_no_colo(p):
    t=T(); t.E(66,110,78,120,'s'); t.P([(39,78),(46,72),(53,79),(54,98),(68,109),(68,119),(46,114),(39,100)],'b'); t.P([(39,78),(42,76),(43,102),(50,114),(44,112),(38,100)],'bd'); t.L([(51,82),(51,98),(66,110)],'bl')
    if p.get('roupa')=='avental': t.P([(47,97),(55,97),(69,109),(69,119),(50,116),(44,108)],'s'); t.P([(44,108),(50,116),(69,119),(60,119),(46,115)],'sh'); t.L([(43,99),(55,96)],'bo')
    return t
def braco_no_rosto(p):
    t=T(); t.P([(39,78),(46,72),(53,80),(56,98),(60,72),(67,74),(64,108),(54,112),(42,104)],'b'); t.P([(39,78),(42,76),(45,102),(54,112),(42,104)],'bd'); t.P([(60,72),(58,52),(63,46),(68,50),(68,74)],'s'); t.L([(61,52),(62,60)],'sh'); return t
def lado(p,angulo=0,sentado=False,de_la=None,cot=(0,0)): # olhando para a direita; devolve o braço de lá e o resto
    atras=nova(); tela=nova(); cab=p.get('cabelo','coque'); r=p.get('roupa'); homem=p.get('homem',False)
    if not sentado and not p.get('mao_no_rosto'): braco(p,-angulo if de_la is None else de_la,cot[1]).em(atras)
    b=5 if p.get('largo') else 0
    t=T(); t.P([(41,64),(34,70),(28,80),(26,96),(29,112),(29,133),(66+b//2,133),(68+b,114),(68+b,100),(66,84),(60,71),(54,65)],'b')
    t.P([(41,64),(34,70),(28,80),(26,96),(29,112),(29,133),(38,133),(37,100),(40,76)],'bd'); t.P([(58,71),(64,84),(66+b,100),(62,100),(56,80)],'bl')
    if r in ('cardiga','florido'): t.P([(56,67),(60,71),(66,84),(68,100),(68,114),(66,133),(60,133),(62,100)],'v')
    if r=='florido': [t.R(x,y,x+1,y+1,'fl') for x,y in ((64,92),(65,104),(63,114),(64,124))]
    if r in ('social','xadrez'): t.L([(62,78),(66,100),(65,132)],'bo')
    estampa(p,t)
    if r=='uniforme': t.L([(62,78),(66,100),(65,132)],'bo'); t.R(56,90,62,93,'w')
    t.em(tela)
    if r=='moletom': t=T(); t.P([(30,72),(40,62),(52,64),(54,70),(44,78),(33,82)],'bl'); t.em(tela,'bo')
    t=T(); t.P([(40,48),(54,52),(55,70),(41,68)],'sh'); t.P([(48,58),(54,58),(55,70),(49,69)],'s'); t.em(tela)
    if r in ('social','uniforme','xadrez','polo'): t=T(); t.P([(40,64),(54,66),(60,71),(55,77),(48,70),(40,69)],'v' if r=='polo' else 'bl'); t.em(tela,'bo')
    # rosto
    nx=1 if homem else 0
    t=T(); t.P([(40,14),(54,15),(61,19),(64,25),(64,31),(66,35),(70+nx,42),(66,45),(68,49),(66,51),(67,54),(65,58),(57,60),(48,55),(38,48),(30,40),(30,26),(34,18)],'s')
    t.P([(48,55),(57,60),(65,58),(62,56),(54,53),(48,44),(40,46)],'sh'); t.P([(54,17),(60,20),(62,26),(56,26)],'sl'); t.E(54,41,61,46,'ch')
    t.E(43,33,50,42,'sh'); t.E(44,34,49,41,'s'); t.L([(46,36),(47,39)],'sd') # orelha
    t.L([(66,44),(68,44)],'sd'); t.L([(62,51),(67,51)],'lipd'); t.L([(64,52),(67,52)],'lip'); t.L([(64,50),(67,50)],'lip')
    if p.get('febre'): t.E(52,39,63,47,'ch')
    if p.get('maquiagem'): t.P([(56,32),(58,29),(64,29),(64,32)],'mq')
    t.R(59,33,63,36,'w'); t.R(61,33,63,36,'i'); t.L([(57,33),(59,31),(64,31)],'o'); t.L([(58,37),(62,37)],'sh'); t.L([(56,28),(60,27),(64,28)],'h'); t.L([(57,40),(60,41)],'sh')
    if p.get('rugas'): t.L([(56,22),(62,23)],'sh'); t.L([(54,34),(52,36)],'sh'); t.L([(59,45),(60,49)],'sh')
    t.em(tela)
    if p.get('barba'): t=T(); t.P([(45,42),(50,45),(58,46),(63,47),(66,48),(62,51),(67,53),(66,59),(57,61),(48,56),(43,48)],'h'); t.L([(52,50),(54,54)],'hl'); t.L([(58,53),(60,57)],'hl'); tela.alpha_composite(t.i); q=Risco(tela); q.line([(63,51),(67,51)],fill=C['lip'],width=1)
    if p.get('bigode'): t=T(); t.P([(58,48),(62,46),(68,46),(69,49),(62,50)],'h'); tela.alpha_composite(t.i)
    q=Risco(tela)
    if p.get('suor'): [q.line([(x,y),(x,y+3)],fill=C['t']) for x,y in ((58,24),(53,44),(62,40))]
    # cabelo
    t=T()
    if cab=='calvo': t.L([(42,17),(52,17)],'sl',2); t.P([(29,27),(40,30),(46,30),(47,34),(42,40),(42,46),(36,48),(30,42)],'h')
    elif cab=='raspado': t.P([(63,24),(60,17),(50,12),(40,12),(31,18),(28,28),(29,38),(34,45),(41,45),(42,36),(47,32),(48,26),(55,21)],'h'); [t.R(34+a*5,16+(a%2)*5,34+a*5,16+(a%2)*5,'hl') for a in range(4)]
    elif cab in CURTOS:
        f=27 if cab=='franja' else 22
        t.P([(65,f),(64,16),(56,9),(44,7),(33,11),(27,20),(26,32),(30,44),(36,49),(41,48),(42,36),(47,33),(48,27),(55,f-2),(60,f-1)],'h'); t.P([(30,18),(26,32),(30,44),(36,49),(36,30)],'hd'); [t.L([(40+a*6,10),(37+a*7,18)],'hl') for a in range(4)]
        if cab=='curto': t.L([(42,34),(44,30)],'g',2)
    elif cab=='chanel': t.P([(64,23),(62,14),(53,8),(42,7),(30,12),(24,26),(23,52),(29,60),(46,60),(50,50),(49,34),(55,24)],'h'); t.P([(28,14),(24,26),(23,52),(29,60),(34,60),(32,30)],'hd'); [t.L([(52-a*5,11),(44-a*5,24),(42-a*5,52)],'hl') for a in range(3)]
    elif cab=='solto': t.P([(64,23),(62,14),(53,8),(42,7),(30,12),(23,28),(19,66),(17,94),(36,97),(44,72),(50,50),(49,34),(55,24)],'h'); t.P([(18,82),(41,84),(36,97),(17,94)],'hx'); [t.L([(50-a*6,11),(40-a*5,34),(34-a*5,78)],'hl') for a in range(3)]
    elif cab=='trancas':
        t.P([(64,23),(60,13),(50,8),(38,9),(29,16),(25,30),(28,44),(36,50),(46,44),(48,32),(55,23)],'h')
        for x in (22,30,38):
            for k in range(8): t.E(x,32+k*8,x+6,40+k*8,'h'); t.L([(x+1,35+k*8),(x+4,37+k*8)],'hl')
            t.R(x+2,97,x+4,99,'gold')
    elif cab=='lenco':
        t.P([(30,34),(31,46),(39,49),(44,42),(47,30)],'h'); t.P([(65,26),(61,14),(52,8),(40,8),(30,14),(26,28),(28,38),(38,34),(50,28)],'lk'); t.P([(30,14),(26,28),(28,38),(34,35),(34,16)],'lkd')
        for x,y in ((36,14),(44,11),(53,13),(58,20),(34,24),(46,20)): t.R(x,y,x+1,y+1,'fl')
    else:
        t.P([(64,24),(61,14),(52,8),(40,9),(30,14),(25,26),(26,40),(32,49),(41,50),(44,42),(44,32),(50,28),(57,22)],'h'); t.P([(30,14),(25,26),(26,40),(32,49),(36,49),(32,30)],'hd'); [t.L([(56-a*6,13),(44-a*3,24+a*3),(36-a*2,40)],'hl') for a in range(3)]
        if p.get('cachos'): [t.E(x-3,y,x+3,y+6,'h') for x,y in ((58,9),(50,4),(42,3),(34,7),(27,14),(24,24),(24,35),(29,44),(37,46))]
    if cab=='rabo': t.P([(30,16),(26,26),(20,24),(12,38),(9,58),(14,74),(21,62),(25,44),(30,34)],'h'); t.L([(20,30),(14,46),(15,64)],'hl'); t.R(24,22,29,28,'lip')
    t.em(tela)
    if cab=='coque': t=T(); t.E(29,0,47,14,'h'); t.L([(33,5),(38,3),(43,5)],'hl'); t.L([(32,9),(38,7),(44,9)],'hl'); t.em(tela)
    if cab=='bone':
        t=T(); t.P([(65,24),(63,13),(54,7),(42,6),(32,11),(27,24),(46,27)],'cap'); t.P([(32,11),(27,24),(36,26),(37,9)],'capd'); t.P([(60,21),(80,25),(80,28),(62,27)],'capd'); t.em(tela)
    if cab=='palha':
        t=T(); t.P([(12,22),(30,18),(66,18),(84,23),(82,27),(64,25),(32,25),(14,26)],'cap'); t.P([(14,25),(32,24),(64,24),(82,26),(64,27),(32,27)],'capd'); t.em(tela); t=T(); t.P([(31,20),(33,9),(39,4),(55,4),(61,9),(63,20)],'cap'); t.P([(31,20),(33,9),(39,4),(40,20)],'capd'); t.R(31,14,63,19,'fita'); t.em(tela)
    if p.get('turbante'): t=T(); t.P([(30,14),(26,7),(31,1),(42,-1),(53,1),(58,7),(56,13),(42,16)],'lk'); t.P([(30,14),(26,7),(31,1),(37,0),(34,8),(36,15)],'lkd'); t.L([(34,9),(44,5),(56,8)],'fl'); t.em(tela)
    elif cab=='lenco': t=T(); t.P([(28,28),(16,24),(14,32),(27,36)],'lk'); t.P([(27,34),(17,42),(20,50),(29,38)],'lkd'); t.em(tela)
    q=Risco(tela)
    if p.get('oculos'): q.rounded_rectangle((57,30,66,39),2,outline=C['ocu']); q.line([(56,33),(46,34)],fill=C['ocu'])
    if not homem and not p.get('sem_joias') and cab not in ('chanel','solto','trancas'): q.rectangle((46,43,47,44),fill=C['gold'])
    (braco_no_rosto(p) if p.get('mao_no_rosto') else braco_no_colo(p) if sentado else braco(p,angulo,cot[0])).em(tela)
    return atras,tela
# ---------------------------------------------------------------- pernas
CW,CH,CHAO,MEIO=144,276,253,72 # o quadro, a linha do chão e o centro
COXA,CANELA,PE=54,58,13 # em pontos do desenho; o pé vai do tornozelo ao chão
METRO=2*1.3*math.tan(math.radians(25))/180 # quanto mede um ponto do desenho no jogo
def tom(c,k): return tuple(max(0,min(255,round(v*k+(255*(k-1)*.25 if k>1 else 0)))) for v in c[:3])+(255,)
def vestir(p,ap):
    k,z=R_['h'](ap['calca']),R_['h'](ap['sapato'])
    C.update(k=k,kd=tom(k,.78),kdd=tom(k,.6),kl=tom(k,1.16),z=z,zd=tom(z,.7),zl=tom(z,1.25),sola=R_['h']('e8e4da'))
def dobra(q,a): # quadril e tornozelo dados, onde fica o joelho (sempre para a frente)
    dx,dy=a[0]-q[0],a[1]-q[1]; d=min(math.hypot(dx,dy),COXA+CANELA-.4); f=math.acos(max(-1,min(1,(COXA**2+d*d-CANELA**2)/(2*COXA*d))))+math.atan2(dx,dy)
    return (q[0]+COXA*math.sin(f),q[1]+COXA*math.cos(f))
def sapato(t,p,a,giro,longe): # de lado; giro positivo levanta a ponta
    r=math.radians(-giro); g=lambda x,y:(a[0]+x*math.cos(r)-y*math.sin(r),a[1]+x*math.sin(r)+y*math.cos(r)); c,e=('zd','zd') if longe else ('z','zd'); tipo=p.get('calcado','tenis')
    if tipo=='descalco': k='sh' if longe else 's'; t.P([g(-6,-4),g(5,-4),g(9,3),g(17,7),g(20,10),g(19,13),g(-7,13),g(-8,7)],k); t.L([g(-6,12),g(18,12)],'sh'); t.L([g(16,9),g(19,10)],'sd'); return
    if tipo=='chinelo': t.P([g(-6,-4),g(5,-4),g(10,5),g(18,8),g(18,11),g(-7,11)],'sh' if longe else 's'); t.P([g(-8,11),g(20,11),g(20,13),g(-8,13)],c); t.L([g(5,3),g(12,10)],c,3); return
    t.P([g(-7,-3),g(6,-3),g(10,3),g(18,6),g(21,10),g(20,13),g(-8,13)],c); t.P([g(-7,-3),g(-3,-3),g(-3,13),g(-8,13)],e)
    if tipo=='tenis': t.P([g(-8,10.5),g(21,10.5),g(20,13),g(-8,13)],'sola'); t.L([g(8,1),g(12,4)],'sola')
    elif tipo=='sapatilha': t.P([g(-5,-4),g(5,-4),g(9,4),g(-1,5)],'sh' if longe else 's')
    else: t.L([g(-8,12),g(20,12)],'zd',2)
def corta(a,b,k): return (a[0]+(b[0]-a[0])*k,a[1]+(b[1]-a[1])*k)
def perna_de_lado(tela,p,q,a,giro,longe):
    j=dobra(q,a); veste=p.get('baixo','calca'); c,e,l=('kd','kdd',None) if longe else ('k','kd','kl'); s,se=('sh','sd') if longe else ('s','sh'); g=p.get('_k',0)*.5; tam=(CW,CH)
    if veste!='calca':
        t=T(tam); membro(t,j,a,7.5,5,s,se); t.E(j[0]-7.5,j[1]-7.5,j[0]+7.5,j[1]+7.5,s); membro(t,corta(q,j,.6),j,9,7.5,s,se); t.em(tela)
    t=T(tam); sapato(t,p,a,giro,longe); t.em(tela)
    if veste=='calca':
        t=T(tam); membro(t,q,j,13+g,10,c,e,l); t.E(q[0]-13-g,q[1]-12,q[0]+13+g,q[1]+12,c); t.E(j[0]-9.5,j[1]-9.5,j[0]+9.5,j[1]+9.5,c); b=corta(j,a,.99); membro(t,j,b,9.7,7.6,c,e,l)
        if math.hypot(a[0]-q[0],a[1]-q[1])<98: t.L([(j[0]-7,j[1]+4),(j[0]+1,j[1]+1)],e)
        t.em(tela)
    elif veste=='bermuda': t=T(tam); b=corta(q,j,.86); membro(t,q,b,14+g,12.5,c,e,l); t.E(q[0]-13-g,q[1]-12,q[0]+13+g,q[1]+12,c); t.em(tela)
    return j
def saia_de_lado(tela,p,q,pernas,sentado): # pernas: (joelho, tornozelo) de cada uma
    g=p.get('_k',0)*.5; t=T((CW,CH)); L=p.get('saia',.45) # até onde desce da canela
    b=[corta(j,a,L) for j,a in pernas]; x0=min(x for x,_ in b)-11; x1=max(x for x,_ in b)+(3+min(L,.5)*14 if sentado else 11); y=max(y for _,y in b); jx=max(j[0] for j,_ in pernas); jy=min(j[1] for j,_ in pernas)
    if sentado: t.P([(q[0]-17,q[1]-14),(q[0]+16,q[1]-14),(jx-2,jy-11),(jx+9,jy-6),(x1+2,y),(x0-4,y),(jx-16,jy+12),(q[0]-14,q[1]+11)],'k'); t.P([(q[0]-17,q[1]-14),(q[0]-10,q[1]-14),(q[0]-8,q[1]+6),(jx-14,jy+6),(x0+6,y),(x0-4,y),(jx-16,jy+12),(q[0]-14,q[1]+11)],'kd'); t.L([(jx+1,jy-4),(x1-5,y-2)],'kl')
    else:
        t.P([(q[0]-15-g,q[1]-8),(q[0]+15+g,q[1]-8),(max(q[0]+17+g,min(jx+9,x1+7)),jy-4),(x1,y),((x0+x1)/2,y+2),(x0,y),(q[0]-18-g,q[1]+18)],'k'); t.P([(q[0]-15-g,q[1]-8),(q[0]-7,q[1]-8),(q[0]-9,q[1]+20),(x0+8,y),(x0,y),(q[0]-18-g,q[1]+18)],'kd')
        for k in (.45,.7): t.L([(q[0]-4+k*12,q[1]+14),(x0+(x1-x0)*k,y-2)],'kd')
        t.L([(q[0]+10,q[1]+6),(x1-5,y-4)],'kl')
    t.L([(x0,y),(x1,y)],'kdd'); t.em(tela)
def passo_do_pe(f): # f: 0 é o calcanhar tocando o chão; devolve avanço, altura e giro do pé
    T_=[(1,1,14),(.5,0,0),(0,0,0),(-.5,0,0),(-1,5,-18),(-.72,13,-38),(.1,13,-8),(.8,7,10)]; return T_[round(f*8)%8]
# O que o campo "andar" muda no desenho, além do tamanho do passo e de mancar. Os pares são (direita, esquerda) da pessoa; ceifa e caido são da perna direita.
JEITO=('para','passo','bracos','cotovelo','tronco','joelhos','pende','base','oscila','ceifa','caido','raspa')
CAIDO=[(.9,4,-16),(.5,0,0),(0,0,0),(-.5,0,0),(-1,5,-18),(-.72,18,-40),(.1,28,-40),(.8,17,-34)] # a ponta do pé não sobe: o joelho sobe por ela
CEIFA=[(.8,0,-6),(.45,0,0),(0,0,0),(-.45,0,0),(-.8,2,-16),(-.55,4,-22),(.1,5,-20),(.65,3,-14)] # a perna vai dura, e quem dá a volta é o quadril
def andar(k,S,manca,j={}): # quadro k de 8: quadril e as duas pernas (a boa e a que dói) vistas de lado, com o quadril em x=0
    alto=-3.5 if k%4==0 else -1.5 if k%2 else 0; h=108.5+alto-(4*manca if k in (5,6,7) else 0)+(2*manca if k in (1,2,3) else 0)
    r=[]
    for i,f in enumerate((k/8,k/8+.5)):
        x,y,g=passo_do_pe(f%1); m=manca*i; e=min(S/38,1.1)
        especial=CAIDO if j.get('caido') and i else CEIFA if j.get('ceifa') and i else None; rz=j.get('raspa',(0,0))[1-i]
        if especial: x,y,g=especial[round(f*8)%8]; r.append((x*S,-y,g))
        else: r.append((x*S,-(y*(1-.55*m)*(.45+.55*e)*(1-.8*rz)),g*(1-.7*m)*(.4+.6*e)*(1-.7*rz)))
    return h-7*j.get('joelhos',0),r
def alarga(im,k): # tipo físico: repete ou tira colunas do tronco, sem mexer na cabeça
    if not k: return im
    w,h=im.size; o=im.copy(); y0=70; x0,x1=MEIO-18,MEIO+18; corpo=im.crop((0,y0,w,h)); q=Image.new('RGBA',(w,h-y0)); n=abs(k)
    if k>0: q.paste(corpo.crop((n,0,x0,h-y0)),(0,0)); [q.paste(corpo.crop((x0,0,x0+1,h-y0)),(x0-n+i,0)) for i in range(n)]; q.paste(corpo.crop((x0,0,x1,h-y0)),(x0,0)); [q.paste(corpo.crop((x1-1,0,x1,h-y0)),(x1+i,0)) for i in range(n)]; q.paste(corpo.crop((x1,0,w-n,h-y0)),(x1+n,0))
    else: q.paste(corpo.crop((0,0,x0,h-y0)),(n,0)); q.paste(corpo.crop((x0+n,0,x1-n,h-y0)),(x0+n,0)); q.paste(corpo.crop((x1,0,w,h-y0)),(x1-n,0))
    o.paste(Image.new('RGBA',(w,h-y0)),(0,y0)); o.paste(q,(0,y0)); return o
def encolhe(im,k): # inclinado para a frente, visto de frente ou de costas: o tronco fica mais curto
    k=round(k); w,h=im.size
    if not k: return im
    de=[y for y in range(h)]; tira={round(78+(i+.5)*48/k) for i in range(k)}; de=[y for y in de if y not in tira]; o=Image.new('RGBA',(w,h))
    for i,y in enumerate(de): o.paste(im.crop((0,y,w,y+1)),(0,i+h-len(de)))
    return o
def tomba(im,graus,base=131): # inclina sem girar os pontos: cada linha escorrega
    if not graus: return im
    w,h=im.size; o=Image.new('RGBA',(w,h)); t=math.tan(math.radians(graus))
    for y in range(h): o.paste(im.crop((0,y,w,y+1)),(round((base-y)*t),0+y))
    return o
def quadro(): return Image.new('RGBA',(CW,CH))
def no_quadro(im,y,x=0): # o tronco, com a barra da roupa na altura do quadril
    q=quadro(); q.paste(im,(MEIO-48+x,round(y)-131)); return q
def de_lado(p,h,pes,angulo=0,de_la=None,inclina=0,sentado=False,qx=0,troca=False,cot=(0,0),gira=False): # pes: boa e a que dói; troca: a que dói é a de lá; gira: inclina o desenho antes de pintar, sem serrilhar (não serve para roupa estampada)
    tela=quadro(); q=(MEIO+qx,CHAO-PE-h); inc=inclina+p.get('inclina',0); y=q[1]+5; gira=gira and p.get('roupa') not in ('xadrez','time','estampada') and not p.get('manchas') and not p.get('colete')
    if gira: T.giro=(-inc,(48,131),(MEIO+qx,round(y)),(CW,CH))
    atras,frente=lado(p,angulo,sentado,de_la,cot); T.giro=None; X=(lambda im: im) if gira else lambda im: tomba(no_quadro(im,y,qx),inc,round(y))
    tela.alpha_composite(X(atras)); ordem=[pes[1],pes[0]] if troca else pes; js=[]
    for i,(x,alto,giro) in enumerate(ordem): a=(MEIO+x,CHAO-PE+alto); js.append((perna_de_lado(tela,p,q,a,giro,i==0),a))
    if p.get('baixo')=='saia': saia_de_lado(tela,p,q,js,sentado)
    if p.get('bengala') and not sentado and not troca: # na mão direita, a do lado de cá; de volta, a ponta fica para trás
        a=math.radians(angulo+inc*.3); f=a+math.radians(10+cot[0]+max(angulo,0)*.7); m=(q[0]-2+27*math.sin(a)+30*math.sin(f),y-51+27*math.cos(a)+30*math.cos(f)); bengala(tela,m,(m[0]+(m[0]-MEIO)*.25,CHAO+2))
    tela.alpha_composite(X(frente)); return tela
def de_frente(p,tronco,h,pes,c=.2,encurta=0,inclina=0,costas=False,abre=0,sentado=False,base=0,volta=0): # base: pés afastados; volta: a perna que ceifa vai por fora; c: quanto o que está à frente desce no desenho, por ser visto de cima
    tela=quadro(); tam=(CW,CH); v=p.get('baixo','calca'); g=p.get('_k',0); sinal=-1 if costas else 1; q=(0,CHAO-PE-h); ps=[]
    for i,(x,alto,giro) in enumerate(pes):
        a=(x,CHAO-PE+alto); j=dobra(q,a); e=(1 if i==0 else -1)*sinal # de frente, a perna esquerda fica à direita do desenho
        Y=lambda pt: pt[1]+c*pt[0]*sinal
        ps.append((x*sinal,dict(q=(MEIO+e*(13+g*.6),Y(q)),j=(MEIO+e*(12+g*.5+(4 if sentado else 0)),Y(j)),a=(MEIO+e*(10+g*.4+(2 if sentado else 0)+abre*(i==1)*(alto<-3)+base+volta*(i==1)),Y(a)),giro=giro,frente=j[0]*sinal)))
    for _,d in sorted(ps,key=lambda t:t[0]):
        q_,j,a=d['q'],d['j'],d['a']; longe=d is not sorted(ps,key=lambda t:t[0])[-1][1] and not sentado; c1,c2,c3=('kd','kdd',None) if longe and abs(ps[0][0]-ps[1][0])>8 else ('k','kd','kl'); s1,s2=('sh','sd') if c1=='kd' else ('s','sh')
        # calçado: visto pela ponta, ou pelo calcanhar
        sola=max(0,-d['giro'])/38*7 if costas else 0; comp=(10 if costas else 13+(5 if sentado else 0))-(max(0,-d['giro'])*.12); t=T(tam); z1='zd' if c1=='kd' else 'z'; tipo=p.get('calcado','tenis')
        if v!='calca' : membro(t,j,a,7.5,5.2,s1,s2); t.E(j[0]-7.5,j[1]-7,j[0]+7.5,j[1]+7,s1); membro(t,corta(q_,j,.55),j,9,7.5,s1,s2); t.em(tela); t=T(tam)
        if tipo=='chinelo': t.P([(a[0]-6,a[1]-3),(a[0]+6,a[1]-3),(a[0]+8,a[1]+comp-3),(a[0]-8,a[1]+comp-3)],s1); t.R(a[0]-8,a[1]+comp-3,a[0]+8,a[1]+comp,'zd'); (not costas) and t.L([(a[0]-6,a[1]+comp-5),(a[0],a[1]+2),(a[0]+6,a[1]+comp-5)],z1,2)
        else:
            t.P([(a[0]-6,a[1]-3),(a[0]+6,a[1]-3),(a[0]+8,a[1]+comp-6),(a[0]+8,a[1]+comp),(a[0]-8,a[1]+comp),(a[0]-8,a[1]+comp-6)],z1); t.P([(a[0]+2,a[1]-3),(a[0]+6,a[1]-3),(a[0]+8,a[1]+comp-6),(a[0]+8,a[1]+comp),(a[0]+3,a[1]+comp)],'zd')
            if tipo=='tenis': t.R(a[0]-8,a[1]+comp-2,a[0]+8,a[1]+comp,'sola'); (not costas) and [t.L([(a[0]-3,a[1]+y),(a[0]+3,a[1]+y)],'sola') for y in (1,4)]
            elif tipo=='descalco' and not costas: [t.L([(a[0]+x,a[1]+comp-3),(a[0]+x,a[1]+comp)],'zd') for x in (-4,-1,2,5)]
            elif tipo=='sapatilha' and not costas: t.P([(a[0]-5,a[1]-4),(a[0]+5,a[1]-4),(a[0]+4,a[1]+comp-9),(a[0]-4,a[1]+comp-9)],s1)
        if sola: t.P([(a[0]-7,a[1]+comp-sola),(a[0]+7,a[1]+comp-sola),(a[0]+7,a[1]+comp),(a[0]-7,a[1]+comp)],'zd')
        t.em(tela)
        if v=='calca':
            t=T(tam); lq=13.5+g*.5; k=1 if a[0]>MEIO else -1
            if sentado: t.P([(q_[0]-13,q_[1]-6),(q_[0]+13,q_[1]-6),(j[0]+12,j[1]),(j[0]-12,j[1])],'kl'); t.E(j[0]-12,j[1]-11,j[0]+12,j[1]+11,'k'); membro(t,(j[0],j[1]+2),a,11.5,8.4,'k','kd'); t.P([(j[0]-9,j[1]-8),(j[0]+9,j[1]-8),(j[0]+7,j[1]-3),(j[0]-7,j[1]-3)],'kl'); t.L([(j[0]-7,j[1]+7),(j[0]+4,j[1]+9)],'kd')
            else: membro(t,q_,j,lq,10.5,c1,c2,c3); t.E(j[0]-10,j[1]-9,j[0]+10,j[1]+9,c1); membro(t,j,a,10.2,8.2,c1,c2,c3); t.L([(j[0]-6,j[1]+5),(j[0]+3,j[1]+6)],c2)
            t.L([(a[0]-8,a[1]),(a[0]+8,a[1])],'kdd'); t.em(tela)
        elif v=='bermuda':
            t=T(tam); b=corta(q_,j,.95 if sentado else .84); membro(t,q_,b,13.5+g*.5,12.5,c1 if not sentado else 'k',c2,c3); t.L([(b[0]-12,b[1]),(b[0]+12,b[1])],'kdd'); t.em(tela)
    y=CHAO-PE-h+5; w=26+g
    if v=='saia':
        L=p.get('saia',.45); b=[corta(d['j'],d['a'],L) for _,d in ps]; y1=max(q[1] for q in b); x0=min(q[0] for q in b)-14; x1=max(q[0] for q in b)+14; jy=min(d['j'][1] for _,d in ps); t=T(tam)
        t.P([(MEIO-w,y-8),(MEIO+w,y-8),(max(x1,MEIO+w+2),jy+2 if sentado else jy-14),(x1,y1),(MEIO+6,y1+2),(MEIO-8,y1+1),(x0,y1),(min(x0,MEIO-w-2),jy+2 if sentado else jy-14)],'k')
        t.P([(MEIO+w-9,y-8),(MEIO+w,y-8),(max(x1,MEIO+w+2),jy-14),(x1,y1),(x1-9,y1)],'kd'); t.L([(MEIO-w+6,y+8),(x0+6,y1-4)],'kl')
        if sentado: t.P([(MEIO-w+3,y-4),(MEIO+w-10,y-4),(x1-10,jy-4),(x0+5,jy-4)],'kl'); t.L([(MEIO,y+4),(MEIO-1,y1)],'kd')
        else: [t.L([(MEIO+k,y+16),(MEIO+k*1.3,y1-1)],'kd') for k in (-9,3,12)]
        t.L([(x0,y1),(x1,y1)],'kdd'); t.em(tela)
    elif not sentado: # a pelve, que junta as duas pernas
        t=T(tam); t.P([(MEIO-w,y-8),(MEIO+w,y-8),(MEIO+w,y+6),(MEIO+6,y+16),(MEIO-6,y+16),(MEIO-w,y+6)],'k'); t.P([(MEIO+w-9,y-8),(MEIO+w,y-8),(MEIO+w,y+6),(MEIO+w-10,y+11)],'kd'); t.L([(MEIO,y+4),(MEIO,y+16)],'kd'); tela.alpha_composite(t.i)
        o=contorno(t.i,C['o']); o.paste(Image.new('RGBA',(CW,CH)),(MEIO-w+1,0)) if False else None
        borda=Image.new('L',(CW,CH)); ImageDraw.Draw(borda).rectangle((0,0,MEIO-w-1,CH),fill=255); ImageDraw.Draw(borda).rectangle((MEIO+w+1,0,CW,CH),fill=255); m=Image.new('RGBA',(CW,CH)); m.paste(o,(0,0),borda); m.paste((0,0,0,0),(0,round(y)+7,CW,CH)); tela.alpha_composite(m)
    im=alarga(encolhe(no_quadro(tronco,131),encurta),g); o=quadro(); o.paste(im,(0,round(y)-131)); tela.alpha_composite(tomba(o,inclina,round(y)))
    if p.get('bengala'):
        if not sentado: x=MEIO-35-g if not costas else MEIO+35+g; m=y+7+p.get('_mao',0)*(-1 if costas else 1); bengala(tela,(x,m),(x+(-3 if not costas else 3),CHAO+4))
        elif not costas: d=ImageDraw.Draw(tela); d.line([(MEIO+38,y-1),(MEIO+38,CHAO+4)],fill=C['o'],width=5); d.line([(MEIO+38,y-1),(MEIO+38,CHAO+3)],fill=C['bg'],width=3) # encostada na perna
    return tela
def bengala(tela,mao,chao): # do punho ao chão, com o cabo por cima da mão
    d=ImageDraw.Draw(tela); (x,y),(a,b)=mao,chao; r=lambda w,c: (d.line([(x,y),(a,b)],fill=C[c],width=w),d.line([(x-6,y),(x+5,y)],fill=C[c],width=w)); r(5,'o'); d.line([(x-7,y),(x+6,y)],fill=C['o'],width=5); r(3,'bg'); d.line([(x+1,y+1),(a+1,b)],fill=C['bgd']); d.rectangle((a-2,b-2,a+2,b),fill=C['o'])
def no_colo(p,expr,pisca): # o retrato, com os cotovelos arredondados para não terminar em linha reta
    im=frame(p,expr,pisca); m=Image.new('L',im.size,255); d=ImageDraw.Draw(m)
    for x in (0,1):
        X=lambda pts: [(95-a if x else a,b) for a,b in pts]; d.polygon(X([(0,117),(8,122),(15,128),(24,131),(24,132),(0,132)]),fill=0)
    im.putalpha(ImageChops.multiply(im.getchannel('A'),m)); o=Image.new('RGBA',im.size); o.alpha_composite(contorno(im,C['o'])); o.alpha_composite(im); return o
def pausa(p,como): # o que a pessoa faz quando para no caminho, na mesma ordem de parada(): em pé, com a mão na coxa direita, ou curvada, com as duas mãos nas coxas
    r=[]; um=como=='perna'; h,pes,qx,inc=(109,[(4,0,0),(-5,-1,-12)],-3,12) if um else (99,[(6,0,0),(-2,0,0)],-22,36)
    for t in (0,1):
        fr=frame(p,'neutro' if um else 'baixo',False,pe=((5+t*2,0),(0,0)) if um else ((4,15),(4,15))); a,b=(inc+14+t*4,inc-4) if um else (inc-14,inc-16); y=dict(encurta=5 if um else 18+t)
        r+=[de_frente(p,fr,h,pes,**y),de_lado(p,h-t*(not um),pes,a,b,inc,qx=qx,gira=True),de_frente(p,costas(p,((0,0),(5+t*2,0)) if um else ((4,15),(4,15))),h,pes,costas=True,**y),de_lado(p,h-t*(not um),pes,b,a,inc,qx=qx,troca=True,gira=True)]
    return r
def caminhadas(casos): # as que a pessoa usa, no caso e nos retornos: (meio passo em pontos, quanto manca, o resto do jeito)
    r={}
    for a in casos:
        v=a.get('vel',1); j={k:a[k] for k in JEITO if a.get(k)}; S=round(38*a['passo']) if 'passo' in a else round(max(16,min(43,38*(.42+.58*v)))/3)*3
        r[(S,round(a.get('manca',0)*2)/2,json.dumps(j,sort_keys=True))]=j
    return [(S,m,j) for (S,m,_),j in sorted(r.items(),key=lambda x:(x[0][2]!='{}',x[0][1],-x[0][0],x[0][2]))]
def antebraco(p,im,lado_): # dobrado na frente do corpo, visto de frente; lado_: 0 é a esquerda do desenho
    t=T(im.size); X=lambda q: (95-q[0],q[1]) if lado_ else q; curta=C.get('curta'); m=X((44,113)); t.E(m[0]-5,m[1]-5,m[0]+6,m[1]+5,'sh' if lado_ else 's'); membro(t,X((13,112)),X((40,112)),5.5,5,*(('s','sh','sl') if curta else ('b','bd','bl'))); t.E(X((13,112))[0]-6,106,X((13,112))[0]+6,118,'bd' if lado_ else 'b'); t.em(im); return im
def parada(p,j): # em pé, com a postura de quem anda assim: de frente, de lado (vê-se a direita), de costas, de lado (vê-se a esquerda); depois os mesmos com a mão que treme um ponto fora do lugar
    (bd,be),(cd,ce)=j.get('bracos',(1,1)),j.get('cotovelo',(0,0)); tr=j.get('tronco',0); b=j.get('base',0); h=111-7*j.get('joelhos',0); pes=[(2,0,0),(-2,0,0)]; r=[]
    for t in (0,1):
        fr=frame(p,'neutro',False,pe=((t*2,cd),(0,ce))); [antebraco(p,fr,i) for i,c in enumerate((cd,ce)) if c>60]
        r+=[de_frente(p,fr,h,pes,encurta=tr*.6,base=b),de_lado(p,h,pes,2+t*4,2,tr,cot=(cd,ce),gira=True),de_frente(p,costas(p,((0,ce),(t*2,cd))),h,pes,encurta=tr*.6,costas=True,base=b),de_lado(p,h,pes,2,2+t*4,tr,cot=(ce,cd),troca=True,gira=True)]
    return r
def respira(im,y): # o peito sobe um ponto e a cintura fica onde está
    o=im.copy(); y=round(y); o.paste(Image.new('RGBA',(CW,y)),(0,0)); o.paste(im.crop((0,1,CW,y)),(0,0)); o.paste(im.crop((0,y-1,CW,y)),(0,y-1)); return o
MAO_NO_COLO=(44,161)
def treme(im): # as mãos ficam uma sobre a outra, e o que se vê é o punho subir e descer
    x,y=MAO_NO_COLO; o=im.copy(); o.paste(im.crop((x,y+1,x+42,y+22)),(x,y)); return o
SENTA=(64,[(44,0,0),(41,0,0)]); LEVANTA=[(70,[(38,0,0),(34,0,0)],19,.38,16,-6),(86,[(14,0,0),(4,0,0)],15,.3,12,-8),(104,[(3,0,0),(-12,0,0)],8,.2,6,-1)]
def folha(p,ap,andares):
    pintar(p); vestir(p,ap); p=dict(p); p['_k']={'largo':4,'magro':-3}.get(p.get('corpo','largo' if p.get('largo') else ''),0); pe=lambda k=0,e='neutro',b=False: frame(p,e,b,pe=k); em_pe=[(2,0,0),(-2,0,0)]; l=[]
    l.append([de_frente(p,no_colo(p,e,b),*SENTA,c=.4,sentado=True) for e,b in R_['QUADROS']]+[de_lado(p,*SENTA,sentado=True),de_frente(p,costas(p,0,True),*SENTA,c=.1,costas=True,sentado=True),de_frente(p,pe(0,'neutro',True),111,em_pe)])
    l.append([de_frente(p,pe(),111,em_pe),de_lado(p,111,em_pe),de_frente(p,costas(p),111,em_pe,costas=True)]+[de_frente(p,pe(0,'baixo'),109,[(5,0,0),(-4,0,0)],encurta=9),de_lado(p,109,[(7,0,0),(-6,0,0)],12,8,15),de_frente(p,costas(p),109,[(5,0,0),(-4,0,0)],encurta=9,costas=True)]+[de_frente(p,pe(0,'baixo'),111,em_pe)])
    l=[l[0],[respira(q,155 if k<7 else 105) for k,q in enumerate(l[0])],l[1],[respira(q,105) for q in l[1]]]
    l.append([de_frente(p,no_colo(p,'neutro',False) if i==0 else pe(),h,ps,c=c,encurta=e,sentado=i==0) for i,(h,ps,inc,c,e,qx) in enumerate(LEVANTA)]+[de_lado(p,h,ps,20-6*i,14-4*i,inc,sentado=False,qx=qx) for i,(h,ps,inc,c,e,qx) in enumerate(LEVANTA)])
    l.append([de_frente(p,costas(p),h,ps,c=.1,encurta=e,costas=True) for h,ps,inc,c,e,qx in LEVANTA]); info=[]
    for S,m,j in caminhadas(andares):
        info.append(dict(passo=S,manca=m,linha=len(l),volta=round(4*S*METRO,3))); ang=lambda k: 24*S/38*math.cos(k*math.pi/4); fr=[];co=[];la=[];lb=[]
        if j:
            info[-1]['jeito']=j; (bd,be),(cd,ce)=j.get('bracos',(1,1)),j.get('cotovelo',(0,0)); tr=j.get('tronco',0); S2=max(S,24) # quem anda curto por outro motivo ainda balança os braços
            for k in range(8):
                h,ps=andar(k,S,m,j); no_apoio={4:.4,5:1,6:1,7:1,0:.4}.get(k,0); pende=no_apoio*(5.5*m+j.get('pende',0))-(1.5*m if k in (1,2,3) else 0)+j.get('oscila',0)*math.cos((k-1)*math.pi/4); onda=math.cos(k*math.pi/4)*S2/38
                gira=j.get('ceifa',0)*{1:7,2:17,3:13,4:4}.get(k,0); d,e=(7*onda*bd,cd),(-7*onda*be,ce); tb=dict(encurta=tr*.6,base=j.get('base',0),volta=gira,abre=5*m) # na metade em que a direita vai à frente, k de 1 a 4
                q=frame(p,'neutro',False,pe=(d,e)); [antebraco(p,q,i) for i,c in enumerate((cd,ce)) if c>60]
                fr.append(de_frente(p,q,h,ps,inclina=-pende*.8,**tb)); co.append(de_frente(p,costas(p,((-e[0],ce),(-d[0],cd))),h,ps,inclina=pende*.8,costas=True,**tb))
                AD,AE=24*onda*bd+(14 if cd>60 else 0),-24*onda*be; inc=2+4*m+tr
                la.append(de_lado(p,h,ps,AD,AE,inc,cot=(cd,ce),gira=True)); lb.append(de_lado(p,h,ps,AE,AD,inc,cot=(ce,cd),troca=True,gira=True))
            info[-1]['parada']=len(l)+4; l+=[fr,co,la,lb,parada(p,j)]
            if j.get('para'): info[-1]['pausa']=len(l); l.append(pausa(p,j['para']))
            continue
        for k in range(8):
            h,ps=andar(k,S,m); lado_=(5.5*m if k in (5,6,7) else -1.5*m if k in (1,2,3) else 0); b=round(7*S/38*math.cos(k*math.pi/4)) # os braços vão ao contrário das pernas
            fr.append(de_frente(p,pe(b),h,ps,inclina=-lado_*.8,abre=5*m)); co.append(de_frente(p,costas(p,b),h,ps,inclina=lado_*.8,costas=True,abre=5*m))
            la.append(de_lado(p,h,ps,ang(k),-ang(k),2+4*m)); lb.append(de_lado(p,h,ps,-ang(k),ang(k),2+4*m,troca=True))
        l+=[fr,co,la]+([lb] if m else [])
    if any(any(a.get('treme_mao') or []) for a in andares): # sentada, a mão treme no colo: as duas primeiras linhas de novo, com as mãos um ponto acima
        for i in info: i['senta']=len(l)
        l+=[[treme(q) for q in x] for x in l[:2]]
    f=Image.new('RGBA',(CW*8,CH*len(l)))
    for i,x in enumerate(l):
        for k,q in enumerate(x): f.paste(q,(CW*k,CH*i))
    return f,info
def acha(d): # todos os campos "andar" do caso, somados ao de base como o jogo faz; "muda" é o jeito de uma parte do caminho
    base=d.get('andar',{}); t=[base]+[{**base,**v['andar']} for v in d['retorno']['versoes'] if 'andar' in v]; return t+[{**a,**a['muda']} for a in t if a.get('muda')]
def andadores(): # um corpo só, de bermuda e descalço, para mostrar cada marcha no treino
    c=os.path.join(CASOS,'marcha.json')
    return {'marcha_'+m['id']:dict(ANDADOR,andar=[m['andar']]) for m in json.load(open(c,encoding='utf-8'))['treino']} if os.path.exists(c) else {}
if __name__=='__main__':
    os.makedirs(ARTE,exist_ok=True); J=os.path.join(ARTE,'corpos.json'); info=json.load(open(J,encoding='utf-8')) if os.path.exists(J) else {}; so=sys.argv[1:]
    for n,p in {**PESSOAS,**EQUIPE,**PEDESTRES,**andadores()}.items():
        if so and n not in so: continue
        c=os.path.join(CASOS,p.get('de',n)+'.json'); d=json.load(open(c,encoding='utf-8')) if os.path.exists(c) else dict(aparencia=p.get('aparencia'),andar=p['andar'][0] if n.startswith('marcha_') else {},retorno=dict(versoes=[dict(andar=dict(vel=v)) for v in p.get('andar',[]) if not isinstance(v,dict)]))
        if not d['aparencia']: continue
        if 'de' in p: d['retorno']=dict(versoes=[v for v in d['retorno']['versoes'] if v.get('traje')==n]) # só os passos dos dias em que aparece assim
        f,info[n]=folha(p,d['aparencia'],acha(d)); f.save(os.path.join(ARTE,n+'.png'))
    json.dump(info,open(J,'w',encoding='utf-8',newline='\n'),indent=1)
    s=Image.new('RGBA',(40,20)) # a sombra no chão, pontilhada na borda
    for y in range(20):
        for x in range(40):
            d=math.hypot((x-19.5)/19.5,(y-9.5)/9.5)
            if d<.72 or (d<1 and (x+y)%2==0): s.putpixel((x,y),(20,12,30,96))
    s.save(os.path.join(ARTE,'..','sombra.png'))
