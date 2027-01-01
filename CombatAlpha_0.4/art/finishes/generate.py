"""Seamless 512px painted-metal studies, sampled on a periodic UV domain."""
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw
root = Path(__file__).resolve().parent
v,u = np.mgrid[0:512,0:512] / 512
x,y = 2*np.pi*u,2*np.pi*v
warp = .45*np.sin(2*x+y)+.24*np.cos(3*y-x)+.13*np.sin(4*x-2*y)
vein = np.abs(np.sin(3*x+2*y+4*warp))
grain = .5+.5*np.cos(128*x+np.sin(8*y))
facet = np.abs(np.cos(6*x+4*y)*np.sin(5*y-x))
rng = np.random.default_rng(731)
stars = (rng.random(u.shape)>.997)*rng.random(u.shape)
weave = np.where((np.floor(32*u)+np.floor(32*v))%2, np.cos(64*x),np.cos(64*y))
recipes = [
 ("Carbon", (11,15,19),(60,66,73),.5+.35*weave+.15*np.cos(32*x)*np.cos(32*y)),
 ("Damascus",(22,25,33),(102,108,124),(.5+.5*np.cos(19*(x+y)+14*warp))**3),
 ("Crimson",(68,12,24),(193,52,69),.25+.34*grain+.21*np.cos(y-x)),
 ("Engraved",(93,59,25),(231,186,93),.3+.65*np.exp(-16*vein)+.05*grain),
 ("Iridescent",(37,148,158),(130,68,174),.5+.5*np.sin(x+y+2*warp)),
 ("Obsidian",(14,13,22),(75,62,90),facet**2),
 ("Galaxy",(18,19,41),(143,103,175),.48*np.exp(-4*vein)+stars),
 ("Frost",(102,151,171),(222,241,244),.35*facet+.65*np.exp(-12*vein)),
 ("Molten",(52,25,27),(246,134,53),np.exp(-7*vein)),
 ("Sovereign",(24,23,31),(208,170,82),np.maximum(np.exp(-30*np.abs(np.sin(3*x+3*y))),np.exp(-36*np.abs(np.sin(3*x-3*y))))*.9+.1*facet),
]
sheet = Image.new("RGB",(640,280),(24,26,31))
for i,(name,lo,hi,field) in enumerate(recipes):
    f=np.clip(field,0,1)
    rgb=np.asarray(lo)+(np.asarray(hi)-lo)*f[:,:,None]
    im=Image.fromarray(np.uint8(rgb))
    im.save(root/(name+".png"))
    rough=np.uint8(70+65*(1-f)+12*grain)
    Image.fromarray(rough).save(root/(name+"_rough.png"))
    pos=(i%5*128,i//5*140)
    sheet.paste(im.resize((128,112)),pos)
    ImageDraw.Draw(sheet).text((pos[0]+5,pos[1]+117),name,fill="white")
sheet.save(root/"swatches.jpg")
