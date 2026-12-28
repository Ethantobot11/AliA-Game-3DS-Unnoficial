#!/usr/bin/env python3
"""Normalise the Wii U channel meta TGAs for NUSPacker / the Home Menu.

The Wii U Home Menu shows "???" and a "?" icon (and "data corrupted" when
launching) unless the meta TGAs match the layout its decoder expects:
  iconTex.tga      128x128  32-bit BGRA, bottom-left origin (descriptor 0x08)
  bootTvTex.tga    1280x720 24-bit BGR,  bottom-left origin (descriptor 0x00)
  bootDrcTex.tga   854x480  24-bit BGR,  bottom-left origin (descriptor 0x00)
  bootLogoTex.tga  170x42   32-bit BGRA, bottom-left origin (descriptor 0x08)
plus the 26-byte TGA 2.0 footer. Top-left origin TGAs (descriptor bit 0x20)
are rejected by the console (the same reason the old Deltarune-SDL WUP
showed "???" and a "?" icon).

This script converts existing uncompressed TGAs in place (drops the alpha
channel for the 24-bit boot images, flips top-left rows to bottom-left,
fixes the descriptor and appends the TGA 2.0 footer) and creates
bootLogoTex.tga from iconTex.tga if it is missing. No external deps.

Usage: fix_wup_tga.py <meta-dir>
"""
import os
import struct
import sys

FOOTER = b"\x00" * 8 + b"TRUEVISION-XFILE.\x00"


def read_tga(path):
    data = open(path, "rb").read()
    if data[-len(FOOTER):] == FOOTER:
        data = data[:-len(FOOTER)]
    if len(data) < 18:
        raise SystemExit("%s: too short for a TGA" % path)
    idlen, cmap, imgtype = data[0], data[1], data[2]
    if cmap != 0 or imgtype != 2:
        raise SystemExit("%s: expected an uncompressed true-color TGA (type 2)" % path)
    w, h, bpp, desc = struct.unpack_from("<HHBB", data, 12)
    if bpp not in (24, 32):
        raise SystemExit("%s: unsupported %d bpp" % (path, bpp))
    off = 18 + idlen
    n = w * h * (bpp // 8)
    if len(data) < off + n:
        raise SystemExit("%s: pixel data truncated" % path)
    return w, h, bpp, desc, data[off:off + n]


def to_bottom_up(w, h, bpp, desc, pixels):
    """Return rows ordered bottom-to-top (TGA bottom-left origin)."""
    if not (desc & 0x20):
        return pixels  # already bottom-left
    stride = w * (bpp // 8)
    return b"".join(pixels[y * stride:(y + 1) * stride] for y in range(h - 1, -1, -1))


def write_tga(path, w, h, bpp, pixels):
    # Bottom-left origin, 8 alpha bits for 32-bit images, none for 24-bit.
    desc = 0x08 if bpp == 32 else 0x00
    header = struct.pack("<BBBHHBHHHHBB", 0, 0, 2, 0, 0, 0, 0, 0, w, h, bpp, desc)
    assert len(header) == 18
    with open(path, "wb") as f:
        f.write(header)
        f.write(pixels)
        f.write(FOOTER)


def to_bgr(w, h, bpp, pixels):
    if bpp == 24:
        return pixels
    out = bytearray(w * h * 3)
    out[0::3] = pixels[0::4]
    out[1::3] = pixels[1::4]
    out[2::3] = pixels[2::4]
    return bytes(out)


def to_bgra(w, h, bpp, pixels):
    if bpp == 32:
        return pixels
    out = bytearray(w * h * 4)
    out[0::4] = pixels[0::3]
    out[1::4] = pixels[1::3]
    out[2::4] = pixels[2::3]
    out[3::4] = b"\xff" * (w * h)
    return bytes(out)


def scale_nearest(w, h, bpp, pixels, tw, th):
    out = bytearray(tw * th * (bpp // 8))
    for y in range(th):
        sy = min(h - 1, y * h // th)
        for x in range(tw):
            sx = min(w - 1, x * w // tw)
            si = (sy * w + sx) * (bpp // 8)
            di = (y * tw + x) * (bpp // 8)
            out[di:di + (bpp // 8)] = pixels[si:si + (bpp // 8)]
    return bytes(out)


def fix(meta_dir):
    # iconTex.tga: 128x128, 32-bit BGRA, bottom-left origin
    p = os.path.join(meta_dir, "iconTex.tga")
    w, h, bpp, desc, px = read_tga(p)
    if (w, h) != (128, 128):
        raise SystemExit("iconTex.tga: expected 128x128, got %dx%d" % (w, h))
    px = to_bottom_up(w, h, bpp, desc, px)
    icon = to_bgra(w, h, bpp, px)
    write_tga(p, 128, 128, 32, icon)
    print("fixed iconTex.tga (128x128, 32-bit, bottom-left)")

    # bootTvTex.tga: 1280x720, 24-bit BGR, bottom-left origin
    p = os.path.join(meta_dir, "bootTvTex.tga")
    w, h, bpp, desc, px = read_tga(p)
    if (w, h) != (1280, 720):
        raise SystemExit("bootTvTex.tga: expected 1280x720, got %dx%d" % (w, h))
    px = to_bottom_up(w, h, bpp, desc, px)
    write_tga(p, 1280, 720, 24, to_bgr(w, h, bpp, px))
    print("fixed bootTvTex.tga (1280x720, 24-bit, bottom-left)")

    # bootDrcTex.tga: 854x480, 24-bit BGR, bottom-left origin
    p = os.path.join(meta_dir, "bootDrcTex.tga")
    w, h, bpp, desc, px = read_tga(p)
    if (w, h) != (854, 480):
        raise SystemExit("bootDrcTex.tga: expected 854x480, got %dx%d" % (w, h))
    px = to_bottom_up(w, h, bpp, desc, px)
    write_tga(p, 854, 480, 24, to_bgr(w, h, bpp, px))
    print("fixed bootDrcTex.tga (854x480, 24-bit, bottom-left)")

    # bootLogoTex.tga: 170x42, 32-bit BGRA, bottom-left origin
    p = os.path.join(meta_dir, "bootLogoTex.tga")
    if os.path.isfile(p):
        w, h, bpp, desc, px = read_tga(p)
        if (w, h) != (170, 42):
            raise SystemExit("bootLogoTex.tga: expected 170x42, got %dx%d" % (w, h))
        px = to_bottom_up(w, h, bpp, desc, px)
        logo = to_bgra(w, h, bpp, px)
    else:
        side = 42
        small = scale_nearest(128, 128, 32, icon, side, side)
        canvas = bytearray(b"\x00\x00\x00\xff" * (170 * 42))
        x0 = (170 - side) // 2
        for y in range(side):
            row = small[y * side * 4:(y + 1) * side * 4]
            di = (y * 170 + x0) * 4
            canvas[di:di + side * 4] = row
        logo = bytes(canvas)
        print("created bootLogoTex.tga (170x42, 32-bit, bottom-left) from iconTex.tga")
    write_tga(p, 170, 42, 32, logo)
    print("fixed bootLogoTex.tga (170x42, 32-bit, bottom-left)")


def main():
    if len(sys.argv) != 2:
        raise SystemExit("usage: fix_wup_tga.py <meta-dir>")
    fix(sys.argv[1])


if __name__ == "__main__":
    main()
