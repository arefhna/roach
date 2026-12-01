# ROACH CHAOS — Godot 4 Android Prototype 0.1

Bu paket Godot 4.3 üçün hazırlanmış, əlavə model və tekstura tələb etməyən 3D prototipdir. Personaj, mətbəx, gizli şəhər, yeməklər, təqibçi və mobil idarəetmə primitive 3D obyektlərdən kodla yaradılır.

## GitHub-dan APK almaq

1. ZIP faylını telefonda çıxart.
2. GitHub-da yeni, boş repository yarat.
3. ZIP-in içindəki fayl və qovluqları repository-nin kök qovluğuna yüklə. `project.godot` birbaşa kökdə olmalıdır.
4. `.github/workflows/android.yml` faylının da yükləndiyini yoxla.
5. GitHub repository-də **Actions** bölməsinə keç.
6. `Build ROACH CHAOS Android APK` workflow-unu aç və **Run workflow** seç. `main`-ə push etdikdə də avtomatik başlayır.
7. Build bitdikdə workflow run səhifəsinin aşağısındakı **Artifacts** bölməsindən `ROACH-CHAOS-Android-APK` yüklə.
8. ZIP-i çıxart və Android-də `roach-chaos.apk` faylını quraşdır. Android soruşarsa, brauzerə/fayl menecerinə bu quraşdırma üçün icazə ver.

## Telefonla GitHub-a yükləmə

GitHub mobil saytında repository aç → **Add file** → **Upload files**. ZIP-i repository-yə sadəcə ZIP kimi yükləmək kifayət deyil: əvvəlcə çıxart və layihənin daxilindəki faylları yüklə. `.github` gizli qovluğunun da daxil olduğuna diqqət et. Əgər mobil brauzer gizli qovluğu yükləməyə imkan vermirsə, GitHub-un desktop görünüşündən və ya GitHub mobil tətbiqində brauzerdən istifadə et.

## Godot Editor-da açmaq

Godot 4.3 və ya uyğun 4.x versiyada `project.godot` faylını import et. Main scene `scenes/main.tscn`-dir. Android export üçün Godot Android export templates və SDK/JDK quraşdırılmış olmalıdır; GitHub Actions container bunları build mühitində təmin edir.

## İdarəetmə

- WASD: hərəkət
- Space: tullanmaq
- Shift: qaçmaq
- E: qarşılıqlı əlaqə üçün nəzərdə tutulmuş düymə
- Ekrandakı oxlar: mobil hərəkət
- QAÇ / TULLA: mobil düymələr
- Mavi halqa: gizli şəhər portalı

## Prototipin sərhədləri

Bu, işlək ilk prototipdir, tam istehsal versiyası deyil. Hazırda insan təqibçisi sadə məsafə əsaslı AI-dir; təsadüfi hadisələr HUD dialoqu və xaos göstəricisi ilə təqdim olunur. Animasiya, səs, saxlanılan oyun, real joystick, əlavə otaqlar və daha mürəkkəb missiyalar növbəti mərhələdə əlavə edilə bilər.

## Build haqqında

Workflow `barichello/godot-ci:4.3.0` container image-i ilə Godot 4.3 headless export edir və Android ARM64 debug APK yaradır. Release/Play Store imzalı APK üçün ayrıca keystore və export signing konfiqurasiyası lazımdır.
