from world import *
f=lambda b,o,s,g=.5:fbm(N,N,b,o,g,s)-.5
du=np.abs(np.sin((X*.8+Z*.45)/38+f(4,4,41)*9)); H=6+du**1.6*7*sm(-60,-140,X-Z*.1)*1.+f(5,5,42)*9+f(24,4,43)*1.2; H=np.maximum(H,2.6); H+=sm(340,440,np.maximum(np.abs(X),np.abs(Z)))*26*(1+f(7,4,44))*(X<150)
L=Land('egypt',44,H); L.carve([(150,-450),(170,-250),(140,-80),(170,60),(150,220),(180,450)],36,-4.5,20)
L.flat(10,108,20,96,4.4,18); L.flat(-260,-110,-170,-20,9,40); L.flat(-24,24,-150,-60,6,18); L.disc(-180,150,30,8,22); L.disc(60,-200,18,7,16); L.disc(240,-40,24,4.6,18); L.disc(250,110,18,5,14); L.disc(-60,260,16,9,14)
L.path('town',[(8,58),(56,58),(112,58)]); L.path('temple',[(56,24),(40,-10),(14,-36),(0,-56)]); L.path('giza',[(8,58),(-50,30),(-90,-10),(-128,-44)]); L.path('pyr',[(-128,-44),(-140,-52)]) if 0 else None; L.path('desert',[(-50,30),(-100,80),(-146,124),(-180,146)]); L.path('south',[(56,94),(40,150),(-10,200),(-60,256)]); L.path('north',[(18,-96),(40,-140),(56,-180),(60,-200)]); L.path('bank',[(100,58),(108,10),(98,-50),(88,-100),(74,-150),(60,-190)]); L.path('eastb',[(214,60),(236,20),(240,-34)]); L.path('eastc',[(214,60),(240,90),(250,108)])
def way(x0,z0,x1,z1,arch):
    a,b=L.hs(x0,z0)+.05,L.hs(x1,z1)+.05; LL=math.hypot(x1-x0,z1-z0); n=max(1,round(LL/10)); yaw=-math.atan2(z1-z0,x1-x0)
    for i in range(n): t=(i+.5)/n; L.pl.append(['bridge',round(x0+(x1-x0)*t,2),round(a+(b-a)*t+arch*math.sin(PI*t),2),round(z0+(z1-z0)*t,2),round(yaw,3),1.,round(LL/n/10,3),round(math.atan2((b-a)/LL+arch*PI/LL*math.cos(PI*t),1),3)])
    L.decks.append([x0,z0,x1,z1,a,b,arch,1.6])
