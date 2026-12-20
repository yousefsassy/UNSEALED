"""#075B contact sheets. python sheet.py <out.jpg> <cols> <cell_w> <raw names...>; unedited captures, labels only."""
import os,sys
from PIL import Image, ImageDraw
here=os.path.dirname(os.path.abspath(__file__)); out,cols,w=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]); N=sys.argv[4:]
h=w*764//1475; rows=-(-len(N)//cols); S=Image.new("RGB",(cols*w,rows*(h+16)),(20,20,20)); d=ImageDraw.Draw(S)
for i,n in enumerate(N):
    im=Image.open(f"{here}/raw/{n}.png").convert("RGB").resize((w,h),Image.LANCZOS); x,y=i%cols*w,i//cols*(h+16); S.paste(im,(x,y+16)); d.text((x+4,y+2),n,fill=(230,230,230))
S.save(os.path.join(here,out),quality=88)
