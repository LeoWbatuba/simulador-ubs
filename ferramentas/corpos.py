# Tronco de quem anda ou espera na UBS: de frente, de costas e de lado, em pé e sentado. As pernas são peças em volume, feitas no jogo.
# Usa as mesmas pessoas e cores de retratos.py. Grava arte/corpos/<nome>.png, com onze quadros de 96x150.
import os, math, runpy
from PIL import Image, ImageDraw
AQUI=os.path.dirname(os.path.abspath(__file__))
R_=runpy.run_path(os.path.join(AQUI,'retratos.py')); C,frame,pintar,PESSOAS=R_['C'],R_['frame'],R_['pintar'],R_['PESSOAS']; bracos_soltos=R_['bracos_soltos']
ARTE=os.path.join(AQUI,'..','arte','corpos'); W,H=96,150
# quem trabalha na UBS
EQUIPE={'recepcao':dict(cachos=True,roupa='uniforme',cor=dict(s='8a5a42',sl='a8745a',sh='6b4332',sd='52332a',ch='9c5f50',h='2b2026',hl='574049',hd='1e161b',g='574049',b='3f9c8f',bl='6fc3b5',bd='2d7569',bo='1d4f48',lip='a04a4c',lipd='6e2f33')),
 'farmaceutica': dict(cabelo='rabo',oculos=True,roupa='cardiga',cor=dict(s='e8bfa0',sl='f5d6bc',sh='c4937a',sd='9f6f5c',ch='dd9384',h='4a2f28',hl='79503f',hd='33201c',g='6a463a',b='f3f4f6',bl='ffffff',bd='c5ccd6',bo='6a7590',v='3a9c96',lip='b5615c',lipd='854441',ocu='2a2438')),
 'farmaceutico': dict(cabelo='curto',homem=True,barba=True,roupa='cardiga',cor=dict(s='8a5a42',sl='a8745a',sh='6b4332',sd='52332a',ch='9c5f50',h='2b2026',hl='574049',hd='1e161b',g='574049',b='f3f4f6',bl='ffffff',bd='c5ccd6',bo='6a7590',v='5fa455',lip='8a4a42',lipd='5a2f2b'))}
# quem passa na rua; nenhum deles é paciente
PEDESTRES={
 'rua_1': dict(cabelo='cheio',homem=True,roupa='polo',cor=dict(s='b8835c',sl='cf9d75',sh='936347',sd='754c38',ch='bb765c',h='33262a',hl='57434a',hd='231a1e',g='57434a',b='4f86c6',bl='86b7e6',bd='3a639f',bo='28406a',v='f7f7f2',lip='99594a',lipd='6b3a33')),
 'rua_2': dict(cabelo='solto',cor=dict(s='6f4433',sl='8a5a44',sh='54322a',sd='3f2520',ch='85493c',h='2c2027',hl='54404b',hd='1f161b',g='54404b',hx='2c2027',b='f2c14e',bl='f7d98a',bd='d1933f',bo='7d5a1d',lip='8a3f43',lipd='5a2629')),
 'rua_3': dict(cabelo='bone',homem=True,roupa='moletom',cor=dict(s='d9946c',sl='eab48c',sh='b3704f',sd='8d5440',ch='d8705a',h='6b4a35',hl='8d6a4c',hd='4d3526',g='8d6a4c',b='5fa455',bl='93c866',bd='3f7a4c',bo='28502f',cap='d1495b',capd='a3344e',lip='a8604f',lipd='7a4338')),
 'rua_4': dict(cabelo='chanel',roupa='social',cor=dict(s='e8bfa0',sl='f5d6bc',sh='c4937a',sd='9f6f5c',ch='dd9384',h='7a3b2a',hl='a05a40',hd='54261c',g='a05a40',b='7d5a9c',bl='a07fc0',bd='5d4180',bo='3b2a55',lip='b5615c',lipd='854441')),
 'rua_5': dict(cabelo='raspado',homem=True,barba=True,roupa='camiseta',cor=dict(s='7b5140',sl='946655',sh='5f3d32',sd='482d26',ch='80564a',h='2c2027',hl='4a3a42',hd='1f161b',g='4a3a42',b='d1495b',bl='e58fa0',bd='a3344e',bo='5f1d28',lip='7a3d3c',lipd='54272a')),
}
CURTOS=('curto','cheio','raspado','calvo','bone','franja')
class T: # uma peça: pinta sem contorno e depois ganha um, de um ponto
    def __init__(s): s.i=Image.new('RGBA',(W,H)); s.d=ImageDraw.Draw(s.i)
    def P(s,pts,c): s.d.polygon([tuple(q) for q in pts],fill=C[c])
    def L(s,pts,c,w=1): s.d.line([tuple(q) for q in pts],fill=C[c],width=w)
    def E(s,x0,y0,x1,y1,c): s.d.ellipse((x0,y0,x1,y1),fill=C[c])
    def R(s,x0,y0,x1,y1,c): s.d.rectangle((x0,y0,x1,y1),fill=C[c])
    def em(s,tela,borda='o'):
        a=s.i.load(); o=Image.new('RGBA',(W,H)); q=o.load()
        for y in range(H):
            for x in range(W):
                if a[x,y][3]==0 and any(0<=x+i<W and 0<=y+j<H and a[x+i,y+j][3] for i,j in ((0,1),(1,0),(0,-1),(-1,0))): q[x,y]=C[borda]
        tela.alpha_composite(o); tela.alpha_composite(s.i)
