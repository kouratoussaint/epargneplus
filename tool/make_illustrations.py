"""Illustrations vectorielles originales d'Épargne+ (palette de la DA, aucun visuel copié)."""
import os, sys
out = sys.argv[1]
os.makedirs(out, exist_ok=True)

NAVY='#082C60'; ROYAL='#0059C7'; TURQ='#00BFC8'; LIME='#91D600'; GOLD='#F5B82E'; GOLD_D='#D9901A'

DEFS = f'''<defs>
<linearGradient id="gBlue" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#2F86F0"/><stop offset="1" stop-color="{ROYAL}"/></linearGradient>
<linearGradient id="gNavy" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="{ROYAL}"/><stop offset="1" stop-color="{NAVY}"/></linearGradient>
<linearGradient id="gTurq" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#3FE0E6"/><stop offset="1" stop-color="{TURQ}"/></linearGradient>
<linearGradient id="gLime" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#B5EE3A"/><stop offset="1" stop-color="#6DB800"/></linearGradient>
<linearGradient id="gGold" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFD45A"/><stop offset="1" stop-color="{GOLD_D}"/></linearGradient>
<linearGradient id="gSky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#E6F1FF"/><stop offset="1" stop-color="#F4F9FF"/></linearGradient>
<linearGradient id="gRed" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FF6B6B"/><stop offset="1" stop-color="#E03131"/></linearGradient>
<radialGradient id="gHalo" cx="0.5" cy="0.5" r="0.5"><stop offset="0" stop-color="#DDF0FF"/><stop offset="1" stop-color="#DDF0FF" stop-opacity="0"/></radialGradient>
</defs>'''

def svg(body, w=160, h=160):
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}">{DEFS}{body}</svg>'

def shadow(cx=80, cy=138, rx=52, ry=8):
    return f'<ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}" fill="{NAVY}" opacity="0.10"/>'

def halo(): return '<circle cx="80" cy="80" r="76" fill="url(#gHalo)"/>'

def leaf(x, y, s=1, flip=False):
    sx = -s if flip else s
    return (f'<g transform="translate({x},{y}) scale({sx},{s})">'
            f'<path d="M0 0 C-4 -16 6 -28 18 -30 C20 -16 12 -4 0 0Z" fill="url(#gLime)"/>'
            f'<path d="M0 0 C6 -10 10 -18 16 -27" stroke="#5A9B00" stroke-width="1.4" fill="none"/></g>')

def coins(x, y, n=3, w=26):
    parts = []
    for i in range(n):
        yy = y - i*7
        parts.append(f'<ellipse cx="{x}" cy="{yy+4}" rx="{w/2}" ry="5" fill="{GOLD_D}"/>'
                     f'<rect x="{x-w/2}" y="{yy-2}" width="{w}" height="6" fill="url(#gGold)"/>'
                     f'<ellipse cx="{x}" cy="{yy-2}" rx="{w/2}" ry="5" fill="#FFE07A" stroke="{GOLD_D}" stroke-width="0.8"/>')
    return ''.join(parts)

def sparks(x, y, color=LIME, s=1):
    return (f'<g transform="translate({x},{y}) scale({s})" stroke="{color}" stroke-width="4" stroke-linecap="round">'
            f'<line x1="0" y1="0" x2="6" y2="-10"/><line x1="12" y1="4" x2="22" y2="-2"/><line x1="-8" y1="2" x2="-14" y2="-6"/></g>')

def calendar(x, y, w=70, h=62, check=True):
    cols = ''.join(f'<rect x="{x+10+c*15}" y="{y+24+r*12}" width="10" height="8" rx="2" fill="#C9DCF5"/>' for r in range(3) for c in range(4))
    rings = ''.join(f'<rect x="{x+12+i*15}" y="{y-6}" width="5" height="14" rx="2.5" fill="{ROYAL}"/>' for i in range(4))
    chk = (f'<circle cx="{x+w-6}" cy="{y+h-6}" r="13" fill="url(#gLime)" stroke="#fff" stroke-width="3"/>'
           f'<path d="M{x+w-12} {y+h-6} l4 5 l9 -10" stroke="#fff" stroke-width="3.5" fill="none" stroke-linecap="round" stroke-linejoin="round"/>') if check else ''
    return (f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="10" fill="#fff" stroke="#D5E3F5" stroke-width="2"/>'
            f'<path d="M{x} {y+10} a10 10 0 0 1 10 -10 h{w-20} a10 10 0 0 1 10 10 v8 h-{w}z" fill="url(#gBlue)"/>'
            f'{cols}{rings}{chk}')

