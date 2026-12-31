from pathlib import Path
import csv
home=Path(__file__).resolve().parents[1]/'results'
(home.parent/'output').mkdir(exist_ok=True)
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle
plt.rcParams.update({'ps.fonttype':42,'font.size':10,'axes.spines.top':True,'axes.spines.right':True,'axes.linewidth':.8})
def read(p):return list(csv.DictReader(open(home/p,encoding='utf-8-sig')))
cfg={r['dataset']:r for r in read('../settings.csv')}
rank=read('rank.csv');joint=read('joint.csv')
def ranks(r):return tuple(int(r[k]) for k in ['r1','r2','r3'])
def save(fig,n):
 f=home.parent/'output'/(n+'.eps')
 fig.savefig(f,format='eps',bbox_inches='tight',pad_inches=.05)
 plt.close(fig)


from matplotlib.ticker import MaxNLocator
fig,axes=plt.subplots(5,2,figsize=(7.55,10.45),layout='constrained')
fig.get_layout_engine().set(w_pad=.045,h_pad=.045,hspace=.015,wspace=.03)
seen=0
for i,(ax,d) in enumerate(zip(axes.flat,cfg)):
 rows=[r for r in rank if r['dataset']==d]
 for j,a in enumerate(sorted(set(int(r['r1']) for r in rows))):
  rr=sorted([r for r in rows if int(r['r1'])==a],key=lambda r:int(r['r2']))
  assert len(rr)==10
  seen+=len(rr)
  ax.plot([int(r['r2']) for r in rr],[float(r['ACC']) for r in rr],marker='os^DvP'[j],ms=3.1,lw=1.05,label=f"({a},{rr[0]['r3']})")
 ax.set_title(d,fontsize=11.5,fontweight='bold',pad=3.5)
 ax.set_xticks([2,4,6,8,10,12,15,20])
 ax.set_xlim(1.45,20.55)
 ax.yaxis.set_major_locator(MaxNLocator(nbins=4))
 ax.tick_params(length=2.6,pad=2,labelsize=9.7)
 ax.grid(color='#dce3eb',lw=.5);ax.set_axisbelow(True)
 ax.legend(loc='upper center',bbox_to_anchor=(.5,-.19),ncol=3 if len(rows)==60 else len(rows)//10,frameon=False,fontsize=9.7,columnspacing=.82,handlelength=1.28,handletextpad=.28,borderaxespad=0,labelspacing=.22)
assert seen==len(rank) and len(cfg)==10
fig.supylabel('Mean development ACC (%)',fontsize=11.5)
fig.supxlabel(r'Middle rank $r_2$',fontsize=11.5)
save(fig,'rank18')
print('Points:',seen)
