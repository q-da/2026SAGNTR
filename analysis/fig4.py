from pathlib import Path
import csv
home=Path(__file__).resolve().parents[1]/'results'
(home.parent/'output').mkdir(exist_ok=True)
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
plt.rcParams.update({'ps.fonttype':42,'font.size':10,'axes.spines.top':True,'axes.spines.right':True,'axes.linewidth':.8})
def read(p):return list(csv.DictReader(open(home/p,encoding='utf-8-sig')))
cfg={r['dataset']:r for r in read('../settings.csv')}
rank=read('rank.csv');joint=read('joint.csv')
def ranks(r):return tuple(int(r[k]) for k in ['r1','r2','r3'])
def save(fig,n):
 f=home.parent/'output'/(n+'.eps')
 fig.savefig(f,format='eps',bbox_inches='tight',pad_inches=.05)
 plt.close(fig)



import numpy as np
with open(home/'traces.csv') as f:tr=list(csv.reader(f))
from matplotlib.ticker import NullLocator
fig,axes=plt.subplots(5,2,figsize=(7.6,8.55),layout='constrained')
fig.get_layout_engine().set(w_pad=.05,h_pad=.04,hspace=.028,wspace=.04)
t=np.arange(1,101)
for ax,d in zip(axes.flat,cfg):
 rows=[r for r in tr if r[0]==d]
 assert len({r[1] for r in rows})==10
 X=np.array([r[2:] for r in rows],float)
 assert X.shape==(10,100) and np.isfinite(X).all() and X.min()>0
 Y=X/X[:,0,None]
 median=np.median(Y,axis=0)
 assert (Y[:,-1]<1).all()
 ax.semilogy(t,median,lw=2,color='#123d70')
 ax.set_title(d,fontsize=12,fontweight='bold',pad=3)
 low=int(np.ceil(np.log10(median.min())))
 if low<0:
  ax.set_yticks(10.**np.arange(0,low-1,-max(1,int(np.ceil(-low/2)))))
 else:
  ax.set_yticks([.6,.8,1],['0.6','0.8','1'])
 pad=(1/median.min())**.07
 ax.set_ylim(median.min()/pad,pad)
 ax.yaxis.set_minor_locator(NullLocator())
 ax.set_axisbelow(True)
 ax.grid(color='#dce3eb',lw=.6)
 ax.set_xticks([1,25,50,75,100])
 ax.set_xlim(1,100)
 ax.tick_params(labelsize=10.5,pad=2,length=2.5)
fig.supxlabel('Sweep number',fontsize=12)
fig.supylabel(r'Median relative objective $f_t/f_1$',fontsize=12)
save(fig,'objective18')
