#!/usr/bin/env python3
"""Genera fondos de pantalla estilo macOS para mocOS (degradados suaves + blobs)."""
import zlib, struct, math, os

W, H = 1920, 1200
OUT = os.path.dirname(os.path.abspath(__file__))

def png_chunk(tag, data):
    return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xffffffff)

def write_png(path, w, h, rows):
    raw = b"".join(b"\x00" + bytes(v for px in row for v in px) for row in rows)
    ihdr = struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)
    out = b"\x89PNG\r\n\x1a\n" + png_chunk(b"IHDR", ihdr) + png_chunk(b"IDAT", zlib.compress(raw, 9)) + png_chunk(b"IEND", b"")
    with open(path, "wb") as f:
        f.write(out)

def hexc(s):
    s = s.lstrip("#")
    return tuple(int(s[i:i+2], 16) for i in (0, 2, 4))

def lerp(a, b, t):
    return a + (b - a) * t

def grad(stops, t):
    t = max(0.0, min(1.0, t))
    n = len(stops) - 1
    pos = t * n
    i = int(pos)
    if i >= n:
        return stops[n][1]
    frac = pos - i
    c0 = stops[i][1]
    c1 = stops[i + 1][1]
    return tuple(int(round(lerp(c0[k], c1[k], frac))) for k in range(3))

def render(name, stops, blobs, diag=0.0):
    print(f"generando {name} ...")
    rows = []
    for y in range(H):
        row = []
        ny = y / (H - 1)
        for x in range(W):
            nx = x / (W - 1)
            t = (1.0 - diag) * ny + diag * nx
            r, g, b = grad(stops, t)
            # blobs suaves (screen-like)
            for (bx, by, rad, col, wgt) in blobs:
                d2 = (nx - bx) ** 2 + (ny - by) ** 2
                s = math.exp(-d2 / (2.0 * rad * rad))
                if s > 0.003:
                    a = s * wgt
                    r = int(r + (col[0] - r) * a)
                    g = int(g + (col[1] - g) * a)
                    b = int(b + (col[2] - b) * a)
            row.append((r, g, b))
        rows.append(row)
    write_png(os.path.join(OUT, name), W, H, rows)
    print(f"ok {name}")

# --- mocOS Light: azules suaves, lavanda, rosa tenue (profesional y suave) ---
LIGHT_STOPS = [
    (0.00, hexc("#9DB8DC")),
    (0.28, hexc("#C3D4EA")),
    (0.55, hexc("#E4DDEC")),
    (0.80, hexc("#F0DCE2")),
    (1.00, hexc("#F2E4D6")),
]
LIGHT_BLOBS = [
    (0.22, 0.20, 0.55, hexc("#EAF2FC"), 0.55),   # luz superior izquierda
    (0.80, 0.28, 0.50, hexc("#F5E8F0"), 0.45),   # rosa tenue derecha
    (0.50, 0.85, 0.60, hexc("#FBEFE2"), 0.40),   # crema inferior
    (0.15, 0.75, 0.45, hexc("#E7EFF8"), 0.35),   # azul frio abajo-izq
]

# --- mocOS Dark: azul noche, indigo, ciruela suave ---
DARK_STOPS = [
    (0.00, hexc("#141B2E")),
    (0.35, hexc("#232C4A")),
    (0.65, hexc("#2E2A4E")),
    (1.00, hexc("#3A2440")),
]
DARK_BLOBS = [
    (0.25, 0.22, 0.55, hexc("#2E3E6A"), 0.55),
    (0.78, 0.30, 0.50, hexc("#4A2E58"), 0.50),
    (0.45, 0.85, 0.60, hexc("#1E2740"), 0.45),
    (0.85, 0.80, 0.45, hexc("#3A2E4A"), 0.40),
]

render("mocos-light.png", LIGHT_STOPS, LIGHT_BLOBS, diag=0.25)
render("mocos-dark.png", DARK_STOPS, DARK_BLOBS, diag=0.25)
print("listo")
