#!/usr/bin/env python3
"""Namlu parlamasi doku degistirme kaynaklari (assets/flash/).

Vanilla MX / tufek / tabanca / MG / susturucu parlama proxy'leri su iki dokuyu kullanir:
  a3\\data_f\\proxies\\muzzle_flash\\data\\muzzleflash_rifle_set01_front_ca.paa
  a3\\data_f\\proxies\\muzzle_flash\\data\\muzzleflash_rifle_set01_side_ca.paa
Iki varyant uretir (256x256 RGBA PNG; .paa'ya ImageToPAA / TexView ile cevrilir):
  seffaf/          : neredeyse seffaf (siyah, alfa 1/255, gozle gorunmez) -> model parlamasi gorunmez
  kucuk_kivilcim/  : seffaf zemin + birkac kucuk, yumusak turuncu-beyaz nokta
"""
import os
import numpy as np
from PIL import Image

N = 256
root = os.path.join(os.path.dirname(__file__), "..", "assets", "flash")
names = ["muzzleflash_rifle_set01_front_ca.png", "muzzleflash_rifle_set01_side_ca.png"]

def save(folder, arr, name):
    os.makedirs(os.path.join(root, folder), exist_ok=True)
    Image.fromarray(arr, "RGBA").save(os.path.join(root, folder, name))

# Tam sifir (alfa 0 + siyah) bazi donusturuculerde bos / veri uzunlugu 0 cikiyor: alfa 1/255 (gozle gorunmez) kullan
blank = np.zeros((N, N, 4), dtype=np.uint8)
blank[..., 3] = 1
for n in names:
    save("seffaf", blank, n)

yy, xx = np.mgrid[0:N, 0:N]
for i, n in enumerate(names):
    rng = np.random.default_rng(7 + i)
    a = np.zeros((N, N), dtype=np.float32)
    for _ in range(9):
        cx, cy = rng.uniform(24, N - 24, 2)
        r = rng.uniform(2.0, 3.6)
        a = np.maximum(a, np.exp(-(((xx - cx) ** 2 + (yy - cy) ** 2) / (2 * r * r))) * rng.uniform(0.7, 1.0))
    img = np.zeros((N, N, 4), dtype=np.uint8)
    img[..., 0] = 255
    img[..., 1] = (200 + 40 * a).astype(np.uint8)
    img[..., 2] = (120 + 90 * a).astype(np.uint8)
    img[..., 3] = (a * 255).astype(np.uint8)
    img[a < 0.02] = 0
    save("kucuk_kivilcim", img, n)

print("tamam:", os.path.abspath(root))
