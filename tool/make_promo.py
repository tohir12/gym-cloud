#!/usr/bin/env python3
"""Promokod yaratish. Ishlatish: python3 tool/make_promo.py 20
Chiqish: kodlar (foydalanuvchilarga bering) va HASH ro'yxati
(lib/premium/premium.dart dagi kPromoHashes ichiga qo'ying).
SALT premium.dart dagi kPromoSalt bilan bir xil bo'lishi shart."""
import hashlib, secrets, sys
SALT = "gm-salt-7f3a91"
n = int(sys.argv[1]) if len(sys.argv) > 1 else 10
alphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
codes = ["-".join("".join(secrets.choice(alphabet) for _ in range(4)) for _ in range(3)) for _ in range(n)]
print("# KODLAR (foydalanuvchilarga):")
for c in codes: print(c)
print("\n# HASHLAR (premium.dart ga):")
for c in codes:
    norm = c.replace("-", "").upper()
    print("  '%s'," % hashlib.sha256(f"{SALT}:{norm}".encode()).hexdigest())
