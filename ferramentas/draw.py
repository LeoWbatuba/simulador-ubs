# A paleta do jogo e a tela em que os outros programas desenham, ponto a ponto.
from PIL import Image
import random
random.seed(4)
W,H=320,180
def h(s): return tuple(int(s[i:i+2],16) for i in (0,2,4))+(255,)
P={k:h(v) for k,v in dict(
 ink='2a2438',ink2='3d3a55',wall='f0ead8',wall2='ddd5c2',wallhi='fbf7ea',dado='6fb3a8',dado2='549488',dado3='8fcbbd',base='3f6f72',
 fl='d9d3c7',fl2='cdc6ba',fl3='bfb7ad',flh='e6e1d6',shad='a79fa3',
 wd='b9784a',wd2='955a3b',wdh='d99a62',wd3='6d4032',
 wh='f7f7f2',gr='c9d0d6',gr2='98a3b3',gr3='6a7590',st='dfe6ea',
 blu='4f86c6',blu2='3a639f',bluh='86b7e6',teal='3a9c96',teal2='2b7377',
 sky='a9dcee',sky2='d5f1f3',leaf='5fa455',leaf2='3f7a4c',leafh='93c866',terra='c96f4a',terra2='9c4f3f',
 red='d1495b',red2='a3344e',yel='f2c14e',yel2='d1933f',
 sk='c98a62',sk2='a56a4c',skh='e0a77d',sd='8a5a44',sd2='6c4338',sdh='a87256',hair='3a2a30',hair2='5a4040',gh='b9b5bd',gh2='8f8b9c',
 pk='e58fa0',pu='7d5a9c',pu2='5d4180',puh='a07fc0',scr='1f3a4d',scr2='6fe0c0',pap='fffdf4').items()}
class C:
    def __init__(s,w,hh): s.i=Image.new('RGBA',(w,hh)); s.p=s.i.load(); s.w=w; s.h=hh
    def px(s,x,y,c):
        if 0<=x<s.w and 0<=y<s.h: s.p[x,y]=P[c]
    def r(s,x,y,w,hh,c):
        for j in range(y,y+hh):
            for i in range(x,x+w): s.px(i,j,c)
    def box(s,x,y,w,hh,f,o='ink',hi=None,lo=None):
        s.r(x+1,y,w-2,hh,o); s.r(x,y+1,w,hh-2,o); s.r(x+1,y+1,w-2,hh-2,f)
        if hi: s.r(x+1,y+1,w-2,1,hi)
        if lo: s.r(x+1,y+hh-2,w-2,1,lo)
    def m(s,x,y,rows,key):
        for j,row in enumerate(rows):
            for i,ch in enumerate(row):
                if ch in key: s.px(x+i,y+j,key[ch])
    def shade(s,x,y,w,hh):  # sombra projetada, indexada
        mp={P['fl']:'fl3',P['fl2']:'fl3',P['flh']:'fl3',P['fl3']:'shad'}
        for j in range(y,y+hh):
            for i in range(x,x+w):
                if 0<=i<s.w and 0<=j<s.h and s.p[i,j] in mp: s.p[i,j]=P[mp[s.p[i,j]]]
c=C(W,H)
