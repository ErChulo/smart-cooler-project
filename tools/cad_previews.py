"""Draw planning previews of the default SCAD dimensions, without OpenSCAD.

These independent illustrations are not CAD renders. Update them when SCAD changes.
Requires matplotlib and numpy.
"""
from pathlib import Path
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection

OUT = Path('cad/previews')
OUT.mkdir(parents=True, exist_ok=True)

def box(ax, origin, size, color, alpha=1):
    x,y,z=origin; a,b,c=size
    p=np.array([[x,y,z],[x+a,y,z],[x+a,y+b,z],[x,y+b,z],
                [x,y,z+c],[x+a,y,z+c],[x+a,y+b,z+c],[x,y+b,z+c]])
    faces=[[p[j] for j in ids] for ids in [(0,1,2,3),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)]]
    ax.add_collection3d(Poly3DCollection(faces,facecolors=color,edgecolors='#52616a', linewidths=.3,alpha=alpha))

def figure(title, sub):
    fig=plt.figure(figsize=(11,8),facecolor='white')
    fig.suptitle(title,fontsize=19,fontweight='bold',y=.96)
    fig.text(.5,.90,sub,ha='center',fontsize=10,color='#465c68')
    ax=fig.add_subplot(111,projection='3d')
    ax.set_xlabel('Width X (mm)'); ax.set_ylabel('Depth Y (mm)'); ax.set_zlabel('Height Z (mm)')
    fig.text(.5,.025,'PLANNING PREVIEW — NOT FOR FABRICATION',ha='center',fontsize=10,color='#9c4e34',weight='bold')
    return fig,ax

def save(fig,name):
    fig.savefig(OUT/name,dpi=150,bbox_inches='tight'); plt.close(fig)

# The front is at Y = depth, as in cooler.scad. The front panels are omitted
# in this illustration so the assumed shelf positions are visible.
w,d,h=78.2*25.4,29.9*25.4,78.7*25.4
wall,base,top=40,150,120
fig,ax=figure('Vortex VA-3GDR-B — planning envelope','Outside: 1986.3 × 759.5 × 1999.0 mm (W × D × H) · Four shelf levels are assumptions')
box(ax,(0,0,0),(w,d,base),'#333f48')
box(ax,(0,0,h-top),(w,d,top),'#333f48')
box(ax,(0,0,base),(wall,d,h-base-top),'#455560')
box(ax,(w-wall,0,base),(wall,d,h-base-top),'#455560')
box(ax,(wall,0,base),(w-2*wall,wall,h-base-top),'#d7e1e5')
for i in range(4):
    box(ax,(wall,wall,base+(i+1)*(h-base-top)/5),(w-2*wall,d-2*wall,5),'#84959d')
for x in [w/3,2*w/3]: box(ax,(x-5,d-5,base),(10,4,h-base-top),'#33728a',.8)
ax.set(xlim=(0,w),ylim=(0,d),zlim=(0,h)); ax.set_box_aspect((w,d,h)); ax.view_init(19, -63)
save(fig,'cooler.png')

w,d,ring=27.9*25.4,27*25.4,3.25*25.4
floor=.3*25.4
fig,ax=figure('Visi-Slide 20 oz — simplified glide','Nine lanes · Outside: 708.7 × 685.8 mm · Front ring: 82.6 mm high')
box(ax,(0,0,0),(w,d,floor),'#8fb4c5',.7)
for i in range(10): box(ax,(i*w/9,0,floor),(1,d,ring-floor),'#6c9fb2',.45)
box(ax,(0,d-3,0),(w,3,ring),'#49869e',.6)
ax.set(xlim=(0,w),ylim=(0,d),zlim=(0,ring*2)); ax.set_box_aspect((w,d,ring*2)); ax.view_init(30,-55)
save(fig,'glide.png')

fig,ax=figure('Generic sensor bracket — test plate','45 × 30 × 4 mm · Assumed 25 mm hole pitch · Measure the board before printing')
# Plot the top as a gridded surface with actual through-hole and slot openings.
x=np.linspace(0,45,451); y=np.linspace(0,30,301); X,Y=np.meshgrid(x,y)
mask=np.ones(X.shape,dtype=bool)
for cx in (10,35): mask &= ((X-cx)**2+(Y-15)**2 > (3.2/2)**2)
for cx in (4,41):
    disty=np.maximum(np.abs(Y-15)-(14-5)/2,0)
    mask &= ((X-cx)**2+disty**2 > (5/2)**2)
Z=np.where(mask,4,np.nan)
ax.plot_surface(X,Y,Z,color='#638fa0',linewidth=0,antialiased=False,rstride=2,cstride=2,shade=True)
ax.set(xlim=(0,45),ylim=(0,30),zlim=(0,8)); ax.set_box_aspect((45,30,8)); ax.view_init(52,-60)
save(fig,'sensor_bracket.png')
print('Created three planning previews in cad/previews/.')
