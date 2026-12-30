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

## [1.1.0] - 2026-12-30

Bu sürüm Pantrix UI 1.1.0'ı izler. 1.0.2 kullanan bir uygulama olduğu gibi derlenir; yalnızca `PantrixHapticType` üzerinde
`default`'u olmayan bir `switch`'in yeni bir değeri adlandırması gerekir.

### Eklendi

- `PantrixListItem` `checked` alır: bütünüyle bir anahtar ya da onay kutusu olan bir satır (`PantrixListItemControl`).
  Neresine basılsa çevrilir, VoiceOver'a tek bir denetimdir ve başka bir ekrana götüren satırlarla aynı hizada durur.
  `controlPosition` denetimi satırın sonuna ya da başına koyar.
- `PantrixListItem` `supportingLeading` alır: açıklamasının önünde bir etiket, küçük bir ikon ya da bir nokta, açıklamanın ilk
  satırıyla ortalı. İkisine yer yetmezse açıklama kesilir.
- `PantrixDataTable` `rowGroup` alır, bir satırın içinde olduğu `PantrixDataTableGroup`'u: grubun adı ve sayısıyla bir başlık,
  art arda gelen satırlarının üstünde kolonları boydan boya geçer; tabloda da, dar bir tablonun dönüştüğü listede de.
  `groupHeader` başlığın içini bu ikisinin yerine çizer, `PantrixDataTableStyle`'ın `groupMinHeight`'ı onu bir satırdan alçak ya
  da yüksek yapar.
- `PantrixSankeyChart` `labels` alır: her düğümün saydığı miktar, adından sonra, `PantrixChartDataLabels`'ın `format`'ının
  yazdığı gibi; örneğin bütünün payı. İkisine yer yetmezse ad kısalır, değer kalır.
- `PantrixSankeyLink`'in `color`'ı bir akışın kendi rengidir: bandı ve tooltip'teki satırı, çıktığı düğümün rengi yerine bu
  renktedir.
- `PantrixStatusBlock`'un `fraction`'ı `PantrixStatusTracker`'ın bir bloğunu kısmen doldurur, tracker'ın `highlighted`'ı bir
  aralığın bloklarının altına çizgi çizer.
- `PantrixChartStyle`'ın `stackGap`'i yığılı çubukların parçalarını ayırır.
- `PantrixListDetailScaffoldStyle`'ın `besideFrom`'u liste ile ayrıntının yan yana durmaya başladığı genişlik sınıfıdır: dik
  tutulan bir tablet için `.medium`.
- `PantrixSidebarStyle`'ın `headerDivider`'ı `PantrixSidebar`'ın başlığının altındaki çizgiyi kaldırır.
- `EnvironmentValues.pantrixBarUpright`, bir `PantrixTopBar`'a gezinme ikonu ve eylem olarak verilenlere sistemin dikey
  çubuğunda, iPhone Duo'nun dar sütununda durduklarını söyler: orada bir düğmenin sözleri kesilir.
- `PantrixShareSheet` dosyaları, bir resmi de, yanlarında bir metinle verir (`share(files:text:title:)`); `takesFiles` bir
  sayfanın dosya alıp almadığını söyler. Bir uygulamanın kendi sayfası, aldığını söyleyene kadar
  dosya almaz. `PantrixTestShareSheet` onları `sharedFiles`'ta tutar.
- `PantrixShortcut(character: "?")`, hangi tuşta olursa olsun yazılan karakterle bir kısayoldur: `PantrixKeycaps` onu bir
  kapakta çizer, `onShortcut` tuşu hiçbir şeyin almadığı yerde çalıştırır: bir alan onu yazar, onu karşılayan bir görünümün
  kendi `onKeyPress`'i tek başına alır.
- `PantrixHapticType`'ın `keyPress`'i, uygulamanın çizdiği bir klavyenin tuşu için. Bir uygulamanın tür üzerindeki `default`'suz
  `switch`'i onu adlandırmak zorundadır.
- `PantrixStrings`'in `spaceKey`'i, boşluk tuşunun kapakta yazılan adı, ve bir kısayolun `keys` ile `written`'ının onun için
  aldığı `strings`: Türkçe bir sayfa "Boşluk" yazar.

### Değişti

- `readOnly` olan bir `PantrixCheckbox`, `PantrixRadioButton` ve `PantrixSwitchButton` parmak için yer ayırmaz: kendisi basılan
  bir kartın içindeki, kartın koyduğu yerde durur. Kapalı olan yerini korur.
