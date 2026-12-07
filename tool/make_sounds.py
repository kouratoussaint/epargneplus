"""Sons originaux d'Épargne+, synthétisés (aucun échantillon tiers). Volume bas, courts."""
import sys, os, wave, subprocess, numpy as np
out = sys.argv[1]; os.makedirs(out, exist_ok=True)
SR = 44100
def env(n, a=0.005, r=0.08):
    t = np.arange(n)/SR; e = np.ones(n)
    na = max(1,int(a*SR)); e[:na] = np.linspace(0,1,na)
    nr = int(r*SR); e[-nr:] *= np.linspace(1,0,nr)**2
    return e
def tone(f, dur, amp=0.25, harm=(1.0,0.25,0.08), a=0.004, r=None, decay=6.0):
    n = int(dur*SR); t = np.arange(n)/SR
    s = sum(h*np.sin(2*np.pi*f*(k+1)*t) for k,h in enumerate(harm))
    s *= np.exp(-decay*t)
    return amp*s*env(n, a, r if r is not None else min(0.08, dur*0.5))
def seq(parts, gap=0.0):
    out = []
    for p in parts:
        out.append(p); out.append(np.zeros(int(gap*SR)))
    return np.concatenate(out)
def mix(*xs):
    n = max(len(x) for x in xs); y = np.zeros(n)
    for x in xs: y[:len(x)] += x
    return y
def write(name, x, peak=0.32):
    x = x / max(1e-9, np.abs(x).max()) * peak
    pcm = (x*32767).astype(np.int16)
    wav = f'/tmp/{name}.wav'
    with wave.open(wav,'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(pcm.tobytes())
    subprocess.run(['ffmpeg','-y','-loglevel','error','-i',wav,'-c:a','libvorbis','-q:a','3',f'{out}/{name}.ogg'], check=True)
    return len(x)/SR
# Gamme pentatonique douce (do majeur)
C5,D5,E5,G5,A5,C6,E6,G4 = 523.25,587.33,659.25,783.99,880.0,1046.5,1318.5,392.0
d = {}
d['startup'] = write('startup', seq([tone(G4,0.16,decay=5), tone(C5,0.16,decay=5), tone(E5,0.30,decay=4)], 0.0))
d['tap'] = write('tap', tone(1400,0.06,harm=(1.0,0.1),decay=40,r=0.03), peak=0.18)
d['project_saved'] = write('project_saved', seq([tone(E5,0.12,decay=8), tone(A5,0.18,decay=7)]))
d['deposit'] = write('deposit', mix(seq([tone(C6,0.10,harm=(1,0.4,0.2),decay=14), tone(E6,0.22,harm=(1,0.4,0.2),decay=10)]), tone(G5,0.32,decay=7)*0.4))
d['withdrawal'] = write('withdrawal', seq([tone(A5,0.09,decay=12), tone(E5,0.13,decay=10)]), peak=0.25)
d['simulation'] = write('simulation', seq([tone(D5,0.08,decay=12), tone(G5,0.14,decay=10)]), peak=0.25)
d['reminder'] = write('reminder', seq([tone(E5,0.14,decay=6), tone(C5,0.26,decay=5)], 0.03))
d['milestone'] = write('milestone', seq([tone(C5,0.10,decay=9), tone(E5,0.10,decay=9), tone(G5,0.20,decay=7)]))
d['goal_reached'] = write('goal_reached', mix(seq([tone(C5,0.14,decay=6), tone(E5,0.14,decay=6), tone(G5,0.14,decay=6), tone(C6,0.42,decay=3.5)]),
                                             np.concatenate([np.zeros(int(0.42*SR)), tone(E6,0.4,decay=4)*0.35])))
d['error'] = write('error', seq([tone(330,0.07,harm=(1,0.3),decay=15), tone(262,0.10,harm=(1,0.3),decay=12)]), peak=0.22)
for k,v in d.items(): print(f'{k}: {v*1000:.0f} ms')
