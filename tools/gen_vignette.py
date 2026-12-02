#!/usr/bin/env python3
"""Vignette dokusu (addons/main/data/vignette_ca.png): siyah, kenarlarda opak, merkeze dogru yumusakca sifirlanan alfa.

Kullanim:  python3 tools/gen_vignette.py        (Pillow + numpy gerekir)

Profil, eski halka / katman vignette'iyle ayni: kenardan icerye derinlik genislikte %20, yukseklikte %32; her eksende
yumusak gecis a(t) = (1 - t)^2 (1 + 2t) (t = derinlik 0..1); iki eksen alfa-birlesimiyle (1 - (1 - ax)(1 - ay)) birlestirilir,
yani koseler dogal olarak daha koyudur. Oyunda tek bir RscPicture ile cizilir; siddet ctrlSetFade ile ayarlanir.
Banding olmasin diye +/- yarim kademe titresim (dither) eklenir. 512 x 512 (2'nin kuvveti, _ca = renk + alfa).
"""
import numpy as np
from PIL import Image

N = 512
x = (np.arange(N) + 0.5) / N
xx, yy = np.meshgrid(x, x)

u = np.clip(np.minimum(xx, 1 - xx) / 0.20, 0, 1)
v = np.clip(np.minimum(yy, 1 - yy) / 0.32, 0, 1)


def profile(t):
    return ((1 - t) ** 2) * (1 + 2 * t)


alpha = 1 - (1 - profile(u)) * (1 - profile(v))

rng = np.random.default_rng(7)
alpha = np.clip(alpha * 255 + rng.uniform(-0.5, 0.5, alpha.shape), 0, 255).round().astype(np.uint8)

rgba = np.zeros((N, N, 4), dtype=np.uint8)
rgba[..., 3] = alpha

Image.fromarray(rgba, "RGBA").save("addons/main/data/vignette_ca.png", optimize=True)
print("yazildi: addons/main/data/vignette_ca.png", alpha.min(), alpha.max())
