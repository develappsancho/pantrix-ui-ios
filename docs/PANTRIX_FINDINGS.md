# 🔎 Pantrix UI Bulguları

Bu belge, bu kütüphane yazılırken Pantrix UI'ın Compose Multiplatform kütüphanesinde görülen eksikleri ve hataları tutar.
Ölçü o kütüphanedir: burada aynısı yazılırken ya da ikisi yan yana konurken göze çarpan bir şey oraya yazılmaz, buraya
yazılır.

*   **Ne girer:** o kütüphanenin bir bileşeninde, token'ında ya da sözcüğünde yanlış ya da eksik olan. Yalnızca bu kütüphanenin
    olan [OPEN_ITEMS.md](./OPEN_ITEMS.md)'ye girer.
*   **Nasıl tutulur:** her madde nerede olduğunu, ne olduğunu, önerilen düzeltmeyi ve durumunu söyler. Düzeltme o kütüphanenin
    kendi kurallarıyla ve sahibinin onayıyla yapılır; buraya, izlenen commit onu içerince gelir. Kapanan madde silinmez:
    işaretlenir ve ne zaman, neyle kapandığı yanına yazılır.
*   **Yazarken:** bu depo açıktır, o depo değil. Bir bulgu bileşenin adını ve gördüğünü söyler, o deponun kodunu ya da
    dosyalarının yerini değil.
*   **İşaretler:** `[ ]` açık, `[x]` kapandı.

## 1. Bileşenler

*   [x] **Seçim yokken saat seçici, seçilemeyen saatlerle açılıyor (2026-12-23).**
    *   Nerede: `PantrixTimePicker`; burada da aynıydı.
    *   Ne: seçim yokken sütun ilk değerini üst satırdan gösterir. `minTime` 09:00 olan bir seçicide görünen beş saatin hepsi
        (00–04) soluktur; seçilebilen ilk saat ancak kaydırılınca görünür.
    *   Öneri: seçim yokken sütun seçilebilen ilk değerden başlasın, iki kütüphanede birlikte.
    *   Durum: kapandı (2026-12-23). İki kütüphanede birlikte düzeltildi, sahibinin sözüyle; o kütüphanenin commit'i 5.
        aşamanın sonunda izlenir.
    *   Kural: her sütun seçilebilen ilk değeri üst satırda göstererek açılır; o değer sütunun sonuna yakınsa sütun sonunda durur
        (`minTime` 22:30: 23 orta satırda). Saat alanının seçicisi şimdiki saatin çevresinde açılmaya devam eder, ama o saatin
        seçilebilen hiçbir dakikası yoksa bütün sütunlar seçilebilen ilk değerden açılır. Seçilen değerin orta satıra kayması
        değişmez.
*   [x] **Arapçada Elastic seçicinin sayı kutuları Batı rakamlarıyla açılıyor (2026-12-23).**
    *   Nerede: `PantrixElasticDatePicker`'ın hızlı menüsü, göreli ucu ve kendiliğinden yenilemesi; burada da aynıydı.
    *   Ne: alanın kendisi "آخر ١٥ دقيقة" derken hızlı menünün kutusu "15", yenilemeninki "5" yazıyor. Tarih ve saat alanları dilin
        rakamlarını kullanıyor.
    *   Öneri: kutular da dilin rakamlarıyla (`strings.digits`) açılsın, iki kütüphanede birlikte.
    *   Durum: kapandı (2026-12-23). İki kütüphanede birlikte düzeltildi, sahibinin sözüyle; o kütüphanenin commit'i 5.
        aşamanın sonunda izlenir.
    *   Kural: üç kutu da dilin rakamlarıyla açılır. Yazılan, hangi yazının rakamıyla olursa olsun dilin rakamlarına çevrilir:
        rakam olmayanlar atılır, en çok dört rakam kalır, baştaki sıfır durur. Türkçede "٤٥" 45, Arapçada "4x5" ٤٥ olur.
