"""Dérive les logos d'Épargne+ depuis le master sans retoucher le motif central.
Seuls les ornements (composantes connexes touchant le bord de l'image) sont remplacés par du blanc.
Sorties : lockup complet, mot-symbole (sans slogan), pictogramme seul. Aucun redimensionnement non proportionnel."""
import sys, os, hashlib, json, numpy as np
from PIL import Image
from scipy import ndimage
src, out = sys.argv[1], sys.argv[2]
os.makedirs(out, exist_ok=True)
img = Image.open(src).convert('RGB')
a = np.asarray(img).astype(int)
H, W, _ = a.shape
d = 255*3 - a.sum(axis=2)
mask = d > 6                      # tout pixel non blanc, y compris halos
lab, n = ndimage.label(mask, structure=np.ones((3, 3)))
border = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0}
orn = np.isin(lab, list(border))
# garde-fou : les ornements ne doivent pas toucher la zone centrale du logo
cy0, cy1, cx0, cx1 = 100, 1215, 150, 1425
assert not orn[cy0:cy1, cx0+150:cx1-150].any(), 'ornement dans la zone centrale'
clean = np.asarray(img).copy()
clean[orn] = [255, 255, 255]
changed = int(orn.sum())
cl = Image.fromarray(clean)
m2 = (255*3 - clean.astype(int).sum(axis=2)) > 12   # contenu réel (halos résiduels < 12/765 ignorés)
ys, xs = np.where(m2)
bbox = (xs.min(), ys.min(), xs.max()+1, ys.max()+1)
# résidus de halo des ornements (quasi blancs) hors boîte du contenu -> blanc
outside = np.ones((H, W), bool); outside[bbox[1]:bbox[3], bbox[0]:bbox[2]] = False
residue = outside & ((255*3 - clean.astype(int).sum(axis=2)) > 0)
clean[outside] = [255, 255, 255]
orn = orn | residue
cl = Image.fromarray(clean)
def crop_pad(box, pad):
    x0, y0, x1, y1 = box
    return cl.crop((max(0, x0-pad), max(0, y0-pad), min(W, x1+pad), min(H, y1+pad)))
lock = crop_pad(bbox, 24)
lock.save(f'{out}/logo_lockup.png', optimize=True)
# mot-symbole : composantes du texte « Épargne+ » (lettres, accent, souligné, badge +, éclats),
# c.-à-d. les composantes de la bande 770..1140 qui ne prolongent pas le portefeuille (débutant au-dessus de 780).
cm = (255*3 - clean.astype(int).sum(axis=2)) > 6
labw, nw = ndimage.label(cm, structure=np.ones((3, 3)))
keep = np.zeros((H, W), bool)
for i, sl in enumerate(ndimage.find_objects(labw)):
    if sl is None: continue
    y0, y1 = sl[0].start, sl[0].stop
    if y0 >= 780 and y1 <= 1140:
        keep[sl] |= (labw[sl] == i + 1)
ys2, xs2 = np.where(keep & m2)
wm_box = (xs2.min(), ys2.min(), xs2.max()+1, ys2.max()+1)
wm = np.full_like(clean, 255); wm[keep] = clean[keep]
pad = 12
Image.fromarray(wm).crop((wm_box[0]-pad, wm_box[1]-pad, wm_box[2]+pad, wm_box[3]+pad)).save(f'{out}/logo_wordmark.png', optimize=True)
assert (wm[keep] == np.asarray(img)[keep]).all()
# pictogramme : lignes 100..880 (rayons, cible, portefeuille, ombre)
sub = m2[95:885, 380:1150]
ys3, xs3 = np.where(sub)
pic_box = (380 + xs3.min(), 95 + ys3.min(), 380 + xs3.max()+1, 95 + ys3.max()+1)
picto = crop_pad(pic_box, 8)
picto.save(f'{out}/logo_picto.png', optimize=True)
# vérification : hors ornements, chaque pixel du lockup est identique au master
assert (np.asarray(img)[~orn] == clean[~orn]).all()
info = dict(master_sha256=hashlib.sha256(open(src,'rb').read()).hexdigest(), master_size=[W,H],
            ornament_pixels_whitened=changed, bbox=list(map(int,bbox)), wordmark_box=list(map(int,wm_box)),
            picto_box=list(map(int,pic_box)), lockup=lock.size, wordmark=Image.open(f'{out}/logo_wordmark.png').size, picto=picto.size)
json.dump(info, open(f'{out}/derivation.json','w'), indent=2)
print(json.dumps(info, indent=2))
