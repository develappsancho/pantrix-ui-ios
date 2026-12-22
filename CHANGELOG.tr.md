# Değişiklik Günlüğü

English: [CHANGELOG.md](./CHANGELOG.md)

Pantrix UI iOS'ta nelerin değiştiği, kütüphaneyi kullanan biri için.

- **Biçim:** bu dosya [Keep a Changelog](https://keepachangelog.com/tr-TR/1.1.0/)'a, sürümler
  [Semantic Versioning](https://semver.org/lang/tr/)'e uyar.
- **Sürümler:** kütüphanenin kendi numaraları vardır. Her sürüm, Pantrix UI'ın Compose Multiplatform kütüphanesinin hangi
  sürümünün API'sini izlediğini söyler (`README.tr.md`, "Sürümler").
- **Neyin satır aldığı:** [CONTRIBUTING.tr.md](./CONTRIBUTING.tr.md#değişiklik-günlüğü) hangi değişikliğin satır aldığını
  ve satırın nasıl yazıldığını söyler.

## [Yayınlanmamış]

### Eklendi

- `PantrixTheme`, içindeki her şeye markanın renklerini, yazısını, şekillerini, gölgelerini, boşluklarını, hareketini,
  yoğunluğunu, dilini ve sözcüklerini verir; `@Environment(\.pantrixTheme)` ile okunur. `PantrixDesignPreset` bir markanın
  görünüşünü tek bir değerde tutar, `PantrixPreviewTheme` bir ekranı Xcode'un önizlemelerinde gösterir.
- Token'lar: `PantrixColors`, `PantrixPalette`, Plus Jakarta Sans ile `PantrixTypography`, `PantrixShapes`, `PantrixShadows`,
  `PantrixSpacing`, `PantrixElevation`, `PantrixIconSizes`, `PantrixMotion` ve `PantrixDensity`.
- `PantrixStrings`, kütüphanenin sözcüklerini İngilizce, Türkçe ve Arapça taşır; sayıları, tarihleri, saatleri, dosya
  boyutlarını ve listeleri her dilin yazdığı gibi yazar. `PantrixLocale` metinleri bir dilin kendi harfleriyle küçültür,
  arar ve sıralar.
- `PantrixDate`, `PantrixTime`, `PantrixTimePoint` ve `PantrixTimeRange` günleri ve anları sayar; `PantrixClock` bir ekrana
  şimdiyi verir.
- `PantrixWindow` bir pencerenin ne kadar geniş, ne kadar yüksek ve nasıl katlı olduğunu söyler; `PantrixWindowReader`,
  `PantrixFoldsReader`, `PantrixVerticalBarReader` ve `keepClearOfFolds()` ekranı ona göre yerleştirir, katlanan iPhone'da
  da.
- `PantrixIcons`, 47 simgeyi şekil olarak taşır.
- `minTouchTarget(_:)`, `focusRing(_:shape:color:width:inset:)`, `PantrixPressIndication`, `PantrixModalLayer`,
  `onShortcut(_:title:enabled:onTrigger:)` ve `numberKeyboard(decimal:withReturnKey:)`, bileşenlerde olanı bir uygulamanın
  kendi denetimlerine verir.
- `PantrixClipboard`, `PantrixHaptics`, `PantrixShareSheet`, `PantrixFilePicker` ve `PantrixFileSaver` sistemin hizmetlerinin
  yerinde durur; bir uygulama ya da test yerlerine kendininkini koyabilir.
- `PantrixAnalytics` bir kişinin bileşenlerle ne yaptığını duyar, `PantrixTestScope` ve `pantrixTestTag(_:)` onları arayüz
  testleri için adlandırır, `PantrixDiagnostics` çalışan ekrandaki düşük kontrastı, küçük dokunma alanını, eksik adı ve
  tekrarlanan etiketi bildirir.
- `PantrixTesting`, her koşuda aynı olan `PantrixTestTheme`'i ve bir testin pano, saat, dosya, titreşim ve analitik yerine
  koyduklarını taşır.
