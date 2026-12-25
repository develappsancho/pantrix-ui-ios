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
*   [x] **`pantrix-lint` Xcode'un bir derleme adımında denenmedi (2026-12-24).** Kapandı (2026-12-25, 13.7): örnek uygulamanın bir
    kopyasında denendi, uyarı Xcode'da kendi satırında çıkıyor. Betiklerin korumalı alanı kapalı olmalı, komut da `env -i` ile
    çalışmalı; ikisi de `docs/guides/lint.md`'de.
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
*   [x] **Sistemin çubuğu gizlenen bir `NavigationStack`'te kenardan kaydırıp geri dönülmüyor (2026-12-24).** Kapandı
    (2026-12-24, 13.6), sahibinin kararıyla: `onBack` verilen bir `PantrixPageScaffold` bunu kendisi yapar, demo'nun kendi
    kodu gitti. Kaydırma yığının kendisinindir ve `onBack`'e sormaz; önce bir şey soran sayfa `swipeBackDisabled(_:)` ile
    kapatır. Listesinin üstüne gelen bir ayrıntı önce listeye döner. `ScaffoldStackTests` ve `TouchTests` tutar.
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
*   [x] **Seçim bileşenlerinin salt okunur hâli yok (2026-12-24).** Kapandı (2026-12-24, 13.6), sahibinin kararıyla:
    `readOnly: Bool = false`. Onay kutusunda (üç durumlusunda da), anahtarda, radyo düğmesinde, süzgeç ve seçim çipinde. Basış,
    sürükleme ve odak almaz, soluk çizilmez, adını ve durumunu VoiceOver'a söyler. `SelectionTests` tutar.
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
*   [x] **Metin alanlarında dört eksik (2026-12-24).** Kapandı (2026-12-24, 13.6): etikete basmak alanı odaklar; ön ve son ek
    alanın adıyla birlikte okunur; satır sayısı sınırsız bir alan verilen yükseklikte kalır ve içinde kayar; yalnız takvimden ya da
    seçiciden doldurulan bir alan VoiceOver'a onu açan bir düğmedir ve boşken ne istediğini söyler. `TextFieldTests`,
    `DatePickerTests` ve `TouchTests` tutar.
*   [x] **Seçim listesinde ve sayaçta dört eksik (2026-12-24).** Kapandı (2026-12-24, 13.6): geçersiz bir form listeyi hatasının
    üstüne açmıyor, kutuyu görünür yere getiriyor; dar bir kutuda önce seçim kısalıyor, ardındaki not değil; sheet'te açılan
    etiketsiz bir listenin adı var; uzun bir metinle açılan alan sayacını kimse yazmadan söylemiyor.
*   [ ] **Bir seçim kutusunun notu VoiceOver'a söylenmiyor (2026-12-24).**
    *   Nerede: `PantrixSelect`, `trailing`.
    *   Ne: not çağıranın kendi görünümüdür; kutu adını ve seçimini kendisi söylediği için not duyulmuyor. Compose Multiplatform
        kütüphanesinde duyuluyor.
    *   Öneri: notun sözü `accessibilityLabel`'a yazılır; istenirse kutu notu da söyler.
*   [ ] **Dar bir telefonda Elastic seçicinin aralığı kesiliyor (2026-12-24).**
    *   Nerede: `PantrixElasticDatePicker`, `timeWindowButtons` verilince.
    *   Ne: 326 punto genişlikte düğmeler aralığın sözlerine 23–68 punto bırakıyor, "Son 1 saat" kesiliyor. Compose
        Multiplatform kütüphanesinde de öyle.
    *   Öneri: dar yerde düğmeler alanın altına insin; iki kütüphanede birlikte, sahibinin kararıyla.
