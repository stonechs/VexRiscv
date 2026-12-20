"""Check the V4.4-to-compact CPU ALU constraint mapping in post-PnR netlists.

LUT cones are compared as Boolean functions. Registers and RAM output bits
are matched by instance and pin; the check assumes those boundaries correspond.
"""
import argparse
from pathlib import Path
import re

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('baseline', type=Path, help='V4.4 post-PnR .vo')
parser.add_argument('compact', type=Path, help='compact post-PnR .vo')
parser.add_argument('constraints', type=Path, help='original V4.4 .cst')
args = parser.parse_args()
targets = re.findall(r'"(murax/system_cpu/n\d+_s0)"', args.constraints.read_text(encoding='utf-8-sig'))
if len(targets) != 52 or len(set(targets)) != 52:
    raise SystemExit('Expected 52 unique numeric CPU constraints')
mapping = {n: re.sub(r'n(\d+)_s0', lambda m: f'n{int(m[1])+32}_s0', n) for n in targets}

def modes(path):
    text = path.read_text(errors='replace')
    return {n: int(v) for n, v in re.findall(r'defparam \\([^\s]+)\s+\.ALU_MODE=(\d+)', text)}

old_modes, new_modes = modes(args.baseline), modes(args.compact)
for old, new in mapping.items():
    if old not in old_modes or new not in new_modes or old_modes[old] != new_modes[new]:
        raise SystemExit(f'ALU mode mismatch: {old} -> {new}')

from functools import lru_cache
def load(path):
 s=path.read_text(errors='replace'); cells={}; drivers={}
 params={n:int(v,16) for n,w,v in re.findall(r'defparam \\([^\s]+)\s+\.INIT=([0-9]+)\x27h([0-9a-fA-F]+)',s)}
 for m in re.finditer(r'(?m)^(\w+) \\([^\s]+)\s+\((.*?)\);',s,re.S):
  t,n,body=m.groups(); pins={k:re.sub(r'\s+','',v) for k,v in re.findall(r'\.(\w+)\(([^)]*)\)',body)}
  cells[n]=(t,pins,params.get(n))
  for k,v in pins.items():
   if k in ('F','Q','SUM','COUT','DOUT','O'): drivers[v]=(n,k)
  if t in ('SDPB','SDPX9B','SP','SPX9'):
   raw=re.search(r'\.DO\((.*?)\)',body,re.S)
   if raw:
    parts=re.findall(r'(\\[^\s]+)\s*\[(\d+):(\d+)\]',raw[1])
    bit=0
    for wire,hi,lo in reversed(parts):
     for j in range(int(lo),int(hi)+1):
      drivers[wire+'['+str(j)+']']=(n,'DO['+str(bit)+']');bit+=1
 return cells,drivers
nodes=[None,None]; unique={}
def node(v,lo,hi):
 if lo==hi:return lo
 k=(v,lo,hi)
 if k not in unique: unique[k]=len(nodes);nodes.append(k)
 return unique[k]
@lru_cache(None)
def ite(c,t,e):
 if c==1:return t
 if c==0:return e
 if t==e:return t
 if t==1 and e==0:return c
 v=min(nodes[x][0] for x in (c,t,e) if x>1)
 def branch(x,i):return nodes[x][1+i] if x>1 and nodes[x][0]==v else x
 return node(v,ite(*(branch(x,0) for x in (c,t,e))),ite(*(branch(x,1) for x in (c,t,e))))
def lut(init,inputs):
 if not inputs:return init&1
 half=1<<(len(inputs)-1)
 return ite(inputs[-1],lut(init>>half,inputs[:-1]),lut(init&((1<<half)-1),inputs[:-1]))
rev={v:k for k,v in mapping.items()}
def evaluator(cells,drivers,isnew):
 @lru_cache(None)
 def ev(net):
  if net=='GND':return 0
  if net=='VCC':return 1
  d=drivers.get(net)
  if not d:return node('input:'+net,0,1)
  name,pin=d;t,p,init=cells[name]
  if re.fullmatch(r'LUT[1-4]',t) and init is not None:
   return lut(init,tuple(ev(p['I'+str(i)]) for i in range(int(t[-1]))))
  key=rev.get(name,name) if isnew else name
  return node('cell:'+key+':'+pin,0,1)
 return ev

ca, da = load(args.baseline)
cb, db = load(args.compact)
ea, eb = evaluator(ca, da, False), evaluator(cb, db, True)
fail = []
for old, new in mapping.items():
    if ca[old][0] != 'ALU' or cb[new][0] != 'ALU':
        raise SystemExit(f'Expected ALU: {old} -> {new}')
    for pin in ('I0', 'I1', 'I2', 'I3', 'CIN'):
        x, y = ca[old][1].get(pin), cb[new][1].get(pin)
        if x is None and y is None:
            continue
        if x is None or y is None or ea(x) != eb(y):
            fail.append((old, new, pin))
if fail:
    for item in fail:
        print('Unproven:', *item)
    raise SystemExit(1)
print(f'{len(mapping)} ALU modes and input functions matched; {len(nodes)} BDD nodes')
