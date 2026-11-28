#!/usr/bin/env python3
"""Builds assets/geo/countries.bin: every country's outline, simplified, so the
app can tell offline which country a position is in and offer that country's
emergency number after an SOS (lib/utils/emergency_number.dart).

Source: Natural Earth, Admin 0 - Countries, 1:50m (public domain):
  https://github.com/nvkelso/natural-earth-vector/blob/master/geojson/ne_50m_admin_0_countries.geojson

Usage: python3 tool/country_shapes.py ne_50m_admin_0_countries.geojson assets/geo/countries.bin

Format (little-endian):
  b"OKCS", u8 version (1), u16 country count, then per country:
  2 ASCII bytes ISO 3166-1 alpha-2 ("XX" when Natural Earth has none),
  4 x i32 bounding box (min lat, min lon, max lat, max lon) in 1e-4 degrees,
  u16 ring count, and per ring: a varint point count, then each point as
  zig-zag varint deltas of lat and lon in 1e-4 degrees from the previous one.
Rings are tested with the even-odd rule, so holes (Lesotho inside South
Africa) need no flag.
"""
import json
import struct
import sys

TOLERANCE = 0.03  # degrees (about 3 km): well below the 25 km margin the app keeps
SCALE = 10000     # 1e-4 degrees, about 11 m


def simplify(points, tol):
    """Douglas-Peucker on [lon, lat] points, iterative."""
    if len(points) < 3:
        return points
    keep = [False] * len(points)
    keep[0] = keep[-1] = True
    stack = [(0, len(points) - 1)]
    while stack:
        a, b = stack.pop()
        ax, ay = points[a]
        bx, by = points[b]
        dx, dy = bx - ax, by - ay
        norm = (dx * dx + dy * dy) ** 0.5
        best, idx = 0.0, -1
        for i in range(a + 1, b):
            px, py = points[i]
            if norm == 0:
                d = ((px - ax) ** 2 + (py - ay) ** 2) ** 0.5
            else:
                d = abs(dy * px - dx * py + bx * ay - by * ax) / norm
            if d > best:
                best, idx = d, i
        if idx != -1 and best > tol:
            keep[idx] = True
            stack.append((a, idx))
            stack.append((idx, b))
    return [p for p, k in zip(points, keep) if k]


def varint(n, out):
    while True:
        byte = n & 0x7F
        n >>= 7
        if n:
            out.append(byte | 0x80)
        else:
            out.append(byte)
            return


def zigzag(n):
    return (n << 1) ^ (n >> 63)


def main(src, dst):
    data = json.load(open(src, encoding="utf-8"))
    countries = []
    for f in data["features"]:
        iso = f["properties"].get("ISO_A2_EH") or ""
        if len(iso) != 2 or not iso.isalpha():
            iso = "XX"
        geom = f["geometry"]
        polys = geom["coordinates"] if geom["type"] == "MultiPolygon" else [geom["coordinates"]]
        rings = []
        for poly in polys:
            for ring in poly:
                r = simplify(ring, TOLERANCE)
                if len(r) >= 4:  # closed ring: at least a triangle
                    rings.append([(round(lat * SCALE), round(lon * SCALE)) for lon, lat in r])
        if rings:
            countries.append((iso, rings))

    out = bytearray(b"OKCS")
    out += struct.pack("<BH", 1, len(countries))
    for iso, rings in countries:
        lats = [p[0] for r in rings for p in r]
        lons = [p[1] for r in rings for p in r]
        out += iso.encode("ascii")
        out += struct.pack("<iiiiH", min(lats), min(lons), max(lats), max(lons), len(rings))
        for r in rings:
            varint(len(r), out)
            plat = plon = 0
            for lat, lon in r:
                varint(zigzag(lat - plat), out)
                varint(zigzag(lon - plon), out)
                plat, plon = lat, lon
    open(dst, "wb").write(out)
    points = sum(len(r) for _, rs in countries for r in rs)
    print(f"{len(countries)} countries, {points} points, {len(out)} bytes -> {dst}")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