*   [ ] **Yüksekliği verilen bir `PantrixAutoResizeTextField` yazısını ona sığdırmıyor (2026-12-24).**
    *   Nerede: `Sources/PantrixComponents/Inputs/Common/FieldCore.swift`, `fitted`.
    *   Ne: çok satırlı alan yazısını `maxLines`'ına göre küçültüyor. Satır sayısı sınırsızsa ve yükseklik `.frame(height:)` ile
        verildiyse yazı küçülmüyor, kutunun içinde kayıyor; Compose Multiplatform kütüphanesinde küçülüyor.
    *   Neden: SwiftUI bir görünüme verilen yüksekliği yalnız yerleşimde söyler, yazının boyu ise ondan önce seçilir; ölçülen
        yüksekliğe bakmak, küçülen yazıyı yeniden küçülten bir döngü açar.
    *   Öneri: sabit yükseklik `minLines` ve `maxLines`'la verilir, demo'da da öyle; isteyen çıkarsa bir `height` parametresi.
*   [ ] **Gösterilen bir şifre kopyalanabiliyor (2026-12-24).**
    *   Nerede: `PantrixSecureTextField`, `PantrixFilledSecureTextField`.
    *   Ne: göz düğmesiyle gösterilince iOS'un düz metin alanıdır ve metni seçilip kopyalanır; Compose Multiplatform
        kütüphanesinde kopyalanamıyor. Gizliyken iOS da kopyalatmaz.
    *   Öneri: olduğu gibi kalır; iOS'un kendi uygulamalarında da gösterilen şifre kopyalanır.
*   [x] **Xcode, demo'nun kataloğuna binden fazla boş metin ekliyor (2026-12-24).** Kapandı (2026-12-24, 13.6): projeyi Xcode'da
    derlemek koddaki her metni `Localizable.xcstrings`'e yazıyordu. Eski sayfaların Türkçesi, öteki sayfalarınki gibi, Xcode'un
    dokunmadığı `tr.lproj/Localizable.strings`'te durur.
*   [x] **Üstte açılanlarda dört eksik (2026-12-24).** Kapandı (2026-12-24, 13.6): yazılırken açılan bir dialog, modal, sheet, menü ya da
    popover kapanınca klavye alana döner (bir alanın kendi seçicisinde ve seçim listesinde dönmez, seçileni örterdi);
    yarı açık bir sheet, `overscrollMovesSheet: false` iken de içeriğinden yukarı çekilince açılır; bir snackbar'ı üstünde duran
    parmak da tutar; bir dialog'daki ipucunu Escape, dialog'dan önce kapatır. `OverlayTests` ve `TouchTests` tutar.
*   [x] **`PantrixAlert`'te üç erişilebilirlik eksiği (2026-12-24).** Kapandı (2026-12-24, 13.6): başlığı ile mesajı tek öğe olarak
    okunur, ekran okuyucunun kaçış hareketi kapatır, başlığı değişince de duyurulur. Kendiliğinden çıkan duyurular artık
    söylenmekte olanı kesmez, sırasını bekler. `ContainerTests` tutar.
*   [x] **Üst çubukta, durum çubuğunda ve rozette dört eksik (2026-12-24).** Kapandı (2026-12-24, 13.6): büyük başlıklı bir çubuk
    açıkken VoiceOver başlığını hiç duymuyordu; bir sayfanın içindeki örnek çubuk, katlanan iPhone'un kapağında düğmelerini
    sayfanınkilerin yerine veriyordu; durum çubuğunun "…" düğmesi 40 puntoda basılıyordu; "99+" yazan bir rozetin sayısı
    iki kez okunuyordu. Başlığı `ContainerTests`, rozeti `ChipBadgeTests` tutar.
*   [ ] **Bir uyarının içindeki küçük düğme 32 puntoda basılıyor (2026-12-24).**
    *   Nerede: `Sources/PantrixComponents/Container/Alert/Alert.swift`, `actions`.
    *   Ne: düğme uyarıyı büyütmesin diye çizildiği kadar yer kaplıyor; Compose Multiplatform kütüphanesinde parmak uyarının iç
        boşluğundan da basıyor. Denetim de bunu bildirmiyor.
    *   Öneri: düğmelere, yer kaplamadan kenarlarının dışından basılabileceklerini söyleyen bir ortam değeri.
