import sys, sheet
from PIL import Image
full=sheet.SURV
sheet.sheet('crabs','sand',140,100,scale=2)
sheet.SURV=full.resize((round(full.width*17/full.height),17),Image.NEAREST)
sheet.sheet('tree','grass',260,220,scale=1)
