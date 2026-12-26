"""Derive overlapping one-second cues without changing the original recording."""
import subprocess
from pathlib import Path
import numpy as np
folder=Path(__file__).resolve().parent.parent/'space-revolution_0.0.6'/'sound'
rate=44100
pcm=np.frombuffer(subprocess.check_output(['ffmpeg','-v','error','-i',str(folder/'mass-destruction-fire.ogg'),'-ac','1','-ar',str(rate),'-f','f32le','-']),'<f4')
assert len(pcm)==19*rate
# Smooth out the large level drop after seven seconds, retaining the last fade.
rms=np.sqrt(np.mean(pcm.reshape(38,-1)**2,axis=1))
gain=np.interp(np.arange(len(pcm))/rate,np.arange(38)*.5+.25,np.minimum(4,.34/rms))
pcm=.86*np.tanh(pcm*gain)
fade=np.linspace(0,1,rate//20)
for i in range(19):
 a=pcm[i*rate:(i+1)*rate+len(fade)].copy()
 a[:len(fade)]*=fade
 a[-len(fade):]*=1-fade
 subprocess.run(['ffmpeg','-v','error','-y','-f','f32le','-ar',str(rate),'-ac','1','-i','-','-c:a','libvorbis','-q:a','7',str(folder/f'sustain-{i}.ogg')],input=a.astype('<f4').tobytes(),check=True)