def target(cx, cy, r=30, arrow=True):
    a = (f'<line x1="{cx}" y1="{cy}" x2="{cx+r*0.95}" y2="{cy-r*0.95}" stroke="{ROYAL}" stroke-width="4" stroke-linecap="round"/>'
         f'<path d="M{cx+r*0.95} {cy-r*0.95} l2 -12 l8 4 z" fill="url(#gLime)"/>'
         f'<path d="M{cx+r*0.95} {cy-r*0.95} l12 -2 l-4 8 z" fill="url(#gLime)"/>') if arrow else ''
    return (f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="url(#gTurq)"/>'
            f'<circle cx="{cx}" cy="{cy}" r="{r*0.68}" fill="#fff"/>'
            f'<circle cx="{cx}" cy="{cy}" r="{r*0.45}" fill="url(#gTurq)"/>'
            f'<circle cx="{cx}" cy="{cy}" r="{r*0.18}" fill="{LIME}" stroke="#fff" stroke-width="2"/>{a}')

def bars(x, y, heights, w=12, gap=5, grad='gBlue'):
    out=[]
    for i,hh in enumerate(heights):
        out.append(f'<rect x="{x+i*(w+gap)}" y="{y-hh}" width="{w}" height="{hh}" rx="3" fill="url(#{grad})"/>')
    return ''.join(out)

def growth_arrow(x1,y1,x2,y2):
    return (f'<path d="M{x1} {y1} Q{(x1+x2)/2} {y1-4} {x2} {y2}" stroke="url(#gLime)" stroke-width="7" fill="none" stroke-linecap="round"/>'
            f'<path d="M{x2-10} {y2-2} L{x2+6} {y2-6} L{x2} {y2+10} Z" fill="#7CC400"/>')

ILL = {}
ILL['cat_house'] = svg(halo()+shadow()+leaf(30,132,1.1)+leaf(132,132,1.1,True)+
  '<rect x="40" y="70" width="80" height="64" rx="6" fill="#fff" stroke="#D5E3F5" stroke-width="2"/>'
  '<path d="M28 76 L80 34 L132 76 Z" fill="url(#gNavy)"/><path d="M28 76 L80 34 L132 76" stroke="'+ROYAL+'" stroke-width="5" fill="none" stroke-linejoin="round"/>'
  '<rect x="104" y="40" width="12" height="22" rx="2" fill="'+ROYAL+'"/>'
  '<rect x="70" y="98" width="20" height="36" rx="4" fill="url(#gTurq)"/><circle cx="86" cy="117" r="2" fill="#fff"/>'
  '<rect x="48" y="86" width="16" height="16" rx="3" fill="#BFE6FF" stroke="'+ROYAL+'" stroke-width="2"/>'
  '<rect x="96" y="86" width="16" height="16" rx="3" fill="#BFE6FF" stroke="'+ROYAL+'" stroke-width="2"/>')
ILL['cat_vehicle'] = svg(halo()+shadow(rx=60)+
  '<path d="M22 108 C22 96 30 92 40 90 L52 70 C55 65 60 62 66 62 L102 62 C108 62 113 65 117 70 L128 88 C136 90 140 96 140 104 L140 112 C140 116 137 118 134 118 L26 118 C24 118 22 116 22 112Z" fill="url(#gBlue)"/>'
  '<path d="M57 72 C58 69 61 68 64 68 L80 68 L80 88 L48 88Z" fill="#CFE9FF"/><path d="M86 68 L100 68 C104 68 107 70 109 73 L119 88 L86 88Z" fill="#CFE9FF"/>'
  '<rect x="128" y="98" width="10" height="6" rx="2" fill="#FFE07A"/><rect x="22" y="100" width="8" height="6" rx="2" fill="#FF9B9B"/>'
  '<circle cx="50" cy="118" r="15" fill="'+NAVY+'"/><circle cx="50" cy="118" r="7" fill="#D5E3F5"/>'
  '<circle cx="112" cy="118" r="15" fill="'+NAVY+'"/><circle cx="112" cy="118" r="7" fill="#D5E3F5"/>')