*   [x] **Arapçada bazı adlar ekran okuyucuya Latin virgülüyle söyleniyor (2026-12-23, 1.0.0'da).**
    *   Nerede: saat alanının yer tutucusu ("saat, dakika"), `PantrixElasticDatePicker`'ın kutuları ile yenilemesinin adı, rozetli
        bir gezinme hedefi; burada da aynı, ayrıca seçim listesi ve seçim satırlarında.
    *   Ne: 1.0.0 ekran okuyucuya söylenenleri dilin kendi işaretiyle (`strings.listSeparator`, Arapçada "،") birleştiriyor. Tarih
        alanı bunu yapıyor; saat alanı ve yukarıdakiler ", " yazıyor.
    *   Öneri: buralarda da `strings.listSeparator`.
    *   Durum: kapandı (2026-12-29), Compose Multiplatform kütüphanesinin 1.1.0'ına girdi. Orada tablo başlığı, ağaç
        satırı, graf, JSON ve fark görünümü de dilin kendi işaretine geçti. Burada düzeltildi (2026-12-24).
*   [x] **Slayt sahnesinin iOS görüntüsü yarım (2026-12-24, 1.0.0'da).**
    *   Nerede: `PantrixCarousel`'in kaydedilen iOS görüntüsü.
    *   Ne: sahne çizildiği pencereden uzun; son örneğin slaydı görüntüde yok, yalnızca altındaki düğmeler duruyor. Bir
        değişiklik onu bozsa görüntü söylemez.
    *   Öneri: sahne kısaltılsın ya da iki sahneye bölünsün.
    *   Durum: kapandı (2026-12-29), Compose Multiplatform kütüphanesinin 1.1.0'ına girdi. Sahne ikiye bölündü; görüntü
        üç platformda da yarımmış. Burada görüntü bütün.
*   [x] **Düzenleyicide işaretli satır iOS'ta tek renkle yazılmıyor (2026-12-24, 1.0.0'da).**
    *   Nerede: `PantrixCodeEditor`, `lineMarks`.
    *   Ne: belgesi, işaretli bir satırın işaretin zemininde okunan tek renkle yazıldığını söylüyor. iOS görüntüsünde satırın
        parçaları kendi renklerinde duruyor: sarı zeminde turuncu sayı, yeşil metin. `PantrixCodeBlock` tek renkle yazıyor.
    *   Öneri: işaretin rengi satırın parçalarının üstüne gelsin.
    *   Durum: kapandı (2026-12-29), Compose Multiplatform kütüphanesinin 1.1.0'ına girdi. Masaüstünde de öyleymiş.
        Burada satır tek renkle yazılır.
*   [x] **Ölçüm çubuğunun açıklaması `alignment`'ına uymuyor (2026-12-24, 1.0.0'da).**
    *   Nerede: `PantrixMeterGroup`, `legend`.
    *   Ne: açıklama satırların genişliği kadar yer alıyor ve hep başa yaslanıyor; varsayılanı ortalamak olan
        `ChartLegendAlignment` yalnızca satırları birbirine göre hizalıyor. Öteki grafiklerde açıklama grafiğin genişliğinde
        ortalanıyor.
    *   Öneri: açıklama çubuğun genişliğini alsın.
    *   Durum: kapandı (2026-12-29), Compose Multiplatform kütüphanesinin 1.1.0'ına girdi. Burada açıklama çubuğun
        genişliğinde hizalanır.
*   [x] **detekt'in `UntaggedControl`'ı basılan kartı ve etiketi saymıyor (2026-12-24, 1.0.0'da).**
    *   Nerede: uygulamalar için olan kuralın bileşen listesi.
    *   Ne: `PantrixCard` ve `PantrixTag`, `onClick` verilince bir düğme gibi basılıyor ama listede yoklar; `tagKey`'siz
        yazılırsa kural susuyor. `PantrixListItem` için aynı durum listede var.
    *   Öneri: ikisi de "yalnızca `onClick` ile basılanlar" arasına girsin.
    *   Durum: kapandı (2026-12-29), Compose Multiplatform kütüphanesinin 1.1.0'ına girdi. Buradaki kural ikisini de
        sayıyor.
*   [x] **Demo'da `Spacious` yoğunluğunun iki Türkçe adı var (2026-12-24, 1.0.0'da).**
    *   Nerede: demo'nun "Ayarlar"ı ve "Yoğunluk" sayfası.
    *   Ne: ayarlarda "Ferah", sayfanın seçicisinde "Geniş" yazıyor; "Geniş" aynı demo'da pencere genişliğinin de adı.
    *   Öneri: ikisi de "Ferah" olsun.
    *   Durum: kapandı (2026-12-29), Compose Multiplatform kütüphanesinin 1.1.0'ına girdi. Buradaki demo'da ikisi de
        "Ferah".