- `pantrix-lint`'in `UntaggedControl`'ü `checked` verilen ve `tagKey`'i olmayan bir `PantrixListItem`'ı bildirir.

### Düzeltildi

- `scrollable` bir `PantrixTabs` satırı daralınca, küçülen bir pencerede ya da katlanan veya çevrilen bir cihazda, seçili
  sekmesini görünür yerde tutar. Satırın kenarının dışında kalıyordu.
- `PantrixDataTable`'ın `fitsContent` kolonunda, satırlar ona göre dizili olsun olmasın başlığına, alt başlığına ve birkaç
  kolonun sırasındaki yerine yer vardır. `sortedHeaderTextStyle` daha dar olduğunda ya da okun yanına bir sayı geldiğinde başlık
  kısalıyordu.
- `timeWords`'ün sözleri sayılarını paketlerinin `digits`'iyle yazar. 0'dan 9'a rakamlar verilen Arapça paket "15 gün önce"yi
  Arapçanın kendi rakamlarıyla yazıyordu.
- iPhone Duo'nun sütununda `PantrixTopBar`'ın düğmelerini çevreleyen çizgi onların arkasındadır. Bir düğmenin köşesindeki rozetin
  üstünden geçiyordu.
- `pantrixDialog`, `pantrixSheet` ve `PantrixPopover`'ın gövdesi, ilk ve son denetiminin odak halkasını bütün gösterir. Kaydırma
  alanı halkayı kenarından kesiyordu.
- Pencereden dar bir yerde ilk sayfasından başlamayan bir `PantrixCarousel`, verilen sayfada durur ve onun boyundadır. İki
  sayfanın arasında kalabiliyordu.
- `PantrixFormState.reset()`, bir tarih ya da saat alanına yazılıp değer olmayanı da siliyor. Yarım bir tarih alanda kalıyor ve
  formun gönderilmesini engelliyordu.
- Devre dışı bir tarih ya da saat alanı ile metin alanı (`PantrixTextArea`), yarım bir tarihle ya da `maxLength`'i aşan bir
  metinle formun gönderilmesini engellemiyor; orada kimse bunu düzeltemez.
- `PantrixFormState.isValid`'i okuyan bir görünüm, yarım bir tarih yazılınca ya da düzeltilince, bir metin alanının sınırı gelip
  gidince yeniden çiziliyor. Formun doğru olmasını bekleyen bir düğme olduğu gibi kalıyordu.
- Formdaki bir tarih ya da saat alanının altındaki hata, o an yazılanın hatası. Yarım bir tarihten alanın almadığı bir güne
  geçilince ilk hata yazmaya devam ediyordu.
- VoiceOver'a bir metin alanının adı, ön ve son eki ve hatası, aralarında dilin kendi işaretiyle söyleniyor. Arapçaya Latin
  virgülü veriliyordu.

## [1.0.2] - 2026-12-27

### Eklendi

- `PantrixNavigationRailStyle`'da `indicatorHoldsLabel` var: onunla hap, bulunulan hedefin ikonunu ve etiketini birlikte sarar.
  `indicatorShape` da hapın şeklidir.
- `PantrixFilledTextFieldStyle`'da yazılan metnin ve yer tutucunun kalınlıkları için `textWeight` ve `placeholderWeight`, bir de
  `keepsLabelRaised` var: onunla etiket boş alanın üstünde de küçük kalır, yer tutucu altında durur.
  `PantrixFilledTextFieldColors`'ta dinlenirken bir çerçeve için `outline` var.
- `PantrixSheetStyle`'da başlığın ve çarpının sheet'in yanlarından ne kadar içeride durduğunu söyleyen `horizontalPadding` ve
  `closeButtonShape` var: onunla yan sheet'in çarpısı çerçeveli bir düğmenin içinde durur. `PantrixSheetColors`'ta o düğme için
  `closeContainer` ve `closeBorder` var.

### Düzeltildi

- Bir `PantrixScaffold`'a sonradan, başka bir hedef seçilince gelen `NavigationStack`, sayfaları ne olursa olsun çubuğun üstünde
  biter. Uygulamanın kendi sayfalarını taşıyan bir yığın çubuğun arkasına uzanıyordu. Scaffold'un üstüne çizilen bir yığın
  çubuğun yerinden pay almaz.