def estampa(p,t):
    r=p.get('roupa'); px=t.i.load(); pano={C[c] for c in ('b','bl','bd')}
    for y in range(74,134):
        for x in range(W):
            if px[x,y] in pano:
                if r=='xadrez' and ((x-12)%10<2 or (y-82)%9==0): px[x,y]=C['v']
                if r=='time' and (x-18)%14<6 and y>76: px[x,y]=C['v']
    if p.get('manchas'):
        for x,y,k in ((34,88,4),(58,98,3),(44,112,4),(62,120,3)): t.E(x,y,x+k,y+k-1,'w')
def costas(p,passo=0,sentado=False):
    tela=Image.new('RGBA',(W,H)); d=ImageDraw.Draw(tela); cab=p.get('cabelo','coque')
    bracos_soltos(d,0 if sentado else passo)
    if sentado: d.rectangle((0,118,95,149),fill=(0,0,0,0)) # os antebraços estão no colo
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
    if cab=='lenco': t=T(); t.P([(40,38),(56,38),(54,46),(42,46)],'lk'); t.P([(44,45),(36,58),(42,60),(48,47)],'lkd'); t.P([(50,45),(60,57),(54,60),(47,47)],'lk'); t.em(tela)
    return tela
def braco(p,angulo): # de lado, preso no ombro
    t=T(); a=math.radians(angulo); g=lambda x,y:(46+x*math.cos(a)+y*math.sin(a),80-x*math.sin(a)+y*math.cos(a))
    m=g(1,55); t.E(m[0]-5,m[1]-7,m[0]+5,m[1]+7,'s'); t.P([g(-7,-3),g(0,-8),g(7,-2),g(7,24),g(6,50),g(-5,50),g(-8,24)],'b'); t.P([g(-7,-3),g(-3,-6),g(-3,50),g(-5,50),g(-8,24)],'bd'); t.L([g(5,2),g(5,24)],'bl'); t.L([g(-5,50),g(6,50)],'bo')
    return t
def braco_no_colo(p):
    t=T(); t.E(66,110,78,120,'s'); t.P([(39,78),(46,72),(53,79),(54,98),(68,109),(68,119),(46,114),(39,100)],'b'); t.P([(39,78),(42,76),(43,102),(50,114),(44,112),(38,100)],'bd'); t.L([(51,82),(51,98),(66,110)],'bl'); return t
def braco_no_rosto(p):
    t=T(); t.P([(39,78),(46,72),(53,80),(56,98),(60,72),(67,74),(64,108),(54,112),(42,104)],'b'); t.P([(39,78),(42,76),(45,102),(54,112),(42,104)],'bd'); t.P([(60,72),(58,52),(63,46),(68,50),(68,74)],'s'); t.L([(61,52),(62,60)],'sh'); return t
def lado(p,angulo=0,sentado=False): # olhando para a direita
    tela=Image.new('RGBA',(W,H)); cab=p.get('cabelo','coque'); r=p.get('roupa'); homem=p.get('homem',False)
    if not sentado and not p.get('mao_no_rosto'): braco(p,-angulo).em(tela) # o braço de lá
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
    if p.get('barba'): t=T(); t.P([(45,42),(50,45),(58,46),(63,47),(66,48),(62,51),(67,53),(66,59),(57,61),(48,56),(43,48)],'h'); t.L([(52,50),(54,54)],'hl'); t.L([(58,53),(60,57)],'hl'); tela.alpha_composite(t.i); q=ImageDraw.Draw(tela); q.line([(63,51),(67,51)],fill=C['lip'],width=1)
    if p.get('bigode'): t=T(); t.P([(58,48),(62,46),(68,46),(69,49),(62,50)],'h'); tela.alpha_composite(t.i)
    q=ImageDraw.Draw(tela)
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
    if cab=='lenco': t=T(); t.P([(28,28),(16,24),(14,32),(27,36)],'lk'); t.P([(27,34),(17,42),(20,50),(29,38)],'lkd'); t.em(tela)
    q=ImageDraw.Draw(tela)
    if p.get('oculos'): q.rounded_rectangle((57,30,66,39),2,outline=C['ocu']); q.line([(56,33),(46,34)],fill=C['ocu'])
    if not homem and not p.get('sem_joias') and cab not in ('chanel','solto','trancas'): q.rectangle((46,43,47,44),fill=C['gold'])
    (braco_no_rosto(p) if p.get('mao_no_rosto') else braco_no_colo(p) if sentado else braco(p,angulo)).em(tela)
    return tela
def folha(p):
    pintar(p); f=Image.new('RGBA',(W*11,H))
    q=[frame(p,'neutro',pe=0),frame(p,'neutro',pe=-3),frame(p,'neutro',pe=3),costas(p),costas(p,-3),costas(p,3),lado(p),lado(p,24),lado(p,-22),lado(p,0,True),costas(p,0,True)]
    for k,i in enumerate(q): f.paste(i,(W*k,0))
    return f
if __name__=='__main__':
    os.makedirs(ARTE,exist_ok=True)
    for n,p in {**PESSOAS,**EQUIPE,**PEDESTRES}.items(): folha(p).save(os.path.join(ARTE,n+'.png'))
