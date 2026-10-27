from pathlib import Path
import random, math
root=Path('assets/art/mobile');root.mkdir(parents=True,exist_ok=True)
def svg(name,body):
 (root/(name+'.svg')).write_text('<svg xmlns="http://www.w3.org/2000/svg" width="480" height="520" viewBox="0 0 480 520">'+body+'</svg>',encoding='utf-8')
# Independent stain layers for the existing production garment renders.
colors={'coffee':'#8b5838','wine':'#903f58','grass':'#66854c','oil':'#a88a42','ink':'#394c7b','mud':'#7b5c43','sweat':'#c5a54b','rust':'#b36937'}
for n,(name,color) in enumerate(colors.items()):
 rng=random.Random(70+n);body=''
 # Distinct transparent soaked edges plus irregular pigment, never a target-ring icon.
 for layer in range(3):
  points=[]
  for i in range(26):
   a=i*math.tau/26;r=rng.uniform(.76,1.12)
   points.append((240+math.cos(a)*155*r,260+math.sin(a)*125*r))
  body+='<path d="M'+' L'.join('%.1f %.1f'%p for p in points)+' Z" fill="'+color+'" opacity="'+str([.10,.16,.25][layer])+'"/>'
 for i in range(32 if name in ['ink','mud','rust'] else 12):
  x=rng.uniform(95,385);y=rng.uniform(138,382);r=rng.uniform(3,16)
  body+='<ellipse cx="%.1f" cy="%.1f" rx="%.1f" ry="%.1f" fill="%s" opacity=".32"/>'%(x,y,r,r*.65,color)
 if name=='grass':
  for i in range(13):
   x=rng.randint(100,310);y=rng.randint(160,330)
   body+='<path d="M%d %d l%d -%d" stroke="%s" stroke-width="%d" stroke-linecap="round" opacity=".5"/>'%(x,y,rng.randint(40,95),rng.randint(5,40),color,rng.randint(4,10))
 svg('stain_'+name,body)
