from world import *
f=lambda b,o,s,g=.5:fbm(N,N,b,o,g,s)-.5
# a fjord runs down the middle; the village sits on the west shore, mountains all around
fx=60+40*np.sin(Z/120)+f(5,4,1)*40; d=np.abs(X-fx); H=np.where(d<62,-14+12*sm(38,62,d),2.4+sm(62,120,d)*5)
mt=sm(150,330,np.abs(X-fx))*(1-.55*np.exp(-((Z-30)/120)**2)*(X<0)); rid=1-np.abs(f(7,6,3,.56)*2)*1.7; H=H+mt*(78*rid+24)+f(20,4,4)*3*sm(66,110,d); H+=sm(330,430,-Z)*60*sm(60,110,d); H+=sm(330,430,Z)*50*sm(60,110,d)
L=Land('norway',21,H)
L.flat(-130,-6,-10,96,4.6,26); L.flat(-215,-165,-150,-92,24,22); L.disc(-190,-120,34,23.6,16); L.disc(186,-60,30,9,26); L.disc(190,120,20,16,20)
L.path('main',[(-128,42),(-90,42),(-40,42),(-8,42)]); L.path('shore',[(-20,42),(-18,0),(-20,-60),(-34,-120),(-44,-180),(-60,-230)]); L.path('lake',[(-100,0),(-124,-40),(-150,-74),(-172,-96)]); L.path('ridge',[(-190,-150),(-210,-190),(-236,-214),(-262,-190),(-270,-150)]); L.path('south',[(-60,90),(-56,140),(-60,200),(-90,250),(-130,270)]); L.path('west',[(-128,42),(-170,60),(-206,96),(-220,140)])
# bridge of planks over the fjord to the east side
br0=(2,20); br1=(118,20); y0=2.6
L.flat(-8,4,12,28,2.6,8); L.flat(116,132,10,30,2.6,10)
def way(x0,z0,x1,z1,ya,yb,arch=0):
    LL=math.hypot(x1-x0,z1-z0); n=max(1,round(LL/10)); yaw=-math.atan2(z1-z0,x1-x0)
    for i in range(n): t=(i+.5)/n; L.pl.append(['bridge',round(x0+(x1-x0)*t,2),round(ya+(yb-ya)*t+arch*math.sin(PI*t),2),round(z0+(z1-z0)*t,2),round(yaw,3),1.,round(LL/n/10,3),round(math.atan2((yb-ya)/LL+arch*PI/LL*math.cos(PI*t),1),3)])
    L.decks.append([x0,z0,x1,z1,ya,yb,arch,1.6])
