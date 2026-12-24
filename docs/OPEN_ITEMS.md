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
*   [x] **`PantrixCharts`'ın boyut bütçesi yok (2026-12-24).** Kapandı (2026-12-24): 20 grafiğin 1.964 KB'ı için sahibi
    2.200 KB koydu; `check` tutar.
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

*   [x] **Klavye, sürükleyip bırakma ve titreşim denenmedi (2026-12-22).** Kapandı (2026-12-24, 13.5): kısayollar, bir
    alandaki tuşlar, imlecin üstüne gelişi, tekerlek ve fareyle sürükleme `UITests`'te gerçekten gönderiliyor; takvim, saat,
    grafik ve ağaçta oklar klavyesi bağlı bir iPad mini simülatöründe elle denendi. Kalanlar "13.5'te denenmeyenler"de.
*   [x] **İskeletler iPad'de ve iPhone Duo'da yalnızca kısaca denendi (2026-12-23).** Kapandı (2026-12-24, 13.5): iPad mini'de
    küçültülen pencere, iPhone Duo kapalı, açık ve masada duran hâlde gezildi. Bulunan ve düzeltilen: küçük bir pencerede
    geri düğmesi iPadOS'un pencere düğmelerinin altında kalıyordu.
*   [x] **Yan bölme sayfaya geçince içindekini unutuyor (2026-12-23).** Kapandı (2026-12-24, 13.5): Compose Multiplatform
    kütüphanesinde de öyle; bölmede yazılanın ekranın durumunda tutulması gerektiği `supporting`'in belgesinde yazıyor.
*   [ ] **iOS 26'dan önce, Arapça bir alanda rakam ve Latin harf soldan başlıyor (2026-12-23).**
    *   Nerede: `Sources/PantrixComponents/Inputs/Common/FieldText.swift`, `StartOfTheLayout`.
    *   Ne: sistemin metin alanı, içindeki yazının yönünü izler; ekranın yönünü izlemesi iOS 26'nın
        `multilineTextAlignment(strategy:)`'iyle istenebiliyor. Daha eski sürümlerde bir e-posta adresi ya da bir saat, sağdan
        sola bir formda alanın solunda durur.
    *   Öneri: olduğu gibi kalır; o sürümlerde iOS'un kendi alanları da böyledir.
*   [x] **Seçici kapanınca klavye geri gelmiyor (2026-12-23).** Kapandı (2026-12-24, 13.5): `⌥↓` ile açılan seçici
    kapanınca odak alana döner; parmakla açılanda dönmez, çünkü ekran klavyesi bakılanı örterdi. Bunu denerken `⌥↓`'nun hiç
    çalışmadığı görüldü: sistemin alanı o tuşu kendisi alıyordu.
*   [x] **Tarihlerde denenmeyenler (2026-12-23).** Kapandı (2026-12-24, 13.5): takvim katlanan iPhone'da gezildi ve
    VoiceOver'la dinlendi. Kalanlar "13.5'te denenmeyenler"de.
*   [ ] **Kod satırlarında bir parça değil, satırın bütünü seçiliyor (2026-12-24).**
    *   Nerede: `PantrixCodeBlock`, `PantrixJsonView`, `PantrixDiffView`.
    *   Ne: SwiftUI bir metnin yalnızca bütününü seçtirir; Compose Multiplatform kütüphanesinde satırların bir parçası ya da
        birkaçı seçilebiliyor. Kopyalama düğmesi hepsini kopyalar.
    *   Bugün: parça seçmek isteyen bir ekran `PantrixCodeEditor`'ı `readOnly` ile kullanır.
    *   Öneri: olduğu gibi kalır; SwiftUI parça seçtirmeye başlarsa kendiliğinden gelir.
