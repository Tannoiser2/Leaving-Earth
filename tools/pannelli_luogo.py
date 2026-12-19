import sys, cv2, numpy as np
from PIL import Image, ImageDraw
def pannelli(path):
    im = np.array(Image.open(path).convert('RGB').resize((720, 720)))
    g = cv2.cvtColor(im, cv2.COLOR_RGB2GRAY)
    e = cv2.Canny(g, 40, 120)
    e = cv2.dilate(e, np.ones((3, 3), np.uint8))
    cs, hi = cv2.findContours(e, cv2.RETR_TREE, cv2.CHAIN_APPROX_SIMPLE)
    box = []
    for c in cs:
        x, y, w, h = cv2.boundingRect(c)
        if w > 380 and 50 < h < 230 and y > 180 and x > 40 and x + w < 690:
            area = cv2.contourArea(c)
            if area > 0.75 * w * h:
                box.append((x, y, x + w, y + h))
    # togli i doppioni (bordo interno/esterno)
    box.sort(key=lambda b: (b[1], -(b[2]-b[0])))
    out = []
    for b in box:
        dentro = any(b[0] >= o[0] - 4 and b[1] >= o[1] - 4 and b[2] <= o[2] + 4 and b[3] <= o[3] + 4 for o in out)
        if not dentro and not any(abs(b[1]-o[1]) < 25 and abs(b[3]-o[3]) < 25 for o in out):
            out.append(b)
    return out
if __name__ == '__main__':
    fs = sys.argv[2:]
    ims = []
    for f in fs:
        im = Image.open(f).convert('RGB').resize((720, 720)); d = ImageDraw.Draw(im)
        for b in pannelli(f):
            d.rectangle(b, outline=(255, 0, 0), width=4)
        ims.append(im.resize((360, 360)))
    m = Image.new('RGB', (360 * 4, 360 * ((len(ims) + 3) // 4)))
    for i, im in enumerate(ims): m.paste(im, ((i % 4) * 360, (i // 4) * 360))
    m.save(sys.argv[1])
