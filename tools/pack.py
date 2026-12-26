from PIL import Image,ImageFilter
import numpy as np, os
from pathlib import Path
src=Path(__file__).resolve().parent
raw=Path(os.environ.get("RAW","/tmp/raw"))
out=src.parent/'space-revolution_0.0.6/graphics'
out.mkdir(exist_ok=True,parents=True)
rng=np.random.default_rng(21028)
def mask(alpha,rgb):
 im=Image.new('RGBA',alpha.size,rgb); im.putalpha(alpha);return im
def shadow(im,k,dx,dy):
 a=im.getchannel('A').filter(ImageFilter.GaussianBlur(k)).point(lambda a:a*.56)
 o=Image.new('RGBA',im.size);o.paste(mask(a,(12,9,17)),(dx,dy));return o
def save(im,label):im.save(out/(label+'.png'))
def lum(im,i):
 a=np.asarray(im).astype('f');r,g,b,t=a.transpose(2,0,1)
 v=[np.minimum(b-r-26,g-r-12),np.minimum(b-g-20,r-g-8),np.minimum(r-g-44,r-b-36)][i]
 if i==2:v=np.minimum(v,(b-g+34)*2)
 return Image.fromarray((np.clip(v/42,0,1)*t).astype('uint8'))
colors=[(39,190,255),(177,72,255),(255,48,12)]
for i,name in enumerate(['thunderhawk','point-breaker','mass-destruction']):
 beauty=Image.open(raw/(name+'-beauty.png')).convert('RGBA')
 pre=shadow(beauty,10,43,24);pre.alpha_composite(beauty)
 pre.alpha_composite(mask(lum(beauty,i).filter(ImageFilter.GaussianBlur(9)),colors[i]))
 pre.crop((64,38,896,870)).save(src/'previews'/(name+'.png'))
 save(beauty.crop((88,48,872,832)).resize((64,64),Image.Resampling.LANCZOS),name+'-icon')
 base=Image.open(raw/(name+'-base.png')).convert('RGBA')
 bg=shadow(base,base.width/120,base.width//22,base.width//45)
 bg.alpha_composite(base);save(bg,name+'-base')
 for j in range(64):
  p=Image.open(raw/(name+str(j)+'.png')).convert('RGBA')
  assert min(p.getbbox()[:2])>0 and max(p.getbbox()[2:])<p.width
  n=p.width
  # Compensate the 56.3 degree elevation for map-space bearings.
  p=p.resize((n,round(n*1.202)))
  p=p.crop((0,(p.height-n)//2,n,(p.height-n)//2+n))
  p=p.filter(ImageFilter.GaussianBlur(.68))
  sh=shadow(p,n/116,n//38,n//34)
  # Feather only the cast shadow where it approaches the sprite boundary.
  if sh.getchannel("A").getbbox()[3]==n:
   opacity=np.array(sh.getchannel("A"))
   opacity[-14:]=(opacity[-14:]*np.linspace(1,0,14)[:,None]).astype("uint8")
   sh.putalpha(Image.fromarray(opacity))
  sh.alpha_composite(p)
  save(sh,name+'-barrel-'+str(j))
  a=lum(p,i)
  a=Image.fromarray(np.minimum(255,np.asarray(a,dtype='f')*.84+np.asarray(a.filter(ImageFilter.GaussianBlur(n/87)))*1.9).astype('uint8'))
  save(mask(a,colors[i]).resize((n//2,n//2)),name+'-coil-'+str(j))
def field(v):
 return Image.fromarray(np.uint8(255*np.clip(v,0,1)))
y,x=np.mgrid[-1:1:128j,-1:1:128j];r=np.hypot(y,x)
save(mask(field((.78-r+ .08*rng.normal(size=r.shape))*1.4),(29,19,16)),'scorch')
