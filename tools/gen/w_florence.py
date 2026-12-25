from world import *
f=lambda b,o,s,g=.5:fbm(N,N,b,o,g,s)-.5
H=5+f(5,5,61)*18+f(20,4,62)*2; H=np.maximum(H,3.4); r=np.hypot(X,Z); H+=sm(210,420,r)*40*(.8+f(6,4,63))
L=Land('florence',66,H); rv=[(-450,110),(-250,84),(-120,70),(0,64),(120,70),(250,92),(450,120)]; L.carve(rv,26,-4.5,8)
L.flat(-120,120,-150,24,4.,18); L.flat(-120,120,104,170,4.,18); L.disc(-180,-60,22,12,20); L.disc(190,-110,22,14,20); L.disc(170,170,26,12,20); L.disc(-170,190,22,14,20); L.disc(0,250,30,14,24)
L.path('north',[(0,20),(0,-20),(0,-60)]); L.path('main',[(-116,-10),(-60,-10),(0,-10),(60,-10),(116,-10)]); L.path('sq',[(0,-60),(-20,-72),(0,-86)]) if 0 else None; L.path('west',[(-116,-10),(-150,-34),(-180,-54)]); L.path('east',[(116,-10),(150,-50),(180,-90),(188,-106)]); L.path('south',[(0,108),(0,130),(0,170),(0,210),(0,246)]); L.path('se',[(0,150),(60,150),(120,156),(166,168)]); L.path('sw',[(0,150),(-60,150),(-120,166),(-166,188)]); L.path('nw',[(-180,-66),(-170,-130),(-120,-190),(-60,-214),(0,-220)]); L.path('ne',[(188,-116),(150,-180),(80,-214),(0,-220)])
for q in((-118,118,-16,-4),(-7,7,-62,26),(-46,46,-86,-34),(-7,7,102,166),(-60,60,144,156)): L.pavebox(*q)
L.put('duomo',0,-112,0,1.,4) ; L.put('campanile',22,-92,0,1.) if 0 else L.put('campanile',19,-98,0)
L.put('oldbridge',0,64,PI/2,1.1,0-.36); 
L.row(['casaA','casaB','casaC','casaD'],-100,-24,0,.5) ; L.row(['casaC','casaA','casaD','casaB'],50,-24,0,.5) if 0 else L.row(['casaC','casaA','casaD'],58,-24,0,.5); L.row(['casaD','casaA','casaC','casaB'],-54,4,PI,.5) if 0 else None
L.row(['casaB','casaC','casaA','casaD','casaB','casaA'],-11,3,PI,.5); L.row(['casaA','casaD','casaC','casaB','casaA','casaC'],62,3,PI,.5)
L.row(['casaC','casaA'],-44,-60,PI/2,.6) if 0 else None
for z,k in((-42,'casaA'),(-50,'casaC'),(-58,'casaB'),(-67,'casaA')): L.put(k,-51,z,PI/2); L.put({'casaA':'casaC','casaC':'casaB','casaB':'casaA'}[k],51,z,-PI/2)
L.row(['casaA','casaC','casaB'],-52,136,0,.5) if 0 else L.row(['casaD','casaA','casaC'],-36,136,0,.5); L.row(['casaB','casaC','casaA'],12,136,0,.5); L.row(['casaA','casaB','casaD','casaC'],-10,164,PI,.5); L.row(['casaC','casaA','casaB','casaD'],44,164,PI,.5)
L.put('fountain',0,-50,0,1.3); L.put('statue',-22,-52); L.put('statue',22,-52); L.put('statue',-22,-72); L.put('statue',30,-76); L.put('statue',0,144,0)
for x,z,y in((-14,-46,.4),(-10,-60,-.3),(14,-58,.2),(16,-44,-.5),(-70,-7,.2),(30,150,.3)): L.put('easel',x,z,y)
for x in range(-108,112,18): L.put('lamppost',x,-15.2); L.put('lamppost',x+9,-4.8)
for z in(-28,14,20,108,126): L.put('lamppost',-5.6,z); L.put('lamppost',5.6,z)
for x,z,k,y in((-26,-40,'tableset',0),(-29,-43,'tableset',0),(-25,-45,'tableset',0),(28,-42,'tableset',0),(31,-45,'tableset',0),(-34,-56,'stallA',PI/2),(34,-60,'stallB',-PI/2),(-60,-14.4,'bench',0),(60,-5.4,'bench',PI),(-24,147,'bench',0),(40,146,'stallA',0),(-44,154,'stallB',PI)): L.put(k,x,z,y)
for x,z,y in((-60,68,.1),(60,72,3.),(-140,74,.2),(150,76,2.9)): L.put('gondola',x,z,y,1.3,0)
L.put('bigframe',-184,-66,.9); L.put('portal',174,180,PI); L.put('signpost',8,20); L.put('signpost',8,112); L.put('signpost',-112,-4); L.put('casaD',-160,206,1.); L.put('casaB',188,176,-1.4); L.put('casaA',196,-122,-.6)
L.find('brush','Magical Paintbrush',[190,-104],{'type':'lead','who':'Giulia','model':'f1','at':[-8,-44],'ask':'I am painting the square, but the wind took three of my paint pots! Find them and I will walk you to my secret hill, where my best brush lives.','kind':'fetch','thing':'i_palette','label':'paint pots','spots':[[26,-56],[-28,-60],[4,-24]],'done':'Red, blue and a very cross yellow. Wonderful! To the hill!'},0,text='Whatever it draws wants to be real.')
L.find('palette','Rainbow Palette',[-172,194],{'type':'riddle','who':'Maestro Lorenzo','model':'f2','at':[20,-46],'ask':'A painter must mix with the mind first. Which two colours make green?','opts':['Red and blue','Yellow and blue','Red and yellow'],'ans':1,'done':'Bravo! The palette is drying at my hill house, south-west, over the bridge.'},1,text='Seven colours and one that has no name.')
L.find('frame','Golden Frame',[0,-226],{'type':'stone','at':[-160,-150],'text':'"Behind the great dome, where the hills begin, a frame waits for a picture brave enough to live in it."'},2,text='Empty, but something is breathing in it.')
L.find('rapier','Duelist\'s Rapier',[116,-78] if 0 else [168,162],{'type':'talk','who':'Signora Bianca','model':'f3','at':[4,140],'text':'My grandfather won every duel with his smile, but he kept a rapier too. It is in the chest on the south-east hill.'},3,text='Long reach, perfect manners.')
L.find('treasure','The Banker\'s Chest',[0,256],{'type':'stone','at':[-8,176],'text':'"Follow the straight road south until the city looks like a toy. Look down. Dig up."'},4,text='Interest included.')
L.trial('order','The Colour Tiles',[0,-60+12] if 0 else [-36,-10+0],(2,['mob']),text='The square remembers a painting. Follow the colours in order.'); L.trial('collect','The Missing Artist',[0,-60],(2,['mob']),spots=[[-150,-40],[130,-26],[60,150]],text='An artist vanished into his canvas. Collect the three torn sketches.'); L.trial('seal','The River Seal',[0,176+20] if 0 else [-86,150+0],(3,['mob','fast']))
P2=['mob','fast','fly']
for n_,ts in(('west',(.5,)),('east',(.5,)),('south',(.35,.7)),('se',(.6,)),('sw',(.6,)),('nw',(.3,.7)),('ne',(.3,.7))): L.along(n_,ts,2,P2)
for x in(-90,90): L.pack(x,-10,2,6,['mob','fast'])
L.pack(0,20,2,5,['mob']); L.pack(20,150,2,7,['fly','mob'])
L.disc(-240,-20,0,None) if 0 else None; L.keep.append((-196,-10,28)); L.disc(-200,-6,28,12,18); L.path('arenaw',[(-180,-54),(-186,-34),(-198,-10)])
rq=np.full((N,N),1e9)
for a in curve(np.array(rv,float),10,False)[::3]: rq=np.minimum(rq,np.hypot(X-a[0],Z-a[1]))
tw=lambda x,z:(-122<x<122 and -152<z<30) or(-78<x<80 and 100<z<172)
L.scatter('cypress',520,lambda x,z,h,s:h>3 and s<.8 and not tw(x,z),5,(.8,1.5)); L.scatter('olive',420,lambda x,z,h,s:h>3.4 and s<.8 and not tw(x,z),6,(.6,.95)); L.scatter('flower',620,lambda x,z,h,s:h>2 and s<.7 and not tw(x,z),4,r=.4); L.scatter('bush',420,lambda x,z,h,s:h>2 and s<.8 and not tw(x,z),4,(.7,1.2),r=.4); L.scatter('rock0',120,lambda x,z,h,s:h>1 and not tw(x,z),8); L.scatter('rock1',60,lambda x,z,h,s:h>8 and s>.4 and not tw(x,z),10)
L.plant('cypress',[(-10,-30),(10,-30),(-36,-36),(36,-36),(-9,112),(9,112),(-20,-82),(36,-84),(-110,-20),(112,-18)],.9); L.plant('flower',[(x,z) for x in(-8,8) for z in(-34,-70,16,120)],1.)
L.folkto([('f1',-60,-8,['The light! Look at the light on the roofs!']),('f2',30,-50,['The painting of the river moved. I am sure of it.']),('f3',-24,-42,['One lemon ice, please. Make it two.']),('f2',70,-12,['Three hundred steps up the tower. Three hundred down.']),('leo',-6,-56,['I drew a horse. It looks like a sofa.']),('f1',36,148,['On this side of the river, even the cats are artists.']),('mum',4,-42,['Stand still, I am taking your photo!']),('dad',6,-42,['The dome has no wooden frame inside. None!']),('f3',-150,-36,['There is a golden frame on the west hill with nothing in it. Walk through? Are you mad?']),('mira' if 0 else 'yuki',12,-44,['I would paint everything pink.'])])
L.town=[[round(float(L.R.uniform(-104,104)),1),round(float(L.R.uniform(-13,-7)),1)] for _ in range(14)]+[[round(float(L.R.uniform(-30,30)),1),round(float(L.R.uniform(-64,-38)),1)] for _ in range(6)]
L.gems=[[0,64],[-186,-52],[196,-104],[176,160],[-164,184],[0,240],[0,-214],[-108,-34],[108,-34],[-12,-94]]
L.money(extra=[(0,-50,14,4.6),(0,64,8,1.2),(0,150,8,4)])
L.save(name='FLORENCE',sub='Inside the Painting',start=[0,-20],yaw=PI,bed=[0,0,'' ] if 0 else [-46.5,-58,'the Painter\'s Inn'],arena=[-200,-6,25],boss='ink',secret=dict(enter=[-182.8,-65],exit=[174,175],room='room_gallery',item='goldbrush',name='Brush of Creation',hint='a golden frame on the western hill',title='THE MIDNIGHT GALLERY'),guests=['f1','f2','f3','leo','yuki','f1','f2'],ground=['mud','grass','rock','palestone'],tint=['f0d8b0','eef0c0','e0d4c0','efe2cc'],night='gold',mapcols=['7fb8a8','3f7f8f','d9c79a','9fbf6a','b0a58c','d9b98a','e0c8a4'],water=['6fae94','3a8a8a','1c5060'],grassf=lambda x,z,h:np.clip((h-1.)/.9,0,1))