*   [x] **Demo'da "Kaydedildi" haberi görünmeden siliniyor (2026-12-24, 1.0.0'da).**
    *   Nerede: demo'nun "Button" sayfası, `ButtonLoadingAndDisabled`.
    *   Ne: snackbar `LaunchedEffect(saving)`'in içinden, `saving = false` yazıldıktan sonra gösteriliyor. Anahtar değişince o
        coroutine iptal olur, iptal de snackbar'ı kaldırır. Kodu okunarak bulundu, çalıştırılarak denenmedi.
    *   Öneri: haber `rememberCoroutineScope()` ile gösterilsin.
    *   Durum: kapandı (2026-12-29), Compose Multiplatform kütüphanesinin 1.1.0'ına girdi. Buradaki örnekte haber
        görünüyor.
*   [x] **Demo'da form düğmesi, snackbar kapanana kadar yükleniyor kalıyor (2026-12-24, 1.0.0'da).**
    *   Nerede: demo'nun "Button" sayfası, `ButtonSubmitsAForm`.
    *   Ne: `snackbars.show` `form.submit`'in içinde bekleniyor ve snackbar kalkmadan dönmüyor; form da o sürede gönderiliyor
        sayılıyor. Kodu okunarak bulundu, çalıştırılarak denenmedi.
    *   Öneri: haber `submit`'ten sonra gösterilsin.
    *   Durum: kapandı (2026-12-29), Compose Multiplatform kütüphanesinin 1.1.0'ına girdi. Buradaki örnek öyle.
*   [x] **Demo'nun öğe sayfalarında metniyle uyuşmayan dört yer (2026-12-24, 1.0.0'da).**
    *   Nerede ve ne: `ImagePlain`, resmin açıklaması olmadığını söylüyor, kodunda var. "Skeleton" sayfası bandı "açık" diye
        anlatıyor, koyu temada band bloktan koyu. `ChipChoices` "ilk satır" diyor, örnekte tek satır var.
        `ButtonGroupShapeAndStyle`'da "İleri"nin İngilizcesi "Next", yanındaki düğme "Back".
    *   Öneri: metinler koda uydurulsun; "İleri" "Forward" olsun.
    *   Durum: kapandı (2026-12-29), Compose Multiplatform kütüphanesinin 1.1.0'ına girdi. Buradaki sayfalarda dördü de
        doğru.
*   [x] **Demo'nun alan sayfalarında iki küçük metin yanlışı (2026-12-24, 1.0.0'da).**
    *   Nerede ve ne: "Auto Resize Text Field"ın salt okunur bakiyesi İngilizcede "125000000000000.00" diye çevrilmiş, onu
        gruplayan `GroupedInThousands` ise virgül arıyor: "…000..00" yazar. `TextFieldPrefixAndSuffix`'in Türkçesi
        "alttaki satır onu adresin önüne koyar" diyor, kod ve İngilizcesi ardına koyuyor.
    *   Öneri: İngilizce değer virgülle kalsın; Türkçe cümle "ardına" olsun.
    *   Durum: kapandı (2026-12-29), Compose Multiplatform kütüphanesinin 1.1.0'ına girdi. Buradaki sayfalarda ikisi de
        doğru.
*   [x] **Demo'nun katman ve gezinme sayfalarında metniyle uyuşmayan beş yer (2026-12-24, 1.0.0'da).**
    *   Nerede ve ne: `CommandPaletteConsole`, uygulamanın kendi boş yerini görmek için "zzz" yazdırıyor; bir şey yazılınca
        "Çökmeler" hep yükleniyor, boş yer hiç görünmüyor. `SheetOwnColors`, içeriğin yazısına `color` verilmesi gerektiğini
        söylüyor; `SheetColors.content` onu başlığın renginden kendisi alıyor. "Menu" sayfası dar penceredeki sheet'in
        başlığı olmadığını söylüyor, `title` onun başlığı. `NavigationBarBadge`, `PantrixIcons`'ta dolu biçimler olmadığını
        söylüyor, `StarFilled` ve ötekiler var. İngilizce saatlerin kimi "09:00", kimi "14.00" yazılmış.
    *   Öneri: metinler koda uydurulsun; palet örneğinde arama bitince yükleme de bitsin.
    *   Durum: kapandı (2026-12-29), Compose Multiplatform kütüphanesinin 1.1.0'ına girdi. Buradaki sayfalarda beşi de
        doğru.
