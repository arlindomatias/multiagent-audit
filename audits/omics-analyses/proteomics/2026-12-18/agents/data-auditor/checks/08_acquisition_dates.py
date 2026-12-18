# Acquisition start from bytes 0x28-0x2F (FILETIME) of the first 256 bytes of each PXD017271 raw file, saved in hdr/ with curl -r 0-255 https://ftp.pride.ebi.ac.uk/pride/data/archive/2020/05/PXD017271/<run>.raw; run inside pride/
# Run from a scratch folder that holds a clone of the repository in ./proteomics (and the outputs of the earlier checks).
# Order: 00 dump, 01 ids, 02 mapping, 03 matrix/QC, 04 composition, 05 MW + normalisation, 06 GSEA, 07 models, 08 acquisition dates, 09 sample table.
# Expected: samples acquired in order 100,200,300,(400),101,...,303
import struct,datetime,glob,os
r={}
for f in sorted(glob.glob('hdr/*.raw')):
    b=open(f,'rb').read()
    t=struct.unpack('<Q',b[0x28:0x30])[0]; d=datetime.datetime(1601,1,1)+datetime.timedelta(microseconds=t//10)
    n=os.path.basename(f)[13:-4]; r[n]=d
for s in sorted({k[:3] for k in r}):
    v=sorted((d,k) for k,d in r.items() if k[:3]==s); gaps=[(b[0]-a[0]).total_seconds()/60 for a,b in zip(v,v[1:])]
    print(s,len(v),v[0][0].strftime('%F %H:%M'),'->',v[-1][0].strftime('%F %H:%M'),'order',''.join(k[4:]+' ' for _,k in v),'maxgap min',round(max(gaps)) if gaps else '')
open('acq.tsv','w').write('run\tacq_utc\n'+''.join(f'{k}\t{d:%Y-%m-%d %H:%M:%S}\n' for k,d in sorted(r.items(),key=lambda x:x[1])))
