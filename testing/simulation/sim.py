"""Quick balance simulation for Council of Magi stage 1. python3 sim.py [games]"""
import json, random, sys, os, collections
from math import comb
HERE=os.path.dirname(os.path.abspath(__file__))
CH=json.load(open(os.path.join(HERE,'../../hub/reference/challenges.json')))
TURNS=8
REGIONS=['kem','roth','ithgar']; AFF=['koinon','ocelots','alisei']
ORDERS=['indago','verum','ars','vendex','aedilis','rutilis']
ARENAS=REGIONS+AFF+ORDERS
RIV={'verum':1,'vendex':-1,'rutilis':0}
STANCE={ # actions, influence, aether, dice mods
 'respite':(2,2,2,{}),'studious':(3,2,3,{'magery':1,'charisma':-1}),
 'guarded':(3,3,1,{'magery':-1,'potence':-1,'guard':2}),
 'wary':(3,3,1,{'assess':2}),'aggressive':(4,2,1,{'potence':1,'charisma':-1})}
AG={ # trait options, difficulty, cost, scrutiny per step, rival arenas
 'canto':dict(t=['magery'],cost={'aether':1},scr=0,ar=['indago','ars']),
 'forbidden':dict(t=['magery'],cost={'aether':1},scr=2,ar=['vendex','ocelots']),
 'imperium':dict(t=['charisma','potence'],cost={'resources':1},scr=0,ar=['roth','kem','ithgar']),
 'councilor':dict(t=['charisma'],cost={'allies':1},scr=0,n=2,f=4,ar=['aedilis','koinon'])}
