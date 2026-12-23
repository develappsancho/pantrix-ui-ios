# 📌 Açık Maddeler

Bu belge, geliştirme sırasında göze çarpan ama o an dokunulmayan maddeleri tutar: bir hata, bir risk, bir tutarsızlık,
yarım kalan ya da doğrulanamayan bir şey.

*   **Nasıl tutulur:** göze çarpan her madde, fark edildiği anda başlığının altına girer: nerede olduğu, ne olduğu ve
    önerilen düzeltme. Kapanan madde silinmez: işaretlenir ve ne zaman, neyle kapandığı yanına yazılır.
*   **İşaretler:** `[ ]` açık, `[x]` tamamlandı.

## 1. Yapı ve Araçlar

*   [ ] **En düşük sürüm, iOS 18, yalnızca derleniyor, denenmiyor (2026-12-22).**
    *   Nerede: `Package.swift`, `Demo/Config/Demo.xcconfig`.
    *   Ne: geliştirme makinesinde yalnızca iOS 27.3 simülatörü var. Derleyici iOS 18'de olmayan bir API'yi yakalar, ama iOS
        18'in farklı davranışını yakalamaz.
    *   Denendi (2026-12-22, 13.3): sahibi iOS 18 simülatörünü istedi, ama Xcode 27.3 onu indirmiyor. 18.0'dan 18.6'ya sekiz
        sürümün hepsi için "not available for download" dedi.
    *   Karar (sahibi, 2026-12-23): daha eski bir simülatör indirilmez; en düşük sürüm derlenerek tutulur. iOS 18 yüklü bir
        telefon ele geçerse bir tur atılır.
*   [x] **Kapsama ve paket boyutu ölçülmüyor (2026-12-22).** Kapandı (2026-12-22, 13.3): `./pantrix measure` ikisini de her
    modül için söyler. İlk sayılar: `PantrixFoundation` %89,9 kapsama, 1,08 MB kod ve 182 KB dosya; `PantrixTesting` %96,8.
*   [x] **Kapsamanın alt sınırı yok (2026-12-22).** Kapandı (2026-12-23): sahibi %88'i seçti; her modül için `check` tutar.
*   [x] **Boyutun bütçesi yok (2026-12-22).** Kapandı (2026-12-23): sahibi `PantrixFoundation` için 1.200, `PantrixComponents`
    için 1.600 KB kod koydu; `check` tutar (`Measure.budgets`). Bileşenlerinki 13.4'ün her aşamasının sonunda yeniden konur.
*   [x] **`api --update`, sırayla verilen çağrıları kıran bir değişikliği durdurmuyor (2026-12-22).** Kapandı (2026-12-22,
    13.3): eskisi gibi çağrılamayan her bildirimi adıyla söyler. Durdurmaz: 1.0.0'dan önce kırıcı değişiklik serbest.
*   [ ] **Testlerin erişilebilirlik anahtarı Apple'ın açmadığı bir işlev (2026-12-22).**
    *   Nerede: `Tests/Support/HostedView.swift`, `_AXSSetAutomationEnabled`.
    *   Ne: SwiftUI ağacı ancak bir ekran okuyucu ya da otomasyon aracı isterse kuruyor. Anahtar yalnızca test kodunda, iş
        bitince eski hâline dönüyor. iOS'un bir sürümü onu kaldırırsa testler `Missing.automation` ile düşer.
    *   Öneri: düşerse bileşen testleri XCUITest'e geçer; o yavaştır ama Apple'ın açık yoludur.

*   [ ] **Klavye, sürükleyip bırakma ve titreşim denenmedi (2026-12-22).**
    *   Nerede: `onShortcut`, `onPaste`, `fileDropTarget`, `PantrixSystemHaptics`.
    *   Ne: simülatörde denendi: paylaşma, dosya ve fotoğraf seçme, dosya kaydetme, kopyalama. Bağlı bir klavyenin tuşları,
        iPad'de iki uygulama arasında sürüklenen bir dosya ve titreşimin kendisi denenmedi; bir testin içinden de
        gönderilemiyorlar.
    *   Bileşenlerle birlikte (2026-12-23): seçimlerin ok tuşları, odak halkası, imlecin üstüne gelişi ve dosya bırakma alanı da
        yalnızca hesaplarıyla sınandı.
    *   Metin alanlarında (2026-12-23) denenmeyenler: harfleri birleştirerek yazılan diller (Japonca, Çince), dikte, iOS'un parola
        doldurması ve `⌘↩`. Bağlı klavyenin harfleri ve Enter'ı simülatörde denendi.
    *   Öneri: 13.5'in turunda, iPad'de ve sahibinin telefonunda.
