# Quem é examinado na maca, de avental: sentado na beira, inclinado à frente, em pé, agachado, em pé de costas, e deitado com a cabeceira alta, de barriga para cima ou sobre o lado esquerdo.
# Usa as mesmas peças de corpos.py, com outra roupa. Grava arte/maca/<nome>.png (de pé e sentado, quadros de 144x276) e arte/maca/<nome>_deita.png (quadros de 288x200).
import os, sys, json, math
from PIL import Image
import corpos as K
T,C=K.T,K.C
ARTE=os.path.join(K.AQUI,'..','arte','maca'); LW,LH=288,200; QUADRIL=(150,152) # onde fica o quadril de quem está deitado
AVENTAL='a9d6cf'; MEIO,CHAO,PE=K.MEIO,K.CHAO,K.PE
def tira_a_roupa(p,ap):
    p={**p,'roupa':'avental','baixo':'saia','saia':.18,'calcado':'descalco','manchas':False,'mao_no_rosto':False,'inclina':0,**{k:False for k in ('colete','molhada','fita','corrente','almofada','bengala')}}
    if p.get('cabelo') in ('bone','palha'): p['cabelo']='curto'
    m=K.R_['cores']('c08a62','000000',AVENTAL); p['cor']={**p.get('cor',{}),**{k:m[k] for k in ('b','bl','bd','bo')},'v':'5f9f98'}
    K.pintar(p); K.vestir(p,dict(calca=AVENTAL,sapato=ap['pele'])); C.update(curta=True,z=C['s'],zd=C['sh'],zl=C['sl'],kdd=C['bo'])
    p['_k']={'largo':4,'magro':-3}.get(p.get('corpo','largo' if p.get('largo') else ''),0); return p
def deitado(p,torso=30,expr=None,sobe=0,pernas=90): # torso: graus acima da horizontal. Vê-se o lado direito, como quem examina
    tela=Image.new('RGBA',(LW,LH)); perna=lambda: setattr(T,'giro',(pernas,(MEIO,CHAO-PE-111),QUADRIL,(LW,LH))); tronco=lambda: setattr(T,'giro',(90-torso,(48,131),(QUADRIL[0]+2,QUADRIL[1]-1),(LW,LH)))
    q=(MEIO,CHAO-PE-111); js=[]; tronco(); atras,frente=K.lado(p,0,de_la=6)
    if sobe: # respirando, o peito sobe um ponto
        for im in (atras,frente): alto=im.crop((0,0,LW,LH)); im.paste((0,0,0,0),(0,0,LW,LH)); im.paste(alto,(0,-1))
    perna(); tela.alpha_composite(atras)
    for i,a in enumerate(((MEIO+3,CHAO-PE-1),(MEIO-2,CHAO-PE))): js.append((K.perna_de_lado(tela,p,q,a,0,i==0),a))
    K.saia_de_lado(tela,p,q,js,False); tela.alpha_composite(frente); T.giro=None
    if expr: # olhos fechados
        pass
    return tela
def joelhos_dobrados(p,sobe=0,alto=0,torso=12): # para soltar a barriga, que fica à mostra. alto: quanto ela passa do contorno
    tela=Image.new('RGBA',(LW,LH)); q=(MEIO,CHAO-PE-111); js=[]; T.giro=(90-torso,(48,131),(QUADRIL[0]+2,QUADRIL[1]-1),(LW,LH)); atras,frente=K.lado(p,0,de_la=6)
    tela.alpha_composite(atras); T.giro=(90,(MEIO,CHAO-PE-111),QUADRIL,(LW,LH))
    for i,a in enumerate(((MEIO+12,CHAO-PE-46),(MEIO+8,CHAO-PE-40))): js.append((K.perna_de_lado(tela,p,q,a,0,i==0),a))
    K.saia_de_lado(tela,p,q,[(j,K.corta(j,a,.1)) for j,a in js],False); T.giro=None
    x0,x1=QUADRIL[0]-40,QUADRIL[0]-3; troca={C[a]:C[b] for a,b in (('b','s'),('bl','sl'),('bd','sh'),('v','s'))}; px=frente.load(); topo={}
    for x in range(x0,x1): # o avental aberto deixa ver a barriga
        ys=[y for y in range(LH) if px[x,y][3]]; topo[x]=min(ys) if ys else LH
        for y in ys: px[x,y]=troca.get(px[x,y],px[x,y])
    for x in range(x0,x1):
        if topo[x]==LH: continue
        k=round((alto+sobe)*math.sin(math.pi*(x-x0+.5)/(x1-x0))**.7); y0=topo[x]
        for y in range(y0-k,y0+1): px[x,y]=C['o'] if y==y0-k else C['sl'] if y<y0-k+3 and x<x1-14 else C['s']
        if k and x in (x0,x1-1): px[x,y0]=C['o']
    tela.alpha_composite(frente); d=T((LW,LH)); d.P([(x0-4,topo[x0]-1),(x0+2,topo[x0]-1),(x0+4,topo[x0]+12),(x0-3,topo[x0]+13)],'bl'); d.L([(x0+3,topo[x0]),(x0+5,topo[x0]+12)],'bd'); tela.alpha_composite(d.i); return tela
def de_lado_esquerdo(p,torso=24,sobe=0): # virou para a parede: o que se vê são as costas
    tela=Image.new('RGBA',(LW,LH)); T.giro=(90,(MEIO,CHAO-PE-111),QUADRIL,(LW,LH)); q=(MEIO-4,CHAO-PE-111); js=[]
    for i,a in enumerate(((MEIO+16,CHAO-PE-8),(MEIO-8,CHAO-PE-2))): js.append((K.perna_de_lado(tela,p,q,a,0,i==0),a)) # a de baixo mais dobrada
    K.saia_de_lado(tela,p,q,js,False); T.giro=(90-torso,(50,133),QUADRIL,(LW,LH)); c=K.costas(p,um_braco=True); T.giro=None
    q=Image.new('RGBA',(LW,LH)); q.paste(c,(0,-sobe)); tela.alpha_composite(q); return tela