*   [ ] **Yan menünün rayında imleç ve klavye odağı (2026-12-24).**
    *   Nerede: `Sources/PantrixComponents/Navigation/Sidebar`.
    *   Ne: Compose Multiplatform kütüphanesinde bölümün kartı imleç üstünde durunca da açılır; `flyout: .panel` açılınca odak
        sütuna, kapanınca bölümün satırına gider. Burada kart yalnız basınca açılıyor, odak taşınmıyor.
    *   Öneri: imleci olan bir iPad için, 1.0.0'dan önce sahibinin kararıyla.
*   [ ] **Üç bileşende klavyeyle yürüyüş eksik (2026-12-25).**
    *   Nerede: `Container/Toolbar`, `Navigation/Sidebar`, `Container/Tab`.
    *   Ne: Compose Multiplatform kütüphanesinde araç çubuğunun düğmeleri ok, Home ve End ile, yan menünün satırları yukarı ve aşağı
        okla gezilir; sekmelerde Home ve End ilk ve son sekmeye gider, Delete kapatılabilen sekmeyi kapatır. Burada
        sekmelerde yalnız oklar var, öteki ikisinde hiçbiri yok.
    *   Öneri: klavyesi olan bir iPad için, 1.0.0'dan önce, imleç ve odak maddesiyle birlikte.
*   [x] **Veri ve grafiklerde demo'nun bulduğu on bir eksik (2026-12-25).** Kapandı (2026-12-25, 13.6): tabloda kapalı bir satırın oku
    basılmıyordu, yüklenen satırlar verilen yükseklikten taşıyordu, adsız bir başlık okunuyordu, listede seçili hücrenin
    çerçevesi üstteki yazıya biniyordu; JSON ve fark görünümü bir satıra giderken sayfayı da kaydırıyordu; tembel ağaç,
    dalı o anda açılan bir satıra gidemiyordu; ağaç satırlarının etiketi ölçününkinden ayrıydı; grafikte ekran okuyucu yalnız ilk
    seriye basabiliyordu, gezgin şeridi sayfayı kaydıran parmağı da alıyordu; grafta tuşla tekerlek yakınlaştırmıyordu; kısa sayfalama satırı sayfanın değiştiğini söylemiyordu.
    `DataTests`, `DataLogicTests`, `ChartViewTests` ve `ChartHandTests` tutar; çerçeveye, adsız başlığa ve sayfalamanın söylediğine ekranda ve
    kodda bakıldı.
*   [ ] **Veri bileşenlerinde klavye ve imleç (2026-12-25).** Hepsi kodu okunarak bulundu.
    *   Nerede: `Sources/PantrixComponents/Data`.
    *   Ne: tabloda klavyenin odağı görünmeyen bir kolondaki düğmeye gelince tablo oraya kaymıyor, ok ve Page tuşları da onu
        kaydırmıyor. Sayfalamada son sayfaya klavyeyle gelince basılamaz olan düğmenin odağı kayboluyor; "sayfaya git"
        alanı Return'den sonra odağını bırakıyor. Slaytta düğmeler, imleç gittikten sonra da duruyor ve klavye için hiç
        çıkmıyor; bir noktaya tıklamak o slayta değil bir sonrakine götürüyor. Compose Multiplatform kütüphanesinde hepsi var.
    *   Öneri: yukarıdaki maddeyle birlikte.
*   [x] **Uyarlanabilir sayfaların bulduğu dört eksik (2026-12-25).** Kapandı (2026-12-25, 13.6): analitik olaylarının değerleri küçük harfle
    başlıyordu (`solid`), öteki kütüphanede büyük (`Solid`); destek panelinin yanındaki içeriğin en dar yeri 320 yazılmıştı, ölçüde
    360; durum çubuğunda dar basılan düğmeyi tanılama çubuğun adıyla bildiriyordu; `minTouchTarget` belgesi yapmadığı bir
    denetimi vaat ediyordu. `ButtonTests` ve `ContainerTests` ilk ile üçüncüyü tutar.