*   [ ] **Graf yakından bakılınca kartların yazısı yumuşuyor (2026-12-24).**
    *   Nerede: `Sources/PantrixComponents/Data/Graph/Graph.swift`, `OnTheGround`.
    *   Ne: zemin bir bütün olarak büyütülüyor; SwiftUI kartları kendi boyunda çizip resmi büyütüyor, yazı yeniden çizilmiyor.
    *   Öneri: sahibinin telefonunda bakılır; rahatsız ederse kartlar durunca yakın hâliyle yeniden çizilir.
*   [x] **Veri bileşenlerinde denenmeyenler (2026-12-24).** Kapandı (2026-12-24, 13.5): VoiceOver'la dinlendi, graf ve sütun
    kenarı fareyle sürüklendi, düzenleyicinin kısayolları gönderildi, veri sayfası iPhone Duo'da gezildi, hız sürüm
    derlemesiyle ölçüldü. Bulunan ve düzeltilen: tablo, yanında çentik ya da sütun olan bir ekranda pencere kadar genişliyordu.
*   [x] **Grafiklerde denenmeyenler (2026-12-24).** Kapandı (2026-12-24, 13.5): VoiceOver'la dinlendi; oklar, imleç, tekerlek
    ve fareyle sürükleme denendi; sayfası iPhone Duo'da açıldı; hız sürüm derlemesiyle ölçüldü. Bulunan ve düzeltilen:
    grafiğin adı noktalarından sonra okunuyordu; 100.000 noktaya yakından bakmak kare başına 45–60 ms alıyordu.
*   [ ] **Bir grafik, çevresindeki ekran her çizildiğinde satırlarını yeniden okuyor (2026-12-24).**
    *   Nerede: `Sources/PantrixCharts/Cartesian/Chart.swift`, `body`.
    *   Ne: seriler işlevlerle okunur ve Swift'te iki işlev karşılaştırılamaz; grafik satırlarının değişmediğini bilemez.
        Compose Multiplatform kütüphanesi okuduğunu saklıyor. Bir yere bakmak, yaklaşmak ve kaymak yeniden okutmaz; yalnızca
        grafiği tutan görünümün yeniden çizilmesi okutur. Simülatörde, hata ayıklama derlemesinde 100.000 nokta 0,28
        saniyede okunuyor; birkaç yüz noktada fark edilmez.
    *   Öneri: isteyen biri çıkarsa çok noktalı bir grafiğe verinin değiştiğini söyleyen bir değer verilir.
*   [ ] **13.5'te denenmeyenler (2026-12-24).**
    *   Ne, bir telefonda ya da iPad'de: hız; VoiceOver'ın hareketleri; titreşim; harfleri birleştirerek yazılan diller
        (Japonca, Çince), dikte ve iOS'un parola doldurması; iki uygulama arasında sürüklenen bir dosya.
    *   Ne, simülatörde: iOS'un Tam Klavye Erişimi (seçim grupları, sekmeler ve gezinme çubukları okları onunla alır); yan yana
        iki uygulama; sağdan sola bir dilde iPhone Duo'nun sütunu ve iPad'in pencere düğmeleri; Elastic seçicinin panelleri
        katlanan iPhone'da.
    *   Neden: simülatörde Tam Klavye Erişimi komutla açılmıyor; test aracı Esc'i ve bir alanın dışındaki okları iletmiyor.
        Esc'in iPad'deki karşılığı olan `⌘.` denendi ve çalışıyor.
    *   Öneri: sahibinin telefonunda ve iPad'inde bir tur; kalanı 13.6'nın demo'suyla.
*   [ ] **En dar iPad penceresinde üst çubuğun başlığı kısalıyor (2026-12-24).**
    *   Nerede: `PantrixPageScaffold`, dört eylemle.
    *   Ne: iPadOS'un pencere düğmeleri çubuğun başından 66 nokta alıyor; eylemler pencerenin genişliğine göre toplandığı için
        başlığa birkaç harflik yer kalıyor.
    *   Öneri: eylemlerin kaçının sığdığı, düğmelerin aldığı yer çıkarılarak hesaplanır.
