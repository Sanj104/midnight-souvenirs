"""Packs the small graphics programs of the game, so the page can prepare them while the game is still downloading.
   Without this the first visit to every place waits about ten seconds for the graphics card.
   How the raw list is made: build the page, open it as http://localhost:8123/#collect, wait for "TOUR done", then send
   [...PROGRAMS.values()] as JSON to a file. Do it again whenever a shader or the engine version changes; an old list does no harm.
   usage: python tools/v2/programs.py raw.json tools/programs.json"""
import json,sys,gzip
raw=json.load(open(sys.argv[1],encoding='utf8')); lines={}; out=[]
def pack(t):
    r=[]
    for x in t.split('\n'):
        i=lines.setdefault(x,len(lines))
        if r and r[-2]+r[-1]==i: r[-1]+=1
        else: r+=[i,1]
    return r
for e in raw:
    # the engine makes each program once, so what the best picture already made is missing from the lists of the others
    q,t=e['q'],e['t']; assert len(q)==3
    if '0' in t and '#define LIGHT_USE_PSSM2\n' not in q[1]: t['1']=1
    out.append([sum(1<<int(k) for k in t if k in '0123'),pack(q[0]),pack(q[1]),q[2]])
s=json.dumps({'l':list(lines),'p':out},separators=(',',':')); open(sys.argv[2],'w',encoding='utf8',newline='\n').write(s)
print(len(out),'programs,',{k:sum(1 for o in out if o[0]>>k&1) for k in range(4)},'by quality;',len(lines),'lines;',len(s)//1000,'kB, zipped',len(gzip.compress(s.encode()))//1000,'kB')
