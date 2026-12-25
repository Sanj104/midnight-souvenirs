from world import *
f=lambda b,o,s,g=.5:fbm(N,N,b,o,g,s)-.5
H=6+f(5,5,81)*20+f(20,4,82)*2; H=np.maximum(H,3); H+=sm(120,420,-Z)*70*(.8+f(6,5,83)*1.2)+sm(300,440,np.abs(X))*30
L=Land('japan',88,H); L.flat(-120,130,-10,150,5,22); L.carve([(-450,210),(-260,200),(-120,176),(0,188),(120,180),(260,210),(450,200)],14,-3.,9)
L.H=np.where(Z>250,np.minimum(L.H,4-sm(262,330,Z)*14),L.H)
L.disc(0,-150,40,26,26); L.disc(-190,40,24,9,18); L.disc(200,60,24,10,18); L.disc(170,-90,22,14,20); L.disc(-160,-110,20,18,20); L.disc(0,234,18,4,8); L.disc(-90,-30,14,8,14) ; L.flat(-250,250,-34,-14,5.4,12)
L.path('main',[(-116,70),(-60,70),(0,70),(60,70),(124,70)]); L.path('stn',[(0,70),(0,30),(0,4)]); L.path('shrine',[(30,-10),(34,-40),(30,-80),(12,-112),(0,-122)]); L.path('west',[(-116,70),(-150,58),(-184,42)]); L.path('east',[(124,70),(160,66),(194,60)]); L.path('mt',[(34,-60),(90,-76),(140,-84),(166,-90)]); L.path('mw',[(12,-112),(-60,-110),(-120,-108),(-156,-110)]); L.path('garden',[(0,70),(0,110),(0,150),(0,172)]); L.path('beach',[(0,204),(0,220),(0,236)]); L.path('cross',[(0,4),(16,-4),(30,-12)]); L.path('nw',[(-184,42),(-196,-10),(-190,-60),(-164,-100)])
L.pavebox(-118,126,64,76); L.pavebox(-7,7,8,66); L.pavebox(-26,26,2,12)
L.put('zenbridge',0,188,PI/2,1.75,2.6) if 0 else L.way(0,170,0,206,2.0)
A=['machiyaA','machiyaB','machiyaC','machiyaD']
L.row(['machiyaA','machiyaB','machiyaC','machiyaD','machiyaA','machiyaC'],-104,58,0,1.6) if 0 else L.row(['machiyaA','machiyaB','machiyaC','machiyaD','machiyaA','machiyaC','machiyaB'],-112,58,0,1.9); L.row(['machiyaC','machiyaD','machiyaA','machiyaB','machiyaC','machiyaA','machiyaD'],14,58,0,1.9)
L.row(['machiyaB','machiyaA','machiyaD','machiyaC','machiyaA','machiyaB','machiyaC'],-12,82,PI,1.9); L.row(['machiyaA','machiyaC','machiyaB','machiyaA','machiyaD','machiyaC','machiyaA'],120,82,PI,1.9)
L.row(['machiyaD','machiyaB','machiyaA'],-90,104,0,5); L.row(['machiyaC','machiyaB','machiyaD'],34,104,0,5)
L.put('station',0,-8,0,1.1,4.6) ; 
for i in range(-25,26): L.put('rail',i*10,-19.5,0,1.,5.5)
L.put('loco',-22,-19.5,0,1.15,5.6); [L.put('coach',-2+i*18.6,-19.5,0,1.15,5.6) for i in range(3)]
L.put('pagoda',0,-150,0,1.2,26) ; L.put('torii',0,-126,0,1.3); 
for i in range(9): a=L.PH['shrine'][min(len(L.PH['shrine'])-1,8+i*3)]; b=L.PH['shrine'][min(len(L.PH['shrine'])-1,9+i*3)]; L.put('torii',a[0],a[1],math.atan2(b[0]-a[0],b[1]-a[1]),.82)
for x,z in((-12,-128),(12,-128),(-16,-140),(16,-140),(-20,-154),(20,-154),(-6,100),(6,100),(-6,124),(6,124),(-6,148),(6,148)): L.put('stonelamp',x,z)
L.put('foxstatue',-5.4,-121,0,1.2); L.put('foxstatue',5.4,-121,0,1.2)
for x in(-96,-72,-48,-24,24,48,72,96): L.put('lampline',x,70,PI/2 if 0 else 0,1.) if 0 else L.put('lampline',x,70,PI/2,1.)
for x,z,k,y in((-20,66,'stallA',0),(20,74.4,'stallB',PI),(-66,74.4,'stallA',PI),(70,66,'stallB',0),(-40,65.6,'bench',0),(40,74.6,'bench',PI)): L.put(k,x,z,y)
L.put('tent',206,70,1.); L.put('camp',196,72); L.put('signpost',8,64); L.put('signpost',-112,76); L.put('signpost',26,-14) if 0 else L.put('signpost',38,-34); L.put('portal',2 if 0 else -28,-14.0+0.0,0,1.) if 0 else None
L.disc(196,-150,8,16,14); L.path('tun',[(166,-90),(184,-120),(194,-142)]); L.put('portal',196,-150,0); L.put('machiyaB',-204,50,PI/2); L.put('machiyaD',212,46,-PI/2)
L.find('ticket','Vintage Train Ticket',[-190,30] if 0 else [-190,34],{'type':'lead','who':'Haru the station boy','model':'j2','at':[-4,14],'ask':'Welcome! Three passengers left their bags along the street. Help me collect them and I will take you to the old signal house. There is a ticket there nobody has ever used.','kind':'fetch','thing':'crate','label':'bags','spots':[[-52,72],[44,68],[0,96]],'done':'The station master would be proud. This way please!'},0,text='The date on it is tomorrow.')
L.find('lantern','Spirit Lantern',[-160,-116],{'type':'riddle','who':'Hana the lantern maker','model':'j1','at':[-12,67],'ask':'My finest lantern hangs high in the western woods. It shows what hides. A riddle first: the more of them you take, the more you leave behind. What are they?','opts':['Footsteps','Coins','Photos'],'ans':0,'done':'Footsteps! Follow yours past the pagoda, then west along the ridge.'},1,text='Hold it up, and shadows look away.')
L.find('bell','Sacred Bell',[170,-96],{'type':'stone','at':[44,-62],'text':'"One bell for the living, one bell for the lost. The second hangs where the eastern trail forgets to climb."'},2,text='You feel it more than you hear it.')
L.find('katana','Moonlit Katana',[0,240],{'type':'talk','who':'Master Kenji','model':'j3','at':[24,73],'text':'A sword should not hang on a wall. Mine rests by the sea, beyond the garden and the red bridge. Bow before you open the chest.'},3,text='So sharp it cuts the quiet.')
L.find('treasure','The Station Master\'s Safe',[202,56],{'type':'stone','at':[118,66],'text':'"Fares collected on a line that no map shows. East, where the last lamp stands."'},4,text='All in very old coins.')
L.trial('order','The Four Bells',[0,40],(2,['mob']),text='Four bells ring in the fog. Step on them in the order they ring.'); L.trial('fires','The Lantern Path',[0,120],(3,['fly','mob']),spots=[[-10,100],[10,112],[-10,130],[10,146]],text='The dead follow the light. Light the four garden lanterns to lead them home.'); L.trial('seal','The Ridge Seal',[-160,-92] if 0 else [-60,-124],(3,['mob','fast']))
P2=['mob','fast','fly']
for n_,ts in(('shrine',(.4,.8)),('west',(.6,)),('east',(.6,)),('mt',(.4,.8)),('mw',(.6,)),('beach',(.5,)),('nw',(.3,.7)),('tun',(.6,))): L.along(n_,ts,2,P2)
for x in(-90,-40,40,90): L.pack(x,70,2,6,['mob','fly'])
L.keep+=[(0,-150,34)]
tw=lambda x,z:(-122<x<132 and 46<z<116) or(-254<x<254 and -36<z<16)
L.scatter('sakura',620,lambda x,z,h,s:h>2.4 and s<.8 and h<40 and not tw(x,z),6.5,(.8,1.35)); L.scatter('pine',520,lambda x,z,h,s:h>12 and s<1. and not tw(x,z),5.5,(.8,1.4)); L.scatter('bush',420,lambda x,z,h,s:h>2 and s<.8 and not tw(x,z),4,(.6,1.1),r=.4); L.scatter('flower',420,lambda x,z,h,s:h>2 and s<.7 and h<30 and not tw(x,z),4,(.6,1.),r=.4); L.scatter('rock0',160,lambda x,z,h,s:h>0 and not tw(x,z),7); L.scatter('rock1',100,lambda x,z,h,s:h>6 and s>.4,9); L.scatter('rock2',60,lambda x,z,h,s:-2.6<h<1.,7)
L.plant('sakura',[(-9,20),(9,20),(-9,36) if 0 else (-12,48),(12,48),(-9,54),(-28,8),(28,8),(-10,90),(10,90),(-14,108),(14,120),(-12,138),(-48,14),(50,14),(-70,10),(74,8)],1.); 
L.folkto([('j1',-30,68,['Paper from the river reeds, light from a candle.']),('j2',10,14,['The midnight train is not on the timetable.']),('j3',60,72,['Tea first. Then everything else.']),('yuki',-60,68,['The petals are falling. Make a wish!']),('j1',84,72,['Rice cakes, three for a coin!']),('j2',-16,0 if 0 else 14,['Please stand behind the yellow line. Always.']),('mum',6,68,['Look up! It is raining pink.']),('dad',8,69,['A real steam engine! Quick, a photo!']),('j3',150,-80,['Up the trail, past the bell, there is an arch where a train goes in and never comes out.']),('finn',-6,132,['The fish in the pond know my name.'])])
L.town=[[round(float(L.R.uniform(-108,116)),1),round(float(L.R.uniform(66.5,73.5)),1)] for _ in range(18)]
L.gems=[[-196,46],[0,188],[0,-172] if 0 else [-20,-128],[178,-84],[-166,-104],[194,66],[12,230],[0,150],[190,-134],[-110,-112]]
L.money(extra=[(0,70,10,4),(0,120,8,4),(0,-130,8,3)])
L.save(name='JAPAN',sub='The Midnight Train',start=[0,56],yaw=PI,bed=[-24.7 if 0 else -22,76.4,'the Moon Inn'],arena=[0,-150,24] if 0 else [40,-150+30,0] if 0 else [-190,40,23],boss='conductor',secret=dict(enter=[196,-148],exit=[-14,-6 if 0 else 6],room='room_train',item='moonnaginata',name='Moon Glaive',hint='an arch at the end of the eastern trail, where a train goes in',title='THE GHOST CARRIAGE'),guests=['j1','j2','j3','yuki','finn','j1','j2'],ground=['mud','grass','rock','cobble'],tint=['e8d4b8','dff0c4','d0d4d8','e8e2d6'],night='indigo',weather='petals',mapcols=['7fb8c8','2f6f8f','dcc9a0','9fc97a','a8a6a4','d9bc94','c8c2b6'],water=['5fb0a8','2a7f90','164a66'],grassf=lambda x,z,h:np.clip((h-1.2)/.9,0,1)*(1-((z<-13)&(z>-27)))*(1-sm(228,246,z)))
