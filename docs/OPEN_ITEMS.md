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
*   [x] **Bileşenler, sahibinin koyduğu boyut bütçesini aşıyor (2026-12-23).** Kapandı (2026-12-23): 74 bileşenin 4.524 KB'ı
    için sahibi bütçeyi 4.200'den 4.600, 5. aşamanın sonunda 7.000 KB'a çıkardı (2026-12-24).
*   [ ] **`PantrixCharts`'ın boyut bütçesi yok (2026-12-24).** Ölçülen: 20 grafikle 1.964 KB kod. Öneri: 2.200 KB.
    Sahibi bir sayı koyunca `check` onu da tutar (`Measure.budgets`).
*   [x] **Kütüphaneyi alan bir uygulama bileşenlerin hepsini taşıyor (2026-12-23).** Karar (sahibi, 2026-12-23): grafikler ayrı
    bir ürün olur, `PantrixCharts`; 6. aşamada yazılır ve grafik çizmeyen bir uygulama onları taşımaz. Kalan bileşenler tek
    modülde kalır. Ölçülen (74 bileşenle, sürüm derlemesi): boş uygulama 1,1 MB, dört bileşenle 5,2 MB.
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
    *   Kapsayıcılarda ve açılan pencerelerde (2026-12-23) denenmeyenler: ok tuşları, Esc, sekmeler arasında gezinme ve
        imlecin üstüne gelişi (ipucu, yan menünün rayı) yalnızca hesaplarıyla sınandı.
    *   Öneri: 13.5'in turunda, iPad'de ve sahibinin telefonunda.
*   [ ] **İskeletler iPad'de ve iPhone Duo'da yalnızca kısaca denendi (2026-12-23).**
    *   Nerede: `PantrixScaffold`, `PantrixListDetailScaffold`, `PantrixSupportingPaneScaffold`, `PantrixTwoPane`,
        `PantrixTabletopLayout`, `PantrixShowcaseScaffold`, `PantrixSidebar`.
    *   Ne: simülatörde bakılan: iPhone Duo kapalı, açık ve yarı açık (iskelet, liste ve ayrıntı); iPad Pro 11" dik ve yatay
        (iskelet, seçim listesi, oynatıcı). Bakılmayan: iPad'de bölünmüş ekran ve pencereler, masada duran Duo, menteşede bir
        katman, sağdan sola bir dilde sütunun yeri.
    *   Öneri: 13.5'in turunda.
*   [ ] **Yan bölme sayfaya geçince içindekini unutuyor (2026-12-23).**
    *   Nerede: `PantrixSupportingPaneScaffold`'un yan bölmesi, `PantrixListDetailScaffold`'un üçüncü bölmesi.
    *   Ne: pencere daralınca bölme bir sayfanın içine geçiyor ve SwiftUI onu yeni bir görünüm sayıyor; içinde yazılan bir metin
        uygulamanın durumunda değilse silinir. Ana bölme, liste ve ayrıntı bunu yapmıyor.
    *   Öneri: 13.5'te: sayfa, bölmenin yalnızca çerçevesi olur.
*   [ ] **iOS 26'dan önce, Arapça bir alanda rakam ve Latin harf soldan başlıyor (2026-12-23).**
    *   Nerede: `Sources/PantrixComponents/Inputs/Common/FieldText.swift`, `StartOfTheLayout`.
    *   Ne: sistemin metin alanı, içindeki yazının yönünü izler; ekranın yönünü izlemesi iOS 26'nın
        `multilineTextAlignment(strategy:)`'iyle istenebiliyor. Daha eski sürümlerde bir e-posta adresi ya da bir saat, sağdan
        sola bir formda alanın solunda durur.
    *   Öneri: olduğu gibi kalır; o sürümlerde iOS'un kendi alanları da böyledir.
*   [ ] **Seçici kapanınca klavye geri gelmiyor (2026-12-23).**
    *   Nerede: `PantrixDateTextField`, `PantrixTimeTextField` ve dolguluları.
    *   Ne: alana yazılırken takvim açılırsa klavye iner; takvim kapanınca odak alana kendiliğinden dönmez, kişi alana yeniden
        basar.
    *   Öneri: 13.5'in turunda, bağlı klavyeyle birlikte bakılır.
*   [ ] **Tarihlerde denenmeyenler (2026-12-23).**
    *   Nerede: `Sources/PantrixComponents/Date`.
    *   Ne: katlanan iPhone'da takvim ve Elastic seçicinin panelleri, VoiceOver'ın kendisiyle dinlemek, imlecin üstüne gelişi.
    *   Öneri: 13.5'in turunda.