ILL['cat_education'] = svg(halo()+shadow()+
  '<rect x="34" y="106" width="92" height="16" rx="4" fill="url(#gTurq)"/><rect x="38" y="110" width="84" height="4" fill="#fff" opacity="0.7"/>'
  '<rect x="30" y="90" width="100" height="16" rx="4" fill="url(#gBlue)"/><rect x="34" y="94" width="92" height="4" fill="#fff" opacity="0.7"/>'
  '<rect x="36" y="122" width="88" height="14" rx="4" fill="url(#gLime)"/>'
  '<path d="M80 34 L136 56 L80 78 L24 56 Z" fill="url(#gNavy)"/><path d="M52 66 L52 82 C52 90 108 90 108 82 L108 66 L80 78Z" fill="'+NAVY+'"/>'
  '<line x1="128" y1="59" x2="128" y2="84" stroke="'+GOLD+'" stroke-width="3"/><circle cx="128" cy="88" r="5" fill="url(#gGold)"/>')
ILL['cat_travel'] = svg(halo()+shadow(cy=140,rx=40)+
  '<rect x="92" y="86" width="40" height="50" rx="8" fill="url(#gLime)"/><rect x="104" y="76" width="16" height="12" rx="4" fill="none" stroke="#5A9B00" stroke-width="4"/>'
  '<line x1="104" y1="92" x2="104" y2="130" stroke="#fff" stroke-width="3" opacity="0.6"/><line x1="120" y1="92" x2="120" y2="130" stroke="#fff" stroke-width="3" opacity="0.6"/>'
  '<g transform="rotate(-22 70 70)"><path d="M14 72 C14 66 20 64 26 64 L118 64 C130 64 138 68 138 72 C138 76 130 80 118 80 L26 80 C20 80 14 78 14 72Z" fill="#fff" stroke="#C9DCF5" stroke-width="2"/>'
  '<path d="M66 66 L44 34 L58 34 L92 66Z" fill="url(#gBlue)"/><path d="M66 78 L50 104 L62 104 L90 78Z" fill="url(#gBlue)"/>'
  '<path d="M20 66 L12 50 L22 50 L34 66Z" fill="url(#gTurq)"/>'
  + ''.join(f'<circle cx="{40+i*12}" cy="70" r="2.6" fill="{ROYAL}"/>' for i in range(7)) + '</g>')
ILL['cat_business'] = svg(halo()+shadow()+
  '<rect x="34" y="70" width="92" height="64" rx="6" fill="#fff" stroke="#D5E3F5" stroke-width="2"/>'
  '<path d="M28 52 L132 52 L136 72 L24 72Z" fill="url(#gLime)"/>'
  + ''.join(f'<path d="M{24+i*22.4} 72 a11.2 11.2 0 0 0 22.4 0" fill="{"#fff" if i%2 else "#7CC400"}" stroke="#7CC400" stroke-width="1.5"/>' for i in range(5)) +
  '<rect x="44" y="92" width="30" height="42" rx="3" fill="url(#gTurq)"/><rect x="84" y="90" width="32" height="24" rx="3" fill="#BFE6FF" stroke="'+ROYAL+'" stroke-width="2"/>'
  '<rect x="30" y="40" width="100" height="14" rx="4" fill="url(#gNavy)"/>'+leaf(28,134)+leaf(132,134,1,True))
ILL['cat_health'] = svg(halo()+shadow()+
  '<path d="M80 128 C40 100 22 80 22 60 C22 44 34 32 50 32 C62 32 72 38 80 50 C88 38 98 32 110 32 C126 32 138 44 138 60 C138 80 120 100 80 128Z" fill="url(#gRed)"/>'
  '<path d="M36 72 L58 72 L66 56 L78 92 L88 66 L94 72 L124 72" stroke="#fff" stroke-width="5" fill="none" stroke-linecap="round" stroke-linejoin="round"/>'
  '<circle cx="122" cy="110" r="20" fill="url(#gLime)" stroke="#fff" stroke-width="4"/><rect x="118" y="99" width="8" height="22" rx="2" fill="#fff"/><rect x="111" y="106" width="22" height="8" rx="2" fill="#fff"/>')