*   [ ] **`pantrix-lint` Xcode'un bir derleme adımında denenmedi (2026-12-24).**
    *   Ne: bir Swift paketinin indirdiği kopyadan, komut satırında denendi. Xcode'da betiklerin korumalı alanı kapalı olmalı ve
        yol başka; satırları Xcode'un beklediği biçimde.
    *   Öneri: 13.7'nin rehberinde, denenerek.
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

*   [x] **`PantrixScaffold`'un içindeki bir `NavigationStack` çubukların yerini bilmiyor (2026-12-24).** Kapandı
    (2026-12-24, 13.6): SwiftUI bir `safeAreaInset`'in açtığı yeri yığının içindekilere söylemiyor, sayfanın sonu alt çubuğun
    altında kalıyordu. İskelet o yeri yığına UIKit'in kendi yoluyla verir (`StackRoom`); `ScaffoldStackTests` tutar.
*   [x] **Bir kartın içinde, satıra ucu ucuna sığmayan yazı kesiliyor (2026-12-24).** Kapandı (2026-12-24, 13.6): kart, dialog ve
    sheet içindekilere istedikleri yüksekliği yeniden bildiriyor, SwiftUI'ın yığınları da onu eşit bölüşüyordu. İstediğini
    alan görünüme yükseklik söylenmez (`HuggingColumn`, `HuggingFrame`); `HuggingColumnTests` tutar.
*   [x] **Katlanan iPhone'un kapağında, yığına açılan sayfanın geri düğmesi görünmüyor (2026-12-24).** Kapandı (2026-12-24, 13.6):
    sistemin sütununda alttaki sayfanın düğmeleri kalıyordu, üsttekininkiler duruyor (`HandedButtons`); `ScaffoldStackTests` tutar.
*   [x] **`clearFocusOnTap()` verilen bir ekranda, kenarın ötesine çizilen bir düğmeye basılamıyor (2026-12-24).** Kapandı
    (2026-12-24, 13.6): katlanan iPhone'un kapağındaki sütunun hiçbir düğmesi çalışmıyordu. Dokunulan alan içeriğin arkasında
    durur, içeriği kırpmaz; `TouchTests` dışarıdan basarak tutar.
*   [ ] **Sistemin çubuğu gizlenen bir `NavigationStack`'te kenardan kaydırıp geri dönülmüyor (2026-12-24).**
    *   Nerede: `PantrixPageScaffold`'u bir yığının içinde kullanan her uygulama.
    *   Ne: sayfanın çubuğu Pantrix'in olduğu için sistemin çubuğu gizlenir, iOS da onunla birlikte geri kaydırmayı kapatır.
        Demo bunu on satırlık bir UIKit koduyla açıyor (`DemoShell`, `SwipeBack`); her uygulama aynısını yazmak zorunda.
    *   Öneri: `onBack` verilen bir `PantrixPageScaffold` bunu kendisi yapsın. 1.0.0'dan önce sahibinin kararıyla.
*   [ ] **Bir `PantrixTextStyle`'ın yazı tipi bir `AttributedString`'e verilemiyor (2026-12-24).**
    *   Nerede: `PantrixTextStyle`.
    *   Ne: bir cümlenin yalnız bir parçasını temanın `code` ailesiyle yazmak isteyen uygulama, sistemin eş aralıklısını
        kendisi seçiyor (`TypographyCodeSample`): stilin `Font`'u dışarıya kapalı.
    *   Öneri: `PantrixTextStyle.font(for: DynamicTypeSize)` gibi bir okuma. 1.0.0'dan önce sahibinin kararıyla.
*   [x] **Rengi verilmeyen tek renkli bir sistem simgesi `PantrixImage`'da hiç görünmüyor (2026-12-24).** Kapandı (2026-12-24,
    13.6): bulunduğu yerin içerik rengiyle çizilir; `ElementTests` tutar.
*   [x] **Bir rozetin sayısı iki kez okunuyor (2026-12-24).** Kapandı (2026-12-24, 13.6): "3 okunmamış" diyen bir rozetten
    sonra VoiceOver "3" de diyordu. Adı sayıyı söylüyorsa sayı ayrıca okunmaz; `ChipBadgeTests` tutar.