STEP_D=2; STEPS=4; END_D=4; R_DICE=4; R_NEED=5
BOOST={'charisma':'allies','magery':'aether','potence':'resources','foresight':'apprenti'}
def p(n,d): return sum(comb(n,k) for k in range(d,n+1))/2**n if n>0 else (1.0 if d<=0 else 0.0)
class G:
  def __init__(s,rng,agenda,order,main):
    s.r=rng; s.ag=agenda; s.order=order
    s.t=dict(potence=2,charisma=2,foresight=2)
    for x in main: s.t[x]+=1
    s.b=dict(aether=3,allies=1,apprenti=1,resources=2,prestige=2); 
    if order=='aedilis': s.b['apprenti']+=2
    s.busy=0; s.scr=0; s.inc=0; s.clues=0
    s.inv={a:0 for a in ARENAS}; s.inv[order]=2
    left=[a for a in AG if a!=agenda]; rng.shuffle(left)
    s.riv={o:dict(reg=v,ag=left[i],plan=0,ev=0,done=False,inv={a:0 for a in ARENAS}) for i,(o,v) in enumerate(RIV.items())}
    for o in s.riv: s.riv[o]['inv'][o]=2
    s.trib=0; s.steps=0; s.over=None; s.inf=0; s.stance='wary'; s.deck=CH[:]; rng.shuffle(s.deck); s.opps=[]; s.log=collections.Counter()
  def trait(s,x):
    v=round(sum(s.t.values())/3) if x=='magery' else s.t[x]
    if s.order=='indago' and x=='magery': v+=1
    return max(1,v+STANCE[s.stance][3].get(x,0))
  def add(s,k,n):
    if k=='scrutiny': s.scr=max(0,min(6,s.scr+n))
    elif k=='prestige' or k in s.b: s.b[k]=max(0,min(10,s.b[k]+n))
  def avail(s,x):
    r=BOOST[x]; return s.b[r]-(s.busy if r=='apprenti' else 0)
  def roll(s,x,d,extra=0,lim=2,spend=True):
    n=s.trait(x)+extra; 
    k=0
    while spend and k<min(lim,s.avail(x)) and p(n+k,d)<.8: k+=1
    if BOOST[x]=='apprenti': s.busy+=k
    else: s.b[BOOST[x]]-=k
    dice=[s.r.randint(1,6) for _ in range(n+k)]
    if x=='magery':
      if dice.count(1)>=2: s.log['backlash']+=1; s.add('scrutiny',1)
      
    return sum(v>=4 for v in dice)>=d
  def rroll(s,n=R_DICE): return sum(s.r.randint(1,6)>=4 for _ in range(n))
  def chance(s,x,d,extra=0,lim=2):
    return p(s.trait(x)+extra+min(lim,s.avail(x)),d)
  def invest(s,a,n):
    top=max(s.riv.values(),key=lambda r:r['inv'][a])
    if top['inv'][a]>=max(1,s.inv[a]) :
      need=s.rroll(); top['reg']=max(-3,top['reg']-1)
      if not s.roll('charisma',need,spend=False): n//=2; s.log['contest_lost']+=1
      s.log['contest']+=1
    s.inv[a]=min(10,s.inv[a]+n)
  def leads(s,a): return s.inv[a]>=3 and all(r['inv'][a]<s.inv[a] for r in s.riv.values())
  def lowest(s): return min(s.riv.values(),key=lambda r:r['reg'])
  def apply(s,eff,a):
    for k,n in eff.items():
      if k=='invest': s.inv[a]=max(0,min(10,s.inv[a]+n))
      elif k=='regard': r=s.lowest(); r['reg']=max(-3,min(3,r['reg']+n))
      elif k=='clue': s.lowest()['ev']+=n
      elif k=='aether_income': s.inc+=n
      else: s.add(k,n)
  def can(s,c,ap):
    return s.inf>=c['cost'].get('influence',0) and all(s.b[k]-(s.busy if k=='apprenti' else 0)>=n for k,n in ap['cost'].items())
  def challenge(s,c,ap):
    a={'own_order':s.order,'rival':s.order}.get(c['arena'],c['arena'])
    s.inf-=c['cost'].get('influence',0)
    for k,n in ap['cost'].items(): s.b[k]-=n
    d=ap['difficulty']; ok=ap['trait']=='none' or s.roll(ap['trait'],d,s.ab(ap['trait']),ap.get('boost_limit',2))
    s.log['ch_ok' if ok else 'ch_fail']+=1
    s.apply(ap['success'] if ok else ap['failure'],a)
  def ab(s,x): return 1 if (x=='potence' and s.leads('ocelots')) or (x=='foresight' and s.leads('koinon')) else 0
  def foundation(s):
    if s.ag=='canto': return sum(s.inv[o]>=2 for o in ORDERS if o!=s.order)>=2
    if s.ag=='forbidden': return s.inv['vendex']>=3
    if s.ag=='imperium': return max(s.inv[a] for a in REGIONS)>=4
    return s.b['prestige']>=4
  def votes(s): # orders voting with player
    n=1
    for o in ORDERS:
      if o!=s.order and o not in RIV and s.inv[o]>=2 and all(r['inv'][o]<s.inv[o] for r in s.riv.values()): n+=1
    return n
  def turn(s,pol):
    a,inf,ae,m=STANCE[s.stance]
    s.worked=False; s.inf=inf+(1 if s.leads('roth') else 0); s.add('aether',ae+s.inc); s.busy=0
    s.add('resources',(1 if s.leads('kem') else 0)+(1 if s.leads('alisei') else 0))
    if s.stance=='respite': s.add('allies' if s.b['allies']<2 else 'resources',1); s.add('scrutiny',-1)
    if s.leads('ithgar'): s.add('scrutiny',-1)
    # council
    if s.scr>=5:
      s.log['tribunal']+=1; f=s.trib; s.trib+=1; ag=s.votes()-1; sw=2
      for o,r in s.riv.items():
        lean=1 if r['reg']<=0 else -1; w=2 if r['done'] else 1
        if lean>0 and s.inf>0 and sw and pol!='random': s.inf-=1; sw-=1; lean=0
        f+=w*(lean>0); ag+=w*(lean<0)
      if f>ag: s.over='expelled'; return
      s.scr=2; s.add('prestige',-1)
    else: 
      ev=[r for r in s.riv.values() if r['ev']>=2 and not r['done'] and r['plan']>=2]
      if ev and s.b['prestige']>=1 and pol!='random':
        r=ev[0]; yes=s.votes()+sum(o['reg']>=0 for o in s.riv.values() if o is not r); no=1+sum(o['reg']<0 for o in s.riv.values() if o is not r)
        s.b['prestige']-=1
        if yes>no: r['plan']=max(0,r['plan']-2); s.add('prestige',2); r['reg']=max(-3,r['reg']-2); s.log['censure']+=1
        r['ev']=0
      elif s.r.random()<.5: s.add(s.r.choice(['resources','aether','prestige']),1)
    # events
    if s.deck:
      c=s.deck.pop()
      ev=None
      if c['kind']=='opportunity': s.opps.append([c,3])
      else: ev=c
    else: ev=None
    acts=a
    if ev:
      ap=s.pick(ev,pol)
      if ap: s.challenge(ev,ap); acts-=1
    # delegate
    if s.b['apprenti']-s.busy>0 and s.b['apprenti']>0:
      s.busy+=1; s.add('resources' if s.b['resources']<2 else 'aether',1)
    while acts>0 and not s.over: 
      acts-=1; s.act(pol)
    s.stance=s.choose(pol)
    s.opps=[[c,n-1] for c,n in s.opps if n>1]
    if s.over: return
    # rivals
    for o,r in s.riv.items():
      if r['done']: continue
      r['inv'][s.r.choice(AG[r['ag']]['ar'])]+=1
      if s.rroll()>=2: r['plan']+=1
      if r['plan']>=R_NEED: r['done']=True; s.log['rival_done']+=1; s.add('prestige',-1)
    r=s.lowest()
    if r['reg']<=-1:
      if s.rroll()>s.sdef(): 
        s.log['schemed']+=1; best=max(ARENAS,key=lambda a:s.inv[a]); s.inv[best]=max(0,s.inv[best]-1); s.add('scrutiny',1)
  def sdef(s):
    n=s.trait('foresight')+STANCE[s.stance][3].get('guard',0); return s.rroll(n)
  def val(s,c,ap):
    a={'own_order':s.order,'rival':s.order}.get(c['arena'],c['arena'])
    ch=1 if ap['trait']=='none' else s.chance(ap['trait'],ap['difficulty'],s.ab(ap['trait']),ap.get('boost_limit',2))
    w=dict(aether=.4,allies=.8,apprenti=.6,resources=.6,prestige=1.2 if s.ag=='councilor' else .5,scrutiny=-.9,regard=.5,clue=.4,aether_income=1.5)
    iv=.25
    if (s.ag=='imperium' and a in REGIONS and not s.foundation()) or (s.ag=='forbidden' and a=='vendex' and not s.foundation()) or (s.ag=='canto' and a in ORDERS and a!=s.order and not s.foundation()): iv=.9
    f=lambda e:sum((iv if k=='invest' else w[k])*n for k,n in e.items())
    return ch*f(ap['success'])+(1-ch)*f(ap['failure'])-sum(w[k]*n for k,n in ap['cost'].items())
  def pick(s,c,pol):
    o=[ap for ap in c['approaches'] if s.can(c,ap)]
    if not o: return None
    if pol=='random': return s.r.choice(o+[None])
    b=max(o,key=lambda ap:s.val(c,ap)); return b if s.val(c,b)>.7 else None
  def choose(s,pol):
    if pol=='random': return s.r.choice(list(STANCE))
    if s.scr>=4 and pol!='reckless': return 'respite'
    if s.foundation() and s.ag in('canto','forbidden'): return 'studious'
    if s.lowest()['reg']<=-2 and s.ag not in('canto','forbidden'): return 'guarded'
    return 'wary'
  def act(s,pol):
    if pol=='random':
      x=s.r.choice(['invest','gather','agenda','lie','court','opp','assess'])
    else:
      x=s.plan()
    s.log[x]+=1
    if x=='opp':
      o=[(c,ap) for c,_ in s.opps for ap in [s.pick(c,pol)] if ap]
      if not o: x='gather'
      else:
        c,ap=max(o,key=lambda q:s.val(*q)); s.opps=[q for q in s.opps if q[0] is not c]; s.challenge(c,ap); return
    if x=='invest':
      n=min(3,s.inf); s.inf-=n
      if n: s.invest(s.target(pol),n); return
      x='gather'
    if x=='gather':
      if (s.ag=='councilor' or (s.ag=='imperium' and s.steps>=AG[s.ag].get('n',STEPS))) and s.b['allies']<3:
        if s.roll('charisma',1,spend=False): s.add('allies',2)
      elif s.ag=='imperium' and s.b['resources']<3: s.add('resources',2)
      else: s.add('aether',2+(1 if s.order=='ars' else 0))
    elif x=='lie': s.add('scrutiny',-2)
    elif x=='court':
      r=s.lowest()
      if s.roll('charisma',2): r['reg']=min(3,r['reg']+1)
    elif x=='assess':
      r=max(s.riv.values(),key=lambda r:r['plan'])
      if s.roll('foresight',2,STANCE[s.stance][3].get('assess',0)+s.ab('foresight')): r['ev']+=1
    elif x=='agenda': s.further()
  def further(s):
    if not s.foundation() or s.worked: return
    g=AG[s.ag]; s.worked=True
    if s.steps<AG[s.ag].get('n',STEPS):
      if any(s.b[k]<n for k,n in g['cost'].items()): return
      for k,n in g['cost'].items(): s.b[k]-=n
      t=max(g['t'],key=s.trait); s.add('scrutiny',g['scr'])
      if s.roll(t,STEP_D): s.steps+=1
    elif s.ag=='councilor':
      yes=s.votes(); no=0
      for r in s.riv.values():
        w=2 if r['done'] else 1
        if r['reg']>=2: yes+=w
        elif r['reg']<0: no+=w
      if yes>no and yes>=4-0: s.over='win'
      else: s.add('prestige',-1)
    else:
      t=max(g['t'],key=s.trait)
      if s.roll(t,END_D,0,3): s.over='win'
      else: s.add('scrutiny',1)
  def target(s,pol):
    if pol=='random': return s.r.choice(ARENAS)
    if s.ag=='councilor':
      o=[o for o in ORDERS if o!=s.order and o not in RIV]; return min(o,key=lambda a:s.inv[a])
    if s.ag=='canto':
      o=[o for o in ORDERS if o!=s.order and s.inv[o]<2]; 
      return min(o or REGIONS,key=lambda a:max(r['inv'][a] for r in s.riv.values()))
    if s.ag=='forbidden': return 'vendex' if s.inv['vendex']<3 else 'ithgar'
    return max(REGIONS,key=lambda a:s.inv[a]-max(r['inv'][a] for r in s.riv.values()))
  def plan(s):
    if s.scr>=3 and s.pol!='reckless': return 'lie'
    if s.opps:
      v=[s.val(c,ap) for c,_ in s.opps for ap in [s.pick(c,'x')] if ap]
      if v and max(v)>1.2: return 'opp'
    if not s.foundation():
      if s.ag=='councilor': 
        if s.inf>0 and min(s.inv[o] for o in ORDERS if o!=s.order and o not in RIV)<2: return 'invest'
        return 'press' if False else ('court' if s.lowest()['reg']<0 else 'deed')
      return 'invest' if s.inf>0 else ('gather')
    g=AG[s.ag]
    if s.worked:
      k=list(g['cost'])[0]
      if s.b[k]<3 or (s.ag=='imperium' and s.b['allies']<3): return 'gather'
      r=max((r for r in s.riv.values() if not r['done']),key=lambda r:r['plan'],default=None)
      if r and r['plan']>=2 and r['ev']<2: return 'assess'
      return 'court'
    if s.steps<AG[s.ag].get('n',STEPS):
      k=list(g['cost'])[0]
      return 'agenda' if s.b[k]>=2 else 'gather'
    if s.ag=='councilor':
      yes=s.votes()+sum(r['reg']>=2 for r in s.riv.values())
      if yes>=4: return 'agenda'
      if s.votes()<3 and s.inf>0: return 'invest'
      s.log['court_up']+=1
      r=max(s.riv.values(),key=lambda r:r['reg'])
      if s.roll('charisma',2): r['reg']=min(3,r['reg']+1)
      return 'noop'
    t=max(g['t'],key=s.trait)
    return 'agenda' if s.chance(t,END_D,0,3)>=.5 or s.avail(t)>=3 else 'gather'