way(0,20,120,20,2.65,2.65,3.2)
L.path('east',[(122,20),(150,0),(172,-30),(186,-60)]); L.path('eastsouth',[(150,0),(160,50),(176,90),(190,120)]); L.path('falls',[(186,-60),(196,-110),(214,-150),(222,-176)])
L.pavebox(-110,-22,36,48); L.pavebox(-72,-48,26,70)
A=['cabinA','cabinB','cabinC','cabinT','cabinD','cabinE']
L.row(['cabinB','cabinC','cabinA'],-112,30,0,2.4); L.row(['cabinD','cabinE'],-46,30,0,2.6) ; L.row(['cabinE','cabinB','cabinT'],-76,54,PI,2.4); L.row(['cabinA','cabinD'],-22,54,PI,2.4); L.row(['cabinC','cabinT','cabinA'],-112,12,0,3); L.row(['cabinA','cabinC','cabinE'],-70,78,PI,3)
L.put('stave',-60,10,0) ; L.put('cabinT',-140,-16,.5); L.put('cabinA',146,26,-1.2); L.put('cabinE',160,72,-1.4); L.put('cabinT',204,124,-PI/2)
for i,z in enumerate((-46,-30,62,78,94)): L.put('boathouse',-7,z,PI/2,1,1.7)
L.put('longship',22,-20,1.3,1,-.1); L.put('longship',34,70,1.9,1,-.1); L.put('rowboat',14,46,.5,1,0); L.put('boat',60,-120,.5,1.2,0); L.put('boat',52,150,2.4,1.2,0)
for x,z,y in((-60,42,0),): L.put('camp',x,z)
for x in range(-104,-24,14): L.put('lamppost',x,37.6); L.put('lamppost',x+7,46.8)
for x,z,y in((-84,34.5,0),(-36,49,PI),(-58,48,PI),(-62,36,0)): L.put('bench',x,z,y)
L.put('snowman',-74,46); L.put('snowman',-98,6); L.put('sled',-80,49,.5); L.put('sled',-150,-66,.8); L.put('fishrack',-20,66,PI/2); L.put('fishrack',-20,82,PI/2); L.put('fishrack',-22,-10,PI/2); L.put('barrel',-30,36); L.put('crate',-31.2,36.4,.4); L.put('stallA',-50,37,0); L.put('stallB',-68,47.5,PI)
for i in range(7): a=i*.9; L.put('iceA' if i%2 else 'iceB',-190+34*math.cos(a),-120+34*math.sin(a),a,1.3)
for x,z in((-196,-128),(-182,-112),(-204,-110),(-186,-134)): L.put('frozen',x,z,1.,1.)
L.put('icefall',226,-186,-.3,1.3,L.hs(222,-176)-1); L.put('portal',222,-178,-.3); L.put('icefall',-240,60,PI/2,1.4); L.put('signpost',-26,34); L.put('signpost',-120,36); L.put('signpost',128,24); L.put('tent',-126,262,.6); L.put('camp',-118,262)
L.find('choco','Magical Hot Chocolate',[190,120],{'type':'lead','who':'Ingrid','model':'n1','at':[-40,38.6],'ask':'Welcome to the cold! My cousin brews chocolate that never cools. Gather three bundles of firewood for the square and I will take you across the fjord to her.','kind':'fetch','thing':'barrel','label':'firewood','spots':[[-92,50],[-24,8],[-60,84]],'done':'Now the fire will last. Come along, mind the planks!'},0,text='Warm enough to melt a glacier.')
L.find('musicbox','Singing Music Box',[-220,140],{'type':'riddle','who':'Old Astrid','model':'n3','at':[-104,38.4],'ask':'My music box? I hid it from the frost. Tell me, dear: I have a neck and no head, two arms and no hands. What am I?','opts':['A river','A jumper','A snowman'],'ans':1,'done':'A jumper! Clever thing. The box is on the western hill, at the end of the forest path.'},1,text='One note, and even ice falls asleep.')
L.find('mirror','Crystal Mirror',[-190,-120],{'type':'stone','at':[-116,-30],'text':'Runes under the snow: "She looked into the frozen lake and the lake looked back. Her mirror stands where the ice is thickest."'},2,text='It throws back whatever is thrown at it.')
L.find('icepick','Climber\'s Ice Pick',[-130,272],{'type':'talk','who':'Bjorn','model':'n2','at':[-66,49],'text':'You want to climb? I left my pick at the old camp, south along the pine road. Take it, my knees are retired.'},3,text='Fast, sharp and trusty.')
L.find('treasure','The First King\'s Treasure',[-270,-150],{'type':'stone','at':[-186,-152],'text':'"Beyond the lake the ridge climbs like a sleeping whale. On its back the first king buried his gold."'},4,text='Coins and gems, frozen for a thousand years.')
L.trial('seal','The Frozen Lake Seal',[-206,-104],(3,['mob','fast'])); L.trial('order','The Singing Stones',[186,-60],(2,['mob']),text='Four stones hum a tune. Step on them in the order they sing.'); L.trial('fires','The Hearths of the Village',[-60,42],(3,['fly','mob']),spots=[[-96,42],[-24,24],[-60,68],[-126,20]],text='The villagers are frozen. Light the four hearths to thaw them.')
L.put('stave',-60,10,0) if 0 else None; L.disc(-60,-232,34,8,20); 
P2=['mob','fast','fly']
for n_,ts in(('shore',(.3,.55,.8)),('lake',(.5,)),('ridge',(.3,.7)),('south',(.3,.6,.9)),('west',(.6,)),('east',(.6,)),('eastsouth',(.5,)),('falls',(.5,))): L.along(n_,ts,2,P2)
L.pack(-90,42,3,9,['mob']); L.pack(-30,42,2,8,['mob','fast'])
L.keep+=[(-60,-232,36),(-60,42,8)]
pine=lambda x,z,h,s:h>3.2 and s<1.0 and h<70
L.scatter('pine',1100,lambda x,z,h,s:pine(x,z,h,s) and not(-134<x<0 and -14<z<100) and FJ[int((z+HALF)/S),int((x+HALF)/S)]>.46 if 1 else 0,5.4,(.7,1.5)) if 0 else None
FJ=fbm(N,N,7,4,.55,9); jj=lambda x,z:FJ[int((z+HALF)/S),int((x+HALF)/S)]
L.scatter('pine',1050,lambda x,z,h,s:pine(x,z,h,s) and not(-134<x<0 and -14<z<100) and jj(x,z)>.46,5.2,(.7,1.5)); L.plant('pine',[(-118,58),(-8,58),(-132,8),(-90,64),(-40,4),(-84,2),(-30,72)],.8)
L.scatter('snowbush',520,lambda x,z,h,s:h>3 and s<.9 and jj(x,z)>.4,3,r=.5); L.scatter('rock0',240,lambda x,z,h,s:h>1,5); L.scatter('rock1',150,lambda x,z,h,s:h>1 and s>.4,8); L.scatter('rock2',70,lambda x,z,h,s:-1<h<3,8)
for m,x,z,say in(('n1',-90,40,['The lights in the sky are dancing early this year.']),('n2',-52,36,['Forty winters here. Still cold.']),('n3',-70,41,['Soup is on. Always soup.']),('finn',-100,44,['I skated the whole lake in one breath!']),('n1',-14,-34,['The fish hang to dry till spring.']),('n2',-18,58,['That old longship still floats. Proud thing.']),('dad',-46,47,['I cannot feel my nose, but the view!']),('mum',-44,47,['Put your scarf on properly.']),('n3',150,32,['Behind the great frozen waterfall there is a door, my grandmother said.']),('yuki',-82,45,['Snowflakes: all different, all cold.']),('n1',-176,-90,['Something under the ice blinked at me.'])): L.person(m,x,z,L.R.uniform(0,6),say)
L.town=[[round(float(L.R.uniform(-108,-24)),1),round(float(L.R.uniform(38.5,46)),1)] for _ in range(18)]
L.gems=[[-262,-190],[-124,266],[60,20],[196,-110],[-212,100],[-60,-150],[178,90],[-186,-134],[-20,96],[154,4]]
L.money(extra=[(-60,42,10,5),(-190,-120,14,9),(60,20,6,1.2)])
L.save(name='NORWAY',sub='The Frozen Village',start=[-60,58],yaw=0,bed=[-60,17.4,'the old wooden church inn'],arena=[-60,-232,30],boss='giant',secret=dict(enter=[222,-176],exit=[-64,-196],room='room_ice',item='frostaxe' if 0 else 'frostaxe',name='Glacier Heart Axe',hint='a door behind the great frozen waterfall in the east',title='THE ICE PALACE'),guests=['n1','n2','n3','finn','yuki','n1','n2'],ground=['snow','snow','rock','cobble'],tint=['ffffff','eef4ff','c8d4e6','dfe6f0'],night='aurora',weather='snow',grassf=lambda x,z,h:np.clip((h-60)/1e3,0,1),mapcols=['8fc6e0','2b5f8a','f2f6fc','e2ebf6','a7b2c4','c9bda8','d8d2c8'],water=['2f8fa8','1f5f86','12324f'])