*   [x] **Demo'nun veri ve grafik sayfalarında metniyle uyuşmayan yerler (2026-12-25, 1.0.0'da).** Kodu okunarak bulundu.
    *   Grafikler: `LineChartNumeric`, zirvenin çizgisinin hiçbir ölçümün yerinde olmadığını söylüyor; 9,6 km satırlarda var.
        `AreaChartPlain` değerlerin kısa yazıldığını söylüyor, `format` yalnız " GB" ekliyor. `SparklineExport`'un adı "son on
        iki gün", verisi on iki hafta. Bir ölçek örneği, uç verilmese iki çizginin aynı yükseklikte görüneceğini söylüyor;
        `reference` ucu zaten ona çekiyor. `BarChartLongNames`'te "ucları" yazılmış, doğrusu "uçları".
    *   Veri: "Code Block" sekiz tür parça olduğunu söylüyor, `CodeTokenKind`'da on tane var. "Diff View"ün ilk örneğinde
        `active` satırı da değişiyor, metin "geri kalanı aynı" diyor. "Data Table" sabit kolonların tablonun yarısından çoğunu
        kaplayınca kaydığını söylüyor, sınır 0,6; ok da satırın başında değil sonunda. "Tag" sayfası basılan şeyin çip
        olduğunu söylüyor, `TagWithAMenu` bir etikete bastırıyor.
    *   Kod: `TreeViewOwnColors` kılavuz çizgisinin rengini veriyor, çizgiler kapalı. `Graph`'ın düzey düğmelerinin etiketi
        Türkçe sözden geliyor (`level_Tümü`), dil değişince değişmese de bir testin yazacağı şey değil.
        `JsonViewSearchControlled`'da arama açıkken basılan satır, aramanın açtıklarını da ekranın kendi kümesine katıyor.
    *   Öneri: metinler ve örnekler koda uydurulsun.
    *   Durum: kapandı (2026-12-29), Compose Multiplatform kütüphanesinin 1.1.0'ına girdi. Buradaki sayfalarda hepsi
        doğru.
