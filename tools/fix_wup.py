#!/usr/bin/env python3
"""Post-process the NUSPacker output so it installs cleanly on real hardware.

Fixes two NUSPacker quirks:

1. FST secondary header group IDs are sign extended for group IDs >= 0x8000
   (e.g. 0xFFFFD3B5 instead of 0x0000D3B5). The console expects the upper
   half to be zero, like every retail title. We patch the FST content
   (content 0), re-encrypt it and update the TMD hashes.

2. NUSspli's TMD validation rejects title.tmd files with fewer than 9 content
   records (it checks size >= sizeof(TMD) + 9 * sizeof(TMD_CONTENT)). Adding a
   meta/*.jpg (see the Makefile) makes NUSPacker emit a 9th content so the
   package installs with both WUP Installer GX2 and NUSspli. If the TMD still
   has fewer than 9 contents this script only warns.

Usage: fix_wup.py <wup_dir> [title_id_hex] [common_key_hex]
"""
import hashlib
import os
import struct
import sys

COMMON_KEY = bytes.fromhex("d7b00402659ba2abd2cb0db27fa2b656")  # Wii U retail common key
TMD_HDR = 0xB04
TMD_CONTENT_SIZE = 0x30
TMD_INFO_SIZE = 0x24

# ---------------- AES-128 (pure Python fallback) ----------------
SBOX = [0x63, 0x7c, 0x77, 0x7b, 0xf2, 0x6b, 0x6f, 0xc5, 0x30, 0x01, 0x67, 0x2b, 0xfe, 0xd7, 0xab, 0x76,
        0xca, 0x82, 0xc9, 0x7d, 0xfa, 0x59, 0x47, 0xf0, 0xad, 0xd4, 0xa2, 0xaf, 0x9c, 0xa4, 0x72, 0xc0,
        0xb7, 0xfd, 0x93, 0x26, 0x36, 0x3f, 0xf7, 0xcc, 0x34, 0xa5, 0xe5, 0xf1, 0x71, 0xd8, 0x31, 0x15,
        0x04, 0xc7, 0x23, 0xc3, 0x18, 0x96, 0x05, 0x9a, 0x07, 0x12, 0x80, 0xe2, 0xeb, 0x27, 0xb2, 0x75,
        0x09, 0x83, 0x2c, 0x1a, 0x1b, 0x6e, 0x5a, 0xa0, 0x52, 0x3b, 0xd6, 0xb3, 0x29, 0xe3, 0x2f, 0x84,
        0x53, 0xd1, 0x00, 0xed, 0x20, 0xfc, 0xb1, 0x5b, 0x6a, 0xcb, 0xbe, 0x39, 0x4a, 0x4c, 0x58, 0xcf,
        0xd0, 0xef, 0xaa, 0xfb, 0x43, 0x4d, 0x33, 0x85, 0x45, 0xf9, 0x02, 0x7f, 0x50, 0x3c, 0x9f, 0xa8,
        0x51, 0xa3, 0x40, 0x8f, 0x92, 0x9d, 0x38, 0xf5, 0xbc, 0xb6, 0xda, 0x21, 0x10, 0xff, 0xf3, 0xd2,
        0xcd, 0x0c, 0x13, 0xec, 0x5f, 0x97, 0x44, 0x17, 0xc4, 0xa7, 0x7e, 0x3d, 0x64, 0x5d, 0x19, 0x73,
        0x60, 0x81, 0x4f, 0xdc, 0x22, 0x2a, 0x90, 0x88, 0x46, 0xee, 0xb8, 0x14, 0xde, 0x5e, 0x0b, 0xdb,
        0xe0, 0x32, 0x3a, 0x0a, 0x49, 0x06, 0x24, 0x5c, 0xc2, 0xd3, 0xac, 0x62, 0x91, 0x95, 0xe4, 0x79,
        0xe7, 0xc8, 0x37, 0x6d, 0x8d, 0xd5, 0x4e, 0xa9, 0x6c, 0x56, 0xf4, 0xea, 0x65, 0x7a, 0xae, 0x08,
        0xba, 0x78, 0x25, 0x2e, 0x1c, 0xa6, 0xb4, 0xc6, 0xe8, 0xdd, 0x74, 0x1f, 0x4b, 0xbd, 0x8b, 0x8a,
        0x70, 0x3e, 0xb5, 0x66, 0x48, 0x03, 0xf6, 0x0e, 0x61, 0x35, 0x57, 0xb9, 0x86, 0xc1, 0x1d, 0x9e,
        0xe1, 0xf8, 0x98, 0x11, 0x69, 0xd9, 0x8e, 0x94, 0x9b, 0x1e, 0x87, 0xe9, 0xce, 0x55, 0x28, 0xdf,
        0x8c, 0xa1, 0x89, 0x0d, 0xbf, 0xe6, 0x42, 0x68, 0x41, 0x99, 0x2d, 0x0f, 0xb0, 0x54, 0xbb, 0x16]
