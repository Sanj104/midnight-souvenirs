import re,sys
S='/home/claude/MidnightSouvenirs/scripts/lore.gd'; s=open(S).read()
for a in sys.argv[1:]:
    n,h,d=a.split(','); i=s.index('	"%s": {"name"'%n); j=s.index('"needs"',i); s=s[:i]+re.sub(r'"hp": [\d.]+, "dmg": [\d.]+','"hp": %.1f, "dmg": %.1f'%(float(h),float(d)),s[i:j])+s[j:]
open(S,'w').write(s)