- Bir `PantrixWindowFrame`'in içindeki `NavigationStack`'in sayfasına çerçevenin katları ve dikey çubuğu oldukları yerde söylenir:
  `PantrixFoldsReader`, `PantrixVerticalBarReader` ve `keepClearOfFolds()` onları uygulamanın penceresinin köşesinden ölçülmüş
  sayıyordu. Önizlemelerde görülür; uygulamanın kendi penceresinde doğruydu.
- Parmakla atılan bir tablo, kod bloğu ya da graf, o sırada sayfasından çıkılınca gerçekten durur. Onu yürüten parça bellekte
  kalıyor ve uygulama kapanana dek ekranın her karesinde çalışıyordu.
- `pantrixFileSaver`, diskteki bir dosyayı belleğe okumadan ve ana iş parçacığının dışında kopyalar. Yüzlerce megabaytlık bir
  dosya bir o kadar bellek alıyor ve ekranı bir an durduruyordu.

## [1.0.1] - 2026-12-26

### Düzeltildi

- `PantrixListDetailScaffold`, düz açılan katlanan bir iPhone'da da, ikisine en az genişlikleri kalıyorsa, listeyi ayrıntının
  yanında gösterir. Ray ile saatin sütunu, iki panele geçtiği yerden biraz daha azını bırakıyordu ve tek panel gösteriyordu.

## [1.0.0] - 2026-12-25

