# Retratos de quem é atendido: cinco quadros (neutro, piscando, olhar baixo, choro, sorriso), 96x132, do colo para cima.
# As caras de quem está sendo examinado (incomodo, dor, ar_preso) só entram nas folhas de avental.py.
import os
from PIL import Image, ImageDraw
def h(s): return tuple(int(s[i:i+2],16) for i in (0,2,4))+(255,)
BASE=dict(o='2b1b26',bg='a8703f',bgd='7a4c2a',rb='d47a68',s='b47350',sl='cf9068',sh='8f5440',sd='6f3f36',ch='c0705a',h='33222a',hl='5b3d42',hd='22161d',g='8a7f88',
 b='8a6bb0',bl='a98ccb',bd='634a8a',bo='463466',w='f3ece2',i='3b2320',lip='9a4a48',lipd='74333a',ap='e8e4da',apd='c3bdb6',t='8fd0e8',gold='e0b04e')
C={}
W,H=96,132
def frame(p,expr,blink=False,b=0,pe=None): # pe: em pé, com os braços soltos; o número é quanto um desce e o outro sobe
    cab=p.get('cabelo','coque'); homem=p.get('homem',False); joias=not homem and not p.get('sem_joias')
    if pe is not None: p['_mao']=pe[0][0] if isinstance(pe,tuple) else pe # quanto a mão da bengala desceu
    curto=cab in ('curto','cheio','raspado','calvo','bone','palha','franja')
    im=Image.new('RGBA',(W,H if pe is None else 150)); d=ImageDraw.Draw(im)
    P=lambda pts,c: d.polygon(pts,fill=C[c]); L=lambda pts,c,w=1: d.line(pts,fill=C[c],width=w); E=lambda x0,y0,x1,y1,c: d.ellipse((x0,y0,x1,y1),fill=C[c])
    R=lambda x0,y0,x1,y1,c: d.rectangle((x0,y0,x1,y1),fill=C[c])
    dy=b
    # tronco / ombros
    if pe is not None: bracos_soltos(d,pe)
    body=[(38,66+dy),(24,71+dy),(14,78+dy),(9,90+dy),(6,112),(5,131),(91,131),(90,112),(87,90+dy),(82,78+dy),(72,71+dy),(58,66+dy)]
    if pe is None: P(body,'o')
    else: P([(38,66),(24,71),(16,78),(14,91),(19,108),(20,134),(76,134),(77,108),(82,91),(80,78),(72,71),(58,66)],'o')
    tronco=[(39,67),(25,72),(17,79),(15,91),(20,108),(21,133),(75,133),(76,108),(81,91),(79,79),(71,72),(57,67)]
    P(tronco if pe is not None else [(39,67+dy),(25,72+dy),(16,79+dy),(11,91+dy),(8,112),(7,131),(89,131),(88,112),(85,91+dy),(80,79+dy),(71,72+dy),(57,67+dy)],'b')
    if pe is None:
        P([(66,70+dy),(71,72+dy),(80,79+dy),(85,91+dy),(88,112),(89,131),(74,131),(75,100),(72,84+dy)],'bd')
        P([(25,72+dy),(17,79+dy),(12,91+dy),(10,106),(16,100),(20,86+dy),(32,74+dy)],'bl')
        L([(22,92+dy),(20,112),(21,131)],'bo'); L([(75,92+dy),(77,112),(76,131)],'bo')
    else: P([(66,70),(71,72),(79,79),(81,91),(76,108),(75,133),(66,133),(68,100),(66,84)],'bd'); P([(25,72),(18,79),(16,90),(22,88),(32,74)],'bl')
    L([(30,96+dy),(34,104),(33,116)],'bd'); L([(62,94+dy),(60,106),(63,118)],'bd')
    # decote e pescoco
    P([(37,67+dy),(48,86+dy),(59,67+dy)],'bo'); P([(39,66+dy),(48,83+dy),(57,66+dy)],'s'); P([(48,83+dy),(57,66+dy),(50,66+dy)],'sh')
    if p.get('pescoco'): R(35,52+dy,61,70+dy,'o'); R(36,52+dy,60,69+dy,'sh'); R(36,60+dy,46,69+dy,'s'); L([(37,59+dy),(59,59+dy)],'sd',2) # largo
    else: R(40,54+dy,56,69+dy,'sh'); R(40,62+dy,46,69+dy,'s'); L([(40,58+dy),(56,58+dy)],'sd',2)
    if joias: L([(41,68+dy),(48,78+dy),(55,68+dy)],'gold'); R(47,78+dy,49,80+dy,'gold')
    roupa(p,P,L,R,E,dy,d,pe)
    # antebracos e maos juntas no colo
    if pe is None:
        B_=('s','sl','sh','o') if p.get('roupa')=='avental' or p.get('manga_curta') else ('b','bl','bd','bo') # de manga curta, o antebraço é pele
        if p.get('mao_nas_costas'): # o cotovelo sai para o lado, e a mão some atrás
            P([(16,84+dy),(7,92+dy),(1,108),(2,118),(10,122),(20,116),(22,100)],'bo'); P([(16,86+dy),(8,93+dy),(3,108),(4,116),(10,120),(18,114),(20,100)],'b'); L([(9,95+dy),(5,108),(6,115)],'bl')
        else: P([(13,131),(16,118),(30,112),(44,118),(44,131)],B_[3]); P([(15,131),(18,120),(30,114),(42,120),(42,131)],B_[0]); L([(18,120),(30,114),(40,118)],B_[1])
        P([(83,131),(80,118),(66,112),(52,118),(52,131)],B_[3]); P([(81,131),(78,120),(66,114),(54,120),(54,131)],B_[2])
        if p.get('roxo'): E(65,116,76,124,'rx'); E(68,117,74,122,'rxd') # a mancha no braço esquerdo
        if p.get('caderno'): # no colo, sob as mãos
            P([(24,106),(66,103),(70,126),(27,130)],'o'); P([(25,107),(65,104),(69,125),(28,129)],'lip'); P([(29,108),(64,106),(67,123),(31,126)],'w')
            for a in range(4): L([(33+a,111+a*3),(62+a,109+a*3)],'g')
        E(37,115,60,130,'o'); E(38,116,59,129,'s'); E(40,117,54,123,'sl')
        for x in (43,47,51,55): L([(x,120),(x+1,127)],'sh')
        if p.get('unhas'):
            for x,c in ((41,'u1'),(45,'u2'),(49,'u3'),(53,'u4')): R(x,126-(x in (41,53)),x+1,128-(x in (41,53)),c)
    # cabelo atras + coque
    hy=dy+(1 if expr=='baixo' else 0)
    if cab in ('raspado','calvo'): pass
    elif curto: E(27,9+hy,69,46+hy,'o'); E(28,10+hy,68,45+hy,'h')
    elif cab=='chanel':
        P([(24,30+hy),(30,14+hy),(48,7+hy),(66,14+hy),(72,30+hy),(73,54+hy),(66,60+hy),(30,60+hy),(23,54+hy)],'o'); P([(25,30+hy),(31,15+hy),(48,8+hy),(65,15+hy),(71,30+hy),(72,53+hy),(65,59+hy),(31,59+hy),(24,53+hy)],'h'); P([(60,14+hy),(65,15+hy),(71,30+hy),(72,53+hy),(65,59+hy),(61,59+hy)],'hd')
    elif cab=='solto':
        P([(23,32+hy),(29,14+hy),(48,6+hy),(67,14+hy),(73,32+hy),(78,70+dy),(80,96+dy),(68,98+dy),(62,60+hy),(34,60+hy),(28,98+dy),(16,96+dy),(18,70+dy)],'o'); P([(24,32+hy),(30,15+hy),(48,7+hy),(66,15+hy),(72,32+hy),(77,70+dy),(78,94+dy),(69,96+dy),(62,58+hy),(34,58+hy),(27,96+dy),(18,94+dy),(19,70+dy)],'h')
        P([(66,40+hy),(72,40+hy),(77,70+dy),(78,94+dy),(72,95+dy)],'hd')
        for x in (20,24): L([(x+5,44+hy),(x+1,70+dy),(x,92+dy)],'hl')
        P([(18,80+dy),(27,82+dy),(27,96+dy),(18,94+dy)],'hx'); P([(77,80+dy),(68,82+dy),(69,96+dy),(78,94+dy)],'hx')
    elif cab=='trancas':
        E(25,8+hy,71,54+hy,'o'); E(26,9+hy,70,53+hy,'h')
        for x0,x1 in ((25,20),(29,26),(67,72),(63,68)):
            for k in range(9):
                x=x0+(x1-x0)*k/8; y=34+hy+k*7; E(x-3,y,x+3,y+8,'o'); E(x-2,y+1,x+2,y+7,'h'); L([(x-1,y+3),(x+1,y+5)],'hl')
            E(x1-2,96+dy,x1+2,100+dy,'gold')
    elif cab=='rabo':
        P([(66,16+hy),(78,22+hy),(82,42+hy),(78,66+dy),(70,72+dy),(73,46+hy),(68,30+hy)],'o'); P([(67,18+hy),(77,23+hy),(80,42+hy),(77,64+dy),(72,68+dy),(75,46+hy),(69,30+hy)],'h'); L([(76,26+hy),(78,44+hy),(76,60+dy)],'hl'); E(65,17+hy,71,25+hy,'lip')
        E(26,9+hy,70,50+hy,'o'); E(27,10+hy,69,49+hy,'h')
    elif cab=='lenco' and p.get('turbante'):
        E(25,8+hy,71,54+hy,'o'); E(26,9+hy,70,53+hy,'h')
    elif cab=='lenco':
        P([(66,34+hy),(78,30+hy),(80,38+hy),(70,42+hy)],'o'); P([(68,35+hy),(77,31+hy),(78,37+hy),(70,40+hy)],'lk'); P([(66,40+hy),(76,46+hy),(72,54+hy),(66,46+hy)],'o'); P([(67,42+hy),(74,47+hy),(71,51+hy)],'lkd')
        E(25,8+hy,71,54+hy,'o'); E(26,9+hy,70,53+hy,'h')
    else:
        E(38,0+hy,58,14+hy,'o'); E(39,1+hy,57,13+hy,'h'); L([(43,4+hy),(48,2+hy),(53,4+hy)],'hl'); L([(42,8+hy),(48,6+hy),(54,8+hy)],'hl')
        E(25,8+hy,71,54+hy,'o'); E(26,9+hy,70,53+hy,'h')
        if p.get('cachos'):
            for x,y in ((37,6),(41,1),(48,-1),(55,1),(59,6),(28,18),(25,27),(26,36),(68,18),(71,27),(70,36),(33,12),(63,12)): E(x-4,y-1+hy,x+4,y+7+hy,'o'); E(x-3,y+hy,x+3,y+6+hy,'h'); d.arc((x-2,y+1+hy,x+2,y+5+hy),180,330,fill=C['hl'])
    # orelhas
    for x in (26,66): E(x,33+hy,x+5,42+hy,'o'); E(x+1,34+hy,x+4,41+hy,'sh' if x>50 else 's')
    if joias: R(28,43+hy,29,44+hy,'gold'); R(68,43+hy,69,44+hy,'gold')
    # rosto
    f=[(31,24+hy),(35,18+hy),(48,16+hy),(61,18+hy),(65,24+hy),(66,38+hy),(63,49+hy),(56,57+hy),(48,60+hy),(40,57+hy),(33,49+hy),(30,38+hy)]
    if p.get('largo'): f=[(x+(-2 if x<40 else 2 if x>56 else 0) if y>30+hy else x,y+(1 if y>50+hy else 0)) for x,y in f]
    lua=lambda l: [(48+(x-48)*1.22,y+(2 if y>50+hy else 0)) if y>28+hy else (48+(x-48)*1.08,y) for x,y in l] # o rosto que arredondou
    if p.get('lua'): f=lua(f)
    P(f,'o'); g=[(32,24+hy),(36,19+hy),(48,17+hy),(60,19+hy),(64,24+hy),(65,38+hy),(62,48+hy),(55,56+hy),(48,58+hy),(41,56+hy),(34,48+hy),(31,38+hy)]
    if p.get('largo'): g=[(x+(-2 if x<40 else 2 if x>56 else 0) if y>30+hy else x,y+(1 if y>50+hy else 0)) for x,y in g]
    if p.get('lua'): g=lua(g)
    P(g,'s'); P([(60,22+hy),(64,24+hy),(65,38+hy),(62,48+hy),(55,56+hy),(49,58+hy),(56,50+hy),(60,40+hy)],'sh')
    P([(35,24+hy),(45,21+hy),(46,27+hy),(36,29+hy)],'sl'); E(34,40+hy,42,46+hy,'sl'); E(35,43+hy,41,46+hy,'ch'); E(54,43+hy,60,46+hy,'ch')
    # cabelo frente (repartido)
    if cab=='calvo':
        for a,b_ in ((-1,29),(1,67)): P([(b_-1,26+hy),(b_+a*2,28+hy),(b_+a*2,40+hy),(b_-a*1,40+hy)],'h')
        L([(38,20+hy),(46,18+hy)],'sl',2)
    elif cab=='raspado':
        P([(29,33+hy),(30,21+hy),(37,14+hy),(48,12+hy),(59,14+hy),(66,21+hy),(67,33+hy),(65,33+hy),(63,24+hy),(56,20+hy),(40,20+hy),(33,24+hy),(31,33+hy)],'o'); P([(30,32+hy),(31,21+hy),(38,15+hy),(48,13+hy),(58,15+hy),(65,21+hy),(66,32+hy),(62,23+hy),(56,19+hy),(40,19+hy),(34,23+hy)],'h')
        for a in range(5): d.point((37+a*5,16+hy+(a%2)),fill=C['hl'])
    elif cab in ('cheio','franja'):
        base=26 if cab=='franja' else 21
        P([(28,34+hy),(28,20+hy),(35,10+hy),(48,7+hy),(61,10+hy),(68,20+hy),(68,34+hy),(65,33+hy),(64,base-1+hy),(58,base-2+hy),(52,base+1+hy),(46,base-2+hy),(40,base+1+hy),(34,base-1+hy),(31,33+hy)],'h'); P([(60,10+hy),(68,20+hy),(68,34+hy),(65,33+hy),(64,base-1+hy),(59,base-2+hy)],'hd')
        for a in range(4): L([(36+a*7,11+hy-(a in (1,2))*2),(34+a*8,17+hy)],'hl')
    elif cab=='bone':
        P([(28,34+hy),(29,24+hy),(67,24+hy),(68,34+hy),(65,33+hy),(64,26+hy),(32,26+hy),(31,33+hy)],'h')
        P([(28,25+hy),(29,14+hy),(38,6+hy),(58,6+hy),(67,14+hy),(68,25+hy)],'o'); P([(29,23+hy),(30,15+hy),(39,7+hy),(57,7+hy),(66,15+hy),(67,23+hy)],'cap'); P([(56,7+hy),(66,15+hy),(67,23+hy),(60,23+hy)],'capd'); L([(48,7+hy),(48,21+hy)],'capd'); R(43,12+hy,53,18+hy,'w'); L([(45,15+hy),(51,15+hy)],'capd')
        P([(26,27+hy),(32,21+hy),(64,21+hy),(70,27+hy),(60,26+hy),(36,26+hy)],'o'); P([(28,26+hy),(33,22+hy),(63,22+hy),(68,26+hy),(60,24+hy),(36,24+hy)],'capd')
    elif cab=='palha': # chapéu de palha, de aba larga
        P([(28,36+hy),(29,24+hy),(67,24+hy),(68,36+hy),(65,35+hy),(64,27+hy),(32,27+hy),(31,35+hy)],'h')
        P([(32,24+hy),(33,10+hy),(39,4+hy),(57,4+hy),(63,10+hy),(64,24+hy)],'o'); P([(33,23+hy),(34,11+hy),(40,5+hy),(56,5+hy),(62,11+hy),(63,23+hy)],'cap'); P([(55,5+hy),(62,11+hy),(63,23+hy),(57,23+hy)],'capd')
        E(14,16+hy,82,31+hy,'o'); E(15,17+hy,81,30+hy,'cap'); P([(33,24+hy),(63,24+hy),(66,30+hy),(30,30+hy)],'capd'); R(33,15+hy,63,20+hy,'fita')
        for a in range(5): L([(18+a*3,22+hy+a%2),(24+a*3,21+hy+a%2)],'capd'); L([(66+a*2,21+hy+a%2),(70+a*2,22+hy+a%2)],'capd')
        for a in range(4): L([(37+a*6,8+hy),(37+a*6,13+hy)],'capd')
    elif cab=='chanel':
        P([(27,44+hy),(26,24+hy),(36,12+hy),(52,10+hy),(48,17+hy),(38,23+hy),(33,32+hy),(32,48+hy)],'h'); P([(69,46+hy),(70,24+hy),(62,13+hy),(50,10+hy),(52,17+hy),(60,22+hy),(64,30+hy),(65,48+hy)],'hd')
        for a in range(3): L([(47-a*4,12+hy+a),(36-a*3,20+hy+a*2),(29,34+hy+a)],'hl')
    elif cab=='lenco':
        P([(27,31+hy),(28,18+hy),(37,9+hy),(48,7+hy),(59,9+hy),(68,18+hy),(69,31+hy),(58,23+hy),(48,21+hy),(38,23+hy)],'o'); P([(28,28+hy),(29,18+hy),(38,10+hy),(48,8+hy),(58,10+hy),(67,18+hy),(68,28+hy),(58,21+hy),(48,19+hy),(38,21+hy)],'lk'); P([(59,10+hy),(67,18+hy),(68,28+hy),(61,23+hy)],'lkd')
        if p.get('turbante'): # o pano enrolado no alto da cabeça
            P([(33,13+hy),(30,6+hy),(36,0+hy),(48,-2+hy),(60,0+hy),(66,6+hy),(63,13+hy),(48,17+hy)],'o'); P([(34,12+hy),(31,6+hy),(37,1+hy),(48,-1+hy),(59,1+hy),(65,6+hy),(62,12+hy),(48,15+hy)],'lk'); P([(52,-1+hy),(59,1+hy),(65,6+hy),(62,12+hy),(54,14+hy),(58,6+hy)],'lkd')
            L([(34,9+hy),(42,5+hy),(52,4+hy),(62,8+hy)],'fl'); L([(32,6+hy),(40,2+hy),(50,1+hy)],'lkd'); L([(30,22+hy),(40,13+hy),(48,17+hy),(57,13+hy),(66,22+hy)],'lkd'); L([(31,26+hy),(42,17+hy),(54,17+hy),(65,26+hy)],'fl')
        for x,y in ((36,14),(44,11),(53,13),(61,17),(33,21),(48,15)): R(x,y+hy,x+1,y+1+hy,'fl')
    elif cab=='rabo':
        P([(27,34+hy),(28,20+hy),(37,11+hy),(48,9+hy),(59,11+hy),(68,20+hy),(69,34+hy),(65,30+hy),(61,21+hy),(48,16+hy),(35,21+hy),(31,30+hy)],'h'); P([(59,11+hy),(68,20+hy),(69,34+hy),(65,30+hy),(61,21+hy)],'hd')
        for a in range(4): L([(34+a*7,19+hy-(a in (1,2))*2),(40+a*6,12+hy)],'hl')
    elif curto: # curto, com entradas
        P([(28,34+hy),(29,20+hy),(36,12+hy),(48,9+hy),(60,12+hy),(67,20+hy),(68,34+hy),(65,32+hy),(64,24+hy),(58,19+hy),(53,22+hy),(48,18+hy),(43,22+hy),(38,19+hy),(32,24+hy),(31,32+hy)],'h')
        P([(60,12+hy),(67,20+hy),(68,34+hy),(65,32+hy),(64,24+hy),(58,19+hy)],'hd')
        for a in range(3): L([(35+a*9,14+hy-(a==1)*2),(34+a*10,18+hy)],'hl')
        L([(30,24+hy),(30,32+hy)],'g'); L([(66,24+hy),(66,32+hy)],'g'); L([(40,12+hy),(44,11+hy)],'g')
    else:
        P([(27,34+hy),(28,20+hy),(37,11+hy),(48,10+hy),(47,16+hy),(39,20+hy),(33,27+hy),(31,36+hy)],'h'); P([(69,34+hy),(68,20+hy),(59,11+hy),(47,10+hy),(48,16+hy),(57,20+hy),(63,27+hy),(65,36+hy)],'hd')
        for a in range(3): L([(45-a*4,12+hy+a),(35-a*2,18+hy+a*2),(30-a//2,27+hy+a)],'hl')
        L([(50,12+hy),(60,17+hy),(66,27+hy)],'hl'); L([(46,12+hy),(37,18+hy)],'g'); L([(51,13+hy),(57,16+hy)],'g')
    if p.get('barba'):
        P([(31,38+hy),(34,48+hy),(41,56+hy),(48,58+hy),(55,56+hy),(62,48+hy),(65,38+hy),(62,40+hy),(58,45+hy),(48,44+hy),(38,45+hy),(34,40+hy)],'h'); P([(55,56+hy),(62,48+hy),(65,38+hy),(62,40+hy),(58,45+hy),(53,46+hy),(52,57+hy)],'hd')
        P([(42,48+hy),(54,48+hy),(53,53+hy),(43,53+hy)],'s')
        for a in range(4): L([(37+a*7,50+hy+(a in (1,2))*4),(38+a*7,53+hy+(a in (1,2))*3)],'hl')
    if p.get('lua'): # bochechas cheias
        for x in (30,56): E(x,39+hy,x+10,49+hy,'ch'); E(x+2,41+hy,x+6,44+hy,'chl')
        L([(41,57+hy),(48,59+hy),(55,57+hy)],'sh')
    if p.get('febre'): E(33,39+hy,43,47+hy,'ch'); E(53,39+hy,63,47+hy,'ch'); L([(46,40+hy),(50,40+hy)],'ch',2)
    if p.get('rubor'): E(33,39+hy,43,46+hy,'rb'); E(53,39+hy,63,46+hy,'rb'); E(45,43+hy,52,47+hy,'rb'); L([(46,39+hy),(50,39+hy)],'rb')
    if p.get('curativo'): d.polygon([(52,20+hy),(62,22+hy),(61,28+hy),(51,26+hy)],fill=C['o']); d.polygon([(53,21+hy),(61,23+hy),(60,27+hy),(52,25+hy)],fill=C['w']); L([(55,22+hy),(54,25+hy)],'sl'); L([(59,23+hy),(58,26+hy)],'sl')
    # sobrancelhas
    ey=34+hy
    if expr=='neutro': L([(35,ey-5),(39,ey-6),(43,ey-5)],'h'); L([(53,ey-5),(57,ey-6),(61,ey-5)],'h')
    elif expr=='sorriso': L([(35,ey-5),(39,ey-7),(43,ey-6)],'h'); L([(53,ey-6),(57,ey-7),(61,ey-5)],'h')
    elif expr in ('incomodo','dor'): b_=expr=='dor'; L([(35,ey-6),(39,ey-5),(44,ey-3+b_)],'h',1+b_); L([(52,ey-3+b_),(57,ey-5),(61,ey-6)],'h',1+b_); L([(47,ey-5),(47,ey-2)],'sh'); L([(49,ey-5),(49,ey-2)],'sd')
    elif expr=='ar_preso': L([(35,ey-7),(39,ey-9),(43,ey-8)],'h'); L([(53,ey-8),(57,ey-9),(61,ey-7)],'h')
    else: L([(35,ey-4),(39,ey-6),(43,ey-7)],'h'); L([(53,ey-7),(57,ey-6),(61,ey-4)],'h')
    # olhos
    for x,m in((35,0),(53,1)):
        if expr=='dor' or expr=='incomodo' and m: # apertados
            R(x,ey-2,x+8,ey+3,'sh' if m else 's'); a,b_=(x+7,x+1) if m else (x+1,x+7); L([(a,ey-2),(b_,ey+1),(a,ey+3)],'o'); L([(a+(1 if m else -1),ey-1),(a+(2 if m else -2),ey-2)],'sd'); L([(a+(1 if m else -1),ey+2),(a+(2 if m else -2),ey+4)],'sd')
        elif blink or expr=='baixo':
            R(x,ey-1,x+8,ey+2,'sh' if m else 's'); L([(x,ey+1),(x+3,ey+3),(x+5,ey+3),(x+8,ey+1)],'o'); L([(x+1,ey-2),(x+7,ey-2)],'sh')
        else:
            t0=ey-2 if expr=='ar_preso' else ey-1 if expr not in ('sorriso','incomodo') and not p.get('febre') else ey
            if p.get('maquiagem'): P([(x-1,ey),(x+1,ey-4),(x+7,ey-4),(x+9,ey)],'mq')
            R(x+1,t0,x+7,ey+2,'w'); R(x+3,t0,x+5,ey+2,'i'); d.point((x+3,t0),fill=C['w']); L([(x,ey),(x+1,ey-2),(x+7,ey-2),(x+8,ey)],'o'); L([(x+2,ey+3),(x+6,ey+3)],'sh'); 
        L([(x+1,ey+6),(x+4,ey+7),(x+7,ey+6)],'sh')  # olheiras
        if p.get('olheiras'): L([(x+1,ey+4),(x+4,ey+5),(x+7,ey+4)],'sd'); L([(x+2,ey+5),(x+6,ey+5)],'sh')
    if expr=='choro':
        R(36,ey+3,42,ey+3,'t'); R(54,ey+3,60,ey+3,'t'); L([(37,ey+4),(37,ey+11)],'t'); d.point((37,ey+12),fill=C['w'])
    # nariz e boca
    L([(49,ey+2),(50,ey+9)],'sh'); L([(46,ey+11),(48,ey+12),(51,ey+11)],'sd'); d.point((47,ey+9),fill=C['sl'])
    my=50+hy
    if expr=='sorriso': L([(42,my-1),(44,my+1),(52,my+1),(54,my-1)],'lipd'); L([(45,my+2),(51,my+2)],'lip')
    elif expr=='neutro': L([(43,my),(53,my)],'lipd'); L([(45,my+1),(51,my+1)],'lip'); L([(45,my-1),(51,my-1)],'lip')
    elif expr=='incomodo': L([(43,my+1),(46,my-1),(50,my),(53,my-1)],'lipd'); L([(46,my+1),(51,my+1)],'lip')
    elif expr=='dor': d.rounded_rectangle([(41,my-2),(55,my+3)],2,fill=C['w'],outline=C['lipd']); L([(42,my),(54,my)],'sh'); [L([(x,my-1),(x,my+2)],'sh') for x in (45,48,51)]; L([(38,my-6),(39,my-1)],'sd'); L([(58,my-6),(57,my-1)],'sd')
    elif expr=='ar_preso': E(45,my-2,51,my+4,'lipd'); E(46,my-1,50,my+3,'o')
    else: L([(43,my+1),(45,my),(51,my),(53,my+1)],'lipd'); L([(45,my+1),(51,my+1)],'lip')
    L([(41,my-4),(40,my-1)],'sh'); L([(55,my-4),(56,my-1)],'sd'); L([(46,my+4),(50,my+4)],'sh')
    if p.get('bigode'):
        P([(40,my-4),(44,my-6),(48,my-5),(52,my-6),(56,my-4),(57,my-1),(52,my-2),(48,my-3),(44,my-2),(39,my-1)],'h'); L([(43,my-4),(47,my-4)],'g'); L([(50,my-4),(54,my-4)],'hl')
    if p.get('suor'):
        for x,y in ((36,24),(58,26),(62,44),(35,48))[2*(cab=='palha'):]: L([(x,y+hy),(x,y+2+hy)],'t'); d.point((x,y+3+hy),fill=C['w'])
    if p.get('rugas'):
        if cab!='palha': L([(37,20+hy),(44,19+hy)],'sh'); L([(52,19+hy),(59,20+hy)],'sh'); L([(38,23+hy),(43,22+hy)],'sh')
        L([(38,ey+9),(41,my-3)],'sh'); L([(58,ey+9),(55,my-3)],'sd'); L([(33,ey+2),(31,ey+4)],'sh'); L([(63,ey+2),(65,ey+4)],'sd')
    if p.get('oculos'):
        for x in (34,52): d.rounded_rectangle((x-1,ey-4,x+10,ey+5),3,outline=C['ocu'])
        L([(44,ey-1),(51,ey-1)],'ocu'); L([(33,ey-1),(29,ey)],'ocu'); L([(62,ey-1),(66,ey)],'ocu')
    if p.get('bengala') and pe is None: # apoiada na perna, à direita do desenho
        d.arc((74,96,88,110),170,360,fill=C['o'],width=5); d.arc((75,97,87,109),175,355,fill=C['bg'],width=3); L([(86,103),(86,131)],'o',5); L([(86,102),(86,131)],'bg',3)
    if p.get('mao_no_peito'): # do lado direito dela, à esquerda do desenho
        z=131 if pe is None else 114
        P([(9,z),(10,112),(16,99),(34,92),(42,96),(40,104),(28,110),(26,z)],'bo'); P([(11,z),(12,113),(17,101),(34,94),(38,102),(26,109),(24,z)],'b'); L([(14,112),(19,102),(32,96)],'bl')
        E(32,88,48,104,'o'); E(33,89,47,103,'s'); E(34,90,44,98,'sl')
        for a in range(3): L([(40+a*2,93+a*3),(46,94+a*3)],'sh')
    if p.get('mao_na_barriga') and pe is None: # espalmada, por cima da roupa
        P([(60,111),(80,111),(84,131),(60,131)],'bd'); P([(59,112),(68,112),(70,131),(60,131)],'b') # esse braço saiu do colo
        P([(83,131),(84,112),(78,101),(64,100),(54,103),(54,112),(66,113),(70,131)],'bo'); P([(81,131),(82,113),(77,103),(64,102),(56,104),(56,110),(67,111),(72,131)],'b'); L([(80,112),(76,104),(64,103)],'bl')
        E(38,98,58,114,'o'); E(39,99,57,113,'s'); E(41,100,52,107,'sl')
        for a in range(3): L([(39,103+a*3),(46,103+a*3)],'sh')
    if p.get('mao_no_rosto'):
        z=131 if pe is None else 114
        P([(12,z),(14,104),(20,72),(31,74),(30,104),(32,z)],'bo'); P([(14,z),(16,104),(22,74),(29,76),(28,104),(30,z)],'b'); L([(18,104),(23,78)],'bl')
        E(21,46+hy,37,66+hy,'o'); P([(20,64+hy),(22,76),(30,77),(35,62+hy)],'o'); E(22,47+hy,36,65+hy,'s'); P([(22,64+hy),(23,75),(29,76),(33,62+hy)],'s')
        for a in range(3): L([(25+a*3,49+hy),(26+a*3,57+hy)],'sh')
    return im
def bracos_soltos(d,passo): # vistos de frente ou de costas; passo: quanto um desce e o outro sobe, ou, da esquerda para a direita do desenho, (quanto desce, graus do cotovelo) de cada um
    for lado,(desce,cot) in enumerate(passo if isinstance(passo,tuple) else ((passo,0),(-passo,0))):
        if cot>60: # o antebraço vai na frente do corpo: daqui só se vê até o cotovelo
            Y=lambda pts: [((95-x if lado else x),y) for x,y in pts]; d.polygon(Y([(20,76),(13,82),(9,94),(7,108),(10,118),(19,118),(24,94)]),fill=C['o']); d.polygon(Y([(20,78),(14,83),(10,95),(8,108),(11,117),(18,117),(23,94)]),fill=C['bd' if lado else 'b']); continue
        X=lambda pts: [((95-x if lado else x)+(-1 if lado else 1)*max(0,y-100)/43*(cot/45*5+desce*.45),y+max(0,min(1,(y-80)/40))*desce-max(0,y-104)/39*min(cot,45)/45*13) for x,y in pts]
        d.polygon(X([(20,76),(13,82),(9,94),(6,110),(6,130),(18,130),(20,110),(24,94)]),fill=C['o'])
        caixa=X([(6,128),(18,143)]); xs=sorted(q[0] for q in caixa); d.ellipse((xs[0],caixa[0][1],xs[1],caixa[1][1]),fill=C['o']); d.ellipse((xs[0]+1,caixa[0][1]+1,xs[1]-1,caixa[1][1]-1),fill=C['sh' if lado else 's'])
        d.polygon(X([(20,78),(14,83),(10,95),(7,110),(7,130),(17,130),(19,110),(23,94)]),fill=C['bd' if lado else 'b'])
        if C.get('curta'): d.polygon(X([(6,106),(20,108),(19,112),(17,130),(7,130),(7,110)]),fill=C['sh' if lado else 's']); d.line(X([(7,106),(20,108)]),fill=C['bo']) # manga curta: o antebraço aparece
        else: d.line(X([(7,130),(17,130)]),fill=C['bo'])
        if lado and 'rx' in C and C.get('curta'): d.polygon(X([(9,111),(14,110),(16,116),(13,121),(8,118)]),fill=C['rx']); d.polygon(X([(10,113),(14,113),(13,118),(10,117)]),fill=C['rxd'])
def roupa(p,P,L,R,E,dy,d,pe=None):
    r=p.get('roupa')
    if r in ('camiseta','time','polo','moletom'): # gola redonda
        P([(37,67+dy),(48,88+dy),(59,67+dy)],'b'); P([(56,67+dy),(48,88+dy),(59,67+dy)],'bd'); E(38,58+dy,58,75+dy,'bo'); E(40,58+dy,56,73+dy,'s'); R(40,58+dy,56,66+dy,'sh'); R(40,62+dy,46,68+dy,'s'); L([(40,58+dy),(56,58+dy)],'sd',2)
    if r=='time':
        for x in (18,32,46,60,74): P([(x,76+dy+(x in (18,74))*4),(x+6,76+dy+(x in (18,74))*4),(x+6,118),(x,118)],'v')
        R(52,86+dy,60,95+dy,'bo'); R(53,87+dy,59,94+dy,'gold')
    if r=='polo':
        P([(38,66+dy),(47,77+dy),(41,83+dy),(32,71+dy)],'bo'); P([(58,66+dy),(49,77+dy),(55,83+dy),(64,71+dy)],'bo'); P([(38,68+dy),(46,77+dy),(41,81+dy),(34,71+dy)],'v'); P([(58,68+dy),(50,77+dy),(55,81+dy),(62,71+dy)],'v'); L([(48,78+dy),(48,92+dy)],'bo')
        R(58,92+dy,74,99+dy,'bo'); R(59,93+dy,73,98+dy,'w'); L([(61,95+dy),(70,95+dy)],'bo')
    if r=='moletom':
        P([(34,66+dy),(30,74+dy),(40,80+dy),(48,84+dy),(56,80+dy),(66,74+dy),(62,66+dy),(57,72+dy),(48,76+dy),(39,72+dy)],'bo'); P([(35,68+dy),(32,73+dy),(41,78+dy),(48,82+dy),(55,78+dy),(64,73+dy),(61,68+dy),(57,73+dy),(48,77+dy),(39,73+dy)],'bl'); L([(43,81+dy),(43,94+dy)],'w'); L([(53,81+dy),(53,94+dy)],'w')
    if r=='avental': # fecha na frente, com dois laços
        L([(48,84+dy),(47,118 if pe is None else 133)],'bd'); L([(37,67+dy),(48,86+dy),(59,67+dy)],'v',2)
        for y in (92,108): L([(44,y+3+dy),(48,y+dy),(52,y+3+dy)],'v'); L([(48,y+dy),(46,y+6+dy)],'v'); L([(48,y+dy),(50,y+6+dy)],'v')
    if p.get('manchas'):
        for x,y,k in ((22,88,4),(34,98,3),(63,90,5),(74,100,3),(46,96,2),(56,108,4),(28,108,2)): E(x,y+dy,x+k,y+k-1+dy,'w')
    if r=='xadrez':
        px=d._image.load(); tecido={C[c] for c in ('b','bl','bd')} # só pinta por cima do pano
        for y in range(76,120 if pe is None else 134):
            for x in range(4,92):
                if px[x,y] in tecido and ((x-12)%10<2 or (y-82-dy)%9==0): px[x,y]=C['v']
    if r=='estampada': # folhas e bichos de todas as cores
        px=d._image.load(); tecido={C[c] for c in ('b','bl','bd')}; cores_=('v','fl','x1','x2')
        for i in range(46):
            x,y,c=(i*37+11)%84+5,(i*23+7)%56+72,C[cores_[i%4]]
            for a,b_ in ((0,0),(1,0),(0,1),(1,1),(2,1),(-1,0),(1,-1),(0,2)):
                if 0<=x+a<96 and y+b_+dy<(120 if pe is None else 134) and px[x+a,y+b_+dy] in tecido: px[x+a,y+b_+dy]=c
    if p.get('avesso'): # as costuras e a etiqueta do lado de fora
        for l in ([(25,73),(21,86),(22,104)],[(71,73),(75,86),(74,104)],[(37,69),(42,80),(48,87),(54,80),(59,69)]):
            for (x0,y0),(x1,y1) in zip(l,l[1:]):
                for k in range(0,10,3): x,y=x0+(x1-x0)*k/10,y0+(y1-y0)*k/10+dy; L([(x,y),(x+(x1-x0)/10,y+(y1-y0)/10)],'v')
        R(58,72+dy,66,79+dy,'bo'); R(59,73+dy,65,78+dy,'w'); L([(60,75+dy),(64,75+dy)],'g'); L([(60,77+dy),(63,77+dy)],'g')
    if r in ('xadrez','social','estampada'):
        P([(38,66+dy),(48,76+dy),(43,84+dy),(33,70+dy)],'bo'); P([(58,66+dy),(48,76+dy),(53,84+dy),(63,70+dy)],'bo'); P([(38,67+dy),(47,76+dy),(43,82+dy),(35,70+dy)],'bl'); P([(58,67+dy),(49,76+dy),(53,82+dy),(61,70+dy)],'b'); L([(48,78+dy),(48,116)],'bo')
        for y in (86,96,106): R(47,y,48,y+1,'w')
    if r=='cardiga': # casaquinho aberto sobre a blusa
        P([(37,67+dy),(48,84+dy),(59,67+dy),(63,80+dy),(62,118),(34,118),(33,80+dy)],'v'); P([(39,66+dy),(48,80+dy),(57,66+dy)],'s'); P([(48,80+dy),(57,66+dy),(50,66+dy)],'sh'); L([(33,72+dy),(34,118)],'bo'); L([(63,72+dy),(62,118)],'bo')
        if pe is None:
            E(37,115,60,130,'o'); E(38,116,59,129,'s'); E(40,117,54,123,'sl')
            for x in (43,47,51,55): L([(x,120),(x+1,127)],'sh')
    if p.get('roupa')=='uniforme': # camisa de botão com gola e bolso
        P([(38,66+dy),(48,76+dy),(43,84+dy),(33,70+dy)],'bo'); P([(58,66+dy),(48,76+dy),(53,84+dy),(63,70+dy)],'bo'); P([(38,67+dy),(47,76+dy),(43,82+dy),(35,70+dy)],'bl'); P([(58,67+dy),(49,76+dy),(53,82+dy),(61,70+dy)],'b')
        L([(48,78+dy),(48,116)],'bo')
        for y in (86,96,106): R(47,y,48,y+1,'w')
        R(60,90+dy,72,103+dy,'bo'); R(61,91+dy,71,102+dy,'b'); L([(61,94+dy),(71,94+dy)],'bo')
        R(24,90+dy,35,94+dy,'w'); L([(25,92+dy),(33,92+dy)],'bo')
    if p.get('xale'): # por cima dos ombros
        P([(36,66+dy),(22,72+dy),(10,86+dy),(9,108),(30,112),(47,100),(66,112),(87,108),(86,86+dy),(74,72+dy),(60,66+dy),(48,88+dy)],'o'); P([(37,68+dy),(23,74+dy),(12,87+dy),(11,106),(30,110),(47,98),(48,90+dy)],'v'); P([(59,68+dy),(73,74+dy),(84,87+dy),(85,106),(66,110),(48,98),(48,90+dy)],'vd')
        for x in range(13,84,5): L([(x,107+(3 if 24<x<72 else 0)-(8 if 40<x<56 else 0)),(x,111+(3 if 24<x<72 else 0)-(8 if 40<x<56 else 0))],'v')
        for x,y in ((20,84),(26,92),(18,96),(33,100),(74,84),(68,92),(78,96),(62,100)): d.point((x,y+dy),fill=C['fl'])
    if p.get('touca'): # a touca do trabalho, no bolso
        E(60,83+dy,72,95+dy,'bo'); E(61,84+dy,71,94+dy,'w'); L([(63,88+dy),(66,86+dy),(69,88+dy)],'v'); R(60,91+dy,72,103+dy,'bo'); R(61,92+dy,71,102+dy,'b')
    if r=='macacao': # peitilho e alças sobre a camisa
        f=119 if pe is None else 134
        for a,b_ in ((33,37),(59,63)): P([(a,68+dy),(b_,68+dy),(b_,90+dy),(a,90+dy)],'o'); P([(a+1,69+dy),(b_-1,69+dy),(b_-1,89+dy),(a+1,89+dy)],'v')
        P([(31,88+dy),(65,88+dy),(68,f),(28,f)],'o'); P([(32,89+dy),(64,89+dy),(67,f),(29,f)],'v'); R(41,95+dy,55,106+dy,'o'); R(42,96+dy,54,105+dy,'v'); L([(50,92+dy),(50,99+dy)],'gold',2)
        for x in (33,60): R(x+1,90+dy,x+2,91+dy,'gold')
        L([(34,110),(39,113)],'o',2); L([(58,100+dy),(62,99+dy)],'o',2) # graxa
    if p.get('maco'): # o maço no bolso da camisa
        R(60,92+dy,71,104+dy,'bd'); R(62,87+dy,69,95+dy,'o'); R(63,88+dy,68,94+dy,'w'); R(63,88+dy,68,90+dy,'lip'); L([(60,95+dy),(71,95+dy)],'bo')
    if p.get('roupa')=='florido': # vestido florido sob o casaco de lã
        P([(37,67+dy),(48,84+dy),(59,67+dy),(63,80+dy),(62,118),(34,118),(33,80+dy)],'v'); P([(39,66+dy),(48,82+dy),(57,66+dy)],'s'); P([(48,82+dy),(57,66+dy),(50,66+dy)],'sh')
        L([(33,72+dy),(34,118)],'bo'); L([(63,72+dy),(62,118)],'bo')
        for x,y in ((38,88),(47,93),(56,88),(41,100),(53,103),(46,111),(59,97),(37,110)):
            for a,b in ((0,-1),(0,1),(-1,0),(1,0)): d.point((x+a,y+b+dy),fill=C['fl'])
            d.point((x,y+dy),fill=C['gold'])
        if pe is None:
            E(37,115,60,130,'o'); E(38,116,59,129,'s'); E(40,117,54,123,'sl')
            for x in (43,47,51,55): L([(x,120),(x+1,127)],'sh')
    f=119 if pe is None else 134
    if p.get('colete'): # aberto, de bolsos
        for a in (0,1):
            X=lambda pts: [(95-x if a else x,y) for x,y in pts]; P(X([(35,69+dy),(24,72+dy),(17,82+dy),(19,96),(17,f),(40,f),(39,92+dy)]),'o'); P(X([(35,70+dy),(25,73+dy),(18,83+dy),(20,96),(18,f),(39,f),(38,92+dy)]),'vd' if a else 'v')
            P(X([(22,100),(35,100),(35,112),(22,112)]),'o'); P(X([(23,101),(34,101),(34,111),(23,111)]),'vd' if a else 'v'); L(X([(23,104),(34,104)]),'o')
    if p.get('molhada'): # o suor na camisa
        E(40,84+dy,56,104+dy,'bd'); E(13,88+dy,22,104+dy,'bd'); E(74,88+dy,83,104+dy,'bd')
        for x,y in ((44,107),(52,109),(47,112)): R(x,y,x+1,y+1,'bd')
    if p.get('fita'): # a fita métrica em volta do pescoço
        for l in ([(37,66+dy),(33,82+dy),(35,f-2)],[(59,66+dy),(63,82+dy),(61,f-14)]):
            L(l,'o',6); L(l,'ft',4)
            for (x0,y0),(x1,y1) in zip(l,l[1:]):
                for t in range(1,9): x,y=x0+(x1-x0)*t/9,y0+(y1-y0)*t/9; L([(x-1,y),(x+(1 if t%3 else 2),y)],'ftd')
    if p.get('corrente'): # os óculos descansam no peito
        L([(38,66+dy),(36,82+dy),(42,96+dy)],'gold'); L([(58,66+dy),(60,82+dy),(54,96+dy)],'gold')
        for x in (39,49): d.rounded_rectangle((x,95+dy,x+8,102+dy),2,fill=C['w'],outline=C['ocu'])
        L([(47,98+dy),(49,98+dy)],'ocu'); L([(41,97+dy),(43,99+dy)],'bl'); L([(51,97+dy),(53,99+dy)],'bl')
    if p.get('almofada'): # de viagem, em volta do pescoço
        d.arc((27,50+dy,69,90+dy),-25,205,fill=C['o'],width=15); d.arc((28,51+dy,68,89+dy),-24,204,fill=C['al'],width=13); d.arc((28,51+dy,68,89+dy),-24,60,fill=C['ald'],width=13); d.arc((30,53+dy,66,87+dy),95,190,fill=C['all'],width=3)
        for x in (44,52): L([(x,80+dy),(x,86+dy)],'ald')
    if p.get('fone'): # no pescoço, descansando
        d.arc((31,56+dy,65,92+dy),20,160,fill=C['o'],width=5); d.arc((32,57+dy,64,91+dy),22,158,fill=C['fn'],width=3)
        for x in (28,60): E(x,66+dy,x+9,82+dy,'o'); E(x+1,67+dy,x+8,81+dy,'fn'); E(x+3,70+dy,x+6,78+dy,'g')
    if p.get('leque') and pe is None: # aberto na mão, por cima do vestido
        P([(48,124),(22,106),(24,95),(33,88),(45,85),(57,87),(67,94),(71,104)],'o'); P([(48,121),(24,105),(26,96),(34,90),(45,87),(56,89),(65,95),(69,104)],'v')
        P([(48,121),(33,111),(37,103),(47,100),(57,102),(62,109)],'w')
        for a in ((26,101),(31,92),(40,88),(50,88),(60,92),(67,100)): L([(48,120),a],'lip')
        E(37,115,60,130,'o'); E(38,116,59,129,'s'); E(40,117,54,123,'sl')
        for x in (43,47,51,55): L([(x,120),(x+1,127)],'sh')
def cores(pele,cabelo,roupa,**k): # as sombras saem da cor de base; k troca o que for preciso
    def m(c,f,para=0): return ''.join('%02x'%round(v+(255-v)*f if f>0 else v*(1+f)+para) for v in h(c)[:3])
    r=h(pele)
    return {**dict(s=pele,sl=m(pele,.28),sh=m(pele,-.21),sd=m(pele,-.37),ch='%02x%02x%02x'%(min(255,r[0]+8),round(r[1]*.84),round(r[2]*.84)),h=cabelo,hl=m(cabelo,.22),hd=m(cabelo,-.28),g=m(cabelo,.3),
        b=roupa,bl=m(roupa,.28),bd=m(roupa,-.22),bo=m(roupa,-.52),lip='%02x%02x%02x'%(round(r[0]*.8),round(r[1]*.58),round(r[2]*.62)),lipd='%02x%02x%02x'%(round(r[0]*.56),round(r[1]*.4),round(r[2]*.44))),**k}
PESSOAS={
 'marlene': dict(calcado='sapatilha'),
 'valdir': dict(calcado='sapato',cabelo='curto',homem=True,largo=True,bigode=True,roupa='uniforme',cor=dict(s='c08a62',sl='d6a379',sh='9a6848',sd='7d5139',ch='c47e62',h='5d5a60',hl='8d8a90',hd='45424a',g='b9b6bc',b='7fa9d4',bl='a3c6e6',bd='5f88b5',bo='41618a',lip='a06555',lipd='6f3f39')),
 'lourdes': dict(baixo='saia',saia=.6,calcado='sapatilha',inclina=3,rugas=True,oculos=True,roupa='florido',cor=dict(s='7f4f38',sl='99664a',sh='63392a',sd='4b291f',ch='8f5140',h='d9d6d2',hl='f3f1ee',hd='b3afae',g='ffffff',b='9a5a5f',bl='b87a7c',bd='7a4349',bo='54292f',lip='7a3d3c',lipd='54272a',v='3f6f73',fl='f0c9c4',ocu='3a3038')),
 # consultas curtas: renovar a receita
 'rosa': dict(cachos=True,cor=dict(s='c48d66',sl='daa880',sh='9c6a4b',sd='7c4f3a',ch='cc7a66',h='4a2f28',hl='79503f',hd='33201c',g='6a463a',b='e8b83f',bl='f5d676',bd='bf8d2b',bo='7d5a1d',lip='a8504c',lipd='7a3534')),
 'ivone': dict(baixo='saia',saia=.5,calcado='sapatilha',cabelo='chanel',oculos=True,rugas=True,roupa='cardiga',cor=dict(s='e8bfa0',sl='f5d6bc',sh='c4937a',sd='9f6f5c',ch='dd9384',h='a9a5ab',hl='cfccd0',hd='7d7982',g='e2dfe3',b='5f9a72',bl='84bb92',bd='44765a',bo='2c5040',lip='b5615c',lipd='854441',v='f3ece2',ocu='6a2f3a')),
 'edson': dict(calcado='sapato',cabelo='cheio',homem=True,barba=True,roupa='social',cor=dict(s='b8835c',sl='cf9d75',sh='936347',sd='754c38',ch='bb765c',h='33262a',hl='57434a',hd='231a1e',g='57434a',b='e4e8ee',bl='f8f9fb',bd='b7bfcc',bo='6a7590',w='f3ece2',lip='99594a',lipd='6b3a33')),
 'claudia': dict(calcado='tenis',cabelo='trancas',roupa='polo',cor=dict(s='6f4433',sl='8a5a44',sh='54322a',sd='3f2520',ch='85493c',h='2c2027',hl='54404b',hd='1f161b',g='54404b',b='c9454f',bl='e06a70',bd='97303c',bo='5f1d28',lip='8a3f43',lipd='5a2629',v='f2c14e')),
 'marcio': dict(calcado='bota',cabelo='bone',homem=True,roupa='camiseta',manchas=True,cor=dict(s='d9946c',sl='eab48c',sh='b3704f',sd='8d5440',ch='d8705a',h='6b4a35',hl='8d6a4c',hd='4d3526',g='8d6a4c',b='6a7590',bl='8d98b2',bd='4e5872',bo='343b52',cap='3a639f',capd='28497a',lip='a8604f',lipd='7a4338')),
 'tais': dict(baixo='saia',saia=.08,calcado='tenis',corpo='magro',cabelo='solto',maquiagem=True,cor=dict(s='c9936c',sl='dfb088',sh='a2704f',sd='82553e',ch='e0707a',h='4a2f3a',hl='6f4a5c',hd='33202a',g='6f4a5c',hx='d9549a',mq='5f7fd0',b='d95f8e',bl='ef8db1',bd='ae3f6d',bo='702347',lip='d0305a',lipd='931c40')),
 # consultas curtas: pedido de diclofenaco
 'renato': dict(baixo='bermuda',cabelo='raspado',homem=True,roupa='time',cor=dict(s='b07a54',sl='c8946b',sh='8b5b40',sd='6d4532',ch='b26d54',h='3d2d2c',hl='5c4744',hd='2c2020',g='5c4744',b='f3f1ea',bl='ffffff',bd='cfcbc2',bo='4a3f66',v='6f57a8',lip='96544a',lipd='683832')),
 'osvaldo': dict(calcado='chinelo',inclina=4,cabelo='calvo',homem=True,largo=True,bigode=True,rugas=True,roupa='xadrez',cor=dict(s='e3b594',sl='f2cfb2',sh='c08a6e',sd='9b6a55',ch='d98672',h='dedbd6',hl='f5f3f0',hd='b8b4ae',g='ffffff',b='a5644a',bl='c4846a',bd='7f4835',bo='532c22',v='e0c08a',lip='ad6456',lipd='7c443c')),
 'neide': dict(calcado='chinelo',corpo='magro',cabelo='lenco',suor=True,roupa='camiseta',cor=dict(s='7b5140',sl='946655',sh='5f3d32',sd='482d26',ch='80564a',h='2c2027',hl='4a3a42',hd='1f161b',g='4a3a42',b='6fb3a8',bl='93cdc3',bd='4f8d84',bo='2f5f5a',lk='e08a3c',lkd='b3652a',fl='f7e3a0',lip='a88a80',lipd='6f5249')),
 'fabio': dict(calcado='bota',cabelo='cheio',homem=True,barba=True,febre=True,roupa='uniforme',cor=dict(s='edb69b',sl='f7cfb8',sh='cc8a72',sd='a5675a',ch='e0665c',h='7a5236',hl='a0744f',hd='583a26',g='a0744f',b='b9a06a',bl='d5c08d',bd='947d4d',bo='5d4d2d',lip='b85c52',lipd='863f3a')),
 'camila': dict(cabelo='rabo',sem_joias=True,roupa='moletom',cor=dict(s='c8926b',sl='deb088',sh='a16f50',sd='80533e',ch='cf7f68',h='5a3a2c',hl='85594a',hd='3f281f',g='85594a',b='8f8fb8',bl='b0b0d2',bd='6d6d96',bo='454568',lip='b0605a',lipd='7f403d')),
 'leandro': dict(corpo='magro',cabelo='franja',homem=True,oculos=True,mao_no_rosto=True,roupa='camiseta',cor=dict(s='e6bd94',sl='f4d6b3',sh='c4936e',sd='9e7056',ch='d98e76',h='2a2630',hl='4d4757',hd='1c1920',g='4d4757',b='4f8f6a',bl='74b08a',bd='3a6e52',bo='234836',ocu='2a2630',lip='b0675a',lipd='7e463e')),
 # consultas curtas: pedido de amoxicilina
 'priscila': dict(calcado='sapatilha',cachos=True,roupa='cardiga',cor=cores('c08a62','3a2622','c46a3f',v='f3ece2')),
 'caio': dict(cabelo='curto',homem=True,febre=True,corpo='magro',roupa='camiseta',cor=cores('7a4d39','241a1d','e4e8ee',bo='3a639f',g='241a1d')),
 'julia': dict(cabelo='solto',sem_joias=True,roupa='moletom',cor=cores('ecc5a8','6b4030','5b6f9a',hx='7d4d3a')),
 'wesley': dict(calcado='bota',cabelo='raspado',homem=True,febre=True,mao_no_rosto=True,inclina=5,roupa='camiseta',cor=cores('c8946a','2c2024','4f8d84')),
 'rita': dict(calcado='sapato',cabelo='chanel',oculos=True,febre=True,roupa='social',cor=cores('6f4433','2a1f24','d9a441',ocu='2a2630')),
 'diego': dict(calcado='sapato',cabelo='cheio',homem=True,barba=True,roupa='social',cor=cores('e9bfa1','4a3026','6f8fb5')),
 'mae_do_caio': dict(calcado='sapatilha',cabelo='rabo',roupa='polo',aparencia=dict(calca='7a4a63',pele='7a4d39',sapato='6d4a55'),cor=cores('7a4d39','2a1d20','8f5fa0',v='f3ece2')),
 # consultas curtas: pedido de omeprazol
 'lucia': dict(calcado='sapatilha',cabelo='chanel',oculos=True,roupa='social',cor=cores('c08a62','3a2622','f0ebe0',ocu='6a2f3a')),
 'jorge': dict(cabelo='curto',homem=True,largo=True,roupa='polo',cor=cores('dba888','4a3a34','3f7f6a',v='f2c14e')),
 'dalva': dict(calcado='sapatilha',corpo='magro',cabelo='coque',rugas=True,roupa='cardiga',cor=cores('ecc9b0','b9b4b2','7d8fb0',v='f3ece2')),
 'nilton': dict(calcado='bota',cabelo='bone',homem=True,suor=True,manchas=True,rugas=True,roupa='camiseta',cor=cores('6b4534','4a4446','c98f3c',cap='8a3a34',capd='682a26',sl='82665a',ch='6e4f44')),
 'helio': dict(cabelo='raspado',homem=True,largo=True,bigode=True,roupa='uniforme',cor=cores('b8835c','2c2222','f3f1ea',bo='5f5a6a')),
 'tereza': dict(calcado='sapatilha',cabelo='solto',maquiagem=True,roupa='camiseta',cor=cores('eec4a6','a83f3a','3d3450',hx='d9734a',mq='8f6fb5',lip='c03a55',lipd='85263a')),
 # consultas curtas: pedido de diurético. A perna doente nunca aparece: é o exame que mostra
 'sonia': dict(baixo='saia',saia=.9,calcado='chinelo',cabelo='trancas',roupa='florido',cor=cores('5f3b2c','2a1f22','c8763a',v='4a3f6b',fl='f2c14e')),
 'geraldo': dict(calcado='bota',cabelo='calvo',homem=True,largo=True,rugas=True,inclina=4,roupa='xadrez',cor=cores('e0b094','cfcac6','5f7f5a',v='d9cfa0')),
 'vera': dict(baixo='saia',saia=.95,calcado='sapatilha',cabelo='coque',rugas=True,roupa='polo',cor=cores('c48d66','6a4a44','2f7f88',v='f3ece2')),
 'luana': dict(cabelo='franja',calcado='tenis',roupa='camiseta',cor=cores('ecc5ad','2a2630','e0a03c')),
 'igor': dict(cabelo='bone',homem=True,largo=True,corpo='',roupa='moletom',cor=cores('c08a62','2c2222','b04a3f',cap='2a2630',capd='1c1920')),
 'fatima': dict(calcado='chinelo',cabelo='lenco',febre=True,largo=True,roupa='camiseta',cor=cores('6f4433','2a1f22','9ab04a',lk='7f5fa8',lkd='5c4280',fl='f3ece2')),
 # consultas curtas: o sopro
 'livia': dict(calcado='tenis',cabelo='rabo',sem_joias=True,baixo='bermuda',roupa='time',cor=cores('b98560','2f2024','f0ece4',bo='3a5a8f',v='3a5a8f')),
 'mae_da_livia': dict(calcado='sapatilha',cabelo='chanel',roupa='polo',aparencia=dict(calca='5a4a63',pele='b98560',sapato='6d4a55'),cor=cores('b98560','3a2622','c0705a',v='f3ece2')),
 'thiago': dict(calcado='tenis',cabelo='raspado',homem=True,roupa='time',cor=cores('6f4433','241a1d','d8b13a',bo='3f4a2a',v='2f6b4a')),
 'arlindo': dict(calcado='sapato',corpo='magro',cabelo='calvo',homem=True,rugas=True,bigode=True,inclina=5,roupa='xadrez',cor=cores('d9b08c','d4d0cb','8a6248',v='e0c9a0')),
 'norma': dict(calcado='tenis',cabelo='raspado',rugas=True,oculos=True,roupa='camiseta',cor=cores('5f3b2c','eceae6','e4574c',ocu='f2c14e')),
 'ivanilda': dict(calcado='tenis',cabelo='lenco',febre=True,roupa='uniforme',cor=cores('a8714e','2a1f22','5f8fa8',lk='3f6f88',lkd='2c5063',fl='f3ece2')),
 'regina': dict(baixo='saia',saia=.5,calcado='sapato',cabelo='solto',maquiagem=True,roupa='social',cor=cores('e4b896','6a2f2a','b03a5a',hx='8a4438',mq='9a6fb0',lip='c8304a',lipd='8c2238')),
 # consultas curtas: a tosse
 'breno': dict(calcado='tenis',cabelo='bone',homem=True,barba=True,roupa='polo',cor=cores('c08a62','33262a','3f6f8a',cap='c9454f',capd='97303c',v='f3ece2')),
 'celio': dict(calcado='bota',cabelo='curto',homem=True,largo=True,suor=True,febre=True,manchas=True,roupa='camiseta',cor=cores('6f4433','241a1d','c9b98f',lip='8a5048',lipd='5a332e')),
 'janete': dict(baixo='saia',saia=.8,calcado='sapatilha',corpo='magro',cabelo='rabo',sem_joias=True,roupa='cardiga',cor=cores('ecc9b0','6a4a3a','a86a8a',v='f3ece2')),
 'ismael': dict(calcado='sapato',cabelo='calvo',homem=True,oculos=True,rugas=True,roupa='social',cor=cores('b8835c','8d8a90','f0ece4',bo='6a7590',ocu='4a3a34')),
 'sueli': dict(calcado='tenis',cabelo='trancas',maquiagem=True,roupa='moletom',cor=cores('5f3b2c','241a1f','e0843c',v='4a3f6b',mq='c9709a',lip='a04a5a',lipd='6a2f3a')),
 'davi': dict(calcado='tenis',corpo='magro',cabelo='franja',homem=True,mao_no_rosto=False,roupa='camiseta',cor=cores('efc9ae','7a4a30','3a4a6a',ch='e0a08c')),
 # consultas curtas: a dor de barriga. A barriga crescida só se vê bem na maca
 'vanessa': dict(calcado='tenis',cabelo='rabo',oculos=True,roupa='moletom',cor=cores('efc9ae','8a4a2c','5f7f9a',ocu='2a2630')),
 'kaua': dict(calcado='tenis',corpo='magro',cabelo='franja',homem=True,suor=True,febre=True,manchas=True,inclina=9,roupa='camiseta',cor=cores('c08a62','2a1f22','7a5a8f')),
 'aldo': dict(calcado='sapato',cabelo='curto',homem=True,largo=True,corpo='',bigode=True,rugas=True,roupa='social',cor=cores('dfc08a','6a6468','f3f1ea',bo='5f5a6a',sh='b5945f',sd='8d7048')),
 'firmino': dict(calcado='bota',cabelo='palha',homem=True,rugas=True,suor=True,roupa='xadrez',cor=cores('5f3b2c','d8d5d0','5f8a4f',cap='e0bf72',capd='b8924a',fita='8a3a34',v='d9cfa0')),
 'raquel': dict(calcado='sapatilha',cabelo='lenco',roupa='cardiga',cor=cores('6f4433','2a1f22','e0a03c',lk='f3ece2',lkd='c9c2b8',fl='e4574c',v='f7f7f2')),
 # consultas curtas: o exame na mão. O que elas têm aparece andando
 'amelia': dict(baixo='saia',saia=.55,calcado='sapatilha',corpo='magro',cabelo='chanel',oculos=True,rugas=True,roupa='cardiga',cor=cores('ecd0b8','d6d2cd','7a6a9a',v='f3ece2',ocu='5a4a63')),
 'benedito': dict(calcado='sapato',cabelo='curto',homem=True,bigode=True,rugas=True,roupa='social',cor=cores('6f4433','b9b4b2','c9d8e8',bo='5a6a88')),
 'everaldo': dict(calcado='bota',cabelo='raspado',homem=True,largo=True,barba=True,roupa='uniforme',cor=cores('b07a54','2c2024','d9743a')),
 'armando': dict(calcado='sapato',cabelo='cheio',homem=True,rugas=True,maco=True,roupa='polo',cor=cores('e2b594','a9a5ab','8a3a44',v='f3ece2')),
 'judite': dict(baixo='saia',saia=.7,calcado='chinelo',cabelo='trancas',largo=True,rugas=True,roupa='camiseta',cor=cores('5f3b2c','8d8a90','e0b83c')),
 'olavo': dict(calcado='bota',cabelo='palha',homem=True,largo=True,rugas=True,manchas=True,roupa='camiseta',cor=cores('a8714e','4a4446','4f7f8a',cap='d9b56a',capd='b08a42',fita='3a5a3f')),
 'nair': dict(baixo='saia',saia=.75,calcado='chinelo',cabelo='solto',rugas=True,roupa='florido',cor=cores('b8835c','b9a89f','7a4a63',hx='9a8a82',v='2f7f88',fl='f2c14e')),
 # consultas curtas: a pressão que não baixa. O rosto de Sandra e o cansaço de Joel são achados
 'cida': dict(calcado='sapatilha',cabelo='rabo',rugas=True,touca=True,roupa='uniforme',cor=cores('5f3b2c','4a4248','f3f1ea',bo='6a6478',v='c9c2b8')),
 'roberto': dict(calcado='bota',cabelo='cheio',homem=True,largo=True,corpo='',barba=True,roupa='macacao',cor=cores('e8c0a0','6a4632','c9ccd2',v='3a5a8f')),
 'iracema': dict(baixo='saia',saia=.6,calcado='sapatilha',cabelo='coque',rugas=True,caderno=True,roupa='social',cor=cores('c99a74','cfcac6','d98a9a')),
 'sandra': dict(calcado='sapatilha',corpo='',cabelo='solto',lua=True,roupa='polo',cor=cores('f0cdb4','7a4a2c','4f6f9a',hx='8a5a3a',ch='e59a88',chl='f0b5a2',v='f3ece2')),
 'joel': dict(calcado='bota',cabelo='raspado',homem=True,largo=True,corpo='',olheiras=True,pescoco=True,bigode=True,roupa='uniforme',cor=cores('5a3526','241a1d','3f4f6a')),
 'marta': dict(calcado='sapatilha',cachos=True,oculos=True,roupa='cardiga',cor=cores('b98760','2f2024','4f8a6a',v='f3ece2',ocu='8a2f3a')),
 # consultas curtas: a falta de ar na ladeira. A palidez de Elza é achado
 'zilda': dict(baixo='saia',saia=.7,calcado='chinelo',cabelo='chanel',rugas=True,leque=True,roupa='florido',cor=cores('ecc9b0','c9c4c0','6a4a5a',v='c0564a',fl='f2dca0')),
 'otavio': dict(calcado='bota',corpo='magro',cabelo='bone',homem=True,rugas=True,barba=True,maco=True,roupa='xadrez',cor=cores('b8835c','8d8a90','6f7f5a',v='c9c08a',cap='7a3a34',capd='5a2824')),
 'elza': dict(baixo='saia',saia=.6,calcado='sapatilha',cabelo='trancas',xale=True,roupa='camiseta',cor=cores('7d5546','4a4248','5a3f5f',v='c97a4a',vd='a05c34',fl='f2dca0',ch='7d5a4c',lip='8f6a60',lipd='5f4238')),
 'gilberto': dict(calcado='sapato',cabelo='calvo',homem=True,largo=True,corpo='',oculos=True,rugas=True,roupa='social',cor=cores('e4c0a2','6a5a54','dfe6ee',bo='5a6a88',ocu='2a2630')),
 'patricia': dict(calcado='sapatilha',cabelo='solto',suor=True,mao_no_peito=True,roupa='camiseta',cor=cores('c08a62','2c2024','d8c27a',hx='3d2c30')),
 'bete': dict(calcado='tenis',cabelo='coque',roupa='moletom',sem_joias=True,cor=cores('f0cfb8','c08a4a','8a8fa5')),
 # consultas curtas: as primeiras semanas de fluoxetina. As olheiras de Sérgio, a blusa de Odete, a mancha de Wagner e a mão de Helena são achados
 'helena': dict(calcado='tenis',cabelo='rabo',sem_joias=True,mao_na_barriga=True,roupa='camiseta',cor=cores('c08a62','2f2024','5f9a8a')),
 'sergio': dict(calcado='bota',cabelo='bone',homem=True,largo=True,olheiras=True,barba=True,roupa='uniforme',cor=cores('5f3b2c','241a1d','c9853f',sd='341c1a',cap='2f4a6a',capd='203650')),
 'odete': dict(baixo='saia',saia=.75,calcado='chinelo',corpo='magro',cabelo='coque',rugas=True,oculos=True,avesso=True,roupa='camiseta',cor=cores('ecd0b8','dcd8d4','8f7fb0',v='f3ece2',ocu='6a4a5a')),
 'wagner': dict(calcado='sapato',cabelo='cheio',homem=True,rugas=True,manga_curta=True,roxo=True,roupa='polo',cor=cores('e8bfa0','8a8288','e9e4d8',v='3a5a8f',rx='8a5a86',rxd='5f3566')),
 'murilo': dict(calcado='tenis',corpo='magro',cabelo='franja',homem=True,fone=True,roupa='estampada',cor=cores('b8835c','2a1f22','3a7f8f',v='f2c14e',fl='e4574c',x1='f3ece2',x2='7ac07a',fn='c9454f')),
 # consultas curtas: a ardência para urinar. O casaco e a mão nas costas de Simone são achados
 'larissa': dict(calcado='tenis',cabelo='rabo',maquiagem=True,roupa='uniforme',cor=cores('b8835c','2f2024','c9454f',mq='8a5fa0')),
 'simone': dict(calcado='tenis',cabelo='chanel',febre=True,suor=True,mao_nas_costas=True,inclina=6,sem_joias=True,roupa='moletom',cor=cores('ecc9b0','5a3426','4a6f7f')),
 'debora': dict(calcado='sapatilha',cabelo='trancas',unhas=True,roupa='social',cor=cores('6f4433','2a1f24','e3a7c0',u1='f2c14e',u2='4fb3a8',u3='e4574c',u4='8f6fd0')),
 'rafael': dict(calcado='tenis',cabelo='raspado',homem=True,barba=True,roupa='polo',cor=cores('c08a62','2c2222','2f3a4a',v='c9a24a')),
 'conceicao': dict(baixo='saia',saia=.75,calcado='sapatilha',cabelo='lenco',turbante=True,rugas=True,maquiagem=True,roupa='estampada',cor=cores('5f3b2c','8d8a90','e08a3c',lk='c9454f',lkd='8f2c38',fl='f2c14e',v='f2c14e',x1='3f8f8a',x2='7a3f6b',mq='4f8a9a',lip='b8384a',lipd='6f2430')),
 'filha_da_conceicao': dict(calcado='sapato',cabelo='chanel',oculos=True,roupa='cardiga',aparencia=dict(calca='4a4f63',pele='6f4433',sapato='2b2838'),cor=cores('6f4433','2c2024','5a6a8f',v='f3ece2',ocu='f2c14e')),
 'tania': dict(calcado='tenis',cabelo='coque',roupa='polo',cor=cores('efc9ae','a8683a','9fd0c8',v='f7f7f2')),
 # consultas curtas: as gotas para dormir. As olheiras de Ademir, o rosto de Rogério, o curativo de Dirce e o suor de Nelson são achados
 'marilene': dict(calcado='sapatilha',cabelo='chanel',corrente=True,roupa='camiseta',cor=cores('b8835c','6a3a2c','2f8f8a',ocu='7a2f3a')),
 'dirce': dict(baixo='saia',saia=.65,calcado='sapato',cabelo='coque',rugas=True,curativo=True,bengala=True,roupa='estampada',cor=cores('eccbb2','dedad6','7a6fa8',v='f3ece2',fl='e8a0b8',x1='a9c8ea',x2='f2dca0')),
 'ademir': dict(calcado='bota',cabelo='bone',homem=True,largo=True,olheiras=True,barba=True,colete=True,roupa='camiseta',cor=cores('5f3b2c','241a1d','e9e4d8',sd='341c1a',v='4a5a3f',vd='36432e',cap='c98f3c',capd='96682a')),
 'rogerio': dict(calcado='tenis',cabelo='cheio',homem=True,bigode=True,rubor=True,unhas=True,manchas=True,roupa='camiseta',cor=cores('e6b59a','6a5a50','3f4f6a',rb='d47a68',u1='3a5fb0',u2='3a5fb0',u3='3a5fb0',u4='3a5fb0')),
 'kelly': dict(calcado='tenis',cabelo='trancas',maquiagem=True,almofada=True,roupa='social',cor=cores('6a4334','241a1f','f1ede4',bo='8a8088',mq='8a5fa0',al='7a6fc0',ald='564c96',all='a59ae0')),
 'nelson': dict(calcado='sapato',corpo='magro',cabelo='calvo',homem=True,oculos=True,bigode=True,suor=True,molhada=True,fita=True,roupa='social',cor=cores('b07a54','8d8a90','a9c0d8',bo='5a6a88',ocu='2a2630',ft='f2c14e',ftd='b8862f')),
 # a família de Dona Lourdes: o neto. As olheiras são achado
 'vinicius': dict(calcado='tenis',corpo='magro',cabelo='curto',homem=True,olheiras=True,fone=True,roupa='camiseta',cor=cores('c8946b','241a1d','3f6f8f',fn='2b2838')),
}
SECO=dict(suor=False,molhada=False,febre=False)
VARIANTES={ # quem sarou, dormiu ou parou de tremer; qual retorno usa cada uma está em gerador/trajes.py
 'nelson_firme':SECO,'dirce_sarou':dict(curativo=False),'ademir_dormiu':dict(olheiras=False),'rogerio_sobrio':dict(rubor=False),'leandro_sarou':dict(mao_no_rosto=False),'sergio_dormiu':dict(olheiras=False),
 'odete_sarou':dict(avesso=False),'wagner_sarou':dict(roxo=False),'sandra_sarou':dict(lua=False,cor=cores('f0cdb4','7a4a2c','4f6f9a',hx='8a5a3a',v='f3ece2')),'joel_dormiu':dict(olheiras=False),'vinicius_dormiu':dict(olheiras=False),'patricia_sarou':dict(SECO,mao_no_peito=False),
 'kaua_sarou':dict(SECO,inclina=0),'firmino_sarou':SECO,'celio_sarou':SECO,'ivanilda_sarou':SECO,'nilton_sarou':SECO,'neide_sarou':SECO,'simone_sarou':dict(SECO,mao_nas_costas=False,inclina=0,roupa='camiseta',cor=cores('ecc9b0','5a3426','c98a9a')),
 'fabio_sarou':SECO,'caio_sarou':SECO,'wesley_sarou':dict(SECO,mao_no_rosto=False,inclina=0),'rita_sarou':SECO,'fatima_sarou':SECO,
 # quem volta pior (gerador/meses.py)
 'jorge_palido':dict(suor=True,cor=cores('e6cdb6','4a3a34','3f7f6a',v='f2c14e',ch='dcbba6',lip='c49c90',lipd='906c64')),'diego_magro':dict(corpo='magro',olheiras=True,cor=cores('e2c4ae','4a3026','6f8fb5')),'priscila_febre':dict(febre=True),
}
for nome,muda in VARIANTES.items(): de=nome.rsplit('_',1)[0]; PESSOAS[nome]={**PESSOAS[de],**muda,'de':de}
QUADROS=[('neutro',0),('neutro',1),('baixo',0),('choro',0),('sorriso',0)]
ARTE=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','arte')
def pintar(p):
    C.clear(); C.update({k:h(v) for k,v in {**BASE,**p.get('cor',{})}.items()})
    if p.get('manga_curta'): C['curta']=True
for nome,p in PESSOAS.items():
    pintar(p)
    folha=Image.new('RGBA',(W*len(QUADROS),H))
    for k,(e,bl) in enumerate(QUADROS): folha.paste(frame(p,e,bl),(k*W,0))
    folha.save(os.path.join(ARTE,nome+'.png'))