*   [x] **Yana kayan bir satırda, önünde işareti olan bir çipin adı kesiliyor (2026-12-24).** Kapandı (2026-12-24, 13.6):
    altı puntoluk bir nokta, çip çizilirken bir ikonun yerini alıyor, farkı ad ödüyordu ("Active" yerine "Ac…"). İşaret
    kendi boyu kadar yer alır; `ChipBadgeTests` tutar.
*   [x] **`minLines` istenen satırlardan alçak bir yer ayırıyor (2026-12-24).** Kapandı (2026-12-24, 13.6): SwiftUI stilin satır
    yüksekliğini değil yazı tipininkini sayıyordu; yan yana iki kutunun boyu tutmuyordu. `ElementTests` tutar.
*   [x] **Tek başına duran dışa aktarma düğmesi 32 punto genişliğinde basılıyor (2026-12-24).** Kapandı (2026-12-24, 13.6): 44
    puntoda basılır. Yakınlaştırma düğmelerinin arasında 32'de kalır, çünkü altısı küçük bir grafiğin üstüne 44'er punto
    sığmaz; uygulama bunu değiştiremediği için denetim de bildirmez. `ChartViewTests` tutar.
*   [ ] **Dışarıdan basan imleç testleri, ekranda gösterilmeyen bir simülatörde düşüyor (2026-12-24).**
    *   Nerede: `UITests/PointerTests.swift`, `./pantrix uitest`.
    *   Ne: iOS, hiçbir pencerede gösterilmeyen bir simülatöre imlecin üstüne gelişini iletmiyor; ipucu, grafik ve sütun kenarı
        testleri düşüyor. Cihaz bir pencerede açıkken beşi de geçiyor. Commit'lenmiş kodda da aynı.
    *   Öneri: `CLAUDE.md`'nin denetimler bölümüne bir cümle; istenirse `uitest` cihaz görünmüyorsa baştan söyler.
*   [ ] **Seçim bileşenlerinin salt okunur hâli yok (2026-12-24).**
    *   Nerede: `PantrixChip(selected:)`, `PantrixChoiceChip`, `PantrixCheckbox`, `PantrixRadioButton`, `PantrixSwitchButton`.
    *   Ne: Compose Multiplatform kütüphanesinde `onCheckedChange = null` bileşeni salt okunur yapar: soluk çizilmez, basılmaz,
        durumunu söyler. Burada bağ her zaman verilir; `.constant(true)` basışı ve titreşimi alır, `.disabled(true)` soluk çizer.
    *   Öneri: metin alanlarındaki `readOnly: Bool = false` bunlara da gelsin; 13.6'nın 3. parçasıyla, form sayfalarından önce.
        "Chip" sayfasındaki "Yalnızca üyelere" örneği de o zaman ölçüdeki gibi bir filtre olur.
*   [ ] **Bir çip içeriğinden geniş çizilemiyor (2026-12-24).**
    *   Nerede: `PantrixChip`, `ChipFrame`.
    *   Ne: Compose Multiplatform kütüphanesinde genişliği verilen çip etiketini ortalar, çarpısını sona koyar; burada
        `.frame(width:)` yalnızca çevresine boşluk katar.
    *   Öneri: istenirse `PantrixButton`'daki gibi bir `fullWidth`.
*   [ ] **Beliren bir `PantrixSpinner` kendini duyurmuyor (2026-12-24).**
    *   Ne: Compose Multiplatform kütüphanesinde spinner nazik bir canlı bölgedir. SwiftUI'da bir görünüm VoiceOver'dan
        gizlendiğini bilemez; kendini duyursa, yükleniyor görünen bir düğmenin içindeki spinner da duyururdu. iOS'un kendi
        `ProgressView`'u da duyurmaz.
    *   Öneri: olduğu gibi kalır; duyurmak isteyen ekran `AccessibilityNotification.Announcement` ile söyler.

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
