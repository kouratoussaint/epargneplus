import sys, os, shutil, hashlib
from PIL import Image, ImageDraw
src_dir, master, proj = sys.argv[1], sys.argv[2], sys.argv[3]
os.makedirs(f'{proj}/assets/brand', exist_ok=True)
os.makedirs(f'{proj}/brand/master', exist_ok=True)
shutil.copyfile(master, f'{proj}/brand/master/logo-officiel-original.png')  # copie octet pour octet
def save_scaled(name, maxw):
    im = Image.open(f'{src_dir}/{name}.png').convert('RGB')
    if im.width > maxw:
        h = round(im.height * maxw / im.width)
        im = im.resize((maxw, h), Image.LANCZOS)  # proportionnel uniquement
    im.save(f'{proj}/assets/brand/{name}.png', optimize=True)
    return im
lock = save_scaled('logo_lockup', 900)
wm = save_scaled('logo_wordmark', 900)
pic = save_scaled('logo_picto', 600)
# Icônes launcher : pictogramme seul, fond blanc, zone de sécurité adaptative (66/108 dp)
res = f'{proj}/android/app/src/main/res'
picto = Image.open(f'{src_dir}/logo_picto.png').convert('RGB')
dens = {'mdpi':1,'hdpi':1.5,'xhdpi':2,'xxhdpi':3,'xxxhdpi':4}
def fit(img, box_h):
    w = round(img.width * box_h / img.height)
    return img.resize((w, round(box_h)), Image.LANCZOS)
for name, s in dens.items():
    d = f'{res}/mipmap-{name}'; os.makedirs(d, exist_ok=True)
    # Premier plan adaptatif 108 dp, pictogramme haut de 54 dp au centre
    fg = Image.new('RGB', (round(108*s), round(108*s)), (255,255,255))
    p = fit(picto, 54*s)
    fg.paste(p, ((fg.width-p.width)//2, (fg.height-p.height)//2))
    fg.save(f'{d}/ic_launcher_foreground.png', optimize=True)
    # Icône héritée 48 dp (carré arrondi blanc) et ronde
    size = round(48*s)
    for kind in ('ic_launcher', 'ic_launcher_round'):
        base = Image.new('RGBA', (size, size), (0,0,0,0))
        mask = Image.new('L', (size, size), 0)
        dr = ImageDraw.Draw(mask)
        if kind == 'ic_launcher': dr.rounded_rectangle([0,0,size-1,size-1], radius=round(size*0.22), fill=255)
        else: dr.ellipse([0,0,size-1,size-1], fill=255)
        white = Image.new('RGBA', (size, size), (255,255,255,255))
        base.paste(white, (0,0), mask)
        p = fit(picto, size*0.66 if kind=='ic_launcher' else size*0.6).convert('RGBA')
        base.alpha_composite(p, ((size-p.width)//2, (size-p.height)//2))
        base.save(f'{d}/{kind}.png', optimize=True)
os.makedirs(f'{res}/mipmap-anydpi-v26', exist_ok=True)
xml = '''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
</adaptive-icon>
'''
for k in ('ic_launcher','ic_launcher_round'):
    open(f'{res}/mipmap-anydpi-v26/{k}.xml','w').write(xml)
os.makedirs(f'{res}/values', exist_ok=True)
open(f'{res}/values/ic_launcher_background.xml','w').write('<?xml version="1.0" encoding="utf-8"?>\n<resources>\n    <color name="ic_launcher_background">#FFFFFF</color>\n</resources>\n')
# Contrôle visuel : masques cercle et squircle sur le premier plan xxxhdpi
fg = Image.open(f'{res}/mipmap-xxxhdpi/ic_launcher_foreground.png').convert('RGBA')
S = fg.width; inset = round(S*(108-72)/2/108)
crop = fg.crop((inset, inset, S-inset, S-inset))
prev = Image.new('RGB', (crop.width*2+60, crop.height+40), (90,90,90))
for i, shape in enumerate(('circle','squircle')):
    m = Image.new('L', crop.size, 0); dr = ImageDraw.Draw(m)
    if shape=='circle': dr.ellipse([0,0,crop.width-1,crop.height-1], fill=255)
    else: dr.rounded_rectangle([0,0,crop.width-1,crop.height-1], radius=crop.width//3, fill=255)
    prev.paste(crop, (20+i*(crop.width+20), 20), m)
prev.save('/tmp/icon_masks.png')
print('master sha', hashlib.sha256(open(f'{proj}/brand/master/logo-officiel-original.png','rb').read()).hexdigest())
print({n: Image.open(f'{proj}/assets/brand/{n}.png').size for n in ('logo_lockup','logo_wordmark','logo_picto')})
