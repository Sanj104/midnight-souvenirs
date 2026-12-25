from world import *
f=lambda b,o,s,g=.5:fbm(N,N,b,o,g,s)-.5
H=5+f(6,5,71)*14+f(20,4,72)*2.; H=np.maximum(H,2.4); r=np.hypot(X,Z); H+=sm(320,440,r)*26*(1+f(8,4,73))*(Z<200); H=np.where(Z>250+f(6,4,74)*50,5-sm(0,60,Z-250-f(6,4,74)*50)*10,H)
L=Land('mexico',77,H); cn=[(-450,60),(-260,70),(-150,40),(-60,30),(20,44),(110,30),(200,60),(300,40),(450,70)]; L.carve(cn,13,-3.2,9)
L.flat(-60,60,-190,-40,6,22); L.flat(40,150,76,150,4.6,18); L.disc(-160,-60,20,8,18); L.disc(180,-60,22,7,18); L.disc(-170,150,22,6,18); L.disc(200,170,18,5,16); L.disc(0,-255,22,9,20); L.disc(-110,-170,28,7,20)
L.path('plaza',[(0,4),(0,-30),(0,-70),(0,-92)]); L.path('south',[(0,72),(20,92),(50,110),(96,112),(144,112)]); L.path('west',[(0,-40),(-60,-44),(-110,-50),(-156,-58)]); L.path('east',[(0,-40),(60,-46),(120,-52),(176,-60)]); L.path('sw',[(0,72),(-50,96),(-110,130),(-166,148)]); L.path('beach',[(96,112),(110,160),(100,210),(90,240)]); L.path('se',[(144,112),(170,140),(196,166)]); L.path('north',[(180,-66),(160,-130),(100,-200),(40,-240),(0,-250)]); L.path('nw',[(-160,-66),(-150,-120),(-116,-160)])
L.way(0,12,0,64,1.6)
L.pavebox(-36,36,-96,-42); L.pavebox(48,148,105,118)
L.put('mpyramid',0,-140,0,1.,6); L.put('mtemple',-46,-66,PI/2,1.,6) ; L.put('mtemple',46,-66,-PI/2,1.,6); L.put('serpent',-7,-98,0) ; L.put('serpent',7,-98,0); L.put('ringwall',-34,-104+0,0,1.) if 0 else None
for x,z,y in((-14,-46,0),(14,-46,0),(-22,-90,.2),(22,-90,-.2),(-150,-66,.8),(170,-70,-.6),(-60,-54,.4),(80,-58,.1)): L.put('stela',x,z,y)
L.put('jaguar_s',-6,-44,PI) if 0 else None; L.put('jaguar_s',-6,-40,0); L.put('jaguar_s',6,-40,0)
L.row(['casitaA','casitaB','casitaC','casitaD'],52,99,0,2.4); L.row(['casitaB','casitaD'],98,99,0,2.4); L.row(['casitaD','casitaA','casitaB','casitaC'],142,125,PI,2.4); L.row(['casitaC','casitaA'],80,125,PI,2.4)
L.put('fountain',96,112); L.put('stallA',78,107,0); L.put('stallB',114,117,PI); L.put('stallA',122,107,0); L.put('bench',88,116.6,PI); L.put('beachhut',104,232,0); L.put('parasol',80,246); L.put('parasol',92,250); L.put('parasol',118,248)
for x in range(56,146,15): L.put('lamppost',x,105.6); L.put('lamppost',x+7,117.6)
L.put('cenote',182,-36,PI/2*0) ; L.put('cenote',-190,150,0) if 0 else None
for x,z in((-20,34),(40,40),(-100,34),(90,34),(150,44),(-180,50)): L.put('lily',x,z,x,1.4,.02)
for x,z,y in((30,46,.3),(-60,32,.1),(130,36,.2)): L.put('boatm',x,z,y,1.2,0)
L.put('tent',-176,146,.7); L.put('camp',-168,142); L.put('tent',-162,158,2.); L.put('crate',-180,152); L.put('signpost',6,72); L.put('signpost',8,8); L.put('portal',204,176,PI); 
L.find('compass','Ancient Compass',[-176,158] if 0 else [-172,154],{'type':'lead','who':'Diego','model':'x3','at':[100,115],'ask':'I guide explorers, but the monkeys took three of my things! Find them round the square and I will take you to the old camp. There is a compass there that points to wishes, not north.','kind':'fetch','thing':'crate','label':'bags','spots':[[62,112],[132,111],[96,122]],'done':'Everything but the bananas. Vamos!'},0,text='It points to what you need most.')
L.find('obsmirror','Obsidian Mirror',[-160,-54],{'type':'riddle','who':'Dona Rosa','model':'x1','at':[84,109],'ask':'My family has carved black glass for a hundred years. A question first: what has a face but no eyes, and hands that never clap?','opts':['A clock','A doll','A coin'],'ans':0,'done':'A clock, yes! The mirror rests by the small altar west of the pyramid, among the carved stones.'},1,text='It shows what stands behind you.')
L.find('jadekey','Jade Key',[0,-260] if 0 else [0,-256],{'type':'stone','at':[-24,-84],'text':'"The builder hid the key behind his work, for people only ever look at the front."'},2,text='Cool in the hand. It opens stone.')
L.find('obsidian','Glass-Edged Club',[92,250] if 0 else [96,244],{'type':'talk','who':'Tomas','model':'x2','at':[118,113],'text':'My wooden club with black glass edges? For the dance, yes. It is in a chest down on the beach, past the round hut.'},3,text='Heavy. Very, very sharp.')
L.find('treasure','The Star Watcher\'s Gold',[0,-136],{'type':'stone','at':[70,-50],'text':'"I counted the stars from the highest step, and buried a coin for each."'},4,text='It took him a very long time.')
f_=L.D['finds'][-1]; pch=[p for p in L.pl if p[0]=='chest'][-1]; pch[2]=24.0; pch.append(0); 
L.trial('order','The Memory Floor',[0,-56],(2,['mob']),text='The tiles light up and fade. Remember their order.'); L.trial('collect','The Broken Calendar',[-24,-60],(2,['mob']),spots=[[-150,-48],[120,-44],[-60,102]],text='Three pieces of the great calendar are missing. Bring them to the plaza.'); L.trial('seal','The Pool Seal',[180,-66],(3,['mob','fast']))
P2=['mob','fast','fly']
for n_,ts in(('west',(.4,.8)),('east',(.4,)),('sw',(.35,.8)),('beach',(.4,)),('se',(.6,)),('north',(.3,.6,.9)),('nw',(.4,))): L.along(n_,ts,2,P2)
L.pack(96,112,3,12,['mob']); L.pack(0,-80,3,9,['mob','fast']); L.keep.append((-110,-170,27))
tw=lambda x,z:(44<x<152 and 90<z<134) or(-64<x<64 and -176<z<-36)
FJ=fbm(N,N,8,4,.55,75); jj=lambda x,z:FJ[int((z+HALF)/S),int((x+HALF)/S)]
L.scatter('tree',980,lambda x,z,h,s:h>1.8 and s<.9 and z<220 and not tw(x,z) and jj(x,z)>.42,5.4,(.8,1.5)); L.scatter('palm',360,lambda x,z,h,s:1.<h<9 and s<.7 and not tw(x,z),6); L.scatter('bush',1300,lambda x,z,h,s:h>1.4 and s<.9 and z<230 and not tw(x,z) and jj(x,z)>.36,2.8,(.8,1.5),r=.4); L.scatter('helico',360,lambda x,z,h,s:h>1.6 and s<.7 and not tw(x,z) and z<230,4,r=.4); L.scatter('rock1',80,lambda x,z,h,s:h>0 and s>.3,9); L.scatter('rock0',220,lambda x,z,h,s:h>-.4,5); L.scatter('rock2',40,lambda x,z,h,s:-2.6<h<1.,8)
L.plant('palm',[(50,118),(74,118),(110,106),(140,118),(-34,-44),(34,-44),(-14,8),(14,8)],.95)
L.folkto([('x1',72,111,['These flags are for the harvest feast.']),('x2',130,110,['Corn, beans, chocolate. What else does a person need?']),('x3',104,119,['The pyramid has ninety steps this side. My knees know.']),('mateo',92,108,['I can see the sea from the top!']),('x1',110,226,['The water is warm like soup.']),('mum',98,108,['This hot sauce is... oh. Oh dear.']),('dad',100,107,['Water. Water!']),('x2',-10,-48,['Clap at the stairs. The stone answers like a bird.']),('x3',174,-44,['The round pool east of the pyramid glows from below. As if there is a room down there.']),('amara',60,-50,['The jungle ate a whole city and it is still hungry.'])])
L.town=[[round(float(L.R.uniform(54,142)),1),round(float(L.R.uniform(107,116.5)),1)] for _ in range(16)]
L.gems=[[-166,-48],[0,38],[-6,-250],[196,176],[84,236],[-178,140],[0,-120],[176,-76],[-110,-150],[140,102]]
L.money(extra=[(96,112,10,4.4),(0,38,6,1),(0,-60,12,8)])
L.save(name='MEXICO',sub='The Maya Treasure',start=[96,106],yaw=PI,bed=[63.4,102.4,'the painted guest house'] if 0 else [64,102.8,'the painted guest house'],arena=[-110,-170,24],boss='jaguar',secret=dict(enter=[182,-36],exit=[200,170],room='room_mtomb',item='jaguarclaw',name='Jaguar Claw',hint='a glowing round pool east of the pyramid',title='THE STAR TOMB'),guests=['x1','x2','x3','mateo','amara','x1','x2'],ground=['sand','jungle','rock','palestone'],tint=['fff0d4','ffffff','d8d4bc','f0e6cc'],night='jade',mapcols=['6fd8d0','2b8f9f','f0dfb0','6fa85a','a8a488','d9b98a','e2cfa4'],water=['6fe0c8','28b0a8','12607a'],grassf=lambda x,z,h:np.clip((h-1.5)/.8,0,1)*(1-sm(228,246,z)))
