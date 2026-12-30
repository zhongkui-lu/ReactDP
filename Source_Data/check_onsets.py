"""Run with Python 3.8+ in any directory. No third-party modules required."""
from pathlib import Path
from statistics import mean,stdev
import csv
root = Path(__file__).resolve().parent
def rows(path):
    with path.open(encoding='utf-8-sig',newline='') as f:
        yield from csv.DictReader(f)
runs=rows(root/'ring_counts_50fs.csv')
means=rows(root/'propargyl_radical_fig4_a-b.csv')
onsets={}
last_zero={(i,k):0 for i in range(1,5) for k in (5,6)}
for j in range(1,200001):
    r=next(runs)
    a=next(means)
    if int(r['step'])!=500*j or abs(float(a['time_ns'])-j/20000)>1e-10:
        raise ValueError('Time mismatch at sample '+str(j))
    for k in (5,6):
        total=0
        for i in range(1,5):
            n=int(r[f'run{i}_N{k}'])
            if n<0: raise ValueError('Negative ring count')
            total+=n
            if n==0:
                last_zero[i,k]=j
            # Count >=1 at both ends and all intermediate samples:
            # 41 samples span 40 intervals of 50 fs each (2 ps).
            if (i,k) not in onsets and j-last_zero[i,k]>=41:
                onsets[i,k]=j-40
        if total/4!=float(a[str(k)]):
            raise ValueError(f'Mean mismatch at sample {j}, size {k}')
if next(runs,None) or next(means,None): raise ValueError('Unexpected additional samples')
diffs=[]
print('Verified 200000 samples of each of the two mean populations.')
print('Trajectory    t5 (ps)   t6 (ps)    t6 - t5 (ps)')
for i in range(1,5):
    t5,t6=onsets[i,5],onsets[i,6]
    diffs.append((t6-t5)/20)
    print(f'{i:>5} {t5/20:>13.2f} {t6/20:>9.2f} {diffs[-1]:>12.2f}')
print(f'Mean paired difference = {mean(diffs):.4f} ps, sample SD = {stdev(diffs):.4f} ps')