*   [x] **Serileri ayrı okunan bir grafikte ekran okuyucu yalnız ilk seriye basabiliyor (2026-12-25, 1.0.0'da).**
    *   Nerede: `chart/cartesian/PlotCanvas.kt`, `PlotStrips`.
    *   Ne: bir yerin basışı hep ilk serinin değerini veriyor; `ChartTooltip(shared = false)` iken ikinci serininkine ekran
        okuyucuyla ulaşılamıyor, seçim de hangi seri olduğunu söylemiyor. Kodu okunarak bulundu.
    *   Öneri: öteki seriler, o yerin öğesinde birer eylem (`customActions`) olsun.
    *   Durum: kapandı (2026-12-29), Compose Multiplatform kütüphanesinin 1.1.0'ına girdi. Burada öyle yapıldı
        (2026-12-25).
*   [x] **Kayıt listesine dönen tabloda seçili hücrenin çerçevesi üstteki satırın yazısına biniyor (2026-12-25, 1.0.0'da).**
    *   Nerede: `data/datatable/DataTableList.kt`, `RecordLine`; `framedAround(around = cellPadding / 2)`.
    *   Ne: çerçeve dört yana 8 dp taşıyor, bir kaydın satırları arasında 4 dp var. Dar bir ekranda "Data Table" sayfasının "Seçili hücre"
        örneğinde görünüyor; burada aynı ölçüyle çizilince ekranda görüldü, orada kodu okunarak bulundu.
    *   Öneri: dikeyde satırların arasından fazla taşmasın.
    *   Durum: kapandı (2026-12-29), Compose Multiplatform kütüphanesinin 1.1.0'ına girdi. Burada düzeltildi
        (2026-12-25).
*   [x] **Demo'nun platform ve uyarlanabilir sayfalarında metniyle uyuşmayan yerler (2026-12-25, 1.0.0'da).** Kodu okunarak bulundu.
    *   "Clipboard" sayfası, kopyalanamayınca bloğun bunu söylediğini yazıyor; düğme hiçbir şey göstermiyor, yalnız `onCopy(false)`
        söylüyor. `AdaptiveTwoPane`, `paneCount()`'un `Large`'dan itibaren üç verdiğini yazıyor; `maxPanes` 2 olduğu için iki
        verir. `AnalyticsConnectorOffline` "ağı kapat" diyor, örnek ağ kapalı açılıyor. `LanguageDateAndList`'in İngilizcesinde
        sözcük paketinin yazdığı virgül eksik.
    *   Kod: `AdaptiveTwoPane`'deki `FoldAwareToolbar` düğmeleri mutlak yerlere koyuyor; sağdan sola bir dilde sıraları ters kalır.
    *   Öneri: metinler koda uydurulsun; sıra yazı yönüyle dönsün.
    *   Durum: kapandı (2026-12-29), Compose Multiplatform kütüphanesinin 1.1.0'ına girdi. Buradaki sayfalarda hepsi
        doğru.
*   [x] **Analitik örneğinde dört eksik (2026-12-25, 1.0.0'da).** Kodu okunarak bulundu, çalıştırılarak denenmedi.
    *   Nerede: `samples/pantrix-analytics/shared`.
    *   Ne: izin, bir gönderim yoldayken geri alınıp yeniden verilirse ve gönderim başarısız olursa, izin alınmadan önceki olaylar yeniden
        kuyruğa giriyor. Bir gönderimin ardından giden olaylar sayacını durdurmuyor, sonraki olay erken gidebiliyor.
        `flush()`, bir gönderim yoldayken hemen dönüyor; arka plana geçen uygulama onu beklemiyor. Siparişin durumu pencere
        sınıfına bakan bir `if`'in içinde hatırlanıyor, sınıf değişince siliniyor. `PANTRIX_VALUES`'da `lines` yok:
        `DiffView`'ün bildirdiği sayı genel olaydan düşüyor.
    *   Öneri: buradaki `Samples/PantrixAnalytics` beşini de ele alıyor, testleriyle.
    *   Durum: kapandı (2026-12-29), Compose Multiplatform kütüphanesinin 1.1.0'ına girdi.
*   [x] **Yarım yazılmış isteğe bağlı bir tarih, formu geçiyor (2026-12-25, 1.0.0'da).** Kodu okunarak bulundu.
    *   Nerede: `elements/form/FormField.kt`, `componentRule`; tarih ve saat alanları.
    *   Ne: bileşenin kendi kuralını forma yalnız metin alanının esnek sınırı veriyor. Yarım kalan ya da aralığın dışındaki bir
        tarih hatasını gösteriyor, değeri ise boş; zorunlu olmayan alanda form geçerli sayılıyor ve tarihsiz gönderiliyor.
        Ekrandan kalkan bir alan da `reset()`'e kadar denetleniyor, `focusFirstError()` onu atlıyor: düğme hiçbir şey yapmamış
        görünüyor.
    *   Öneri: tarih ve saat alanları, yazılan bir gün olmayınca kuralı versin; kalkan alan denetlenmesin.
    *   Durum: kapandı (2026-12-29), Compose Multiplatform kütüphanesinin 1.1.0'ına girdi. Kural dört tarih ve saat
        alanında geçerli; `reset()` yarım yazılanı da siliyor, devre dışı bir alan formu tutmuyor. Bu ikisi burada
        eksik: [OPEN_ITEMS.md](./OPEN_ITEMS.md). Tarih burada düzeltildi (2026-12-25). Ekrandan kalkan alan iki
        kütüphanede de `reset()`'e kadar denetlenir: o kütüphanede sahibinin kararıyla böyle kaldı ve belgelendi, burada
        `ai/skills`'teki `forms.md` onu anlatıyor.
*   [x] **Elastic seçicinin dar yerdeki düğmesinin etiketi belgede yok (2026-12-25, 1.0.0'da).**
    *   Nerede: `PantrixElasticDatePicker`, `tagKey`'in belgesi.
    *   Ne: alanın yanındaki düğme için yalnız `Button_<tagKey>_update` yazıyor; 400 dp'den dar yerde düğme ikonuna iner ve etiketi
        `IconButton_<tagKey>_update` olur. Telefonda yazılan bir test belgedeki adı bulamaz.
    *   Öneri: belgeye ikinci ad eklenir; burada eklendi.
    *   Durum: kapandı (2026-12-29), Compose Multiplatform kütüphanesinin 1.1.0'ına girdi.
*   [x] **`PantrixTwoPane` panellerine kendi yerlerini söylemiyor (2026-12-25, 1.0.0'da).** Kodu okunarak bulundu.
    *   Nerede: `container/twopane/TwoPane.kt`; ötekiler `container/common/ScaffoldPane.kt`, `PaneRoom`.
    *   Ne: liste ve ayrıntı, destek paneli ve masa düzeni içindekilere panelin yerini pencere olarak veriyor; `PantrixTwoPane`'in
        panelindeki bir görünüm `PantrixTheme.window`'da bütün pencereyi okuyor. Dar bir panelde geniş pencerenin düzeni çiziliyor.
    *   Öneri: iki panel de `PaneRoom`'la sarılsın.
    *   Durum: kapandı (2026-12-29), Compose Multiplatform kütüphanesinin 1.1.0'ına girdi. Burada öyle yapıldı
        (2026-12-25).
*   [ ] **Demo: yarıda kesilen bir dönüşten sonra açılan sayfa alttan gelebilir (2026-12-25).** Aynı Navigation 3 sürümünü (1.2.0)
    kullanan başka bir uygulamada, simülatörde ve bir JVM testinde görüldü; demoda denenmedi.
    *   Nerede: demo'nun `navigation/PageTransitions.kt`'si, `PageDisplay`; hata Navigation 3'ün `NavDisplay`'inde görünüyor.
    *   Ne: bir sayfa daha gelirken parmakla geri dönülüp kapatılır, sonra bir sayfa açılırsa, o tek geçişte yeni sayfa üstten değil
        altta kalan sayfanın altından gelir. Sonraki geçiş doğrudur.
    *   Öneri: önce demoda bir testle doğrulansın: iki sayfaya ayrı renk verip üst üste geldikleri noktanın rengine bakmak yeter,
        `PageTransitionTest` yalnız yerlerine bakıyor.
    *   Durum: açık (2026-12-29). Demoda bir testle doğrulandı: hata Navigation 3 1.2.0'ın `NavDisplay`'inin içinde ve
        dışarıdan düzeltilemiyor. O kütüphanenin açık maddelerinde duruyor, Navigation 3 her yükseltildiğinde yeniden
        bakılacak. Buradaki demoyu ilgilendirmez.
*   [x] **Düz açılan katlanan telefonda liste ve ayrıntı yan yana gelmiyor (2026-12-26, 1.0.0'da).** Kodu okunarak bulundu.
    *   Nerede: `container/listdetail/ListDetailScaffold.kt`, `box.paneCount(most)`.
    *   Ne: iki panel iskeletin kendi yeri 840 dp olunca geliyor. Açılınca 901 dp olan bir katlanan telefonda 80 dp'lik ray çıkınca
        821 dp kalıyor: düz açıkken tek panel.
    *   Öneri: içinden dik bir kat yeri geçen iskelet, kat yeri düz dururken de, ikisine en az genişlikleri kalıyorsa iki panel
        göstersin.
    *   Durum: kapandı (2026-12-29), Compose Multiplatform kütüphanesinin 1.1.0'ına girdi. Burada öyle yapıldı
        (2026-12-26).
*   [x] **Bir uygulamanın tasarımının istediği on stil ve renk alanı yok (2026-12-27, 1.0.0'da).** Bu kütüphaneyi alan bir uygulama
    yazılırken görüldü.
    *   Nerede: `PantrixNavigationRail`, `PantrixFilledTextField` ile onun gibi çizilen alanlar, `PantrixSheet`.
    *   Ne: rayın hapı yalnız ikonun arkasında durabiliyor ve şekli değişmiyor. Dolgulu alanda dinlenirken çerçeve, boşken de küçük
        duran bir etiket, yazılanın ve yer tutucunun kalınlığı istenemiyor. Yan sheet'in çarpısı bir düğmenin içine
        alınamıyor, başlığının kenardan uzaklığı temanın `lg` boşluğuna bağlı.
    *   Öneri: buradaki alanlar aynı adlarla eklensin: rayda `indicatorHoldsLabel` ve `indicatorShape`; dolgulu alanda `textWeight`,
        `placeholderWeight`, `keepsLabelRaised` ve renklerde `outline`; sheet'te `horizontalPadding`, `closeButtonShape`,
        renklerde `closeContainer` ve `closeBorder`.
    *   Durum: kapandı (2026-12-29), Compose Multiplatform kütüphanesinin 1.1.0'ına girdi. Aynı adlarla. Burada eklendi
        (2026-12-27); iki kütüphanede de verilmeyince görünüm değişmiyor.
