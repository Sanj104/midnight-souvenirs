# builds place.gd from the tested parts of open.gd plus the new shared rules
import re
s=open('/home/claude/old/scripts/open.gd').read()
parts=re.split(r'(?m)^(?=func )',s); head=parts[0]; F={}
for p in parts[1:]: F[re.match(r'func (\w+)',p).group(1)]=p
drop="_ready begin all_gifts aim_goal top place_kit grow grass_patch cast make_foe think blow day_logic stop_task chat win_gift fall_asleep night_logic last_step scenery markers draw_overlay cast_magic harm fall_down strike nearest noise make_terrain big_sea foot_sound swing_start _process".split()
for d in drop: F.pop(d)
keep=''.join(F.values())
keep=keep.replace("blocked(q):\n","blocked(q):\n")
new=open('/home/claude/gen/place_new.gd').read()
sc=s[s.index('sea.shader = shader("')+len('sea.shader = shader('):]; sc=sc[:sc.index('}")\n	sea.set_shader_parameter("bed"')+2]
sc=sc.replace('uniform vec3 orb','uniform vec3 w0:source_color; uniform vec3 w1:source_color; uniform vec3 w2:source_color; uniform vec3 orb').replace('mix(vec3(.10,.74,.72),vec3(.02,.44,.62),smoothstep(.6,4.5,d))','mix(w0,w1,smoothstep(.6,4.5,d))').replace('vec3(.01,.17,.38),smoothstep(4.,13.,d)','w2,smoothstep(4.,13.,d)').replace('vec3(.80,.86,.70)','mix(w0,vec3(.86,.88,.74),.6)').replace('vec3(.03,.17,.27)','w0*.18')
new=new.replace('"@SEA@"',sc)
# shared pieces that change a little
keep=keep.replace('''			hurt((-vel.y - 15) * 5, p, true)''','''			hurt((-vel.y - 15) * 5, p, true)''')
keep=keep.replace('var speed := SPRINT if sprint else HERO_SPEED','var speed := (SPRINT if sprint else HERO_SPEED) * perk("fast", 1.12)').replace('dt * (-13.0 if sprint','dt * (-13.0 * perk("breath", 0.6) if sprint')
keep=keep.replace('	var acc := 34.0','	want *= boost\n	var acc := 34.0').replace('vel.y = 7.4 if not swim else 4.6','vel.y = 7.4 * perk("jump", 1.14) if not swim else 4.6').replace('vel.y -= 17.5 * dt','vel.y -= (17.5 if room == "" or id != "maldives" else 7.0) * dt')
keep=keep.replace('var g := top(p)\n	for r in decks_round','var g := top(Vector3(p.x, pos.y, p.z))\n	for r in decks_round').replace('	p.x = clampf(p.x, -446, 446)\n	p.z = clampf(p.z, -446, 446)','	if room == "":\n		p.x = clampf(p.x, -446, 446)\n		p.z = clampf(p.z, -446, 446)\n		if boss_on:\n			p = keep_in(p)')
keep=keep.replace('if nr.y < 0.64 and not decked','if room == "" and nr.y < 0.64 and not decked').replace('	swim = g < float_y and pos.y < float_y + 0.35','	swim = room == "" and g < float_y and pos.y < float_y + 0.35')
keep=keep.replace('"a1": [0.11, 0.12, 0.2, 12.0], "a2": [0.12, 0.13, 0.22, 13.0], "a3": [0.19, 0.15, 0.38, 22.0]}[act]','"a1": [0.11, 0.12, 0.2, 12.0], "a2": [0.12, 0.13, 0.22, 13.0], "a3": [0.19, 0.15, 0.38, 22.0]}[act].duplicate()\n		for wi in 3:\n			w[wi] /= arm.speed\n		w[3] *= arm.power * perk("strong", 1.15) * (1.0 + 0.12 * Game.data.up.power)')
keep=keep.replace('bl.albedo_color.a = lerpf(bl.albedo_color.a, 0.95 if act in ["a1", "a2"] else (0.25 if is_night and danger > 0.2 else 0.0), 0.35)','bl.albedo_color.a = lerpf(bl.albedo_color.a, 0.0 if weapon != "" else (0.95 if act in ["a1", "a2"] else 0.0), 0.35)')
keep=keep.replace('want.y = maxf(want.y, maxf(hgt(want.x, want.z), 0.0) + 0.3)','if room == "":\n		want.y = maxf(want.y, maxf(hgt(want.x, want.z), 0.0) + 0.3)').replace('var dist := cam_dist + (1.2 if is_night else 0.0) * danger','var dist := cam_dist + (1.2 if is_night else 0.0) * danger + (3.4 if boss_on else 0.0)').replace('if q.y < hgt(q.x, q.z) + 0.3 or blocked(q)','if (room == "" and q.y < hgt(q.x, q.z) + 0.3) or blocked(q)')
keep=keep.replace('	hp -= d\n	safe = 0.75','	hp -= d * perk("tough", 0.85)\n	hits_taken += 1\n	safe = 0.75')
keep=keep.replace('env.fog_density = 0.0011 + 0.0011 * smoothstep(0.7, 1.0, tod)','env.fog_density = (0.0011 + 0.0011 * smoothstep(0.7, 1.0, tod)) * look.fog\n	night_tint()')
keep=keep.replace('i < best.size():','i < best.size():').replace('var f: float = smoothstep(l.on, l.on + 0.012, tod) * l.k','var f: float = (1.0 if l.on < 0 else smoothstep(l.on, l.on + 0.012, tod)) * l.k')
keep=keep.replace('for k in 5):','for k in 5):')
h2=head.replace('const NIGHT_LEN := 900.0\n','')
h2=h2[:h2.index('const TASKS')]+h2[h2.index('var W0'):]
h2=h2.replace('## The whole island as a free 3D world, about 900 metres across.\n## Day: explore and win three souvenirs. Night: fight through three guarded seals, then face the Kraken.','## Every holiday place runs on this script; what it contains comes from world/<place>/place.json.\n## Day: follow clues to souvenirs and weapons. Night: three trials. Then the boss.')
h2=re.sub(r'var (night_time|race_t|rings|ring_i|floats|chalice|task|beacon_on|seal_hold|rocks_seen|seals)\b.*\n','',h2)
keep=keep.replace('uniform float storm=0.;','uniform float storm=0.; uniform float aurora=0.;').replace('	COLOR=c;\n}")','	if(aurora>0. && d.y>.02){ vec2 u=d.xz/(d.y+.25); float a=0.; for(int i=0;i<3;i++){ float k=float(i); float x=n(vec2(u.x*1.1+k*3.1,TIME*.05+k))*2.4+n(vec2(u.x*3.+TIME*.12,k))*.5-1.2+k*.75; a+=exp(-abs(u.y-x)*5.)*(.55+.45*n(vec2(u.x*14.+TIME*.6,k*9.))); } c+=mix(vec3(.15,1.,.55),vec3(.55,.3,1.),smoothstep(.15,.75,d.y))*a*.55*aurora*night*smoothstep(.02,.2,d.y); }\n	COLOR=c;\n}")')
h2+='''var kit_mesh := {}
var leaf_mats := {}
var decks_round := []
var wave_t := 9.0
var shock_at := []
var war: AudioStreamPlayer

'''
# speed
# real
def rr(a,b):
    global keep
    assert a in keep,a[:60]; keep=keep.replace(a,b)
