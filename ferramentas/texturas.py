# Texturas do consultório. Grava em arte/.
import os,runpy,random
from PIL import Image
AQUI=os.path.dirname(os.path.abspath(__file__)); m=runpy.run_path(os.path.join(AQUI,'draw.py')); C=m['C']; random.seed(7)
O=os.path.join(AQUI,'..','arte','')
def save(c,n): c.i.save(O+n+'.png')
# parede 64x208 (0,8 m x 2,6 m), 80 px/m
c=C(64,208); c.r(0,0,64,208,'wall')
for _ in range(50): c.r(random.randrange(60),random.randrange(100),random.choice([2,4]),1,random.choice(['wallhi','wall2']))
c.r(0,116,64,92,'dado'); c.r(0,112,64,1,'wall2'); c.r(0,113,64,2,'dado3'); c.r(0,115,64,1,'dado2')
for x in (0,32): c.r(x,120,1,74,'dado2'); c.r(x+1,120,1,74,'dado3')
c.r(0,194,64,14,'base'); c.r(0,194,64,1,'dado3'); save(c,'parede')
# piso 64x64
c=C(64,64)
for y in range(64):
    for x in range(64):
        t=(x//32+y//32)%2; c.px(x,y,'fl' if t else 'fl2')
        if x%32==0 or y%32==0: c.px(x,y,'fl3')
for _ in range(120): c.px(random.randrange(64),random.randrange(64),random.choice(['flh','fl3']))
save(c,'piso')
# madeira 128x64
c=C(128,64); c.r(0,0,128,64,'wd')
for y in range(3,64,5):
    x=0
    while x<128:
        w=random.randrange(8,30); c.r(x,y,w,1,'wd2'); c.r(x+3,y+1,max(1,w-9),1,'wdh'); x+=w+random.randrange(5,16)
save(c,'madeira')
# porta 72x168
c=C(72,168); c.box(0,0,72,168,'wd2'); c.box(5,5,62,163,'wd',hi='wdh'); c.r(7,7,1,158,'wdh'); c.r(64,7,1,158,'wd2')
c.box(17,18,38,34,'sky',hi='sky2'); 
for a in range(14): c.px(24+a,40-a,'wh'); c.px(25+a,40-a,'wh'); c.px(31+a,42-a,'wh')
for y0,hh in((66,38),(112,42)):
    c.r(15,y0,42,1,'wd2'); c.r(15,y0,1,hh,'wd2'); c.r(15,y0+hh,42,1,'wdh'); c.r(56,y0,1,hh,'wdh')
c.box(57,84,7,12,'yel',hi='wh',lo='yel2'); c.box(22,24,28,11,'wh'); c.r(25,27,22,1,'blu'); c.r(25,30,16,1,'gr2'); save(c,'porta')
# janela 112x80
c=C(112,80); c.box(0,0,112,80,'wh',lo='gr'); c.box(5,5,102,68,'sky'); c.r(6,6,100,20,'sky2')
for x,y,w in((14,18,24),(20,14,14),(64,24,28),(70,20,14)): c.r(x,y,w,4,'wh')
for x,y,w,hh,k in((12,42,24,30,'terra'),(40,36,20,36,'yel'),(74,40,26,32,'bluh')):
    c.r(x,y,w,hh,k); c.r(x-2,y-3,w+4,4,'terra2'); c.r(x+4,y+8,6,7,'scr'); c.r(x+w-9,y+8,5,7,'scr'); c.r(x+w//2-3,y+hh-12,6,12,'wd3')
for x in range(6,106):
    k=(x*7)%5+(x*3)%4; c.r(x,64-k,1,9+k,'leaf2'); c.r(x,65-k,1,3,'leaf' if x%3 else 'leafh')
c.r(54,5,4,68,'wh'); c.r(57,5,1,68,'gr')
for y in range(6,22,3): c.r(6,y,100,1,'pap')
c.box(0,73,112,7,'wh',lo='gr'); save(c,'janela')
# cartaz 44x60: rastreio
c=C(44,60); c.box(0,0,44,60,'pap',lo='gr'); c.r(1,1,42,11,'yel'); c.r(6,4,32,2,'ink2'); c.r(10,8,24,1,'ink2')
c.m(12,18,['..aaa.....aaa..','.aaaaa...aaaaa.','aabbaaa.aaaaaaa','aabaaaaaaaaaaaa','aaaaaaaaaaaaaaa','.aaaaaaaaaaaaa.','..aaaaaaaaaaa..','...aaaaaaaaa...','....aaaaaaa....','.....aaaaa.....','......aaa......','.......a.......'],{'a':'red','b':'pk'})
for y in(36,40,44): c.r(7,y,30 if y<44 else 20,1,'gr2')
c.box(8,49,28,7,'teal'); c.r(11,52,22,1,'wh'); save(c,'cartaz')
# armario 80x152
c=C(80,152); c.box(0,0,80,152,'gr',hi='wh')
for x0 in(5,42):
    c.box(x0,6,33,80,'scr')
    for sy in(30,54,82):
        c.r(x0+1,sy,31,2,'gr2'); x=x0+2
        while x<x0+27:
            w=random.choice([4,5,6]); hh=random.choice([9,12,15]); k=random.choice(['wh','red','blu','yel','teal','pk','pap','bluh'])
            if x+w>x0+32: break
            c.box(x,sy-hh,w,hh,k); c.r(x+1,sy-hh+4,w-2,2,'gr2' if k in('wh','pap') else 'wh'); x+=w+1
    for a in range(18): c.px(x0+3+a,26-a,'bluh')
    c.box(x0,92,33,54,'st',hi='wh')
c.r(34,112,2,12,'gr3'); c.r(45,112,2,12,'gr3'); save(c,'armario')
# monitor 56x36: prontuario
c=C(56,36); c.r(0,0,56,36,'scr'); c.r(0,0,56,5,'teal2'); c.r(2,2,16,1,'wh')
c.r(3,8,14,14,'blu2'); c.r(7,10,6,5,'sk'); c.r(5,16,10,6,'pu')
for y,w in((8,26),(11,32),(14,20),(17,30),(24,46),(27,40),(30,44)): c.r(20 if y<20 else 3,y,w,1,'bluh' if y!=8 else 'scr2')
save(c,'monitor')
# bloco 40x52 e folha
c=C(40,52); c.box(0,0,40,52,'pap',lo='gr'); c.r(1,1,38,5,'yel2')
for x in range(4,38,5): c.r(x,2,2,2,'ink')
for y in range(12,50,5): c.r(3,y,34,1,'bluh')
c.r(7,6,1,45,'pk'); save(c,'bloco')
c=C(20,20); c.r(0,0,20,20,'blu'); c.r(0,0,20,2,'bluh'); 
for y in range(5,20,5): c.r(0,y,20,1,'blu2')
save(c,'estofado')
# quem fica encostado na parede ganha contorno de dois pontos, para se destacar de longe
for n in ('armario','cartaz','porta'):
    i=Image.open(O+n+'.png'); w,hh=i.size; tinta=m['P']['ink']
    for x in range(w):
        for y in range(hh):
            if min(x,y,w-1-x,hh-1-y)==1: i.putpixel((x,y),tinta)
    i.save(O+n+'.png')
