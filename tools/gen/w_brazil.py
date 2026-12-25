from world import *
f=lambda b,o,s,g=.5:fbm(N,N,b,o,g,s)-.5
H=5+f(5,5,31)*22+f(18,4,32)*4; H=np.maximum(H,2.2); edge=sm(330,440,np.maximum(np.abs(X),np.abs(Z))); H+=edge*30*(1+f(8,4,33))
L=Land('brazil',33,H)
# high plateau in the north with the great falls, a river to the south, a side arm to the west
pl_=sm(-206,-226,Z+f(6,4,35)*24)*1.; L.H=L.H*(1-pl_)+(27+f(9,4,36)*8)*pl_
L.carve([(20,-206),(10,-150),(40,-90),(20,-20),(-20,50),(10,130),(60,210),(40,320),(60,450)],17,-3.4,12); r1=L.river.copy(); L.carve([(20,-20),(-60,-10),(-140,20),(-230,0),(-330,30),(-450,20)],10,-2.6,10); r2=np.minimum(r1,L.river)
L.disc(20,-196,30,-3.4,10); L.flat(66,150,60,140,4.2,22); L.disc(-150,-120,30,7,20); L.disc(200,-90,24,9,18); L.disc(-190,130,22,6,18); L.disc(-60,250,34,6,20)
L.path('village',[(66,100),(108,100),(150,98)]); L.path('north',[(108,64),(100,10),(84,-50),(74,-110),(64,-160),(62,-184)]); L.path('east',[(100,10),(150,-20),(186,-60),(200,-88)]); L.path('climb',[(200,-90),(214,-130),(196,-170),(160,-196),(130,-226),(100,-252)]); L.path('bridgeA',[(66,100),(44,104),(24,106)]); L.path('west',[(-22,106),(-60,104),(-110,116),(-160,126),(-190,130)]); L.path('hollow',[(-60,104),(-84,60),(-90,30)]); L.path('hollow2',[(-92,-28),(-110,-70),(-140,-108),(-150,-120)]); L.path('south',[(-60,104),(-70,160),(-60,210),(-60,240)]); L.path('southeast',[(130,138),(150,190),(140,240),(176,290)])
def way(x0,z0,x1,z1,arch):
    a,b=L.hs(x0,z0)+.05,L.hs(x1,z1)+.05; LL=math.hypot(x1-x0,z1-z0); n=max(1,round(LL/10)); yaw=-math.atan2(z1-z0,x1-x0)
    for i in range(n): t=(i+.5)/n; L.pl.append(['bridge',round(x0+(x1-x0)*t,2),round(a+(b-a)*t+arch*math.sin(PI*t),2),round(z0+(z1-z0)*t,2),round(yaw,3),1.,round(LL/n/10,3),round(math.atan2((b-a)/LL+arch*PI/LL*math.cos(PI*t),1),3)])
    L.decks.append([x0,z0,x1,z1,a,b,arch,1.6])
way(26,106,-24,106,-1.2); way(-90,32,-92,-30,-1.2)
L.pavebox(0,0,0,0) if 0 else None
L.row(['stiltA','stiltB','stiltC'],78,82,0,4.5); L.row(['stiltD','stiltA'],122,82,0,4.5) if 0 else L.put('stiltD',136,80,0); L.row(['stiltC','stiltD','stiltB'],140,120,PI,4.5); L.put('stiltA',62,124,PI/2); L.put('stiltB',160,112,-PI/2)
L.put('gianttree',108,54,.4,1.1) ; L.put('hollowtree',-150,-122,.0+PI,1.35); 
for x,z,s in((-30,-120,1.),(140,30,.9),(-120,190,1.1),(-250,-80,1.),(230,60,1.),(-20,180,.9),(90,200,1.),(260,-180,.9),(-60,-200,1.1),(-230,220,1.)): L.disc(x,z,5) if 0 else None; L.put('gianttree',x,z,x,s)
L.put('falls',16,-218,0,1.35,-1.5); L.put('portal',62,-190,.4); L.put('lookout',200,-100,0); L.put('lookout',-196,122,1.)
for x,z,y in((40,60,1.),(-8,132,.6),(44,150,2.),(-150,14,.2)): L.put('canoe',x,z,y,1.2,0)
for x,z in((96,102),(120,94),(84,108),(140,104)): L.put('helico',x,z,x)
L.put('camp',108,98.4); L.put('tent',-120,108,2.); L.put('tent',-126,122,1.2); L.put('camp',-116,121); L.put('crate',-130,116,.3); L.put('barrel',-128.6,115); L.put('stallA',92,94,0); L.put('stallB',122,106.5,PI); L.put('signpost',62,98); L.put('signpost',-58,108); L.put('signpost',98,14)
for i in range(46): 
    for _ in range(30):
        x,z=L.R.uniform(-300,300,2)
        if L.hs(x,z)>3 and L.clear(x,z,2) and L.pathm[int((z+HALF)/S),int((x+HALF)/S)]<.02 and not(56<x<166 and 66<z<136): L.put('shroom',x,z,x,L.R.uniform(.8,1.6)); break