*   [ ] **İki panelli iskeletlerde klavye ve VoiceOver (2026-12-25).** Hepsi kodu okunarak bulundu.
    *   Nerede: `Sources/PantrixComponents/Container/Common/PaneRoom.swift`, `PaneHandle.swift`.
    *   Ne: Escape ne üste açılan paneli ne sheet'i kapatıyor; VoiceOver'ın kaçış hareketi ile kenardan kaydırma sheet'i kapatmıyor. Klavyenin
        odağı açılan panele ya da sheet'e geçmiyor, orada da tutulmuyor. Bir sheet'in içi `pantrixWindow`'da kendi yerini
        değil dıştaki pencereyi okuyor. İki panelin arasındaki tutamacın 44 puntoluk şeridi, panellerin kenarına yapılan
        dokunuşu ve kaydırmayı da alıyor. Compose Multiplatform kütüphanesinde hepsi var.
    *   Öneri: 1.0.0'dan önce.
*   [ ] **Açılan pencere, klavyeyle basılan düğmenin yarısını bilmiyor (2026-12-25).**
    *   Nerede: `Sources/PantrixFoundation/Adaptive/PantrixOverlayWindow.swift`, `openedFrom()`.
    *   Ne: yarı açık bir iPhone'da Return ile açılan dialog, son dokunulan yarıda açılıyor. Compose Multiplatform kütüphanesi o sırada odakta
        olanın yerine de bakar.
    *   Öneri: klavye maddeleriyle birlikte.
*   [ ] **Bir uygulama en dıştaki temaya kendi pencere sınırlarını veremiyor (2026-12-25).**
    *   Nerede: `Sources/PantrixFoundation/Theme/PantrixTheme.swift`, `Adaptive/PantrixWindowRoot.swift`.
    *   Ne: `PantrixTheme(window:)` bütün pencereyi değiştiriyor; pencere hep standart sınırlarla okunuyor. İçteki bir temanın sınırları
        da üstte açılanlara (menü, popover, sheet) ulaşmıyor. Compose Multiplatform kütüphanesinde
        `rememberPantrixWindow(breakpoints =)` var.
    *   Öneri: `PantrixTheme`'e `breakpoints`; genel API'ye ek olduğu için sahibinin kararı.
*   [ ] **`PantrixPlatform.showFocusRingOnlyForKeyboard` hiçbir şey yapmıyor (2026-12-25).**
    *   Ne: değer genel API'de, onu okuyan yok: halka hep yalnız klavyeyle gelince görünüyor. Compose Multiplatform kütüphanesinde `false`, halkayı
        dokunulunca da gösterir. Yoğunluk da `theme.platform`'u ölçekliyor; okuyup geri veren bir uygulamada iki kez ölçeklenir.
    *   Öneri: ikisi birlikte düzeltilsin.
*   [ ] **`PantrixTopBar`'da boş bir gezinme düğmesi yer kaplıyor (2026-12-25).**
    *   Ne: `navigationIcon`'a yazılan bir `if` hiçbir şey vermeyince de başlık, yanında düğme varmış gibi duruyor.
    *   Öneri: düğmenin genişliği ölçülsün.
*   [ ] **Bir dalı açan eylemin adı bir durum sözü (2026-12-25).**
    *   Nerede: `Data/Common/TreeRow.swift`, `Data/JsonView/JsonRow.swift`, `Data/Graph/GraphCard.swift`.
    *   Ne: VoiceOver'ın eylemler listesinde "Genişlet" ve "Daralt" yerine "Genişletildi" ve "Daraltıldı" yazıyor; kütüphanenin
        sözlerinde eylemin kendisi yok. Compose Multiplatform'da onu ekran okuyucu söyler.
    *   Öneri: `PantrixStrings`'e üç dilde iki söz.
*   [ ] **Tablo, VoiceOver'a hücrenin satırını ve kolonunu söylemiyor (2026-12-25).**
    *   Ne: Compose Multiplatform kütüphanesi tablonun boyutunu ve her hücrenin yerini bildirir. SwiftUI'da bunun değiştiricisi yok.
    *   Öneri: `UIAccessibilityContainerDataTable` ile denensin.
