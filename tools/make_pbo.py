#!/usr/bin/env python3
"""Ham PBO paketleyici (isleme / binarize / kontrol YOK): klasordeki dosyalari oldugu gibi PBO'ya koyar.

Kullanim:  python make_pbo.py <kaynak_klasor> <cikti.pbo>
  - Kaynak klasorde $PBOPREFIX$ dosyasi varsa icindeki yol PBO onegi olur (dosyanin kendisi PBO'ya girmez).
  - Zaten binarize edilmis oyun dosyalari (paa / rvmat) icin: Mikero pboProject bunlari reddeder, bu arac olduğu gibi paketler.
  - config.cpp duz metin kalir (oyun duz config.cpp okuyabilir).
PBO bicimi: [surum girisi + ozellikler] + [dosya girisleri] + [bos giris] + [veri] + 0x00 + SHA1.
"""
import hashlib
import os
import struct
import sys

def build(src, out):
    prefix = ""
    pf = os.path.join(src, "$PBOPREFIX$")
    if os.path.isfile(pf):
        prefix = open(pf, "rb").read().decode("ascii", "ignore").strip().strip("\\")
    files = []
    for root, _dirs, names in os.walk(src):
        for n in sorted(names):
            if n == "$PBOPREFIX$":
                continue
            full = os.path.join(root, n)
            rel = os.path.relpath(full, src).replace("/", "\\")
            files.append((rel, full))
    files.sort(key=lambda t: t[0].lower())

    head = b"\x00" + struct.pack("<IIIII", 0x56657273, 0, 0, 0, 0)
    if prefix:
        head += b"prefix\x00" + prefix.encode("ascii") + b"\x00"
    head += b"\x00"

    data = b""
    for rel, full in files:
        blob = open(full, "rb").read()
        head += rel.encode("ascii") + b"\x00" + struct.pack("<IIIII", 0, len(blob), 0, 0, len(blob))
        data += blob
    head += b"\x00" + struct.pack("<IIIII", 0, 0, 0, 0, 0)

    body = head + data
    with open(out, "wb") as f:
        f.write(body + b"\x00" + hashlib.sha1(body).digest())
    print("tamam: %s (%d dosya, onek '%s', %d bayt)" % (out, len(files), prefix, len(body) + 21))

if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    build(sys.argv[1], sys.argv[2])
