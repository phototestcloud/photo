# Photo Studio Security Hardening

Энэ репогийн одоогийн бүтэц дээр тулгуурлаад хамгийн түрүүнд хийх security ажлуудыг доор жагсаав.

## Шууд зассан зүйл

- Android дээр screenshot болон screen recording-ийг `FLAG_SECURE` ашиглан хаасан.
- Android app backup болон cleartext HTTP-г хаасан.
- iOS app switcher дээр blur overlay нэмсэн.
- Admin access-ийг Firebase custom claim (`admin=true`) ашиглахаар чангалсан.
- Chat image path-ийг `chat_images/{conversationId}/...` болгож storage rules-тэй нийцүүлсэн.
- User chat conversation document-ийг message-ээс өмнө үүсгэдэг болгосон.

## Critical

### 1. Admin эрхийг Firestore document-оор бүү итгэ

Production орчинд admin access нь зөвхөн Firebase custom claim-ээр ажиллах ёстой.

- Claim: `admin=true`
- Public admin lookup collection: `admin_directory/{uid}`
- Жишээ document:

```json
{
  "active": true,
  "name": "Studio Admin",
  "createdAt": "<server timestamp>"
}
```

### 2. Firebase rules заавал deploy хий

Энэ репод бэлдсэн template:

- `security/firebase/firestore.rules`
- `security/firebase/storage.rules`

Эдгээрийг deploy хийхгүй бол client код ганцаараа аюулгүй болгохгүй.

### 3. Android release одоогоор debug key-ээр sign хийгдэж байна

`android/app/build.gradle.kts` файлд release build нь debug signing config ашиглаж байна. Энэ нь production-д зөвшөөрөхгүй тохиргоо.

Хийх зүйл:

- private keystore үүсгэх
- release signing config тусад нь тохируулах
- Play App Signing ашиглах

## High Risk Architecture Issue

### Supabase storage одоогийн байдлаар бүрэн secure биш

Апп Firebase Auth ашиглаж байгаа мөртлөө Supabase storage-д anon key-ээр шууд upload/download хийж байна. Энэ загварт:

- bucket public байвал зураг URL тарах эрсдэлтэй
- bucket private бол user identity Supabase талд баталгаажаагүй учраас path-based хамгаалалт хангалтгүй
- `getPublicUrl()` ашиглаж байгаа хэсгүүд privacy-г сулруулж байна

Secure болгох 2 зөв зам байна:

1. Supabase Auth руу бүрэн шилжээд private bucket + RLS policy ашиглах
2. Firebase Auth хэвээр үлдээгээд upload/download-ийг secure backend буюу signed URL service-аар дамжуулах

Хэрэв танай зорилго "маш сайн security" бол public Supabase URL загварыг production-д ашиглахгүй.

## Rollout Checklist

1. Firebase admin user бүрт `admin=true` custom claim оноох.
2. `admin_directory/{uid}` document үүсгээд `active=true` болгох.
3. Firestore болон Storage rules-ээ deploy хийх.
4. Supabase public bucket болон public URL ашиглалтаа зогсоох.
5. Release build-ээ private signing key-ээр sign хийх.
6. `flutter build appbundle --obfuscate --split-debug-info=build/symbols` ашиглаж release гаргах.
7. Firebase App Check, monitoring, audit log-оо идэвхжүүлэх.

## Notes

- Debug mode дээр хуучин `users.role == "admin"` fallback үлдээсэн. Энэ нь зөвхөн local хөгжүүлэлтэд зориулагдсан.
- Production орчинд custom claim байхгүй admin user admin page руу нэвтрэхгүй.