ILL['cat_family'] = svg(halo()+shadow()+
  '<circle cx="62" cy="92" r="30" fill="none" stroke="url(#gGold)" stroke-width="11"/><circle cx="98" cy="92" r="30" fill="none" stroke="url(#gGold)" stroke-width="11"/>'
  '<path d="M84 34 L98 22 L112 34 L98 52Z" fill="#9EE7FF" stroke="'+TURQ+'" stroke-width="2"/><path d="M84 34 L112 34" stroke="'+TURQ+'" stroke-width="2"/>'
  + sparks(116,26,TURQ,0.8))
ILL['cat_equipment'] = svg(halo()+shadow(rx=60)+
  '<rect x="34" y="40" width="92" height="64" rx="8" fill="url(#gNavy)"/><rect x="41" y="47" width="78" height="50" rx="4" fill="url(#gTurq)"/>'
  '<path d="M41 80 L62 64 L78 76 L96 58 L119 72 L119 97 L41 97Z" fill="#fff" opacity="0.35"/>'
  '<path d="M22 108 L138 108 L130 120 L30 120Z" fill="#C9DCF5"/><rect x="66" y="108" width="28" height="4" rx="2" fill="#9DB7DB"/>'+leaf(130,122,1,True))
ILL['cat_emergency'] = svg(halo()+shadow()+
  '<path d="M80 26 L126 42 L126 76 C126 104 106 122 80 134 C54 122 34 104 34 76 L34 42Z" fill="url(#gBlue)"/>'
  '<path d="M80 36 L116 49 L116 76 C116 98 100 113 80 123Z" fill="#fff" opacity="0.18"/>'
  '<path d="M62 80 l12 12 l26 -26" stroke="#fff" stroke-width="9" fill="none" stroke-linecap="round" stroke-linejoin="round"/>')
ILL['cat_other'] = svg(halo()+shadow()+
  '<rect x="34" y="40" width="92" height="92" rx="24" fill="url(#gSky)" stroke="#C9DCF5" stroke-width="2"/>'
  '<circle cx="56" cy="86" r="8" fill="'+ROYAL+'"/><circle cx="80" cy="86" r="8" fill="'+TURQ+'"/><circle cx="104" cy="86" r="8" fill="'+LIME+'"/>')

# Simulateur
ILL['sim_amount'] = svg(halo()+shadow()+calendar(48,36,76,70)+coins(44,126,4,30))
ILL['sim_duration'] = svg(halo()+shadow()+calendar(30,44,72,66,check=False)+target(108,92,30))
ILL['sim_capital'] = svg(halo()+shadow()+coins(40,128,3,26)+coins(72,128,5,26)+coins(104,128,7,26)+growth_arrow(26,92,128,34))
ILL['sim_banner'] = svg('<g>'+bars(98,128,[34,52,74,98],w=12,gap=4,grad='gLime')+
  '<rect x="26" y="50" width="70" height="86" rx="12" fill="url(#gBlue)" stroke="#fff" stroke-width="3"/>'
  '<rect x="36" y="60" width="50" height="18" rx="4" fill="#BFE6FF"/>'
  + ''.join(f'<rect x="{36+c*17}" y="{86+r*15}" width="13" height="10" rx="3" fill="#fff" opacity="0.9"/>' for r in range(3) for c in range(3)) +
  coins(94,132,3,26)+sparks(108,24,LIME,1)+'</g>')
# Onboarding
ILL['onb_plan'] = svg(halo()+'<circle cx="80" cy="82" r="70" fill="#EAF4FF"/>'+shadow(cy=146,rx=62)+
  target(70,70,40)+calendar(84,92,60,52)+coins(46,142,3,26)+
  '<rect x="112" y="26" width="38" height="28" rx="8" fill="#fff" stroke="#D5E3F5" stroke-width="2"/><path d="M120 46 L131 34 L142 46Z" fill="'+ROYAL+'"/><rect x="124" y="42" width="14" height="8" fill="url(#gTurq)"/>'
  + sparks(32,32,LIME,0.9), 160, 160)