for x,z in((-142,-108),(-160,-108),(-134,-124),(-128,-100),(-90,44),(-86,60),(-94,-40),(-112,-74),(-104,-60)): L.put('shroom',x,z,x,1.3)
L.find('jar','Firefly Jar',[200,-84],{'type':'lead','who':'Tiago','model':'b1','at':[104,94.5],'ask':'You want fireflies? My three little parrot chicks jumped out of the nest again. Find them around the village and I will show you the tower where the light lives.','kind':'fetch','thing':'nest','label':'chicks','spots':[[74,96],[148,108],[108,118]],'done':'Home again, you feathered rascals! Come, the tower is this way.'},0,text='A hundred tiny lights, all friends.')
L.find('vine','Living Vine Rope',[100,-252],{'type':'stone','at':[70,-150],'text':'Carved in the root: "Above the falling river grows a vine that ties and unties itself. The path climbs from the eastern tower."'},1,text='It listens. It ties whatever you point at.')
L.find('whistle','Bird Whistle',[-190,134],{'type':'riddle','who':'Professor Clara','model':'b2','at':[-122,112],'ask':'Explorers must be sharp! I fly without wings and cry without eyes. Wherever I go, darkness follows. What am I?','opts':['A bat','A cloud','A drum'],'ans':1,'done':'A cloud, exactly! The whistle hangs at the western lookout. The birds will know you by it.'},2,text='One call and the whole sky answers.')
L.find('machete','Explorer\'s Machete',[176,292],{'type':'talk','who':'Seu Antonio','model':'b3','at':[134,98.6],'text':'My old machete is in a chest far south-east. I put it down for lunch in 1987 and walked home without it.'},3,text='Cuts through thorns like butter.')
L.find('treasure','The Explorers\' Lost Chest',[-60,254],{'type':'stone','at':[-64,170],'text':'Scratched on the bark: "We hid what we could carry no further. South of the camp, where four paths of roots cross."'},4,text='Coins, gems and one very old sandwich.')
L.trial('collect','The Torn Diary',[-116,116],(2,['mob']),spots=[[-76,150],[-90,50],[-172,130]],text='The explorers\' diary was ripped into three. Find the pages.'); L.trial('fires','The Firefly Trail',[-88,36],(2,['fly']),spots=[[-86,56],[-90,20],[-104,-60],[-126,-92]],text='Wake the four great mushrooms and the trail will shine.'); L.trial('seal','The Root Seal',[200,-66],(3,['mob','fast']))
P2=['mob','fast','fly']
for n_,ts in(('north',(.3,.6,.9)),('east',(.5,)),('climb',(.3,.7)),('west',(.4,.8)),('hollow',(.5,)),('hollow2',(.4,.7)),('south',(.4,.8)),('southeast',(.4,.8))): L.along(n_,ts,2,P2)
L.pack(108,100,3,12,['mob'])
L.keep+=[(-150,-120,32),(108,98,6)]
FJ=fbm(N,N,8,4,.55,34); jj=lambda x,z:FJ[int((z+HALF)/S),int((x+HALF)/S)]; vil=lambda x,z:54<x<168 and 62<z<140
L.scatter('tree',1250,lambda x,z,h,s:h>1.6 and s<.9 and not vil(x,z) and jj(x,z)>.40,5.2,(.9,1.9)); L.scatter('palm',300,lambda x,z,h,s:1.2<h<12 and s<.7 and not vil(x,z),6); L.scatter('bush',1500,lambda x,z,h,s:h>1.2 and s<.9 and not vil(x,z) and jj(x,z)>.36,2.6,(.8,1.6),r=.4); L.scatter('helico',520,lambda x,z,h,s:h>1.3 and s<.7 and not vil(x,z),4,r=.4); L.scatter('rock1',90,lambda x,z,h,s:-1<h and s>.4,8); L.scatter('rock2',110,lambda x,z,h,s:-2.6<h<1.4,7); L.scatter('rock0',200,lambda x,z,h,s:h>-.5,5)
L.plant('palm',[(70,92),(150,92),(70,112),(152,106),(116,112)],.9)
for m,x,z,say in(('b1',88,98,['Careful on the bridge. It likes to swing.']),('b2',118,98,['Did you know? One tree here can hold a thousand kinds of beetle.']),('b3',98,106,['The trees move at night. No, I have not been drinking.']),('mateo',128,102,['I climbed the big tree twice today!']),('amara',80,104,['The toucan stole my breakfast. Beautiful thief.']),('mum',112,94,['Mosquito spray, darling!']),('dad',114,94,['Look, a rainbow over the falls!']),('b1',-56,100,['The explorers went west. Only their tents are left.']),('b2',60,-176,['There is a cave behind the falling water. I heard singing in it.']),('b3',196,-76,['From up here the forest looks like a green sea.'])): L.person(m,x,z,L.R.uniform(0,6),say)
L.town=[[round(float(L.R.uniform(72,148)),1),round(float(L.R.uniform(94,106)),1)] for _ in range(16)]
L.gems=[[108,62],[-196,118],[0,104],[196,-108],[90,-244],[-60,230],[182,284],[-120,186],[-140,-90],[140,38]]
L.money(extra=[(108,98,10,5),(0,106,6,1),(-91,0,6,1)])
L.save(name='BRAZIL',sub='The Living Rainforest',start=[108,104],yaw=PI,bed=[91,88.8,'the riverside guest house'],arena=[-60,250,28] if 0 else [-150,-92,24],boss='root',secret=dict(enter=[62,-190],exit=[-118,-72],room='room_root',item='thornspear',name='Heartwood Spear',hint='a cave behind the great waterfall',title='THE ROOT CHAMBER'),guests=['b1','b2','b3','mateo','amara','b1','b2'],ground=['mud','jungle','rock','mud'],tint=['d9b48a','ffffff','b8c4a4','e6c8a0'],night='jungle',mapcols=['5fb8a0','2b7f7a','c9a67a','5f9a4a','8f9080','d9b07a','d9b07a'],water=['6fae8a','2f8a7a','1a4f52'],grassf=lambda x,z,h:np.clip((h-.7)/.8,0,1))
