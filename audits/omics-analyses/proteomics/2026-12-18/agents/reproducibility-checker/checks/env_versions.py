"""YAML specs against pin files and reports/sessionInfo.txt.
Run from the repository root:  python3 audit/2026-12-18/agents/reproducibility-checker/checks/env_versions.py
Expected at a5f4aa4: 110 session packages ok; the 5 listed differences are base R packages."""
import re
def pins(n):
    d={}
    for l in open(f'env/{n}.linux-64.pin.txt'):
        if l.startswith('http'):
            b=l.strip().split('#')[0].rsplit('/',1)[1]; b=re.sub(r'\.(conda|tar\.bz2)$','',b); a,v,_=b.rsplit('-',2); d[a]=v
    return d
for n in ('limma','prepare','report'):
    p=pins(n); y=[re.match(r'\s+- ([\w.\-]+)(.*?)(#|$)',l).groups()[:2] for l in open(f'env/{n}.yaml') if re.match(r'\s+- ',l)]
    print(n,len(p),[(a,c.strip(),p.get(a)) for a,c in y if a not in('conda-forge','bioconda')])
p=pins('limma'); s=open('reports/sessionInfo.txt').read()
norm=lambda v:v.replace('-','_').replace('_','.')
miss=[];ok=0
for a,v in re.findall(r'\b([A-Za-z][\w.]*)_(\d[\w.\-]*)',s.split('other attached')[1]):
    c=[p.get(x+a.lower()) for x in ('r-','bioconductor-')]; c=[x for x in c if x]
    if c and norm(c[0])==norm(v): ok+=1
    else: miss.append((a,v,c))
print('session pkgs ok',ok,'diff',miss, p['r-base'])