ILL['onb_save'] = svg(halo()+'<circle cx="80" cy="82" r="70" fill="#EAF4FF"/>'+shadow(cy=146,rx=62)+
  bars(86,112,[30,46,62],w=12,gap=6)+growth_arrow(40,78,138,30)+
  '<rect x="50" y="78" width="56" height="62" rx="14" fill="#E8F7FF" stroke="#BFE3F5" stroke-width="3" opacity="0.95"/><rect x="54" y="70" width="48" height="12" rx="5" fill="url(#gBlue)"/>'
  + coins(78,132,5,30)+
  '<rect x="16" y="104" width="44" height="34" rx="9" fill="url(#gBlue)"/><path d="M16 112 h44" stroke="#fff" stroke-width="1.5" stroke-dasharray="4 3" opacity="0.7"/><rect x="44" y="114" width="18" height="12" rx="6" fill="url(#gTurq)"/><circle cx="52" cy="120" r="3" fill="#fff"/>'
  + sparks(132,58,LIME,0.8), 160, 160)
ILL['onb_track'] = svg(halo()+'<circle cx="80" cy="82" r="70" fill="#EAF4FF"/>'+shadow(cy=146,rx=56)+
  '<rect x="46" y="22" width="68" height="120" rx="14" fill="url(#gNavy)"/><rect x="52" y="32" width="56" height="102" rx="8" fill="#fff"/>'
  '<circle cx="80" cy="66" r="18" fill="none" stroke="#E2E8F0" stroke-width="7"/>'
  '<path d="M80 48 A18 18 0 1 1 63 72" fill="none" stroke="'+LIME+'" stroke-width="7" stroke-linecap="round"/>'
  + bars(60,124,[10,16,22,30],w=8,gap=4) +
  '<circle cx="118" cy="118" r="16" fill="url(#gLime)" stroke="#fff" stroke-width="3"/><path d="M110 118 l5 6 l10 -11" stroke="#fff" stroke-width="3.5" fill="none" stroke-linecap="round" stroke-linejoin="round"/>'
  '<rect x="112" y="28" width="28" height="28" rx="8" fill="#fff" stroke="#D5E3F5" stroke-width="2"/><path d="M120 46 h12 l-2 -3 v-5 a4 4 0 0 0 -8 0 v5z" fill="'+NAVY+'"/><circle cx="135" cy="32" r="4" fill="#E03131"/>', 160, 160)
# États
ILL['empty_projects'] = svg(halo()+shadow()+target(80,74,42)+sparks(30,38,LIME,1)+'<circle cx="126" cy="120" r="16" fill="url(#gLime)" stroke="#fff" stroke-width="3"/><rect x="123" y="111" width="6" height="18" rx="2" fill="#fff"/><rect x="117" y="117" width="18" height="6" rx="2" fill="#fff"/>')
ILL['trophy'] = svg(halo()+shadow()+
  '<path d="M50 34 L110 34 L106 82 C104 96 92 104 80 104 C68 104 56 96 54 82Z" fill="url(#gGold)"/>'
  '<path d="M50 42 C30 42 30 72 54 74" stroke="'+GOLD_D+'" stroke-width="7" fill="none"/><path d="M110 42 C130 42 130 72 106 74" stroke="'+GOLD_D+'" stroke-width="7" fill="none"/>'
  '<rect x="72" y="102" width="16" height="16" fill="'+GOLD_D+'"/><rect x="54" y="116" width="52" height="18" rx="5" fill="url(#gNavy)"/>'
  '<path d="M80 50 l6 12 l13 2 l-9 9 l2 13 l-12 -6 l-12 6 l2 -13 l-9 -9 l13 -2z" fill="#fff"/>' + sparks(118,30,LIME,1) + sparks(30,40,TURQ,0.9))
ILL['notifications_empty'] = svg(halo()+shadow()+'<path d="M80 30 C60 30 48 46 48 64 L48 92 L38 106 L122 106 L112 92 L112 64 C112 46 100 30 80 30Z" fill="url(#gBlue)"/><circle cx="80" cy="114" r="10" fill="url(#gTurq)"/><path d="M64 70 l10 10 l22 -22" stroke="#fff" stroke-width="7" fill="none" stroke-linecap="round" stroke-linejoin="round"/>')
ILL['tracking_empty'] = svg(halo()+shadow()+bars(38,128,[30,48,66,90],w=16,gap=8)+growth_arrow(30,92,130,36))

for k, v in ILL.items():
    with open(os.path.join(out, k + '.svg'), 'w') as f:
        f.write(v)
print(len(ILL), 'illustrations')