way(110,58,216,60,2.6)
L.pavebox(12,106,52,64); L.pavebox(-14,14,-150,-58)
L.row(['mudB','mudA','mudD'],14,46,0,2.2); L.row(['mudC','mudB','mudA'],64,46,0,2.2); L.row(['mudA','mudD','mudC'],48,70,PI,2.2); L.row(['mudB','mudC','mudD'],102,70,PI,2.2); L.row(['mudC','mudA','mudB'],18,28,0,3); L.row(['mudD','mudC'],100,88,PI,3); L.row(['mudA','mudB'],44,88,PI,3)
for x,z,k,y in((28,53.6,'stallA',0),(44,62.6,'stallB',PI),(72,53.6,'stallB',0),(90,62.6,'stallA',PI),(56,53,'rugstall' if 0 else 'stallA',0)): L.put(k,x,z,y)
for x in range(18,104,16): L.put('lamppost',x,52.6); L.put('lamppost',x+8,63.6)
L.put('camel',36,61,.4); L.put('camel',82,55,2.8); L.put('camel',-46,36,1.); L.put('camel',-104,84,2.)
L.put('nile_temple',0,-100,0,1.) ; L.put('obelisk',-11,-80,0); L.put('obelisk',11,-80,0)
for i in range(5): L.put('sphinx',-7.5,-62-i*4.2+0*i,PI/2) if i<3 else None; L.put('sphinx',7.5,-62-i*4.2,-PI/2) if i<3 else None
L.put('pyramidA',-160,-110,0,1.,8.6); L.put('pyramidB',-232,-60,0,1.,8.6); L.put('pyramidB',-226,-150,0,.8,8.6); L.put('sphinx',-112,-52,.9,3.4); L.put('pharaoh_s',-142,-66,.4,1.4); L.put('pharaoh_s',-178,-66,-.0,1.4)
L.put('tombdoor',-160,-70,0,1.,9) if 0 else None
L.disc(-160,-60,9,9); L.put('tombdoor',-160,-72.0,0,1.1,9); L.put('portal',250,116,PI)
for x,z,y in((150,20,.4),(170,-60,1.2),(140,110,2.),(164,150,.2),(150,-130,1.)): L.put('felucca',x,z,y,1.3,0)
for x,z in((-20,-40),(28,-44),(-30,-120),(30,-116),(66,-196),(52,-208),(-190,140),(-168,158),(-186,162),(236,-50),(250,-32)): L.put('pcolumn',x,z,0,L.R.uniform(.6,1.),None)
L.put('tent',-172,134,.5); L.put('camp',-166,140); L.put('crate',-176,132); L.put('tent',222,72,1.4); L.put('signpost',6,54); L.put('signpost',52,20); L.put('signpost',212,56)
L.find('torch','Eternal Torch',[60,-206],{'type':'lead','who':'Karim','model':'e3','at':[60,56.4],'ask':'Three water jars rolled off my camel! Bring them back and I will lead you to the shrine where the fire never sleeps.','kind':'fetch','thing':'barrel','label':'water jars','spots':[[20,58],[98,57],[60,82]],'done':'You saved my back. Follow me along the river!'},0,text='The desert wind has tried for ages. It still burns.')
L.find('scarab','Scarab Necklace',[0,-116],{'type':'riddle','who':'Dr. Salma','model':'e2','at':[4,-54],'ask':'The temple only welcomes thinkers. What walks on four legs in the morning, two at noon and three in the evening?','opts':['A camel','A person','A table'],'ans':1,'done':'A person: crawling, walking, then with a stick. The oldest riddle of them all! The necklace lies inside the painted hall.'},1,text='Its wings open when danger is near.')
L.find('scroll','Ancient Scroll',[-180,154],{'type':'stone','at':[-66,48],'text':'Painted on the slab: a tent, three broken columns and a rolled paper. An arrow points south-west, over the dunes.'},2,text='The words move when you look away.')
L.find('khopesh','Guard\'s Khopesh',[240,-36],{'type':'talk','who':'Old Hassan','model':'e1','at':[48,60.5],'text':'A curved blade? The river guards kept theirs across the Nile, by the fallen columns. Take the long bridge.'},3,text='Curved like the new moon.')
L.find('treasure','The Tax Collector\'s Chest',[-60,262],{'type':'stone','at':[36,140],'text':'"He counted every coin twice and still forgot where he buried them. Far south, at the end of the caravan road."'},4,text='He really should have made a map.')
L.trial('collect','The Broken Crown',[0,-70],(2,['mob']),spots=[[-110,-36],[60,-190],[-10,-142]],text='Three pieces of the royal crown lie in the sand. Bring back its shine.'); L.trial('order','The Four Signs',[-180,132],(3,['swarm','mob']),text='The scroll shows an order. Watch the stones glow, then follow it.'); L.trial('seal','The River Seal',[240,-16],(3,['fast','mob']))
P2=['mob','fast','swarm']
for n_,ts in(('temple',(.5,)),('giza',(.4,.75)),('desert',(.4,.7)),('south',(.3,.6,.9)),('north',(.5,)),('bank',(.3,.6)),('eastb',(.5,)),('eastc',(.5,))): L.along(n_,ts,2,P2)
for x,z in((116,20),(112,-30),(104,-80),(120,90),(206,20),(208,100)): L.pack(x,z,2,6,['fast'])
L.pack(56,58,3,12,['mob']); L.pack(0,-108,2,5,['mob'])
L.keep+=[(-160,-60,10),(-128,-30,26)]
near=lambda x,z:L.river[int((z+HALF)/S),int((x+HALF)/S)]
L.river=np.full((N,N),1e9); q=curve(np.array([(150,-450),(170,-250),(140,-80),(170,60),(150,220),(180,450)],float),10,False)
for a in q[::3]: L.river=np.minimum(L.river,np.hypot(X-a[0],Z-a[1]))
tw=lambda x,z:8<x<112 and 18<z<100
L.scatter('palm',420,lambda x,z,h,s:h>1 and s<.6 and near(x,z)<78 and not tw(x,z),5); L.scatter('drybush',420,lambda x,z,h,s:h>1 and s<.7 and near(x,z)<120 and not tw(x,z),3,r=.4); L.scatter('reed',380,lambda x,z,h,s:-.3<h<2.6 and near(x,z)<62,2.5,r=.3); L.scatter('rock0',260,lambda x,z,h,s:h>1,6); L.scatter('rock1',110,lambda x,z,h,s:h>1,10)
L.plant('palm',[(16,66),(34,50.5),(66,66),(108,52),(108,66),(12,50),(-16,-52),(16,-52),(-18,-74),(18,-74)],1.)
for m,x,z,say in(('e1',30,56,['Figs, dates, honey! The best on the Nile!']),('e2',76,57,['My paint is made from crushed blue stone.']),('e3',94,59,['The camel is called Professor. He knows best.']),('e1',20,61,['Crocodiles sleep by day. By day.']),('noor',64,60,['I read that a door under the great pyramid opens to nobody.']),('e2',-10,-60,['Every column tells one story. That one is about onions.']),('mum',52,57,['Drink water!']),('dad',54,58,['I am fairly sure those are triangles.']),('e3',-124,-40,['The pyramid hums on moonlit nights. Listen at the golden door.']),('e1',220,64,['Few people cross the river after sunset.']),('leo',-100,70,['Sand. In. Everything.'])): L.person(m,x,z,L.R.uniform(0,6),say)
L.town=[[round(float(L.R.uniform(14,104)),1),round(float(L.R.uniform(54.5,61.5)),1)] for _ in range(18)]
L.gems=[[6,-120],[-228,-22],[162,59],[-172,160],[66,-212],[246,-46],[-56,250],[-140,-60],[104,-60],[258,104]]
L.money(extra=[(56,58,10,4),(0,-60,8,3),(162,59,6,1)])
L.save(name='EGYPT',sub='The Waking Pyramid',start=[56,60],yaw=PI,bed=[25,41.4 if 0 else 50.6,'the rooftop inn'],arena=[-128,-26,24] if 0 else [-60,-40,24],boss='pharaoh',secret=dict(enter=[-160,-67.5],exit=[250,111],room='room_tomb',item='sunstaff',name='Staff of the Noon Sun',hint='a golden winged door at the foot of the great pyramid',title='THE TOMB OF STARS'),guests=['e1','e2','e3','noor','e1','e2'],ground=['sand','jungle','rock','sandstone'],tint=['ffe9c4','ffffff','f0d2a0','ffffff'],night='desert',mapcols=['5fb8c8','2b7f9f','efd59a','8fae5a','d9b276','d9a860','e2b87a'],water=['5fae9a','2f8a94','17505f'],rockat=.95,grassf=lambda x,z,h:np.clip(1.5-cv2.resize(L.river.astype(np.float32),h.shape[::-1])/52,0,1)*(h>.2))
