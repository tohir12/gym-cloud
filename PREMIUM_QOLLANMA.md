# Premium tizimi — qisqa qo'llanma

## 1. Premium tizimini yoqish / o'chirish (eng oson usul)
`lib/premium/premium.dart` faylining boshidagi:

    const bool kPremiumSystemEnabled = bool.fromEnvironment('PREMIUM_SYSTEM', defaultValue: true);

- `defaultValue: true`  -> premium tizimi YOQILGAN (13 ta bo'lim qulflangan)
- `defaultValue: false` -> O'CHIRILGAN, hamma narsa hammaga ochiq, profildagi "Premium" qatori ham yashirinadi.

## 2. Qaysi bo'limlar qulflangan
`kPremiumRoutes` ro'yxati (13 / 29 bo'lim ≈ 45%): AI reja, Ovqatlanish, Tiklanish, Marshrutlar, Salomatlik, Taqqoslash,
Xronologiya, Lahzalar, Mukofotlar, Gym-pass, Joylar, O'lchovlar, Asboblar.
Bo'limni ochish uchun nomini ro'yxatdan o'chiring, qulflash uchun qo'shing.

## 3. Promokodlar
- Ilovada kodlarning o'zi emas, faqat SHA-256 hashlari bor.
- Yangi kodlar: `python3 tool/make_promo.py 50` -> chiqqan HASHLARni `kPromoHashes` ga qo'shing, KODLARni foydalanuvchilarga bering.
- `kPromoSalt` ni o'zgartirsangiz, `tool/make_promo.py` dagi SALT ni ham bir xil qiling.
- Diqqat: kodlar oflayn tekshiriladi, shuning uchun bitta kodni ko'pchilik ishlatishi mumkin. Bir martalik kod kerak bo'lsa, server kerak bo'ladi.
- Ilova ochiq kodli (GPL), shuning uchun texnik bilimli odam qulfni chetlab o'tishi mumkin. Bu ochiq kodli ilovaning tabiati.

## 4. Google bilan kirish (siz qilishingiz kerak)
1. console.cloud.google.com -> loyiha yarating -> APIs & Services -> OAuth consent screen (External) to'ldiring.
2. Credentials -> Create credentials -> OAuth client ID -> **Android**:
   - Package name: ilovaning `applicationId` si (pastga qarang)
   - SHA-1: imzolash kalitingizniki (`keytool -list -v -keystore upload.jks`). Play App Signing ishlatsangiz, Play Console -> App integrity dagi SHA-1 ni ham qo'shing.
3. Boshqa kod yozish shart emas. Kirgach ism va rasm profilga o'zi qo'yiladi.

## 5. Chiqarishdan oldin MAJBURIY
- **Paket nomini o'zgartiring:** `android/app/build.gradle.kts` da `applicationId = "com.gymmane.app"` -> masalan `uz.sizningnom.gym`. Asl ilovaning nomi/paketi bilan Play Market'da chiqish mumkin emas (taqlid hisoblanadi).
- Ilova nomini o'zgartiring (`android:label="GymMane"` -> yangi nom) va ikonkani almashtiring (`assets/icon/`).
- **Litsenziya (GPL-3.0):** kodni ochiq (public) repo'da saqlang, LICENSE va ADDITIONAL_TERMS.md ni o'chirmang. "Based on GymMane by InlitX" yozuvi About ekranida qo'shildi, olib tashlamang. Rasmlar CC BY-SA 4.0 (CREDITS.md).
- **INTERNET ruxsatnomasi endi qo'shilgan** (Google kirish uchun). Asl ilovaning "to'liq oflayn" va'dasi sizning ilovangizga tegishli emas: Play Console Data safety'da email va profil ma'lumoti (Google orqali) ko'rsatilsin, Privacy Policy'ga yozing. About ekranidagi "to'liq oflayn" matni endi to'g'ri emas, uni tahrirlang.
- Play Market uchun imzo: GitHub repo -> Settings -> Secrets -> KEYSTORE_BASE64, KEYSTORE_PASSWORD, KEY_ALIAS, KEY_PASSWORD. Keyin Actions'dan `aab-playmarket` ni yuklab, Play Console'ga qo'ying.