rr('sun.directional_shadow_max_distance = 85','sun.directional_shadow_max_distance = [62.0, 48.0, 34.0, 10.0][level]')
rr('for(int i=0;i<5;i++){ s+=a*n(p)','for(int i=0;i<4;i++){ s+=a*n(p)')
rr('float f=fbm(q*1.3+fbm(q*.8)*1.1);','float inn=fbm(q*.8)*1.1; float f=fbm(q*1.3+inn);')
rr('float sh=fbm(q*1.3+fbm(q*.8)*1.1+','float sh=fbm(q*1.3+inn+')
rr('	var speed := (SPRINT if sprint else HERO_SPEED) * perk("fast", 1.12)\n','	var speed := (SPRINT if sprint else HERO_SPEED) * perk("fast", 1.12)\n	if not riding.is_empty():\n		speed = riding.speed * perk("fast", 1.08)\n		sprint = false\n	if has_gift("swift"):\n		speed *= 1.55 if riding.is_empty() else 1.3\n')
rr('dt * (-13.0 *','dt * (-8.0 *')
rr('	var acc := 34.0 if on_ground else 12.0','	var acc := (34.0 if on_ground else 12.0) if riding.is_empty() else (20.0 if on_ground else 8.0)')
rr('	var float_y := -1.05','	if not riding.is_empty() and g < -0.95:\n		get_off()\n	var float_y := -1.05')
rr('		if swim:\n			hero.phase += dt * 5','		if not riding.is_empty():\n			ride_pose(dt, flat)\n		elif swim:\n			hero.phase += dt * 5')
rr('	hits_taken += 1\n','	hits_taken += 1\n	get_off()\n')
rr('+ (3.4 if boss_on else 0.0)','+ (3.4 if boss_on else 0.0) + (1.8 if not riding.is_empty() else 0.0)')
h2=h2.replace('const HERO_SPEED := 5.4','const HERO_SPEED := 6.4').replace('const SPRINT := 8.6','const SPRINT := 10.4')
rr('var eye := pos + Vector3(0, 1.52, 0) + right * 0.42','var eye := pos + Vector3(0, 1.22 if hero.human else 1.52, 0) + right * 0.34')
rr('var dist := cam_dist +','var dist := cam_dist * (0.62 if room == "house" else 1.0) +')
rr('	cam_at = want if snap','	if room == "house":\n		want.y = minf(want.y, home_at.y + 2.75)\n	cam_at = want if snap')
sc2=0
a=keep.index('func feed_lamps()'); b=keep.index('\n# ---',a) if '\n# ---' in keep[a:a+2500] else keep.index('func ',a+10)
keep=keep[:a]+'''func feed_lamps() -> void:
	var best := []
	for l in lamps:
		if l.on >= 0 and tod <= l.on:
			continue
		var dd: float = l.p.distance_squared_to(pos)
		if dd < 3600:
			best.append([dd, l])
	best.sort_custom(func(a, b): return a[0] < b[0])
	var most: int = [14, 12, 9, 6][level]
	for i in 14:
		if i < best.size() and i < most:
			var l: Dictionary = best[i][1]
			var f: float = (1.0 if l.on < 0 else smoothstep(l.on, l.on + 0.012, tod)) * l.k * (0.93 + 0.07 * sin(t * 7 + l.s) * sin(t * 11.3 + l.s))
			if best.size() > most:
				f *= smoothstep(sqrt(best[most][0]), sqrt(best[most][0]) * 0.8, sqrt(best[i][0]))
			lamp_img.set_pixel(i, 0, Color(l.p.x, l.p.y, l.p.z, l.r))
			lamp_img.set_pixel(i, 1, Color(l.c.r, l.c.g, l.c.b, maxf(f, 0.011)))
		else:
			lamp_img.set_pixel(i, 1, Color(0, 0, 0, 0))
	lamp_tex.update(lamp_img)

'''+keep[b:]
new=new.replace("vec4 k=texelFetch(lamps,ivec2(i,1),0);","vec4 k=texelFetch(lamps,ivec2(i,1),0); if(k.a<.01) break;")
h2=h2.replace('var cam_dist := 5.2','var cam_dist := 4.3')
for a_,b_ in (('(smoothstep(.6,1.,night)*.45+midnight*.8)','(smoothstep(.6,1.,night)*.10+midnight*.16)'),('smoothstep(.55,1.,night)*.55','smoothstep(.55,1.,night)*.16')): new=new.replace(a_,b_)
open('/home/claude/MidnightSouvenirs/scripts/place.gd','w').write(h2+keep+new)

# fixed types
import subprocess
print(subprocess.run(['python3','/home/claude/test/fix.py'],capture_output=True,text=True).stdout[-900:])
