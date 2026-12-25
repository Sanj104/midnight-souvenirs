src=open('tex2.py').read(); exec(src[:src.index("# snow and ice")])
# rose window, sun calendar (invented), nightmare moon window, headcloth, starry train window, moon station sign, rug seat
def disc(n,cols,k,sz=512):
    a=np.zeros((sz,sz,3),np.float32); c=sz/2; a[:]=C(cols[0]); cv2.circle(a,(int(c),int(c)),int(c*.98),tuple(map(float,C(cols[1]))),-1,cv2.LINE_AA)
    for r,m,q in ((.86,k*2,cols[2]),(.60,k,cols[3]),(.34,k,cols[4 if len(cols)>4 else 2])):
        for i in range(m): t=i/m*6.283; poly(a,curve([(c+np.cos(t)*c*r*.62,c+np.sin(t)*c*r*.62),(c+np.cos(t+2.2/m)*c*r*.84,c+np.sin(t+2.2/m)*c*r*.84),(c+np.cos(t)*c*r,c+np.sin(t)*c*r),(c+np.cos(t-2.2/m)*c*r*.84,c+np.sin(t-2.2/m)*c*r*.84)],5),C(q)*R.uniform(.85,1.12))
    cv2.circle(a,(int(c),int(c)),int(c*.16),tuple(map(float,C(cols[-1]))),-1,cv2.LINE_AA); cv2.circle(a,(int(c),int(c)),int(c*.96),tuple(map(float,C(cols[0]))),9,cv2.LINE_AA); return a
sv('rosewin',disc('r',['3a2a2a','4a6fae','c9405a','f2b84a','4fae9a','ffe08a'],12)); sv('calendar',disc('c',['4a4a3a','a8a284','6f8f6a','3fae8a','d9b45a','ffd25a'],10)*(.8+.4*nz(12,4,5)[:512,:512,None]))
a=np.ones((512,512,3),np.float32)*C('1f2a5e'); cv2.circle(a,(256,220),120,tuple(map(float,C('f2f4ff'))),-1,cv2.LINE_AA)
for i in range(60): cv2.circle(a,(int(R.integers(512)),int(R.integers(512))),int(R.integers(1,4)),(1,1,.9),-1,cv2.LINE_AA)
b=a.copy(); 
for q in(0,170,341,511): cv2.line(a,(q,0),(q,511),tuple(map(float,C('3a2a24'))),12); cv2.line(a,(0,q),(511,q),tuple(map(float,C('3a2a24'))),12)
sv('moonwin',a); poly(b,[(0,430),(120,380),(260,440),(400,370),(511,420),(511,511),(0,511)],C('38488e')); sv('nightsky',b)
a=np.zeros((256,256,3),np.float32); 
for i in range(8): a[i*32:(i+1)*32]=C('e8c15a' if i%2 else '2f6fae')
sv('headcloth',a)
a=np.ones((170,900,3),np.float32)*C('2f3f6a'); cv2.rectangle(a,(9,9),(890,160),tuple(map(float,C('f2dca0'))),5); m=np.zeros((170,900),np.uint8); cv2.putText(m,'MOON STATION',(150,112),cv2.FONT_HERSHEY_DUPLEX,2.5,255,5,cv2.LINE_AA); a=a*(1-m[...,None]/255.)+C('f2dca0')*(m[...,None]/255.); sv('sign_moon',a)
a=np.ones((S,S,3),np.float32)*C('b8433f')*(.9+.2*nz(30,3,6)[...,None])
for x in range(0,S,128): a[:,x:x+6]*=.7
sv('redseat',a)
im=cv2.imread(O+'shoji.jpg'); cv2.imwrite(O+'shoji_lit.jpg',im)
a=np.zeros((256,256,3),np.float32); m=np.zeros((256,256),np.float32)
for i in range(40):
    x=R.uniform(50,206); q=[(x-3,254),(x+3,254),(x+(x-128)*.35+R.normal(0,6),R.uniform(6,90))]; q=np.clip(q,2,254); poly(a,q,C(['8fa85a','a8b86a','7a9448'][i%3])*R.uniform(.85,1.15)); poly(m,q,(1,)) if 0 else cv2.fillPoly(m,[np.round(np.array(q)*16).astype(np.int32)],1.,cv2.LINE_AA,4)
sv('reed',np.where(m[...,None]>.5,a,C('8fa85a')),m); print('tex3')
