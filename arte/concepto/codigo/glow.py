import sys
from PIL import Image,ImageFilter,ImageChops,ImageEnhance
for f,o in zip(sys.argv[1::2],sys.argv[2::2]):
    a=Image.open(f).convert('RGB'); s=a.resize((a.width//4,a.height//4)); hi=s.point(lambda v:max(0,int((v-215)*5)) if v>215 else 0)
    hi=ImageChops.multiply(hi,s); g=Image.blend(hi.filter(ImageFilter.GaussianBlur(a.width/320)),hi.filter(ImageFilter.GaussianBlur(a.width/80)),.5).resize(a.size,Image.BICUBIC)
    ImageEnhance.Color(ImageChops.screen(a,g.point(lambda v:int(v*.5)))).enhance(1.08).save(o)
