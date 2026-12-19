# Texture statistics inside each prop's UV islands + UV overlay sheet. python -I fanix_tex.py <json> <tex_dir> <out_png>
import json, sys, math
from PIL import Image, ImageDraw, ImageStat
R = json.load(open(sys.argv[1])); TD = sys.argv[2]; OUT = sys.argv[3]
fam = {"UFP_Crates": ["Barrel_Rusty", "Crate_Wood_Small"], "UFP_Lights": ["Light_Cage_Wall", "Light_Cage_Wall_Glow"],
       "UFP_Pipes": ["Pipe_Valve_Wheel", "Pipe_Valve_Wheel_Handle"], "UFP_Signs": ["Sign_Danger_HighVoltage"]}
objs = {o["name"]: o for o in R["objects"]}
N = 512
def mask_for(names):
    m = Image.new("L", (N, N), 0); d = ImageDraw.Draw(m)
    for n in names:
        for t in R["uv_tris"][n]:
            d.polygon([(t[0]*N, (1-t[1])*N), (t[2]*N, (1-t[3])*N), (t[4]*N, (1-t[5])*N)], fill=255)
    return m
def srgb2lin(c): c /= 255; return c/12.92 if c <= 0.04045 else ((c+0.055)/1.055)**2.4
tiles = []
for f, names in fam.items():
    print(f"== {f}")
    for n in names:
        o = objs[n]
        print(f"  {n}: texel density {2048*math.sqrt(o['uv_area']/o['area3d_m2']):.0f} px/m @2048, {1024*math.sqrt(o['uv_area']/o['area3d_m2'])/3.571:.0f} px/stud @1024; atlas coverage {o['uv_area']*100:.2f}%")
    fm = mask_for(names); cov = sum(fm.histogram()[255:])/N/N
    print(f"  family UV coverage in this sample: {cov*100:.1f}% of atlas")
    for mp in ["BaseColor", "Normal", "Roughness", "Metallic", "AO", "Emissive"]:
        try: im = Image.open(f"{TD}/{f}_{mp}.png")
        except FileNotFoundError: continue
        full = im.mode; small = im.convert("RGBA").resize((N, N), Image.BILINEAR)
        rgb = small.convert("RGB"); st = ImageStat.Stat(rgb, fm)
        a = small.getchannel("A"); amin, amax = a.getextrema()
        line = f"  {mp:9s} {im.size[0]}x{im.size[1]} mode={full} alpha=[{amin},{amax}] mean={[round(v) for v in st.mean]} sd={[round(v) for v in st.stddev]}"
        if mp == "BaseColor":
            lum = [0.2126*srgb2lin(p[0])+0.7152*srgb2lin(p[1])+0.0722*srgb2lin(p[2]) for p, mk in zip(rgb.getdata(), fm.getdata()) if mk]
            lum.sort(); q = lambda x: lum[int(x*(len(lum)-1))]
            line += f" linLum p5/50/95={q(.05):.3f}/{q(.5):.3f}/{q(.95):.3f}"
        if mp in ("Metallic", "Roughness"):
            g = [p[0] for p, mk in zip(rgb.getdata(), fm.getdata()) if mk]; g.sort()
            line += f" p5/50/95={g[int(.05*len(g))]}/{g[len(g)//2]}/{g[int(.95*len(g))]} binary%={100*sum(1 for v in g if v<16 or v>239)/len(g):.0f}"
        if mp == "Emissive":
            line += f" lit%={100*sum(1 for p in rgb.getdata() if max(p)>20)/N/N:.2f}"
        print(line)
    # Roblox_1024 is a straight downscale?
    try:
        a = Image.open(f"{TD}/{f}_BaseColor.png").convert("RGB").resize((256, 256)); b = Image.open(f"{TD}/Roblox_1024/{f}_BaseColor.png").convert("RGB").resize((256, 256))
        print(f"  Roblox_1024 vs master mean abs diff: {sum(abs(x-y) for p, q2 in zip(a.getdata(), b.getdata()) for x, y in zip(p, q2))/256/256/3:.2f}")
    except Exception as e: print("  cmp fail", e)
    bc = Image.open(f"{TD}/{f}_BaseColor.png").convert("RGB").resize((N, N)); d = ImageDraw.Draw(bc)
    for n in names:
        for t in R["uv_tris"][n]:
            d.polygon([(t[0]*N, (1-t[1])*N), (t[2]*N, (1-t[3])*N), (t[4]*N, (1-t[5])*N)], outline=(0, 255, 255))
    d.text((6, 6), f, fill=(255, 255, 0)); tiles.append(bc)
sheet = Image.new("RGB", (N*2, N*2))
for i, t in enumerate(tiles): sheet.paste(t, ((i % 2)*N, (i//2)*N))
sheet.save(OUT); print("sheet", OUT)
