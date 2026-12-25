src=open('/home/claude/w3d/land.py').read(); a=src.index("# ground colours"); exec(src[:a].replace("H.astype('<f4').tofile(W+'height.bin')","pass"))
b=src.index("# ---- placing things"); c=src.index("# --- quests, people"); hold=dict(H=H,pathm=pathm,PH0=PH,sl=sl)
body=src[b:c].replace("put('lighthouse',398,226,-PI/2)","put('lighthouse2',398,226,-PI/2)"); body=body[:body.index("clear=lambda x,z,rr=6")]
body=body.replace("put('bungalow',74+i*11,347.4,PI,1.,py-.3); put('bungalow',74+i*11,336.6,0,1.,py-.3); put('bungalow',46-i*11,321.4,PI,1.,py-.3); put('bungalow',46-i*11,310.6,0,1.,py-.3)","put('villa',76+i*13,349.2,PI,1.,py); put('villa',76+i*13,334.8,0,1.,py); put('villa',44-i*13,323.2,PI,1.,py); put('villa',44-i*13,308.8,0,1.,py)").replace("range(5): put('villa'","range(4): put('villa'").replace("seals=[[","seals_=[[").replace("for n,x,z in seals: put('seal',x,z)","")
exec(body); from world import *
L=Land('maldives',12,H); L.pathm=pathm; L.PH={}; 
for n_,p_ in P.items(): L.PH[n_]=PH[n_]
br=[p for p in pl if p[0]=='bridge']; L.pl=pl; L.decks=[d[:7] for d in decks]
for q in ((-34,156,140,160),(38,82,118,176),(52,68,170,214),(-6,6,100,142),(118,130,100,142),(100,112,158,194),(8,20,158,194)): L.pavebox(*q)
L.put('boatshed',34,238,PI,1.); L.put('beachhut',86,238,0); L.put('beachhut',-10,232,0); L.put('beachhut',134,232,0); L.put('dhoni',60-9,276,.3,1,0); L.put('dhoni',72,300,1.2,1,0); L.put('dhoni',300,250,2,1,0); L.put('dhoni',-250,150,.6,1,0); L.put('rowboat',26,246,.6); L.put('bottle',58,246,0.4,1.2)
for x,z in((-206,84),(-228,56),(-190,52),(-214,40),(90,276),(40,290),(110,300),(20,284),(-20,292),(130,280),(150,262),(-60,270)): L.put('reefA' if x%4 else 'reefB',x,z,x*.7,1.3,L.hs(x,z)); L.put('reefB',x+4,z+3,z*.7,1.,L.hs(x+4,z+3))
L.put('tent',-122,40,.8); L.put('camp',-118,45); L.put('signpost',-44,112); L.put('signpost',150,118); L.put('signpost',60,206); L.put('crate',38,232); L.put('barrel',36,230); L.put('crate',28,232,.5); L.put('nest',44,241)
L.disc(306,70,26,None,18) if 0 else None
L.path('wreckway',[(150,120),(210,110),(252,96)]); L.path('hut',[(-40,170),(-96,196),(-150,214),(-196,220)])
L.put('dhoni',262,88,.5,1.1,L.hs(262,88)); L.put('portal',255,97,-.9)
for x,z in((-196,220),(16,-96)): L.disc(x,z,6)
L.path('north2',[(10,-40),(14,-70),(16,-96)])
L.find('shell','Magical Seashell',[-196,220],{'type':'lead','who':'Rafi','model':'rafi','at':[36,226],'ask':'Hello, little traveller! The tide took three of my net floats. Bring them back and I will walk you to the finest shell on this island.','kind':'fetch','thing':'i_orb','label':'floats','spots':[[14,240],[72,244],[104,252]],'done':'My floats! Thank you. Come, follow old Rafi along the west beach.'},0,text='It hums with the voice of the sea.')
L.find('coral','Glowing Coral',[-90,-150],{'type':'stone','at':[-34,86],'text':'The carving shows a coral branch above the clouds: "Where the mountain ends and the wind begins, the reef still remembers."'},1,text='Coral on a mountain top, still glowing.')
L.find('net','Fishing Net of Stars',[-205,66],{'type':'riddle','who':'Mira the diver','model':'m1','at':[96,232],'ask':'I know where a silver net lies. First, a diver\'s question. What gets wetter the more it dries?','opts':['A towel','The sea','A fish'],'ans':0,'done':'Ha! A towel. The net is on the tiny islet in the western lagoon. Hop across the rocks.'},2,text='Woven from light. It never tears.')
L.find('oar','Island Oar',[16,-96],{'type':'talk','who':'Ibrahim','model':'m2','at':[4,130],'text':'A good strong oar? I left mine in the chest by the north track, behind the mountain. Take the path past the old camp.'},3,text='Simple, strong and quick to swing.')
L.find('cutlass','Captain\'s Cutlass',[210,-146],{'type':'stone','at':[176,64],'text':'Scratched into the stone: "The captain buried his blade where the cliffs look down on both seas. Follow the eastern track to its end."'},4,text='A pirate captain once swore by it.')
L.trial('seal','The Jungle Seal',[-130,-10],(3,['mob','fast'])); L.trial('fires','The Beacon Fires',[60,186],(4,['mob','fly']),spots=[[60,170],[30,152],[92,152],[60,224]],text='Four beacons keep the deep things away. Light them all.')
L.trial('collect','Three Map Fragments',[-60,200],(0,['mob']),spots=[[-150,196],[-90,112],[150,150]],text='The map to the wreck was torn in three. Gather the pieces.')
for n_,ts in(('jungle',(.35,.7)),('mount',(.2,.5,.8)),('cliff',(.3,.6)),('bridge',(.5,)),('north',(.2,.45,.7)),('west',(.5,)),('hut',(.6,))): L.along(n_,ts,2,['mob','fast','fly'])
for t in(.3,.55,.8): L.foes.append(['mob',round(254+120*t,1),round(204+22*t,1)])
L.pack(0,150,2,8,['mob']); L.pack(120,150,2,8,['mob']); L.pack(150,150,3,7,['mob','fast']); L.pack(-150,196,3,7,['fast','mob']); L.pack(-90,112,3,7,['mob','fly'])
L.keep+=[(-122,42,8),(60,113,6),(-130,-10,17)]
hop=[(-176,76),(-186,70),(-193,63),(-199,58),(-205,62)]
for i,(x,z) in enumerate(hop[:-1]): L.veg.setdefault('rock2',[]).append([x,-1.5,z,i,1.15])
FJ=fbm(N,N,8,4,.55,50); jd=lambda x,z:FJ[int((z+HALF)/S),int((x+HALF)/S)]+(.18 if x<-20 and z<100 else 0); town=lambda x,z:-44<x<164 and 92<z<214
L.scatter('palm',560,lambda x,z,h,s:1.3<h<9 and s<.5 and not town(x,z),5.5); L.scatter('tree',820,lambda x,z,h,s:4<h<62 and s<.75 and jd(x,z)>.52 and not town(x,z),5.); L.scatter('bush',1500,lambda x,z,h,s:2.8<h<70 and s<.85 and jd(x,z)>.42 and not town(x,z),2.6,r=.5); L.scatter('flower',420,lambda x,z,h,s:2.4<h<20 and s<.5 and not town(x,z),4,r=.5)
L.scatter('rock0',300,lambda x,z,h,s:-.6<h<90 and not town(x,z),4); L.scatter('rock1',120,lambda x,z,h,s:-1<h<90 and(s>.5 or h<1.5) and not town(x,z),7); L.scatter('rock2',90,lambda x,z,h,s:-1.5<h<90 and not town(x,z),8)
for x in range(-28,156,16):
    if not 40<x<80: L.plant('palm',[(x+2,154.6 if(x//16)%2 else 145.2)],.85)
for x,z in((49.5,129),(70.5,129),(49.5,165),(70.5,165),(41,143),(79,143),(41,158),(79,158)): L.plant('palm',[(x,z)],.95); L.plant('flower',[(x+.7,z+.4),(x-.8,z-.5)],.9)
for m,x,z,say in(('m1',30,146,['The grouper is fresh today!','Rafi knows every stone on this beach.']),('m3',82,146,['Try the mango. It fell from the tree by itself.']),('m2',104,140,['Sixty steps to the pier. I counted.']),('x3',118,146,['I lost my hat to a crab. We are not friends.']),('mum',56,132,['Be back for dinner, love. And stay near the paths!']),('dad',64,132,['Have you seen the lighthouse? Red and white, like a sweet.']),('leo',90,228,['Race you to the water!']),('zara',-6,224,['I am building a castle with nine towers.']),('m1',60,300,['The villas stand on the reef. Listen to the fish at night.']),('m2',84,342,['That sound at night? Probably waves. Probably.']),('b1',134,226,['Coconut water! Cold as the moon!']),('m3',20,320,['They say a pirate ship sleeps beneath the eastern cove.'])): L.person(m,x,z,L.R.uniform(0,6),say)
L.town=[[round(float(L.R.uniform(-28,150)),1),round(float(L.R.uniform(143,157)),1)] for _ in range(16)]+[[round(float(L.R.uniform(54,66)),1),round(float(L.R.uniform(174,210)),1)] for _ in range(6)]
L.gems=[[-124,46],[60,350],[-205,56],[-86,-146],[214,-150],[118,342],[2,316],[-190,224],[262,96],[176,-40]]
L.money(extra=[(60,148,10,5),(60,240,8,5),(86,250,8,4),(-10,244,8,4),(134,244,8,4),(60,320,6,1.5),(100,342,6,1.5)])
L.save(name='MALDIVES',sub='The Lost Kingdom',start=[60,120],yaw=0,bed=[60,113.6,'Hotel Tide'],arena=[374,226,30],boss='kraken',secret=dict(enter=[255,97],exit=[372,218],room='room_sea',item='trident',name="Sea King's Trident",hint='a glowing arch in the eastern cove',title='THE SUNKEN SHIP'),guests=['m1','m2','m3','x3','b1','leo','zara'],ground=['sand','grass','rock','pave'],night='lagoon')
import sys as _s
if len(_s.argv)>1:
    g,n,c=L.grid(); m=L.PH['mount']; print([(i,p,round(L.hs(*p),1)) for i,p in enumerate(m) if g[int((p[1]+HALF)/2),int((p[0]+HALF)/2)]==1][:20],len(m))