INV_SBOX = [0] * 256
for _i, _v in enumerate(SBOX):
    INV_SBOX[_v] = _i


def _xtime(a):
    a <<= 1
    if a & 0x100:
        a ^= 0x11b
    return a & 0xff


def _mul(a, b):
    p = 0
    for _ in range(8):
        if b & 1:
            p ^= a
        hi = a & 0x80
        a = (a << 1) & 0xff
        if hi:
            a ^= 0x1b
        b >>= 1
    return p


def _expand(key):
    nk = len(key) // 4
    words = [list(key[4 * i:4 * i + 4]) for i in range(nk)]
    for i in range(nk, 4 * 11):
        temp = words[i - 1][:]
        if i % nk == 0:
            temp = temp[1:] + temp[:1]
            temp = [SBOX[b] for b in temp]
            temp[0] ^= [0x01, 0x02, 0x04, 0x08, 0x10, 0x20, 0x40, 0x80, 0x1b, 0x36][i // nk - 1]
        elif nk > 6 and i % nk == 4:
            temp = [SBOX[b] for b in temp]
        words.append([words[i - nk][j] ^ temp[j] for j in range(4)])
    return words


def _state_to_bytes(s):
    out = bytearray(16)
    for c in range(4):
        for r in range(4):
            out[4 * c + r] = s[r][c]
    return bytes(out)


def _bytes_to_state(b):
    return [[b[4 * c + r] for c in range(4)] for r in range(4)]


def _add_round_key(s, w, r):
    for c in range(4):
        for rr in range(4):
            s[rr][c] ^= w[4 * r + c][rr]


def _encrypt_block(w, b):
    s = _bytes_to_state(b)
    _add_round_key(s, w, 0)
    for rnd in range(1, 10):
        for rr in range(4):
            for c in range(4):
                s[rr][c] = SBOX[s[rr][c]]
        for rr in range(1, 4):
            s[rr] = s[rr][rr:] + s[rr][:rr]
        for c in range(4):
            a = [s[rr][c] for rr in range(4)]
            s[0][c] = _xtime(a[0]) ^ (_xtime(a[1]) ^ a[1]) ^ a[2] ^ a[3]
            s[1][c] = a[0] ^ _xtime(a[1]) ^ (_xtime(a[2]) ^ a[2]) ^ a[3]
            s[2][c] = a[0] ^ a[1] ^ _xtime(a[2]) ^ (_xtime(a[3]) ^ a[3])
            s[3][c] = (_xtime(a[0]) ^ a[0]) ^ a[1] ^ a[2] ^ _xtime(a[3])
        _add_round_key(s, w, rnd)
    for rr in range(4):
        for c in range(4):
            s[rr][c] = SBOX[s[rr][c]]
    for rr in range(1, 4):
        s[rr] = s[rr][rr:] + s[rr][:rr]
    _add_round_key(s, w, 10)
    return _state_to_bytes(s)


def _decrypt_block(w, b):
    s = _bytes_to_state(b)
    _add_round_key(s, w, 10)
    for rnd in range(9, 0, -1):
        for rr in range(1, 4):
            s[rr] = s[rr][-rr:] + s[rr][:-rr]
        for rr in range(4):
            for c in range(4):
                s[rr][c] = INV_SBOX[s[rr][c]]
        _add_round_key(s, w, rnd)
        for c in range(4):
            a = [s[rr][c] for rr in range(4)]
            s[0][c] = _mul(a[0], 14) ^ _mul(a[1], 11) ^ _mul(a[2], 13) ^ _mul(a[3], 9)
            s[1][c] = _mul(a[0], 9) ^ _mul(a[1], 14) ^ _mul(a[2], 11) ^ _mul(a[3], 13)
            s[2][c] = _mul(a[0], 13) ^ _mul(a[1], 9) ^ _mul(a[2], 14) ^ _mul(a[3], 11)
            s[3][c] = _mul(a[0], 11) ^ _mul(a[1], 13) ^ _mul(a[2], 9) ^ _mul(a[3], 14)
    for rr in range(1, 4):
        s[rr] = s[rr][-rr:] + s[rr][:-rr]
    for rr in range(4):
        for c in range(4):
            s[rr][c] = INV_SBOX[s[rr][c]]
    _add_round_key(s, w, 0)
    return _state_to_bytes(s)


def aes_cbc(key, iv, data, decrypt):
    try:
        from cryptography.hazmat.primitives.ciphers import Cipher, algorithms, modes
        cipher = Cipher(algorithms.AES(key), modes.CBC(iv))
        ctx = cipher.decryptor() if decrypt else cipher.encryptor()
        return ctx.update(data) + ctx.finalize()
    except Exception:
        pass
    w = _expand(key)
    out = bytearray()
    prev = iv
    for i in range(0, len(data), 16):
        block = data[i:i + 16]
        if decrypt:
            plain = _decrypt_block(w, block)
            out += bytes(a ^ b for a, b in zip(plain, prev))
            prev = block
        else:
            xored = bytes(a ^ b for a, b in zip(block, prev))
            enc = _encrypt_block(w, xored)
            out += enc
            prev = enc
    return bytes(out)


# ---------------- WUP fix ----------------
def fix(wup_dir, tid_hex=None, ck_hex=None):
    tmd_path = os.path.join(wup_dir, "title.tmd")
    tik_path = os.path.join(wup_dir, "title.tik")
    tmd = bytearray(open(tmd_path, "rb").read())
    tik = open(tik_path, "rb").read()
    num = struct.unpack_from(">H", tmd, 0x1DE)[0]
    tid = bytes.fromhex(tid_hex) if tid_hex else bytes(tmd[0x18C:0x194])
    ck = bytes.fromhex(ck_hex) if ck_hex else COMMON_KEY
    key = aes_cbc(ck, tid + bytes(8), tik[0x1BF:0x1CF], True)

    # --- patch FST secondary header group IDs ---
    c0_path = os.path.join(wup_dir, "00000000.app")
    c0 = open(c0_path, "rb").read()
    cid0, idx0, typ0, size0 = struct.unpack_from(">IHHQ", tmd, TMD_HDR)
    if (typ0 & 2) != 0:
        raise SystemExit("content 0 is hashed; refusing to patch the FST")
    if idx0 != 0:
        raise SystemExit("content 0 is not index 0")
    fst = bytearray(aes_cbc(key, bytes(16), c0, True))
    if fst[:4] != b"FST\x00":
        raise SystemExit("decrypted content 0 is not an FST (wrong key?)")
    segs = struct.unpack_from(">I", fst, 8)[0]
    patched = 0
    for i in range(segs):
        off = 0x20 + i * 0x20
        group = struct.unpack_from(">I", fst, off + 0x10)[0]
        if group & 0xFFFF0000 == 0xFFFF0000:
            struct.pack_into(">I", fst, off + 0x10, group & 0xFFFF)
            patched += 1
    if patched:
        enc = aes_cbc(key, bytes(16), bytes(fst), False)
        open(c0_path, "wb").write(enc)
        # content 0 hash: SHA1 of decrypted content padded to 0x8000
        padded = bytes(fst[:((len(fst) + 0x7FFF) // 0x8000) * 0x8000])
        tmd[TMD_HDR + 0x10:TMD_HDR + 0x30] = hashlib.sha1(padded).digest() + bytes(12)

    # --- recompute TMD hashes ---
    cmd_start = TMD_HDR
    cmd_end = TMD_HDR + num * TMD_CONTENT_SIZE
    info_start = 0x204
    info_end = TMD_HDR
    tmd[info_start + 0x04:info_start + 0x24] = hashlib.sha256(bytes(tmd[cmd_start:cmd_end])).digest()
    tmd[0x1E4:0x204] = hashlib.sha256(bytes(tmd[info_start:info_end])).digest()
    open(tmd_path, "wb").write(tmd)

    print("fix_wup: title %s, %d contents, patched %d FST group id(s), tmd %d bytes"
          % (tid.hex(), num, patched, len(tmd)))
    if num < 9:
        print("WARNING: only %d contents; NUSspli rejects TMDs with fewer than 9 contents. "
              "Add a meta/*.jpg so NUSPacker creates an extra content." % num)


def main():
    if len(sys.argv) < 2:
        raise SystemExit("usage: fix_wup.py <wup_dir> [title_id_hex] [common_key_hex]")
    fix(sys.argv[1],
        sys.argv[2] if len(sys.argv) > 2 else None,
        sys.argv[3] if len(sys.argv) > 3 else None)


if __name__ == "__main__":
    main()