*   [ ] **Yüksekliği verilen kısa tablo o yüksekliği doldurmuyor (2026-12-25).**
    *   Ne: üç satırlık bir tabloya 320 punto verilince satırları kadar kalıyor, altlığı da yukarı çıkıyor; Compose Multiplatform
        kütüphanesinde altlık yerinde durur. SwiftUI'da bir görünüm, verilen yerin kesin mi en çok mu olduğunu bilmiyor.
    *   Öneri: tablonun `State`'ine ya da stiline bir seçenek; demo'nun örneği `alignment: .top` ile yazıldı.
*   [ ] **Kod düzenleyicide iki eksik (2026-12-25).** İkisi de kodu okunarak bulundu.
    *   Nerede: `Sources/PantrixComponents/Data/CodeEditor`.
    *   Ne: bir satırın işaretine verilen açıklama (`PantrixCodeMark.description`) VoiceOver'a söylenmiyor; kod bloğu ile fark
        görünümü söylüyor. İmleçle açılan bir ileti, imleç onun üstüne gidince büyük ihtimalle kapanıyor, düğmelerine imleçle
        ulaşılamıyor. Compose Multiplatform kütüphanesinde ikisi de çalışıyor.
    *   Öneri: açıklama satırın değerine eklensin; ileti, imleç onun üstündeyken dursun.
*   [ ] **Kendi düğmelerinden dar kalan sayfalama yerinden taşıyor (2026-12-25).** Compose Multiplatform kütüphanesi kısa satırı
    küçülterek çizer. Kodu okunarak bulundu.
*   [ ] **Kendiliğinden daralan yan menü pencerenin genişliğine bakıyor (2026-12-25).**
    *   Nerede: `Sources/PantrixComponents/Navigation/Sidebar`, `adaptive`.
    *   Ne: Compose Multiplatform kütüphanesinde menü, içinde durduğu yerin genişliğine bakar; burada pencereninkine. Menü bir
        bölmenin içindeyken sonuç ayrılır, pencerenin kenarındayken aynıdır.
    *   Öneri: bir uygulama buna ihtiyaç duyunca; demo'nun metni burada olanı anlatıyor.
*   [ ] **Klavyenin odağı bir ipucunu açmıyor (2026-12-24).**
    *   Ne: Compose Multiplatform kütüphanesinde bir düğmeye klavyeyle gelmek ipucunu açar. iOS'ta düğmeler klavye odağını yalnız Tam
        Klavye Erişimi açıkken alır, o da adını kendisi gösterebilir.
    *   Öneri: olduğu gibi kalır.
*   [ ] **Kapanan bir katman VoiceOver'a söylenmiyor olabilir (2026-12-25).** Kodu okunarak bulundu.
    *   Nerede: `Sources/PantrixFoundation/Overlay/WindowLayer.swift`, `close()`; `Sources/PantrixComponents/Overlay/Common/OverlayLayer.swift`.
    *   Ne: `.screenChanged` yalnız katman ekranı kendine ayırırken gönderiliyor; katman giderken bu ayırma önceden kalkıyor.
    *   Öneri: denenir, doğruysa kapanışta söylenir.
*   [ ] **Kendi alanı odağı bırakan bir katman tuşlarını duymuyor olabilir (2026-12-25).** Kodu okunarak bulundu.
    *   Nerede: `WindowLayer.swift`, katmanın sahnesi ve `leaveKeyboard()`.
    *   Ne: bir dialog'daki alana yazıp Return'e basınca Escape ve `⌘.` duyulmayabilir, kapanınca da sayfadaki alan klavyeyi geri
        almayabilir. Katmanın içeriğine bağlanan bir kısayol da içeride bir şey odağı alana kadar duyulmayabilir.
    *   Öneri: denenir; katman, içinde odak kalmayınca tuşları kendisi alır.
*   [ ] **Sayfanın bir kısayolu, üstündeki katmanda aynı tuşları kapatıyor (2026-12-25).** Kodu okunarak bulundu.
    *   Nerede: `WindowLayer.swift`, `Sources/PantrixFoundation/Keyboard/PantrixShortcut.swift`.
    *   Ne: katman, açıldığı yerin bağlı kısayollarını da alıyor; içindeki aynı kısayol bağlanmıyor ve `shadowedShortcut` diye
        bildiriliyor.
