"""Recreate project-authored synthetic PNG fixtures; requires ImageMagick only for software variants."""
import math
from pathlib import Path
import struct
import subprocess
import zlib

OUT = Path(__file__).resolve().parent


def chunk(kind, data):
    return struct.pack('>I', len(data)) + kind + data + struct.pack('>I', zlib.crc32(kind + data) & 0xffffffff)


for n in range(8):
    w, h = ([(480, 270), (270, 480), (320, 320), (480, 270)] * 2)[n]
    rows = []
    for y in range(h):
        row = bytearray([0])
        for x in range(w):
            a, b = x / w, y / h
            wave = math.sin(a * 12 + n) + math.cos(b * 13 - n)
            rgb = [35 + n * 19 + 160 * a + 20 * wave,
                   40 + (7 - n) * 13 + 130 * b + 15 * wave,
                   70 + n * 10 + 110 * (1 - a) + 18 * wave]
            if abs(a - .5) < .012 or abs(b - .5) < .012 or a < .06 or b < .06 or a > .94 or b > .94:
                rgb = (240, 220, 190) if n % 2 else (35, 20, 55)
            row.extend(int(max(0, min(255, c))) for c in rgb)
        rows.append(row)
    png = (b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 2, 0, 0, 0))
           + chunk(b'IDAT', zlib.compress(b''.join(rows), 9)) + chunk(b'IEND', b''))
    source = OUT / f'synthetic-{n + 1}.png'
    source.write_bytes(png)
    subprocess.run(['magick', str(source), '-resize', '240x162^', '-gravity', 'center', '-extent', '240x162',
                    '(', '-size', '240x89', 'gradient:none-#000000d9', ')', '-gravity', 'south', '-composite',
                    '(', '+clone', '-alpha', 'extract', '-fill', 'black', '-colorize', '100', '-fill', 'white',
                    '-draw', 'roundrectangle 0,0 239,161 15,15', ')', '-alpha', 'off', '-compose', 'CopyOpacity',
                    '-composite', str(OUT / f'synthetic-{n + 1}-software.png')], check=True)
