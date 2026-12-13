# Thai Keyboard Layout (Kedmanee) for Android physical keyboards

แอปเล็กๆ ที่เพิ่ม **layout ภาษาไทยเกษมณี** ให้ **คีย์บอร์ดจริง** บน Android
(คีย์บอร์ด USB / Bluetooth หรือคีย์บอร์ดโน้ตบุ๊กที่ส่งผ่าน [scrcpy](https://github.com/Genymobile/scrcpy) `--keyboard=uhid`)

Adds a **Thai Kedmanee** layout for **physical keyboards** on Android 14+. No code, no permissions.

## ทำไมต้องมี

บาง ROM (เช่น ROM ศูนย์ของแท็บเล็ตจีนหลายรุ่น) ไม่มี layout ไทยสำหรับคีย์บอร์ดจริง
ทำให้ Settings → Physical keyboard → ไทย ไม่มี layout ให้เลือก และพิมพ์ไทยจากคีย์บอร์ดจริงไม่ได้
ส่วน Gboard ก็ไม่ได้แปลงปุ่มจากคีย์บอร์ดจริงเป็นภาษาไทยให้

## ทำงานยังไง

- **ไม่มีโค้ด** (`android:hasCode="false"`) และ **ไม่ขอสิทธิ์ใดๆ**
- แอปประกาศใน manifest ว่ามี layout คีย์บอร์ด (`android.hardware.input.action.QUERY_KEYBOARD_LAYOUTS`)
  แล้ว Android อ่านไฟล์ตาราง [`res/raw/thai_kedmanee.kcm`](res/raw/thai_kedmanee.kcm) ไปใช้เอง
- ไฟล์ `.kcm` แปลงปุ่มเป็นตัวอักษร เช่น `key D { base: 'ก'  shift: 'ฏ' }`
  และเป็น `type OVERLAY` ทับเฉพาะปุ่มตัวอักษร ปุ่ม Enter, ลูกศร และ Ctrl+C/V ยังทำงานเหมือนเดิม
- ต่างจากแอปคีย์บอร์ด (IME): แอปนี้ไม่ได้รับสิ่งที่คุณพิมพ์ เป็นแค่ตารางข้อมูลให้ระบบอ่าน

```
คีย์บอร์ดส่ง "ปุ่ม D" → Android ดูภาษา Gboard ขณะนั้น
   ├─ English → layout English (US)    → d
   └─ ไทย    → layout Thai (Kedmanee) → ก
```

## ติดตั้งและตั้งค่า

1. ติดตั้ง `thai-keyboard-layout.apk` จากหน้า [Releases](../../releases) (หรือ build เอง)
2. Settings → System → Keyboard → On-screen keyboard → **Gboard** → Languages → Add keyboard → **Thai**
3. ต่อคีย์บอร์ดจริงไว้ แล้วไปที่ Settings → System → Keyboard → **Physical keyboard** → (ชื่อคีย์บอร์ด) → **ไทย** → เลือก **Thai (Kedmanee)**
4. สลับภาษาด้วย `Ctrl+Space`

> ทดสอบแล้ว: Android 14 (Headwolf F5) + Gboard + คีย์บอร์ดผ่าน scrcpy 5.0.1 `--keyboard=uhid`
> คนที่ใช้ scrcpy ต้องใช้ `--keyboard=uhid` เพราะโหมดปกติ (`sdk`) ส่งตัวอักษรไทยไม่ได้

## Build เอง

ต้องมี Android SDK (build-tools, platform android-34+) และ JDK

```bat
build.bat
```

- ได้ไฟล์ `thai-keyboard-layout.apk`
- รันครั้งแรกจะสร้าง keystore ส่วนตัวไว้ที่ `build/local.keystore` (ไม่อยู่ใน git) ต้องเก็บไฟล์นี้ไว้ ถ้าจะอัปเดตแอปทับตัวเดิมต้องเซ็นด้วยกุญแจเดิม
- อยากแก้ตำแหน่งตัวอักษร แก้ที่ไฟล์ `res/raw/thai_kedmanee.kcm` แล้ว build ใหม่

## Release อัตโนมัติ (GitHub Actions)

APK ในหน้า Releases ถูก build และเซ็นโดย GitHub Actions ([`.github/workflows/release.yml`](.github/workflows/release.yml))
กุญแจเซ็นแอป **ไม่ได้อยู่ในโค้ด** แต่เก็บเป็น GitHub Secrets ที่เข้ารหัสไว้ (อ่านได้เฉพาะตอน workflow รัน)

| Secret | ค่า |
|---|---|
| `KEYSTORE_BASE64` | ไฟล์ keystore แปลงเป็น base64 |
| `KEYSTORE_PASSWORD` | รหัสผ่าน keystore |
| `KEY_ALIAS` | ชื่อ key ใน keystore |

ออกเวอร์ชันใหม่: `git tag v1.1 && git push origin v1.1` → Actions จะ build, เซ็น และสร้าง Release พร้อม APK ให้เอง
ทดสอบ build เฉยๆ: แท็บ Actions → Build & Release → Run workflow (ได้ APK ใน Artifacts)

Linux/macOS build เองได้ด้วย `build.sh`

## ผังปุ่ม (เกษมณี / TIS 820-2538)

| แถว | ปกติ | Shift |
|---|---|---|
| ตัวเลข | `_ ๅ / - ภ ถ ุ ึ ค ต จ ข ช` | `% + ๑ ๒ ๓ ๔ ู ฿ ๕ ๖ ๗ ๘ ๙` |
| บน | `ๆ ไ ำ พ ะ ั ี ร น ย บ ล ฃ` | `๐ " ฎ ฑ ธ ํ ๊ ณ ฯ ญ ฐ , ฅ` |
| กลาง | `ฟ ห ก ด เ ้ ่ า ส ว ง` | `ฤ ฆ ฏ โ ฌ ็ ๋ ษ ศ ซ .` |
| ล่าง | `ผ ป แ อ ิ ื ท ม ใ ฝ` | `( ) ฉ ฮ ฺ ์ ? ฒ ฬ ฦ` |

## License

MIT