*   [ ] **Dosyalarda ve paylaşmada eksikler (2026-12-25).** Hepsi kodu okunarak bulundu.
    *   Nerede: `Sources/PantrixFoundation/Files/PantrixFileServices.swift`, `Keyboard/KeyboardModifiers.swift`.
    *   Ne: seçilen ve bırakılan dosyaların geçici kopyaları silinmiyor ve belgesi bunu söylemiyor. Fotoğraf seçici yalnız resim
        istendiğinde tür ayırmıyor: PNG isteyene HEIC gelebiliyor. Yüklenemeyen bir dosya sessizce düşüyor. `onPaste`, iOS'un
        yapıştırma sorusunu açabilir; bir metin alanı ve SwiftUI'ın `PasteButton`'ı açmaz. `onPaste`'in, sistemin seçici, kaydetme
        ve paylaşma pencerelerinin testi yok.
*   [ ] **Bazı bileşenler adsız kalınca bildirilmiyor (2026-12-25).** Kodu okunarak bulundu.
    *   Ne: `accessibilityLabel: nil` verilen bir ikon düğmesi ağaçtan etiketiyle birlikte çıkıyor, `missingName` susuyor. Adı
        verilmeyen bir dialog, sheet, popover ve modal da bildirilmiyor; boş metin verilen bildiriliyor.
    *   Öneri: basılabilen ya da ekranı kendine ayıran bir şey adsız kalınca bildirilir.
*   [ ] **İskeletler yatay bir telefonda iki ayrı genişlik okuyor (2026-12-25).** Kodu okunarak bulundu.
    *   Nerede: `ListDetailScaffold.swift`, `SupportingPaneScaffold.swift`; öteki iskeletler `PageFrame.swift`, `ShowcaseScaffold.swift`.
    *   Ne: liste ve ayrıntı ile yardımcı panel güvenli alanın içini ölçüyor, ötekiler payı ekliyor. Yatay tutulan büyük bir
        telefonda pencere `expanded`, `paneCount()` 2 iken iskelet tek panel gösteriyor. Rehberler bugünkünü anlatıyor.
    *   Öneri: sahibinin kararı: panellere yer kalmadığı için böyle bırakılabilir.
*   [ ] **`PantrixTwoPane` panellerine kendi yerlerini söylemiyor (2026-12-25).**
    *   Ne: liste ve ayrıntı, yardımcı panel ve masa düzeni içindekilere kendi yerlerini `pantrixWindow` olarak veriyor,
        `PantrixTwoPane` vermiyor. Bir kitabın yarısındaki panelde `paneCount()` 2 diyor, çünkü panel pencerenin duruşunu koruyor.
*   [ ] **Önizleme temasına dil ve yazı boyutu verilemiyor (2026-12-25).** `PantrixTestTheme`'de ikisi de var,
    `PantrixPreviewTheme`'de yok; yolu temanın dışına konan `.environment(\.locale, …)`.
*   [ ] **`PantrixTextArea(…) { gönder() }` derlenmiyor (2026-12-25).** Sondaki closure `leadingIcon`'a gidiyor; `onSubmit:` adıyla
    yazılmalı. Öneri: belgesi söylesin.
*   [ ] **Testi olmayanlar (2026-12-25).** İskeletin alt çubuğunun üstünde klavye ve orada duran odak; `PantrixTwoPane`'in yönü
    değişince panellerin durumunu koruması; bir uygulamanın verdiği `accessibilityIdentifier`'ın bileşeninkinin yerine
    geçmesi; bir katmanın SwiftUI'ın kendi `.sheet`'inin üstünde açılması.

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

*   [x] **Demo'nun simgesi yok (2026-12-22).** Kapandı (2026-12-24, 13.6): sahibi dört öneriden "A"yı seçti, iOS simgesinin
    çerçevesi içinde Pantrix'in P'si. Açık, koyu ve renklendirilmiş ana ekran için üç hâli var.

## 4. Depo

*   [ ] **GitHub'ın özel açık bildirimi, depo açılınca elle açılacak (2026-12-22).** `SECURITY.md` onu asıl kanal diye
    anlatıyor; ayar deponun Settings → Security bölümünde ve kendiliğinden açık gelmiyor.