*   [ ] **Kod satırlarında bir parça değil, satırın bütünü seçiliyor (2026-12-24).**
    *   Nerede: `PantrixCodeBlock`, `PantrixJsonView`, `PantrixDiffView`.
    *   Ne: SwiftUI bir metnin yalnızca bütününü seçtirir; Compose Multiplatform kütüphanesinde satırların bir parçası ya da
        birkaçı seçilebiliyor. Kopyalama düğmesi hepsini kopyalar.
    *   Bugün: parça seçmek isteyen bir ekran `PantrixCodeEditor`'ı `readOnly` ile kullanır.
    *   Öneri: olduğu gibi kalır; SwiftUI parça seçtirmeye başlarsa kendiliğinden gelir.
*   [ ] **Graf yakından bakılınca kartların yazısı yumuşuyor (2026-12-24).**
    *   Nerede: `Sources/PantrixComponents/Data/Graph/Graph.swift`, `OnTheGround`.
    *   Ne: zemin bir bütün olarak büyütülüyor; SwiftUI kartları kendi boyunda çizip resmi büyütüyor, yazı yeniden çizilmiyor.
    *   Öneri: 13.5'in turunda telefonda bakılır; rahatsız ederse kartlar durunca yakın hâliyle yeniden çizilir.
*   [ ] **Veri bileşenlerinde denenmeyenler (2026-12-24).**
    *   Nerede: `Sources/PantrixComponents/Data`.
    *   Ne: VoiceOver'ın kendisiyle dinlemek; iPad'de farenin grafı ve sütun kenarını sürüklemesi, imlecin üstüne gelişi;
        bağlı klavyenin düzenleyicideki kısayolları; iPhone Duo'da veri sayfası; bir cihazda ve sürüm derlemesiyle hız.
    *   Öneri: 13.5'in turunda.
*   [ ] **Grafiklerde denenmeyenler (2026-12-24).**
    *   Nerede: `Sources/PantrixCharts`.
    *   Ne: VoiceOver'ın kendisiyle dinlemek; bağlı klavyenin okları, artısı ve eksisi; farenin ve dokunma yüzeyinin üstüne
        gelişi, tekerleği ve sürüklemesi; iPhone Duo'da grafik sayfası; bir cihazda hız.
    *   Öneri: 13.5'in turunda.
*   [ ] **Bir grafik, çevresindeki ekran her çizildiğinde satırlarını yeniden okuyor (2026-12-24).**
    *   Nerede: `Sources/PantrixCharts/Cartesian/Chart.swift`, `body`.
    *   Ne: seriler işlevlerle okunur ve Swift'te iki işlev karşılaştırılamaz; grafik satırlarının değişmediğini bilemez.
        Compose Multiplatform kütüphanesi okuduğunu saklıyor. Bir yere bakmak, yaklaşmak ve kaymak yeniden okutmaz; yalnızca
        grafiği tutan görünümün yeniden çizilmesi okutur. Simülatörde, hata ayıklama derlemesinde 100.000 nokta 0,28
        saniyede okundu, 0,13 saniyede çizildi.
    *   Öneri: 13.5'te bir cihazda ölçülür. Gerekirse çok noktalı bir grafiğe verinin değiştiğini söyleyen bir değer verilir.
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
*   [x] **Tuşların `⇧` işareti soluk çiziliyor (2026-12-23).** Kapandı (2026-12-23, 13.4 4. aşama): işaretler sistemin yazı
    tipiyle yazılır; görüntüler yeniden kaydedildi.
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
*   [x] **`OverlayWindow` yazılmadı (2026-12-22).** Kapandı (2026-12-23, 13.4 3. aşama): `PantrixOverlayWindow`,
    `@Environment(\.pantrixOverlayWindow)` ile okunur; `foundation.adaptive` `Parity/complete.txt`'de.
*   [x] **İki sahne Compose Multiplatform kütüphanesinin görüntüsüyle karşılaştırılmıyor (2026-12-23).** Kapandı (2026-12-24,
    13.4 5. aşama): durum çubuğunun ve modal'ın sahneleri `PantrixTag` ve `PantrixListItem` ile tamamlandı, karşılaştırılıyor.

## 3. Demo

*   [ ] **Demo'nun simgesi yok (2026-12-22).** Simge kümesi boş; uygulama ana ekranda boş bir simgeyle duruyor. Öteki iki
    demo'dan ayrılan bir simge 13.6'da, sahibinin seçimiyle.

## 4. Depo

*   [ ] **GitHub'ın özel açık bildirimi, depo açılınca elle açılacak (2026-12-22).** `SECURITY.md` onu asıl kanal diye
    anlatıyor; ayar deponun Settings → Security bölümünde ve kendiliğinden açık gelmiyor.