def de_costas(p,sobe=0,curva=0): # sentado no meio da maca, de costas para quem examina, com o avental descido e as pernas cruzadas do outro lado
    tela=Image.new('RGBA',(LW,LH)); t=T((LW,LH)); x,y=QUADRIL[0],QUADRIL[1]+18
    for s in (-1,1): t.P([(x+s*20,y-14),(x+s*46,y-12),(x+s*50,y-5),(x+s*44,y),(x+s*16,y)],'s' if s<0 else 'sh') # os joelhos
    t.P([(x-31,y-20),(x-26,y-26),(x+26,y-26),(x+31,y-20),(x+37,y-6),(x+34,y),(x-34,y),(x-37,y-6)],'b'); t.P([(x+20,y-26),(x+31,y-20),(x+37,y-6),(x+34,y),(x+14,y)],'bd'); t.L([(x-28,y-18),(x-20,y-4)],'bl'); t.L([(x-4,y-20),(x-2,y-3)],'bd'); t.em(tela)
    pele={k:C[k] for k in ('b','bl','bd','bo')}; C.update(b=C['s'],bl=C['sl'],bd=C['sh'],bo=C['sd']); c=K.costas(p,sentado=True); C.update(pele)
    q=Image.new("RGBA",(LW,LH)); q.paste(c,(x-48,y-20-131+curva-sobe)); q.paste((0,0,0,0),(0,y-19,LW,LH)); tela.alpha_composite(q)
    d=T((LW,LH)); d.P([(x-29,y-27),(x+29,y-27),(x+32,y-20),(x+18,y-17),(x-4,y-19),(x-32,y-18)],'b'); d.L([(x-27,y-24),(x+27,y-25)],'bl'); d.L([(x-28,y-19),(x-4,y-21),(x+30,y-20)],'bd'); d.em(tela); return tela # o avental dobrado na cintura
def em_pe_ou_sentado(p):
    f=lambda e='neutro',b=False: K.no_colo(p,e,b); pe=lambda e='neutro',b=False: K.frame(p,e,b,pe=0); reto=[(2,0,0),(-2,0,0)]
    l=[K.de_frente(p,f(),*K.SENTA,c=.4,sentado=True),K.de_frente(p,f('neutro',True),*K.SENTA,c=.4,sentado=True),K.de_frente(p,f('baixo'),*K.SENTA,c=.4,sentado=True),
       K.de_frente(p,f('baixo'),*K.SENTA,c=.4,sentado=True,encurta=16),K.de_frente(p,pe(),111,reto),K.de_frente(p,pe('neutro',True),111,reto),
       K.de_lado(p,46,[(20,0,0),(4,6,-16)],38,30,26,qx=-14),K.de_lado(p,*K.SENTA,sentado=True),K.de_frente(p,K.costas(p),111,reto,costas=True)]
    return [l,[K.respira(q,155 if k<4 or k==7 else 105) if k!=6 else q for k,q in enumerate(l)]]
BARRIGA={'grande':9,'distendida':11,'ascite':11,'utero':9,'utero_menor':5,'bexiga':3}
def folhas(p,ap,forma='plana',torso=12):
    p=tira_a_roupa(p,ap); a=em_pe_ou_sentado(p); f=Image.new('RGBA',(K.CW*9,K.CH*2))
    for i,x in enumerate(a):
        for k,q in enumerate(x): f.paste(q,(K.CW*k,K.CH*i))
    g=Image.new('RGBA',(LW*3,LH*5)); alto=BARRIGA.get(forma,0)
    for i,x in enumerate(((deitado(p),deitado(p,sobe=1),deitado(p,54)),(de_lado_esquerdo(p),de_lado_esquerdo(p,sobe=1),deitado(p,78)),(de_costas(p),de_costas(p,2),de_costas(p,0,5)),(joelhos_dobrados(p,0,alto,torso),joelhos_dobrados(p,2,alto,torso),deitado(p,45)),(deitado(p,3),deitado(p,3,sobe=1),deitado(p,60)))):
        for k,q in enumerate(x): g.paste(q,(LW*k,LH*i))
    return f,g
CARAS=[('neutro',0),('neutro',1),('incomodo',0),('dor',0),('ar_preso',0)]; CORTE=(12,3,84,61) # o rosto de perto, para a barriga que dói
def rosto(p,ap):
    p=tira_a_roupa(p,ap); f=Image.new('RGBA',(72*len(CARAS),58))
    for k,(e,b) in enumerate(CARAS): f.paste(K.frame(p,e,b).crop(CORTE),(72*k,0))
    return f
if __name__=='__main__':
    os.makedirs(ARTE,exist_ok=True); so=sys.argv[1:]
    for n,p in K.PESSOAS.items():
        c=os.path.join(K.CASOS,p.get('de',n)+'.json')
        if so and n not in so or not os.path.exists(c): continue
        caso=json.load(open(c,encoding='utf-8')); ap=caso['aparencia']; forma=next((a.get('forma','plana') for a in caso.get('abdome',[]) if a['ponto']=='geral'),'plana'); rosto(p,ap).save(os.path.join(ARTE,n+'_rosto.png'))
        f,g=folhas(p,ap,forma,caso.get('cabeceira',12)); f.save(os.path.join(ARTE,n+'.png')); g.save(os.path.join(ARTE,n+'_deita.png'))