*   [ ] **Büyük başlıkların satır aralığı iOS 26'dan önce daha geniş (2026-12-22).**
    *   Nerede: `Sources/PantrixFoundation/Typography/PantrixTextStyle.swift`, `LineHeight`.
    *   Ne: `display` ve `headline`'ın satırı, yazı tipinin kendi satırından alçak (36/42, 28/34). SwiftUI satırları
        ancak iOS 26'nın `lineHeight(_:)`'ıyla yaklaştırıyor. Daha eski sürümlerde tek satırlık başlık doğru yükseklikte
        durur, iki satırlık bir başlığın satırları 3,4 ve 1,3 nokta daha açık olur.
    *   Öneri: olduğu gibi kalır; en düşük sürüm iOS 26'ya çıkınca kendiliğinden kapanır.
*   [ ] **Gösterilip yeniden gizlenen şifre, sonraki ilk harfte siliniyor (2026-12-23).**
    *   Nerede: `PantrixSecureTextField`, `PantrixFilledSecureTextField`.
    *   Ne: iOS'un kendi davranışı: gizli bir şifre alanı odağı alınca ilk harfte eskisini siler. Göz düğmesi alanı değiştirip
        odağı geri verdiği için bu orada da oluyor. Compose Multiplatform kütüphanesinde silinmiyor.
    *   Öneri: olduğu gibi kalır; iOS'ta kişi her şifre alanında bunu görür.

## 2. Eşitlik

*   [x] **Ekran görüntüleri kaydedilmiyor ve karşılaştırılmıyor (2026-12-22).** Kapandı (2026-12-23, 13.4 1. aşama):
    `./pantrix screenshots`, ve testlerin içinde `ScreenshotTests`. Pay: yükseklikte 6 nokta, farklı çizilen piksel binde 5.
*   [ ] **Tuşların `⇧` işareti soluk çiziliyor (2026-12-23).**
    *   Nerede: `PantrixKeycaps`; Compose Multiplatform kütüphanesinde de aynı.
    *   Ne: yazı tipimizin `⇧` harfi çok ince; `⌘` ve harflerin yanında soluk kalıyor.
    *   Öneri: iki kütüphanede birlikte: işaretler sistemin yazı tipiyle yazılır.
*   [x] **Token'ları ve sözcükleri karşılaştıran testler yok (2026-12-22).** Kapandı (2026-12-22, 13.3): `TokenTests` ve
    `LanguageTests`, `Parity/`'deki iki dosyayla değer değer karşılaştırır.
*   [ ] **`PantrixTimeWords`'ün sözcükleri `words.json`'da yok (2026-12-22).**
    *   Nerede: `Tools/Sources/PantrixTools/Parity/KotlinWords.swift`.
    *   Ne: okuyucu `PantrixStrings.kt`'yi okuyor; `timeWords` alanının değeri başka bir sınıfın paketi, `parity follow` onu
        "not words" diye söylüyor.
    *   Bugün: `TimeWordsTests` aynı cümleleri elle sabitliyor (2026-12-22, 13.3); öteki kütüphanede bir cümle değişirse
        denetim bunu söylemez.
    *   Öneri: `parity follow`, `PantrixTimeWords.kt`'nin özetini de yazar; özet değişince elle bakılır.
*   [x] **Test yardımcılarının üç alıcısının Swift'teki karşılığı belli değil (2026-12-22).** Kapandı (2026-12-22, 13.3):
    SwiftUI'da ekrandaki bir şeyi bulan XCUITest'tir. `hasPantrixTag` ona bir koşul verir, `pantrixTags` bir ekranın
    etiketlerini süzer, `PantrixFindings.settled()` bulguları okur; gerisi `Parity/known-differences.txt`'de.
*   [ ] **`OverlayWindow` yazılmadı (2026-12-22).**
    *   Nerede: `com.pantrixui.foundation.adaptive`, Kotlin'de altı bildirim.
    *   Ne: açılan bir pencerenin durduğu yeri ve katlanma çizgisini söyler. Neye benzeyeceği, açılan pencerelerin SwiftUI'da
        hangi katmanda çizileceğine bağlı, o da denenmedi.
    *   Öneri: 13.4'ün 3. aşamasının başında, katmanla birlikte. O güne kadar `foundation.adaptive`,
        `Parity/complete.txt`'de yok.

## 3. Demo

*   [ ] **Demo'nun simgesi yok (2026-12-22).** Simge kümesi boş; uygulama ana ekranda boş bir simgeyle duruyor. Öteki iki
    demo'dan ayrılan bir simge 13.6'da, sahibinin seçimiyle.

## 4. Depo

*   [ ] **GitHub'ın özel açık bildirimi, depo açılınca elle açılacak (2026-12-22).** `SECURITY.md` onu asıl kanal diye
    anlatıyor; ayar deponun Settings → Security bölümünde ve kendiliğinden açık gelmiyor.
