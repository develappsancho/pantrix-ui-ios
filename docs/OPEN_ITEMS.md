# 📌 Açık Maddeler

Bu belge, geliştirme sırasında göze çarpan ama o an dokunulmayan maddeleri tutar: bir hata, bir risk, bir tutarsızlık,
yarım kalan ya da doğrulanamayan bir şey.

*   **Nasıl tutulur:** göze çarpan her madde, fark edildiği anda başlığının altına girer: nerede olduğu, ne olduğu ve
    önerilen düzeltme. Kapanan madde silinmez: işaretlenir ve ne zaman, neyle kapandığı yanına yazılır.
*   **İşaretler:** `[ ]` açık, `[x]` tamamlandı.

## 1. Yapı ve Araçlar

*   [x] **En düşük sürüm, iOS 18, yalnızca derleniyor, denenmiyor (2026-12-22).** Kapandı: karar sahibinin (2026-12-23). Daha eski bir simülatör indirilmez (Xcode 27.3 iOS 18'inkini vermiyor); en
    düşük sürüm derlenerek tutulur. iOS 18 yüklü bir telefon ele geçerse bir tur atılır.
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
*   [x] **Testlerin erişilebilirlik anahtarı Apple'ın açmadığı bir işlev (2026-12-22).** Kapandı (2026-12-25): olduğu gibi kalır. `_AXSSetAutomationEnabled` yalnız test kodunda (`HostedView`). iOS'un bir
    sürümü onu kaldırırsa testler `Missing.automation` ile düşer; o gün bileşen testleri XCUITest'e geçer.

*   [x] **Klavye, sürükleyip bırakma ve titreşim denenmedi (2026-12-22).** Kapandı (2026-12-24, 13.5): kısayollar, bir
    alandaki tuşlar, imlecin üstüne gelişi, tekerlek ve fareyle sürükleme `UITests`'te gerçekten gönderiliyor; takvim, saat,
    grafik ve ağaçta oklar klavyesi bağlı bir iPad mini simülatöründe elle denendi. Kalanlar "13.5'te denenmeyenler"de.
*   [x] **İskeletler iPad'de ve iPhone Duo'da yalnızca kısaca denendi (2026-12-23).** Kapandı (2026-12-24, 13.5): iPad mini'de
    küçültülen pencere, iPhone Duo kapalı, açık ve masada duran hâlde gezildi. Bulunan ve düzeltilen: küçük bir pencerede
    geri düğmesi iPadOS'un pencere düğmelerinin altında kalıyordu.
*   [x] **Yan bölme sayfaya geçince içindekini unutuyor (2026-12-23).** Kapandı (2026-12-24, 13.5): Compose Multiplatform
    kütüphanesinde de öyle; bölmede yazılanın ekranın durumunda tutulması gerektiği `supporting`'in belgesinde yazıyor.
*   [x] **iOS 26'dan önce, Arapça bir alanda rakam ve Latin harf soldan başlıyor (2026-12-23).** Kapandı (2026-12-25): olduğu gibi kalır. iOS 26'dan önce sistemin metin alanı içindeki yazının yönünü izler; o
    sürümlerde iOS'un kendi alanları da böyledir.
*   [x] **Seçici kapanınca klavye geri gelmiyor (2026-12-23).** Kapandı (2026-12-24, 13.5): `⌥↓` ile açılan seçici
    kapanınca odak alana döner; parmakla açılanda dönmez, çünkü ekran klavyesi bakılanı örterdi. Bunu denerken `⌥↓`'nun hiç
    çalışmadığı görüldü: sistemin alanı o tuşu kendisi alıyordu.
*   [x] **Tarihlerde denenmeyenler (2026-12-23).** Kapandı (2026-12-24, 13.5): takvim katlanan iPhone'da gezildi ve
    VoiceOver'la dinlendi. Kalanlar "13.5'te denenmeyenler"de.
*   [x] **Kod satırlarında bir parça değil, satırın bütünü seçiliyor (2026-12-24).** Kapandı (2026-12-25): olduğu gibi kalır. SwiftUI bir metnin yalnızca bütününü seçtirir. Parça seçmek isteyen bir
    ekran `PantrixCodeEditor`'ı `readOnly` ile kullanır.
*   [ ] **Graf yakından bakılınca kartların yazısı yumuşuyor (2026-12-24).**
    *   Nerede: `Sources/PantrixComponents/Data/Graph/Graph.swift`, `OnTheGround`.
    *   Ne: zemin bir bütün olarak büyütülüyor; SwiftUI kartları kendi boyunda çizip resmi büyütüyor, yazı yeniden çizilmiyor.
    *   Denendi (2026-12-25, iki kat yakından, ekran görüntüsünde ölçülerek): yumuşayan yalnızca yazı; ikonlar, kenarlar ve şekiller
        keskin kalıyor. Kartlara daha ince bir `displayScale` vermek (ortamdan ya da ayrı bir `UIHostingController`'ın özelliklerinden),
        `contentScaleFactor` ve `TextRenderer` yazıyı değiştirmiyor: SwiftUI onu pencerenin ölçeğinde çiziyor ve bunun açık bir
        ayarı yok. Keskin çizen tek yol `drawingGroup()`; o da kartın içindeki UIKit görünümlerini (metin alanı) çizmiyor, kartı
        kendi boyunda kesiyor ve yakınlaşırken her karede yeniden çiziyor.
    *   Öneri: sahibinin telefonunda bakılır. Rahatsız ederse grafın yakınlığı `pantrixGraphCard`'a eklenir: kendi yazısını o boyda
        çizmek isteyen uygulama çizer.
*   [x] **Veri bileşenlerinde denenmeyenler (2026-12-24).** Kapandı (2026-12-24, 13.5): VoiceOver'la dinlendi, graf ve sütun
    kenarı fareyle sürüklendi, düzenleyicinin kısayolları gönderildi, veri sayfası iPhone Duo'da gezildi, hız sürüm
    derlemesiyle ölçüldü. Bulunan ve düzeltilen: tablo, yanında çentik ya da sütun olan bir ekranda pencere kadar genişliyordu.
*   [x] **Grafiklerde denenmeyenler (2026-12-24).** Kapandı (2026-12-24, 13.5): VoiceOver'la dinlendi; oklar, imleç, tekerlek
    ve fareyle sürükleme denendi; sayfası iPhone Duo'da açıldı; hız sürüm derlemesiyle ölçüldü. Bulunan ve düzeltilen:
    grafiğin adı noktalarından sonra okunuyordu; 100.000 noktaya yakından bakmak kare başına 45–60 ms alıyordu.
*   [x] **Bir grafik, çevresindeki ekran her çizildiğinde satırlarını yeniden okuyor (2026-12-24).** Kapandı (2026-12-25): olduğu gibi kalır. Swift'te iki işlev karşılaştırılamaz, grafik satırlarının değişmediğini
    bilemez. Birkaç yüz noktada fark edilmez; 100.000 noktada hata ayıklama derlemesinde 0,28 saniye.
*   [ ] **13.5'te denenmeyenler (2026-12-24).**
    *   Denendi (2026-12-25, iPhone 13 mini, iOS 27.3.1, yayın derlemesi): hız. Karelerin %95'i 10.000 satırlık tabloda 11,9,
        100.000 noktalı grafikte 15,1, 5.000 satırlık listede 11,3, 10.000 satırlık düzenleyicide 10,8, 101.000 satırlık ağaçta
        8,0 ms içinde; ekranının bir karesi 16,7 ms. Açılışları 0,21 ile 0,50 saniye arası.
    *   Ne, bir telefonda ya da iPad'de: VoiceOver'ın hareketleri; titreşim; harfleri birleştirerek yazılan diller
        (Japonca, Çince), dikte ve iOS'un parola doldurması; iki uygulama arasında sürüklenen bir dosya.
    *   Ne, simülatörde: iOS'un Tam Klavye Erişimi (seçim grupları, sekmeler ve gezinme çubukları okları onunla alır); yan yana
        iki uygulama; sağdan sola bir dilde iPhone Duo'nun sütunu ve iPad'in pencere düğmeleri; Elastic seçicinin panelleri
        katlanan iPhone'da.
    *   Neden: simülatörde Tam Klavye Erişimi komutla açılmıyor; test aracı Esc'i ve bir alanın dışındaki okları iletmiyor.
        Esc'in iPad'deki karşılığı olan `⌘.` denendi ve çalışıyor.
    *   Öneri: sahibinin telefonunda ve iPad'inde bir tur; kalanı 13.6'nın demo'suyla.
*   [x] **En dar iPad penceresinde üst çubuğun başlığı kısalıyor (2026-12-24).** Kapandı (2026-12-25): `PantrixPageScaffold`'un
    eylemleri, iPadOS'un pencere düğmelerinden kalan yere göre toplanıyor; 375 puntoluk bir pencerede dört eylemin ikisi menüye
    gidiyor, yerleri başlığa kalıyor. Toplanmayı `ContainerTests` tutar; küçültülmüş bir iPad penceresinde bakılmadı.
*   [x] **`pantrix-lint` Xcode'un bir derleme adımında denenmedi (2026-12-24).** Kapandı (2026-12-25, 13.7): örnek uygulamanın bir
    kopyasında denendi, uyarı Xcode'da kendi satırında çıkıyor. Betiklerin korumalı alanı kapalı olmalı, komut da `env -i` ile
    çalışmalı; ikisi de `docs/guides/lint.md`'de.
*   [x] **Büyük başlıkların satır aralığı iOS 26'dan önce daha geniş (2026-12-22).** Kapandı (2026-12-25): olduğu gibi kalır. SwiftUI satırları ancak iOS 26'nın `lineHeight(_:)`'ıyla yaklaştırıyor; en
    düşük sürüm oraya çıkınca kendiliğinden biter.
*   [x] **Gösterilip yeniden gizlenen şifre, sonraki ilk harfte siliniyor (2026-12-23).** Kapandı (2026-12-25): olduğu gibi kalır. iOS'un kendi davranışı; kişi her şifre alanında bunu görür.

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
*   [x] **Bir `PantrixTextStyle`'ın yazı tipi bir `AttributedString`'e verilemiyor (2026-12-24).** Kapandı (2026-12-25): `PantrixTextStyle.font(for:)`, stilin fontunu okuyanın yazı boyutunda verir;
    `TypographyCodeSample` onunla yazıldı. `TokenTests` tutar.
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
*   [x] **Dışarıdan basan imleç testleri, ekranda gösterilmeyen bir simülatörde düşüyor (2026-12-24).** Kapandı (2026-12-25): olduğu gibi kalır. testlerin değil simülatörün sınırı: imleç, ekranda gösterilen bir
    simülatörde gönderilir.
*   [x] **Seçim bileşenlerinin salt okunur hâli yok (2026-12-24).** Kapandı (2026-12-24, 13.6), sahibinin kararıyla:
    `readOnly: Bool = false`. Onay kutusunda (üç durumlusunda da), anahtarda, radyo düğmesinde, süzgeç ve seçim çipinde. Basış,
    sürükleme ve odak almaz, soluk çizilmez, adını ve durumunu VoiceOver'a söyler. `SelectionTests` tutar.
*   [x] **Bir çip içeriğinden geniş çizilemiyor (2026-12-24).** Kapandı (2026-12-25): olduğu gibi kalır. SwiftUI'da bir çip içeriği kadardır; genişlik isteyen bir seçim
    `PantrixSegmentButton`'dır.
*   [x] **Beliren bir `PantrixSpinner` kendini duyurmuyor (2026-12-24).** Kapandı (2026-12-25): olduğu gibi kalır. iOS'un kendi `ProgressView`'u da duyurmaz. Duyurmak isteyen ekran
    `AccessibilityNotification.Announcement` ile söyler.
*   [x] **Metin alanlarında dört eksik (2026-12-24).** Kapandı (2026-12-24, 13.6): etikete basmak alanı odaklar; ön ve son ek
    alanın adıyla birlikte okunur; satır sayısı sınırsız bir alan verilen yükseklikte kalır ve içinde kayar; yalnız takvimden ya da
    seçiciden doldurulan bir alan VoiceOver'a onu açan bir düğmedir ve boşken ne istediğini söyler. `TextFieldTests`,
    `DatePickerTests` ve `TouchTests` tutar.
*   [x] **Seçim listesinde ve sayaçta dört eksik (2026-12-24).** Kapandı (2026-12-24, 13.6): geçersiz bir form listeyi hatasının
    üstüne açmıyor, kutuyu görünür yere getiriyor; dar bir kutuda önce seçim kısalıyor, ardındaki not değil; sheet'te açılan
    etiketsiz bir listenin adı var; uzun bir metinle açılan alan sayacını kimse yazmadan söylemiyor.
*   [x] **Bir seçim kutusunun notu VoiceOver'a söylenmiyor (2026-12-24).** Kapandı (2026-12-25): notu olan
    bir kutunun adından sonra notu da okunur; seçim, her kutudaki gibi değeridir. `OverlayTests` tutar.
*   [x] **Dar bir telefonda Elastic seçicinin aralığı kesiliyor (2026-12-24).** Kapandı (2026-12-25, sahibinin kararıyla):
    `timeWindowButtons`, alana ve yanındaki düğmeye 320 puntodan az yer bırakacaksa alanın altına iner. `DatePickerTests` tutar.
    Compose Multiplatform kütüphanesinde aynı değişiklik ayrıca yapılır; `v1.0.0`'da düğmeler alanın yanındadır.
*   [x] **Yüksekliği verilen bir `PantrixAutoResizeTextField` yazısını ona sığdırmıyor (2026-12-24).** Kapandı (2026-12-25): olduğu gibi kalır. SwiftUI verilen yüksekliği yazının boyu seçildikten sonra söyler. Sabit
    yükseklik `minLines` ve `maxLines`'la verilir; demo'da da öyle.
*   [x] **Gösterilen bir şifre kopyalanabiliyor (2026-12-24).** Kapandı (2026-12-25): olduğu gibi kalır. iOS'un kendi uygulamalarında da gösterilen şifre kopyalanır.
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
*   [x] **Bir uyarının içindeki küçük düğme 32 puntoda basılıyor (2026-12-24).** Kapandı (2026-12-25): düğme yine çizildiği kadar yer
    kaplıyor, ama uyarının iç boşluğundan ve iki düğmenin arasının yarısından da basılıyor, 44 puntoya kadar (`pressesBeyond`, bir ortam
    değeri). Buna da yer yoksa denetim bildirir. `TouchTests` tutar.
*   [x] **Yan menünün rayında imleç ve klavye odağı (2026-12-24).** Kapandı (2026-12-25): bölümün kartı imleç bölümün ya da kartın
    üstünde durdukça açık, bu sırada kimsenin klavyesini almıyor; basınca açılan kart klavyeyi alıyor ve satırları oklarla
    geziliyor. `flyout: .panel` klavyeyle açılınca odağı sütunun ilk satırına alıyor, kapanınca bölümün satırına veriyor. Basışı
    `TouchTests`, imleci `PointerTests` tutar; ikincisi iPad ister ve henüz çalıştırılmadı; kartın okları ve odağın gidip gelişi de elle denenmedi.
*   [x] **Üç bileşende klavyeyle yürüyüş eksik (2026-12-25).** Kapandı (2026-12-25): araç çubuğunun gösterilen düğmeleri ve en sonda
    "…" sol ve sağ okla, yan menünün satırları yukarı ve aşağı okla gezilir, uçlarda durur; ikisinde de Home ve End ilk ve sonuncuya
    gider. Sekmelerde Home ve End seçer, Delete kapatılabilen sekmeyi kapatır ve odak seçili sekmeye geçer. Hangi tuşun nereye
    gittiğini `WalkLogicTests` tutar; Tam Klavye Erişimi'yle elle denenmedi, çünkü test aracı okları bir alanın dışına iletmiyor.
*   [x] **Veri ve grafiklerde demo'nun bulduğu on bir eksik (2026-12-25).** Kapandı (2026-12-25, 13.6): tabloda kapalı bir satırın oku
    basılmıyordu, yüklenen satırlar verilen yükseklikten taşıyordu, adsız bir başlık okunuyordu, listede seçili hücrenin
    çerçevesi üstteki yazıya biniyordu; JSON ve fark görünümü bir satıra giderken sayfayı da kaydırıyordu; tembel ağaç,
    dalı o anda açılan bir satıra gidemiyordu; ağaç satırlarının etiketi ölçününkinden ayrıydı; grafikte ekran okuyucu yalnız ilk
    seriye basabiliyordu, gezgin şeridi sayfayı kaydıran parmağı da alıyordu; grafta tuşla tekerlek yakınlaştırmıyordu; kısa sayfalama satırı sayfanın değiştiğini söylemiyordu.
    `DataTests`, `DataLogicTests`, `ChartViewTests` ve `ChartHandTests` tutar; çerçeveye, adsız başlığa ve sayfalamanın söylediğine ekranda ve
    kodda bakıldı.
*   [x] **Veri bileşenlerinde klavye ve imleç (2026-12-25).** Kapandı (2026-12-25).
    *   Tablo: odağın geldiği hücre görünmeyen bir kolondaysa tablo oraya kayar (`KeyTests`). Kaydırılacak bir şey varken satırların
        kendisi bir duraktır; oklar, Page Up, Page Down, Home ve End onu kaydırır (`ScrolledByKeys`, hesabını `DataLogicTests` tutar).
    *   Sayfalama: uca gelen düğme odağını ekrandaki sayfaya, kısa satırda öteki yandaki düğmeye verir (`DataLogicTests`); "sayfaya
        git" alanı Return'den sonra odağını tutar (`KeyTests`).
    *   Slayt: iki düğme imleç üstündeyken ya da klavyenin odağı slaytlarda veya düğmelerdeyken görünür, sonra kaybolur ve yeri
        kalır; imleç bastığı noktanın slaydına gider, parmak yine yarılara basar (`PointerTests`, `TouchTests`). Bulunan ve
        düzeltilen: bir slaydın içindeki metin alanında ok tuşu slaydı çeviriyordu (`KeyTests`).
    *   Kod bloğu ve karşılaştırma: tabloyla aynı tuşlar satırlarını kaydırır; karşılaştırmada `⌥` ile oklar değişiklikten değişikliğe
        gider. Tuşları alan bir bileşenin içinde bir metin alanına yazılıyorsa tuşlar alanındır (`KeysHeld`).
    *   Bulunan ve düzeltilen: iPad'de Tab, tuşlarla kayan bir tablonun bir alanından ötekine geçmiyordu (`KeyTests`); ağaç ve JSON
        görünümü basılan satırdan oklarla devam etmiyordu.
    *   Denendi (iPhone 17e simülatörü, dışarıdan gönderilen tuşlarla): tablonun, kod bloğunun ve karşılaştırmanın satırları oklarla,
        Page Down ve End ile kaydı; takvim ve ağaç basılan yerden oklarla gezildi. Test oturumu tuştan önce klavyeyi çıkardığı için
        bunları bir test tutmuyor. Denenmedi: sayfalamanın ve slaytın düğmeleri Tam Klavye Erişimi'yle.
*   [x] **Uyarlanabilir sayfaların bulduğu dört eksik (2026-12-25).** Kapandı (2026-12-25, 13.6): analitik olaylarının değerleri küçük harfle
    başlıyordu (`solid`), öteki kütüphanede büyük (`Solid`); destek panelinin yanındaki içeriğin en dar yeri 320 yazılmıştı, ölçüde
    360; durum çubuğunda dar basılan düğmeyi tanılama çubuğun adıyla bildiriyordu; `minTouchTarget` belgesi yapmadığı bir
    denetimi vaat ediyordu. `ButtonTests` ve `ContainerTests` ilk ile üçüncüyü tutar.
*   [x] **İki panelli iskeletlerde klavye ve VoiceOver (2026-12-25).** Kapandı (2026-12-25): üste açılan paneli ve sheet'i Escape,
    `⌘.` ve VoiceOver'ın kaçış hareketi, sheet'i kenardan kaydırma da kapatıyor; ikisi birden açıkken önce sheet kapanır. Örtülen
    alan klavyeyi bırakıyor, örten gidince geri alıyor; Tab örtülen bir alana gitmiyor. Sheet'in içi `pantrixWindow`'da kendi yerini
    okuyor. Tutamacı parmak yine 44 puntoda tutuyor, ama panellerin kenarındaki basış ve kaydırma panelin; imleç yalnız aradaki
    boşluktan tutuyor. `KeyTests`, `TouchTests` ve `PaneTests` tutar. Alan olmayan bir düğmenin odağı (Tam Klavye Erişimi) sheet'e
    ve panele taşınıyor, dönüşte çıktığı düğmeye değil panelin ilk düğmesine gider; elle denenmedi.
*   [x] **Açılan pencere, klavyeyle basılan düğmenin yarısını bilmiyor (2026-12-25).** Kapandı (2026-12-25): olduğu gibi kalır. iOS'ta bir düğme klavyenin odağını yalnız Tam Klavye Erişimi açıkken alır;
    simülatörde açılamıyor, denenmeden yazılmadı. Dokunarak açılanlar doğru yarıda.
*   [x] **Bir uygulama en dıştaki temaya kendi pencere sınırlarını veremiyor (2026-12-25).** Kapandı (2026-12-25): `PantrixTheme(breakpoints:)`. İçerik de üstünde açılanlar da onlarla sınıflanır; içerideki bir
    temaya da verilebilir. `ThemeTests` tutar. iOS'a özgü bir parametredir: `Parity/known-differences.txt`.
*   [x] **`PantrixPlatform.showFocusRingOnlyForKeyboard` hiçbir şey yapmıyor (2026-12-25).** Kapandı (2026-12-25): `false` iken, basılınca tuşları alan bir takvim, ağaç ya da grafik halkasını basınca da
    gösterir. Temadan okunup başka bir temaya verilen dokunma hedefi bir daha büyümez. `DatePickerTests` ve
    `PlatformTests` tutar.
*   [x] **`PantrixTopBar`'da boş bir gezinme düğmesi yer kaplıyor (2026-12-25).** Kapandı (2026-12-25): hiçbir şey vermeyen bir
    `navigationIcon` ya da `actions` başlıktan yer almıyor, katlanan iPhone'un kapağındaki sütunda da boş bir kapsül çizmiyor.
    `ContainerTests` tutar; kapaktaki sütuna bakılmadı.
*   [x] **Bir dalı açan eylemin adı bir durum sözü (2026-12-25).** Kapandı (2026-12-25): `PantrixStrings`'in iki yeni sözü var,
    `expand` ve `collapse` (Genişlet, Daralt; توسيع, طي). Ağacın dalı, JSON görünümünün değeri ve grafın kartı VoiceOver'ın
    eylemler listesinde onlarla adlanır; değerleri "Genişletildi" ve "Daraltıldı" olarak kalır. Ölçüde bu sözler yok, gerekçesi
    `Parity/known-differences.txt`'de. `DataTests` ("what opens a branch, a value and a card says what it does") ve
    `LanguageTests` tutar.
*   [x] **Tablo, VoiceOver'a hücrenin satırını ve kolonunu söylemiyor (2026-12-25).** Kapandı (2026-12-25, sahibinin kararıyla):
    hücrenin ardından kolonunun adı okunur, "3, Letters" (`accessibilityCustomContent`; `VoiceOverTests` tutar). Satırın ve
    kolonun sırası söylenmez, basılan bir satır da eskisi gibi bütün yazılarını tek düğme olarak söyler.
    *   Ne: Compose Multiplatform kütüphanesi tablonun boyutunu ve her hücrenin yerini bildirir. SwiftUI'da bunun değiştiricisi yok.
    *   Denendi (2026-12-25, iOS 27.3, VoiceOver'la dinlenerek): SwiftUI'ın kendi erişilebilirlik öğesi iki protokolü de
        (`UIAccessibilityContainerDataTable`, `…DataTableCell`) taşıyor ama hep boş cevap veriyor (0 satır, `NSNotFound`), onu
        dolduracak açık bir yol yok; `Grid` da doldurmuyor. Hücreye `accessibilityRepresentation` ile, yerini bilen bir `UIView`
        verilince VoiceOver ne satırı ne kolonu söyledi, çünkü üstündeki öğe tablo değil; hücreler ayrı bir tablo nesnesine
        bağlanınca VoiceOver onları hiç gezmedi.
*   [x] **iPad'de Tab, kaydırılan bir görünümün görünen son alanından sonra ilk alana dönüyor (2026-12-25).** Kapandı (2026-12-25,
    sahibinin kararıyla): kütüphanenin işi değil. Kütüphanenin hiçbir kodu olmayan, SwiftUI'ın kendi alanlarından bir `ScrollView`'da
    da oluyor (iPad mini simülatörü, iOS 27.3). Hep değil: aynı görünümde bir koşu alttaki satırlara geçti. Fiziksel klavyeyle
    denenmedi.
    *   Test oturumunda Tab'ın ara sıra kaybolması da araçtandır: oturum her tuştan önce klavyeyi çıkarıp takar. Klavye takılı
        tutulunca tablodaki 20 Tab'ın 20'si gitti; `KeyTests` kaybolanı bir kez daha basar.
*   [x] **Yüksekliği verilen kısa tablo o yüksekliği doldurmuyor (2026-12-25).** Kapandı (2026-12-25):
    `PantrixDataTableStyle(fillsHeight: true)` tabloya verilen yüksekliğin tamamını kaplatır, ayağı dibe koyar. Verilmezse eskisi
    gibi satırları kadardır: SwiftUI kesin bir yükseklikle en çok olanı ayırmaz, düz bir sayfadaki üç satırlık tablo ekranı
    doldururdu. Kayan bir sayfada bir şey değiştirmez. Demo'nun sayfalı tablosu onu kullanır; `DataTests` tutar.
*   [x] **Kod düzenleyicide iki eksik (2026-12-25).** Kapandı (2026-12-25): bir işaretin `description`'ı üstünde durduğu harflere
    bağlanır (`accessibilityTextCustom`); imleç satıra gelince VoiceOver onu satırın sözlerinden sonra okur: "let name = 1 Changed"
    (`VoiceOverTests`, `CodeEditorTests`). Düzenleyiciye ilk gelişte okunan metinde söylenmez, boş bir satırın işareti de
    söylenmez: bağlanacak harfi yoktur. İmleçle açılan ileti, imleç sözcükten ya da iletinin kendisinden ayrılınca
    0,3 saniye, üstündeyken hep durur (`CodeEditorTests`; dışarıdan basan `PointerTests` pencerede gösterilen bir iPad ister).
    Kalan: imlecin değil yazı imlecinin satırındaki ileti, başka bir sözcüğün üstüne gelinince onunkine yer verir; ölçüde de öyle.
*   [x] **Kendi düğmelerinden dar kalan sayfalama yerinden taşıyor (2026-12-25).** Kapandı (2026-12-25): düğmelerinden de dar bir
    yerde kısa satır, başladığı yandan küçültülerek çizilir ve küçük hâliyle basılır. `DataTests` soldan ve sağdan tutar.
*   [x] **Kendiliğinden daralan yan menü pencerenin genişliğine bakıyor (2026-12-25).** Kapandı (2026-12-25): menü, içinde durduğu
    `PantrixScaffold`'un ya da panelin genişliğine bakıyor (`PantrixTwoPane`'inki de içinde). Uygulamanın kendi kutusunun genişliğini
    SwiftUI içindekine söylemiyor; orada yeri bir `PantrixWindowFrame` söyler, belgesinde yazıyor. `NavigationTests` tutar.
*   [x] **Klavyenin odağı bir ipucunu açmıyor (2026-12-24).** Kapandı (2026-12-25): olduğu gibi kalır. iOS'ta düğmeler klavyenin odağını yalnız Tam Klavye Erişimi açıkken alır, o
    da adını kendisi gösterebilir.
*   [x] **Kapanan bir katman VoiceOver'a söylenmiyor olabilir (2026-12-25).** Kapandı (2026-12-25): doğruydu. Katman kapanırken VoiceOver, açılırken üstünde durduğu şeye döner (`WindowLayer`);
    `VoiceOverTests` iPad mini'de dinleyerek tutar.
*   [x] **Kendi alanı odağı bırakan bir katman tuşlarını duymuyor olabilir (2026-12-25).** Kapandı (2026-12-25): denendi, yarısı doğru çıktı. Alanı odağı bırakan bir dialog `⌘.`'yı duyuyor ve kapanınca
    klavyeyi sayfadaki alana veriyor. İçeriğine bağlanan bir kısayol ise içeride bir şey odağı alana kadar
    duyulmuyordu; artık katman onu kendisi çalıştırır. `KeyTests` ikisini de dışarıdan basarak tutar.
*   [x] **Sayfanın bir kısayolu, üstündeki katmanda aynı tuşları kapatıyor (2026-12-25).** Kapandı (2026-12-25): tuşları alan bir katman, açıldığı yerin kısayollarını unutur; aynı tuşlarda katmanınki
    çalışır, sayfanınki altında duyulmaz. `KeyTests` tutar.
*   [x] **Dosyalarda ve paylaşmada eksikler (2026-12-25).** Kapandı (2026-12-25): kütüphanenin yaptığı kopyalar bir gün sonra, yenisi yapılırken silinir (`FileTests`);
    seçicinin belgesi kopyayı, dışarıda kalan dosyayı ve fotoğrafların türe göre ayrılmadığını söylüyor. `onPaste`
    iOS'un `⌘V`'sini duyar, iOS sorarsa soruyu o sorar. Sistemin kendi pencereleri (seçici, kaydetme, paylaşma)
    testlerde açılmıyor: yerlerine `PantrixTesting`'dekiler geçer.
*   [x] **Bazı bileşenler adsız kalınca bildirilmiyor (2026-12-25).** Kapandı (2026-12-25): olduğu gibi kalır; ölçü de böyle. Adı `nil` verilen bir düğme, yanındakinin yaptığını yapan
    bir düğmedir ve belgesi bunu söyler. Bildirilen, adı boş yazılandır.
*   [x] **İskeletler yatay bir telefonda iki ayrı genişlik okuyor (2026-12-25).** Kapandı (2026-12-25): olduğu gibi kalır; ölçüde de panellere, güvenli alanın içinde kalan yer sorulur. Çentiğin iki
    yanı panele yer vermez, iki panel dar kalırdı. Rehberler tuzak olarak anlatıyor.
*   [x] **`PantrixTwoPane` panellerine kendi yerlerini söylemiyor (2026-12-25).** Kapandı (2026-12-25): panelin içindekiler, öteki
    iskeletlerdeki gibi, panelin kendi boyutunu `pantrixWindow` olarak okuyor. Duruş pencereninki kalıyor, bir kitabın yarısında
    `paneCount()` yine 2 der; rehberde yazıyor. Compose Multiplatform kütüphanesinde panel pencereyi okuyor. `PaneTests` tutar.
*   [x] **Önizleme temasına dil ve yazı boyutu verilemiyor (2026-12-25).** Kapandı (2026-12-25): yeni parametre gerekmiyor. Temanın dışına konan SwiftUI'ın kendi `.environment(\.locale, …)`
    ve `.dynamicTypeSize(…)`'ı çalışıyor; `docs/guides/previews.md` anlatıyor.
*   [x] **`PantrixTextArea(…) { gönder() }` derlenmiyor (2026-12-25).** Kapandı (2026-12-25): `onSubmit`'in belgesi adıyla yazıldığını ve sondaki closure'ın `leadingIcon` olduğunu
    söylüyor.
*   [x] **Testi olmayanlar (2026-12-25).** Kapandı (2026-12-25): iskeletin alt çubuğunun üstüne gelen klavyeyi ve SwiftUI'ın `.sheet`'inin üstünde açılan
    dialog'u `TouchTests`, uygulamanın verdiği `accessibilityIdentifier`'ı ve yazılan metnin hiçbir olayda
    geçmediğini `TextFieldTests` tutar.
*   [x] **Gezinme çubuğu ile rayın hedefleri oklarla gezilmiyor (2026-12-25).** Kapandı (2026-12-25): ikisi de yan menü gibi oklarla, Home ve End ile gezilir ve hiçbir hedefi seçmez. Yürüyüşün
    kuralını `WalkLogicTests` tutar; tuşlar elle denenmedi.
*   [x] **İçinde tek bir alan olan sheet'te VoiceOver alanın yerini yanlış biliyor (2026-12-25).** Kapandı (2026-12-25): sürükleme alanı artık yalnız parmak için; öğe ekran okuyucuda çizildiği yerde. `OverlayTests`
    tutar.
*   [ ] **Tema canlandırmayla değişince grafikler renklerini birden değiştiriyor (2026-12-25).**
    *   Nerede: `Sources/PantrixCharts`, grafiklerin çizildiği tuval.
    *   Ne: `darkTheme` `withAnimation` içinde değişince ekranın bütün renkleri yavaşça geçiyor; grafiğin çizgileri ve ızgarası
        ilk karede yeni temanın rengini alıyor. Yarım saniye, açık zeminde koyu temanın ızgarası görünüyor. Tanıtım filmi
        çekilirken görüldü (iPhone Duo simülatörü). Demo temayı canlandırmadan değiştirir; onda görülmez.
    *   Öneri: çizimin renkleri de değerler gibi canlandırılır, ya da grafik tema değişince eski çizimden yenisine erir.
*   [x] **Düz açılan iPhone Duo'da liste ve ayrıntı yan yana gelmiyor (2026-12-26).** Kapandı (2026-12-26, 1.0.1): iskelet düz
    açılan katlanan ekranı kendisi tanır, ikisine en az genişlikleri kalıyorsa iki panel gösterir; yeni bir ayar yok.
    *   Nerede: `Sources/PantrixComponents/Container/ListDetail/ListDetailScaffold.swift`, `paneCount`.
    *   Ne: iç ekran yatayda 951 nokta; iOS sağda 84 noktayı saatine ayırıyor, ray da 80 alıyor. İskelete 787 nokta kalıyor,
        iki panel ise 840'tan başlıyor: düz açıkken tek panel, kitap gibi tutulunca iki panel. Bir ekran bunu yalnız temanın
        `breakpoints`'iyle değiştirebilir, o da bütün uygulamayı değiştirir.
*   [x] **Kayma sürerken ekran kapanırsa kare sayacı durmuyor (2026-12-26).** Kapandı (2026-12-26): sayaç, işi bitince kendisini
    durdurur. `GlideTests` tutar; düzeltmeden önce tabloda da grafta da düşüyordu.
    *   Nerede: `Sources/PantrixComponents/Data/Common/SidewaysScroll.swift`, `Glide`. Onu tablo ile kod bloğunun yana kayması
        (`SidewaysScroll`) ve graf (`PantrixGraphState`, `GraphMotion`) kullanıyor.
    *   Ne: `CADisplayLink` hedefini güçlü tutar. Kaymanın sahibi gidince kare işlevi "bitti" diyordu, ama sayacı yalnız sahibi
        durduruyordu: `Glide` bellekte kalıyor ve uygulama kapanana dek her karede çağrılıyordu.
*   [x] **Dosya kaydetmek dosyayı belleğe alıyor ve ana iş parçacığında yazıyor (2026-12-26).** Kapandı (2026-12-26): diskteki
    dosya okunmadan, ana iş parçacığının dışında kopyalanır (`TemporaryFiles.copy`). `FileSaverTests` ile `TemporaryFileTests`
    tutar.
    *   Nerede: `Sources/PantrixFoundation/Files/PantrixFileServices.swift`, `SystemFileSaver.save`.
    *   Ölçülen (iPhone 18 Pro Max simülatörü, hata ayıklama derlemesi, 419 MB'lık dosya): ana iş parçacığının en uzun duruşu
        150 ms'den 15 ms'ye, bellek 480 MB'tan 58 MB'a indi.

*   [x] **`reset()` yarım yazılmış tarihi ve saati silmiyor (2026-12-29).** Kapandı (2026-12-29, 1.1.0): formun alanı kaç kez
    sıfırlandığını tutar, tarih alanı buna bakıp yazısını siler. `DateFieldTests` tutar.
    *   Nerede: `Sources/PantrixComponents/Date/Common/PickerField.swift`; dört tarih ve saat alanı, forma bağlıyken.
    *   Ne: "10/12" yazılıp `form.reset()` çağrılınca yazı alanda kalıyor ve form gönderilemiyor. Değer önce de sonra da boş
        olduğu için alan sıfırlandığını anlamıyor.
    *   Öneri: formun alanı kaç kez sıfırlandığını tutsun, tarih alanı buna bakıp yazısını silsin. Compose Multiplatform
        kütüphanesi 1.1.0'da böyle yaptı.
*   [x] **Devre dışı bir alan formu tutuyor (2026-12-29).** Kapandı (2026-12-29, 1.1.0): alan devre dışıyken kuralını forma
    vermez, gösterilen hata da kalkar. `DateFieldTests` ile `TextFieldTests` tutar.
    *   Nerede: `PickerField.swift`, `typedProblem`; `Sources/PantrixComponents/Inputs/Common/FieldCore.swift`, `SoftLimit`.
    *   Ne: içinde yarım bir tarih varken devre dışı kalan tarih alanı da, sınırını aşan metniyle devre dışı bir
        `PantrixTextArea` da formu göndertmiyor. Kullanıcı ikisini de düzeltemez.
    *   Öneri: alan devre dışıyken kendi kuralını forma vermesin. Compose Multiplatform kütüphanesi 1.1.0'da tarih ve saat
        alanlarında böyle yaptı; metin alanı orada da açık madde.
*   [x] **Metin alanlarının ekran okuyucuya söylediği, Arapçada Latin virgülüyle birleşiyor (2026-12-29).** Kapandı
    (2026-12-29, 1.1.0): `strings.listSeparator` ile birleşir. `TextFieldTests` tutar.
    *   Nerede: `FieldCore.swift`, `spoken`.
    *   Ne: alanın adı, ön ve son eki, zorunlu olduğu ve hatası ", " ile birleştiriliyor; öteki bileşenler dilin kendi
        işaretini (`strings.listSeparator`, Arapçada "،") kullanıyor.
    *   Öneri: burada da `strings.listSeparator`. Öteki dillerde bir şey değişmez.

*   [ ] **Yalnız okunan bir metin alanı, sınırını aşan metniyle formu tutuyor (2026-12-29).** Kodu okunarak bulundu.
    *   Nerede: `FieldCore.swift`, `SoftLimit`; `readOnly` verilmiş, forma bağlı `PantrixTextArea` ve
        `PantrixFilledTextArea`.
    *   Ne: devre dışı alanla aynı durum: kullanıcı metni kısaltamaz, form gönderilmez. Compose Multiplatform kütüphanesinde
        de böyle.
    *   Öneri: iki kütüphanede birlikte karar verilsin; burada `readOnly` da sayılırsa yeter.
*   [x] **Karakterle kısayol, uygulamanın kendi `onKeyPress`'inin aldığı karakterde de çalışıyor (2026-12-30).** Kapandı
    (2026-12-30): kısayolu artık UIKit'in tuş komutu çalıştırır; UIKit komutlara, tuşu hiçbir şey almadıysa gelir. İngilizce
    ve Türkçe klavye düzeninde bir testle dışarıdan basıldı. Aynı işte `isPressed(by:)`'nin "?" gibi bir karakteri hiç
    tanımadığı görüldü (SwiftUI tuşu söyler, `/`, yazılanı değil) ve düzeltildi.
*   [ ] **Kitap gibi tutulan telefonda sayfa açılırken eski sayfanın bölmeleri bir an yer değiştiriyor (2026-12-30).** Tanıtım
    filmi çekilirken görüldü.
    *   Nerede: `PantrixTwoPane`, bir `NavigationStack`'in sayfasında. iPhone Duo 120 derecede, yeni bir sayfa açılırken.
    *   Ne: sistem eski sayfayı sola kaydırır; kat yeri kayan sayfaya göre sağda kaldığı için soldaki bölme genişler, sağdaki
        kaybolur. Üçte bir saniye sürer, sayfa durunca düzelir. Raf'ın ilk sayfasında ve hesabında kaydedildi.
    *   Öneri: sayfa yerinden oynarken kat yeri son durduğu yerdeki haliyle tutulur.
    *   Ne zaman: 1.2.0 (sahibi, 2026-12-30).

## 2. Eşitlik

*   [x] **Ekran görüntüleri kaydedilmiyor ve karşılaştırılmıyor (2026-12-22).** Kapandı (2026-12-23, 13.4 1. aşama):
    `./pantrix screenshots`, ve testlerin içinde `ScreenshotTests`. Pay: yükseklikte 6 nokta, farklı çizilen piksel binde 5.
*   [x] **Tuşların `⇧` işareti soluk çiziliyor (2026-12-23).** Kapandı (2026-12-23, 13.4 4. aşama): işaretler sistemin yazı
    tipiyle yazılır; görüntüler yeniden kaydedildi.
*   [x] **Token'ları ve sözcükleri karşılaştıran testler yok (2026-12-22).** Kapandı (2026-12-22, 13.3): `TokenTests` ve
    `LanguageTests`, `Parity/`'deki iki dosyayla değer değer karşılaştırır.
*   [x] **`PantrixTimeWords`'ün sözcükleri `words.json`'da yok (2026-12-22).** Kapandı (2026-12-25): `Parity/pin.json`, o dosyanın özetini de tutar; `parity follow` özet değişince
    `TimeWordsTests` ile elle karşılaştırılmasını söyler.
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

*   [x] **GitHub'ın özel açık bildirimi, depo açılınca elle açılacak (2026-12-22).** Kapandı (2026-12-25): sahibi açtı;
    `SECURITY.md` onu tek kanal olarak gösteriyor.
