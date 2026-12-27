# Kelime Oyunu — Android ve iOS Build Rehberi

## Ortak Özellikler
- **Uygulama Adı:** Kelime Oyunu
- **Paket / Bundle ID:** `tr.gen.devinim.kogame`
- **Test Target ID (iOS):** `tr.gen.devinim.kogame.RunnerTests`
- **Ekran Yönü:** Sadece Dikey (Portrait) — Telefon ve Tablet destekli
- **Açılış Ekranı (Splash):** Koyu tema (`#0B1221`)
- **Dil:** Türkçe (`tr`)

---

## Android Release Build

### 1. İmza Anahtarı (Keystore)
Bu projede yerel olarak oluşturulan dosyalar:
- `android/app/upload-keystore.jks`
- `android/key.properties`

> **Önemli:** Bu iki dosya `.gitignore` içinde olduğu için Git deposuna eklenmez. Şifreyi ve `.jks` dosyasını güvenli bir yerde **mutlaka yedekleyin**. Google Play'e yüklendikten sonra aynı upload key gerekir. Şablon için `android/key.properties.example` dosyasına bakabilirsiniz.

### 2. SDK Lisansları (İlk Sefer)
Eğer `flutter doctor` Android lisans uyarısı veriyorsa önce:
```bash
flutter doctor --android-licenses
```

### 3. APK ve Google Play AAB Oluşturma
```bash
flutter pub get

# Cihazlara doğrudan kurulabilir imzalı APK
flutter build apk --release

# Google Play Store yüklemesi için imzalı App Bundle (AAB)
flutter build appbundle --release
```
Çıktılar:
- `build/app/outputs/flutter-apk/app-release.apk`
- `build/app/outputs/bundle/release/app-release.aab`

### 4. Uygulanan Android Optimizasyonları
- `minSdk`: en az `21` (Android 5.0+)
- `R8` küçültme (`isMinifyEnabled = true`) ve kaynak temizleme (`isShrinkResources = true`)
- `android/app/proguard-rules.pro` ile Flutter ve `sqflite` sınıfları korunur.
- `android:windowSoftInputMode="adjustResize"` aktif.

---

## iOS Release Build (macOS + Xcode Gerekli)

> Windows üzerinde iOS `.ipa` derlemesi yapılamaz; macOS ve Xcode yüklü bir ortam gerekir.

### 1. Bağımlılıkları Kurma
```bash
flutter pub get
cd ios
pod install
cd ..
```

### 2. Signing & Team ID Ayarı
1. `ios/Runner.xcworkspace` dosyasını Xcode ile açın.
2. **Runner** target → **Signing & Capabilities** bölümünde **Automatically manage signing** seçip kendi **Apple Developer Team** hesabınızı belirleyin.
3. `ios/ExportOptions.plist` içindeki `REPLACE_WITH_APPLE_TEAM_ID` alanını kendi 10 karakterli Team ID değerinizle değiştirin.

### 3. IPA Oluşturma
```bash
flutter build ipa --release --export-options-plist=ios/ExportOptions.plist
```
Çıktı:
- `build/ios/ipa/Kelime Oyunu.ipa`

### 4. Uygulanan iOS Ayarları
- Minimum iOS sürümü: `13.0` (`IPHONEOS_DEPLOYMENT_TARGET = 13.0`, `ios/Podfile`)
- `ITSAppUsesNonExemptEncryption`: `false` (App Store Connect şifreleme sorusunu otomatik geçer)
- `CFBundleDevelopmentRegion` ve `CFBundleLocalizations`: `tr`
- `LaunchScreen.storyboard` koyu arka plan: `#0B1221`
- Telefon ve iPad için yalnızca dikey yönlendirme (`Portrait`)
