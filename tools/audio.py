"""Deterministic mono Foley generation. Never writes supplied recordings."""
import numpy as np, subprocess
from pathlib import Path
from scipy.signal import butter,sosfilt
out=Path(__file__).resolve().parent.parent/'space-revolution_0.0.6/sound'
rng=np.random.default_rng(733)
sr=44100
for i,name in enumerate(['thunderhawk','point-breaker','mass-destruction']):
 for fx,dur in zip(['charge','fire','rotate','shutdown'],[[1.5,3,.78,1.24],[2.5,5,1.16,1.84],[0,0,1.65,2.32]][i]):
  if dur==0: continue
  t=np.arange(round(sr*dur))/sr
  u=t/dur
  def noise(a,b):
   x=sosfilt(butter(3,[a,b],fs=sr,btype='bandpass',output='sos'),rng.normal(size=len(t)))
   return x/x.std()
  def rotor(f):
   return np.sin(2*np.pi*np.cumsum(np.broadcast_to(f,t.shape))/sr)
  def strike(start):
   dt=np.maximum(0,t-start)
   return (dt>0)*(noise(350,3700)*np.exp(-dt*62)+rotor(74+110*np.exp(-dt*34))*np.exp(-dt*17)+.22*rotor(715-234*i)*np.exp(-dt*13))
  f=[67,42,33][i]
  rumble=noise(34,138)
  air=noise(800,6200)
  motor=noise(160,580)
  if fx=='charge':
   p=f*(.75+u**1.6*2.7)
   y=(.32+u)*(.6*rotor(p)+.33*rotor(2.012*p)+.25*rumble+.15*motor+.12*air*u+.22*rotor(6*p)*(1+.5*rotor(9+21*u)))
   for k in ([.01,.14,.82] if not i else [.01,.19,.4,.72,.94]):y+=strike(k*dur)*.78
  elif fx=='fire':
   p=f*(1+.044*rotor(4+i*5)+.15*u)
   y=(.72*rumble+.43*motor+.23*air+.44*rotor(p)+.29*rotor(p*2.04))*(1+.2*rotor(24-13*i)+.11*noise(4,24))
   y+=np.exp(-t*6)*(2*air+2.6*rotor(42+175*np.exp(-t*21))+2*rumble)
   if i:y+=.43*rotor(3*p)*rotor(6.1)+.22*noise(1200,1700)
   y*=1-.55*u**4
  elif fx=='rotate':
   p=f*(1.2+.65*np.sin(np.pi*u))
   y=(.32*motor+.15*air+.46*rotor(p)+.26*rotor(p*5))*(.78+.2*rotor([37,21,13][i]))*np.sin(np.pi*u)+.29*strike(.01)
  else:
   y=(.82*rotor(f*(1+4*np.exp(-u*6)))+.66*rumble+.36*air)*np.exp(-u*4)+strike(.028)+.69*strike(dur*.37)
  y=np.tanh(y*.86)*np.clip(t/.009,0,1)*np.clip((dur-t)/.065,0,1)
  for delay,level in [(.043,.15),(.097,.09),(.176,.07)]:
   k=int(delay*sr);y[k:]+=level*y[:-k]
  y*=.89/np.max(abs(y))*np.clip((dur-t)/.032,0,1)
  subprocess.run(['ffmpeg','-loglevel','error','-y','-f','f32le','-ar',str(sr),'-ac','1','-i','-','-c:a','libvorbis','-q:a','6',str(out/(name+'-'+fx+'.ogg'))],input=y.astype('<f4').tobytes(),check=True)