1.0.0, Pantrix UI iOS'un ilk sürümüdür: Pantrix UI'ın 108 bileşeni iOS için, Swift ve SwiftUI ile, yalnızca Apple'ın
çatılarıyla yazıldı; iPhone, iPad ve katlanan iPhone için, iOS 18'den başlayarak. Adları, parametreleri, token'ları, sözcükleri
ve otomasyon etiketleri Compose Multiplatform için Pantrix UI 1.0.0'ınkilerdir. Buradan sonra 1.x'in bir sürümüyle derlenen bir
uygulama, sonraki her sürümle olduğu gibi derlenir ([CONTRIBUTING.tr.md](./CONTRIBUTING.tr.md#uyumluluk)).

### Eklendi

- `PantrixTheme`, içindeki her şeye markanın renklerini, yazısını, şekillerini, gölgelerini, boşluklarını, hareketini,
  yoğunluğunu, dilini ve sözcüklerini verir; `@Environment(\.pantrixTheme)` ile okunur. `PantrixDesignPreset` bir markanın
  görünüşünü tek bir değerde tutar, `PantrixPreviewTheme` bir ekranı Xcode'un önizlemelerinde gösterir.
- Token'lar: `PantrixColors`, `PantrixPalette`, Plus Jakarta Sans ile `PantrixTypography`, `PantrixShapes`, `PantrixShadows`,
  `PantrixSpacing`, `PantrixElevation`, `PantrixIconSizes`, `PantrixMotion`, `PantrixOpacity` ve `PantrixDensity`.
- `PantrixStrings`, kütüphanenin sözcüklerini İngilizce, Türkçe ve Arapça taşır; sayıları, tarihleri, saatleri, dosya
  boyutlarını ve listeleri her dilin yazdığı gibi yazar. `PantrixLocale` metinleri bir dilin kendi harfleriyle küçültür,
  arar ve sıralar.
- `PantrixDate`, `PantrixTime`, `PantrixTimePoint` ve `PantrixTimeRange` günleri ve anları sayar; `PantrixClock` bir ekrana
  şimdiyi verir.
- `PantrixWindow` bir pencerenin ne kadar geniş, ne kadar yüksek ve nasıl katlı olduğunu söyler; `PantrixWindowReader`,
  `PantrixFoldsReader`, `PantrixVerticalBarReader` ve `keepClearOfFolds()` ekranı ona göre yerleştirir, katlanan iPhone'da
  da.
- `PantrixVector`, şekil olarak bir simgedir ve 60 simge taşır: `PantrixIcon(.check)`. Uygulama kendi simgesini bir SVG'nin
  çizdiği sözlerle ekler: `PantrixVector("compass", lines: ["M3.5 12a8.5 8.5 0 1 1 17 0"])`.
- Öğeler ve seçimler: `PantrixButton`, `PantrixIconButton`, `PantrixButtonGroup`, `PantrixLink`, `PantrixCheckbox`,
  `PantrixTriStateCheckbox`, `PantrixRadioButton`, `PantrixRadioGroup`, `PantrixSwitchButton`, `PantrixSegmentButton`,
  `PantrixChip`, `PantrixChoiceChip`, `PantrixBadge`, `PantrixBadgedBox`, `PantrixAvatar`, `PantrixIcon`, `PantrixImage`,
  `PantrixText`, `PantrixAutoText`, `PantrixDivider`, `PantrixVerticalDivider`, `PantrixKeycaps`, `PantrixSpinner`,
  `PantrixProgressCircle`, `PantrixSkeleton`, `PantrixSkeletonText`, `PantrixFileDrop`, `PantrixFileItem` ve
  `PantrixSurface`.
- Metin alanları: `PantrixTextField`, `PantrixSecureTextField`, `PantrixTextArea` ve `PantrixAutoResizeTextField`, dördü dolgulu
  kutuyla da: `PantrixFilledTextField`, `PantrixFilledSecureTextField`, `PantrixFilledTextArea` ve
  `PantrixFilledAutoResizeTextField`. Birine ne yazılacağını `PantrixInputTransformation`, nasıl gösterileceğini
  `PantrixOutputTransformation` söyler; `pantrixTextFieldColors(_:)` bir ekranın bütün alanlarını renklendirir.
- Kapsayıcılar: `PantrixCard`, `PantrixCardSkeleton`, `PantrixAccordion`, `PantrixAlert`, `PantrixEmptyState`, `PantrixTabs`,
  `PantrixToolbar`, `PantrixStatusBar` ve `PantrixTopBar`; bir `PantrixTopBarState` verilen üst bar'ın başlığı sayfa kayana
  kadar büyüktür. Yeri yetmeyen bir çubuk en az gerekeni menüsüne katlar.
- Bir uygulamanın ekranlarının iskeletleri: `PantrixScaffold`, `PantrixPageScaffold`, `PantrixLazyPageScaffold`,
  `PantrixListDetailScaffold`, `PantrixSupportingPaneScaffold`, `PantrixShowcaseScaffold`, `PantrixTwoPane` ve
  `PantrixTabletopLayout`. Her biri telefona, iPad'e ve katlanan iPhone'a göre yerleşir ve içindekini katlanma çizgisinden
  uzak tutar.
- Gezinme: `PantrixNavigationBar`, `PantrixNavigationRail`, yeri azalınca raya dönen `PantrixSidebar` ve
  `PantrixBreadcrumb`. Hangi hedefin adını yazacağını `PantrixNavigationLabels` söyler: hepsi, yalnız açık olan ya da hiçbiri.
- Tarihler ve saatler: `PantrixDatePicker` bir takvimden bir günü ya da bir gün aralığını, `PantrixTimePicker` sütunlardan bir
  saati seçtirir. `PantrixDateTextField` ve `PantrixTimeTextField`, dolgulu kutularıyla birlikte
  (`PantrixDateFilledTextField`, `PantrixTimeFilledTextField`), dilin kendi sırasıyla yazılır ve aynı seçicileri popover, sayfa
  ya da dialog olarak açar.
- `PantrixElasticDatePicker`, bir panonun süzüldüğü gibi, saatle birlikte ilerleyen bir zaman aralığı seçtirir: son 15 dakika,
  bu hafta ya da bir andan ötekine. Son kullanılan aralıkları taşır, istenirse kendiliğinden yeniler.
- Bir listenin veri bileşenleri: `PantrixTag`, `PantrixListItem`, `PantrixPagination`, `PantrixPageSize`, `PantrixPageJump`
  ve `PantrixCarousel`.
- `PantrixTreeView` ve `PantrixLazyTreeView` iç içe satırları gösterir: açılır, seçilir ya da işaretlenir ve süzülürler.
  Tembel olanı bir `PantrixTreeSource` alır ve yüz bin satırlık bir ağacı kısa bir ağaç kadar hızlı gösterir.
- `PantrixDataTable` kayıtları sütunlarda gösterir: sütunlar sıralar, genişler, kenara sabitlenir ve yana kayar; satırlar
  seçilir ve açılır. Tabloya yer olmayan yerde bir kayıt listesine döner.
- `PantrixCodeBlock` okunacak ve kopyalanacak kodu, satırlarındaki işaretlerle gösterir; `PantrixJsonView` katlanan ve aranan
  bir JSON metnini; `PantrixDiffView` iki metnin arasında değişeni, yan yana ya da tek sütunda.
- `PantrixCodeEditor` kodun yazıldığı yerdir: onu bir `PantrixCodeHighlighter` renklendirir; satırları numaralar, parantezleri
  kapatır, girintiyi sürdürür, arar ve değiştirir, bir denetimin bulduğunu işaretler ve telefonda klavyenin üstünde bir tuş
  sırası vardır.
- `PantrixGraph` düğümleri ve aralarındaki bağları bir ağaç gibi ya da katmanlar hâlinde yerleştirir; zemini sürüklenir ve
  yakınlaştırılır. `PantrixGraphZoom`, düğmelerini ekranın kendi araç çubuğuna verir.
- `PantrixCharts`, grafik çizen bir uygulama için ayrı bir üründür. `PantrixChart` çizgileri, alanları, sütunları,
  aralıkları, şelaleleri ve mumları üst üste çizer; `PantrixLineChart`, `PantrixAreaChart`, `PantrixBarChart`,
  `PantrixRangeChart`, `PantrixWaterfallChart` ve `PantrixCandlestickChart` onlardan birini tek çağrıda çizer. Yerler ad,
  sayı ya da ekranın saatine göre işaretlenen andır; ikinci bir eksen, okumaya yarayan çizgiler ve bantlar, yığınlar ve
  etiketler vardır.
- Öteki grafikler: `PantrixScatterChart`, `PantrixPieChart`, `PantrixRadarChart`, `PantrixPolarChart`, `PantrixHeatmap`,
  `PantrixTreemap`, `PantrixFunnelChart`, `PantrixSankeyChart`, `PantrixGanttChart`, `PantrixGauge`, `PantrixMeterGroup`,
  `PantrixSparkline` ve `PantrixStatusTracker`.
- Bir grafiğe parmakla, imleçle ve tuşlarla bakılır, bir ekran okuyucu yerlerini tek tek gezer. Neye bakıldığını ve
  açıklamanın neyi çıkardığını bir `PantrixChartState` tutar; iki grafik onu paylaşabilir.
- `PantrixChartZoom` bir grafiğe iki parmakla, dokunma yüzeyiyle, tuşlarla, düğmelerle ya da altındaki gezginle yakından
  baktırır; `PantrixChartExport` onu PNG, SVG ya da PDF olarak verir. Yüz bin noktalı bir çizgi, sığdığı kadar noktadan
  çizilir.
- Bir ekranın üstünde açılanlar: her görünümde `pantrixDialog`, `pantrixModal`, `pantrixSheet` ve `pantrixCommandPalette`,
  bir denetimin yanında `PantrixPopover`, `PantrixMenu` ve `PantrixTooltip`. Sistemin bir sayfasının üstünde de dururlar.
  `PantrixOverlayWindow`, bir uygulamanın kendi açılan penceresine nerede gösterildiğini ve katlanma çizgilerini söyler.
- `PantrixSelect` ve `PantrixMultiSelect`, içinde aranabilen bir listeden seçtirir.
- `PantrixSnackbarState.show(_:)` bir ileti gösterir ve eylemine basılıp basılmadığını geri verir; bir ekran onu
  `pantrixSnackbars`'tan okur.
- `PantrixDiagnosticsInspector`, denetimlerin çalışan ekranda bulduklarını listeler ve yerlerini gösterir.
- `PantrixFormState` bir formun alanlarını ve onlarda yanlış olanı tutar. Bir denetim değerinin yerine bir alan alır, form
  verilen bir `PantrixButton` ilk hatayı gösterip ona gider, `PantrixRule` çoğu formun istediği kuralları taşır.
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
- `Tools/`'taki `pantrix-lint` komutu bir uygulamanın kaynaklarında `tagKey`'i olmayan denetimleri, ne gösterdiğini söylemeyen
  resimleri ve dille birlikte dönmeyen yanları bulur.
- `ai/`'daki `pantrix-documents` komutu kütüphaneyi kodlama asistanları için kendi kaynağından yazar: `llms.txt`, her bileşen
  için örnekleri ve API'siyle bir sayfa, rehberler, veri olarak kütüphane ve kurallarını tutan bir beceri.
- `ai/mcp`'deki `pantrix-mcp` sunucusu, bir kodlama asistanının sorularını aynı belgelerden, Model Context Protocol üzerinden
  cevaplar.
- `docs/guides`'taki rehberler, bir uygulamanın bir bölümünün kütüphaneyle nasıl yapıldığını İngilizce ve Türkçe anlatır.
