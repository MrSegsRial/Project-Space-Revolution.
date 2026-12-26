from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
src=Path(__file__).resolve().parent
out=Image.new('RGB',(1920,840),'#151c22')
d=ImageDraw.Draw(out)
def label(x,y,text,n,color='#e4e6e6',f='Sans-Bold'):
 d.text((x,y),text,font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVu'+f+'.ttf',n),fill=color)
label(56,39,'SPACE REVOLUTION',43)
label(604,51,'WEAPONS OF ANNIHILATION',26,'#aebec6','SansMono')
label(1650,53,'v0.0.6   /   2.1',22,'#aebec6','SansMono')
for i,(title,c,size,cycle) in enumerate([('Thunderhawk','#5dcdff',5,'96 tiles     5 tiles    5,000'),('Point Breaker','#c0a0ff',9,'224 tiles   10 tiles   30,000'),('Mass Destruction','#ff826d',15,'512 tiles   22 tiles  250,000')]):
 x=i*624+52
 d.line((x,122,x+570,122),fill=c,width=4)
 label(x,143,'0'+str(i+1)+'    '+str(size)+' × '+str(size),21,c,'SansMono')
 a=Image.open(src/'previews'/(title.lower().replace(' ','-')+'.png')).resize((624,624),Image.Resampling.LANCZOS)
 out.paste(a,(x-30,104),a)
 label(x,651,title,39)
 label(x,720,'RANGE            WIDTH             DPS',18,'#95aab8','SansMono')
 label(x,756,cycle,25,c,'SansMono')
out.save(src.parent/'Arsenal-0.0.6.png')
