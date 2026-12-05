# The e-ink app's one font: Noto Serif JP (what a Japanese novel uses:
# JIS X 0208 / 0213 and cp932's kanji, kana, punctuation, Latin) with the
# Hangul of Noto Serif KR (Korean translations, and every word of the
# app: Android 4.4 has next to no Hangul of its own). TrueType outlines:
# 4.4's FreeType is safest with glyf.
#   python3 make_font.py NotoSerifJP-Regular.otf NotoSerifKR-Regular.otf out.ttf
import sys
from fontTools.ttLib import TTFont, newTable
from fontTools.pens.cu2quPen import Cu2QuPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools import subset

jp_src, kr_src, out = sys.argv[1:4]


def japanese():
    chars = set(range(0x20, 0x7F)) | set(range(0xA0, 0x180))
    chars |= set(range(0x2000, 0x2070)) | set(range(0x2100, 0x2200))   # punctuation, letterlike
    chars |= set(range(0x2190, 0x2200)) | set(range(0x2460, 0x2500))   # arrows, circled numbers
    chars |= set(range(0x2500, 0x2700))                                # boxes, shapes
    chars |= set(range(0x3000, 0x3100)) | set(range(0x31F0, 0x3200))   # CJK punctuation, kana
    chars |= set(range(0x3200, 0x3400))                                # enclosed CJK, squared
    chars |= set(range(0xFF00, 0xFFF0))                                # full/half width
    for enc in ('cp932', 'euc_jis_2004'):
        for cp in range(0x3400, 0x30000):
            try:
                chr(cp).encode(enc)
                chars.add(cp)
            except (UnicodeEncodeError, ValueError):
                pass
    return chars


HANGUL = set(range(0xAC00, 0xD7A4)) | set(range(0x3131, 0x318F)) | set(range(0x1100, 0x1200))


def cut(path, chars, features):
    font = TTFont(path)
    opts = subset.Options()
    opts.layout_features = features
    opts.name_IDs = ['*']
    opts.notdef_outline = True
    opts.hinting = False
    opts.drop_tables += ['vhea', 'vmtx', 'VORG', 'BASE']
    s = subset.Subsetter(options=opts)
    s.populate(unicodes=chars)
    s.subset(font)
    return font


def to_glyf(font):
    order = font.getGlyphOrder()
    gs = font.getGlyphSet()
    glyf = newTable('glyf')
    glyf.glyphOrder = order
    glyf.glyphs = {}
    for name in order:
        pen = TTGlyphPen(gs)
        gs[name].draw(Cu2QuPen(pen, max_err=1.0, reverse_direction=True))
        glyf.glyphs[name] = pen.glyph()
    font['glyf'] = glyf
    font['loca'] = newTable('loca')
    maxp = font['maxp']
    maxp.tableVersion = 0x00010000
    for a in ('maxZones', 'maxTwilightPoints', 'maxStorage', 'maxFunctionDefs', 'maxInstructionDefs',
              'maxStackElements', 'maxSizeOfInstructions', 'maxComponentElements', 'maxPoints',
              'maxContours', 'maxCompositePoints', 'maxCompositeContours', 'maxComponentDepth'):
        setattr(maxp, a, 0)
    maxp.maxZones = 1
    del font['CFF ']
    font['head'].glyphDataFormat = 0
    font['post'].formatType = 3.0
    font.sfntVersion = '\x00\x01\x00\x00'


jp = cut(jp_src, japanese(), ['ccmp', 'locl', 'mark', 'mkmk', 'kern', 'liga'])
kr = cut(kr_src, HANGUL, [])
to_glyf(jp)
to_glyf(kr)
# Hangul glyphs (and their advance widths) into the Japanese font, by new names.
order = jp.getGlyphOrder()
cmap_kr = kr.getBestCmap()
added = 0
for cp, name in sorted(cmap_kr.items()):
    if cp not in HANGUL:
        continue
    new = 'kr%05X' % cp
    order.append(new)
    jp['glyf'].glyphs[new] = kr['glyf'].glyphs[name]
    jp['hmtx'].metrics[new] = kr['hmtx'].metrics[name]
    added += 1
jp.setGlyphOrder(order)
jp['glyf'].glyphOrder = order
for table in jp['cmap'].tables:
    if table.isUnicode():
        for cp, name in cmap_kr.items():
            if cp in HANGUL and (table.format != 4 or cp <= 0xFFFF):
                table.cmap[cp] = 'kr%05X' % cp
jp['maxp'].numGlyphs = len(order)
name = jp['name']
for rec in name.names:
    if rec.nameID in (1, 4, 16):
        rec.string = 'LightLib Serif'
    elif rec.nameID == 6:
        rec.string = 'LightLibSerif-Regular'
jp.save(out)
print(len(order), 'glyphs,', added, 'Hangul')
