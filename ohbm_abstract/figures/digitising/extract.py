from PIL import Image
import numpy as np, json
def curve(n, box, xmap, ymap, x_at):
    im=np.array(Image.open(f'{n}.png').convert('RGB')).astype(int)
    r,g,b=im[...,0],im[...,1],im[...,2]
    m=(r>170)&(r-g>60)&(b<110)
    x0,x1,y0,y1=box
    pts=[]
    for x in range(x0,x1+1):
        ys=np.nonzero(m[y0:y1+1,x])[0]
        if len(ys): pts.append((x,y0+np.median(ys)))
    px=np.array([p[0] for p in pts]); py=np.array([p[1] for p in pts])
    X=xmap(px); Y=ymap(py)
    return [float(np.interp(t,X,Y)) for t in x_at], (X.min(),X.max())
out={}
# BrainVoyager: 10 depth VOIs, x labels 1..10, gridlines 72.5 (1.0) step 46 px per 0.9
out['bv'],rng=curve('bv',(70,536,85,256), lambda p:1+(p-72.5)/46*0.9, lambda p:17.1-(p-91)*(8.2/158.5), list(range(1,11)))
print('bv',rng,np.round(out['bv'],2))
# FreeSurfer: 11 surfaces, box x 89..496 (1..11), y 429 (5) .. 107.5 (9.5)
out['fs'],rng=curve('fs',(90,495,109,428), lambda p:1+(p-89)/(496-89)*10, lambda p:5+(429-p)/(429-107.5)*4.5, list(range(1,12)))
print('fs',rng,np.round(out['fs'],2))
# LayNii: 10 layers, box x 93..623 (0..9), y 454 (2) .. 31 (26)
out['ln'],rng=curve('ln',(94,622,32,453), lambda p:(p-93)/(623-93)*9, lambda p:2+(454-p)/(454-31)*24, list(range(0,10)))
print('ln',rng,np.round(out['ln'],2))
json.dump(out,open('profiles.json','w'),indent=1)