def deed(s):
  if s.roll('charisma' if s.t['charisma']>=s.t['foresight'] else 'foresight',2): s.add('prestige',1)
_act=G.act
def act(s,pol):
  if pol!='random':
    x=s.plan()
    if x=='deed': deed(s); return
    s.plan=lambda x=x:x
    _act(s,pol); del s.plan; return
  _act(s,pol)
G.act=act
def play(rng,ag,pol):
  main={'canto':['foresight','charisma','potence'],'forbidden':['foresight','charisma','potence'],'imperium':['charisma']*2+['foresight'],'councilor':['charisma']*2+['foresight']}[ag]
  if pol=='random': main=[rng.choice(['potence','charisma','foresight']) for _ in range(3)]
  order={'canto':'indago','forbidden':'indago','imperium':'ars','councilor':'aedilis'}[ag] if pol!='random' else rng.choice(['indago','ars','aedilis'])
  g=G(rng,ag,order,main); g.pol=pol
  for t in range(1,TURNS+1):
    g.turn(pol)
    if g.over: break
  g.t_end=t; return g
if __name__=='__main__':
  N=int(sys.argv[1]) if len(sys.argv)>1 else 2000
  for pol in('focused','reckless','random'):
    for ag in AG:
      rng=random.Random(7); gs=[play(rng,ag,pol) for _ in range(N)]
      w=[g for g in gs if g.over=='win']; L=collections.Counter()
      for g in gs: L.update(g.log)
      print(f"{pol:8}{ag:10} win {len(w)/N:5.0%} expelled {sum(g.over=='expelled' for g in gs)/N:4.0%} mean win turn {sum(g.t_end for g in w)/max(1,len(w)):.1f} | rivals done/game {L['rival_done']/N:.2f} backlash {L['backlash']/N:.2f} tribunal {L['tribunal']/N:.2f} censure {L['censure']/N:.2f} schemed {L['schemed']/N:.2f} contests {L['contest']/N:.1f}")
