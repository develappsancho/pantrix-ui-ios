Temanın verdiği pencere: içeriğin çizildiği pencerenin genişlik ve yükseklik sınıfı, boyutu ve cihazının katlanma duruşu. Kurulumu yoktur: `PantrixTheme` onu sağlar, temanın içindeki her görünüm onu ortamdan okur, `@Environment(\.pantrixWindow)`.

Cihaz ya da ekran değil, penceredir: bölünmüş ekranın yarısındaki ya da küçültülmüş bir iPad penceresindeki uygulama o kadar geniştir. Bir düzen boyuta değil sınıfa sorar. Bu sayfadaki örnekler pencerenin o anki cevabını yazar: telefonu çevirince, iPad'de pencereyi daraltıp genişletince değerler değişir. Her karttaki pencere seçicisi aynı cevapları pencereye dokunmadan gösterir: "Dar", "Orta", "Kısa" ve "Geniş" o örneğe sabit bir pencere verir, "Gerçek" uygulamanınkini. Dördü dört ayrı genişlik sınıfındadır: `compact`, `medium`, `expanded` ve `large`. Katlanmaya bakan örneklerin seçicisinde "Kitap", "Masa" ve "Kapak" da durur: ilk ikisi, katlanan bir iPhone'un yarı açık tutulan iç ekranıdır, kat yeri birinde dikey, ötekinde yataydır; üçüncüsü onun dış ekranıdır.

- **Beş genişlik sınıfı.** `widthClass`: `compact` 600 puntodan dar, `medium` 600, `expanded` 840, `large` 1200, `extraLarge` 1600 puntodan itibaren. Sınıflar sıralıdır: "şu genişlikten itibaren" bir karşılaştırmadır, `widthClass >= .expanded`.
- **Üç yükseklik sınıfı.** `heightClass`: `compact` 480 puntodan kısa, `medium` 480, `expanded` 900 puntodan itibaren. Düzen önce genişliğe bakar; yükseklik, üst üste dizecek yer kalmadığını söyler.
- **Evet ya da hayır.** `isNarrow` genişlik sınıfının, `isShort` yükseklik sınıfının `compact` olduğunu söyler: dikey tutulan telefon dardır, yatay tutulan kısadır.
- **Sınıfa göre değer.** `byWidth`, `byHeight` ve `byPosture` pencerenin sınıfına ya da duruşuna göre bir değer seçer: sütun sayısı, boşluk, yazı stili. Verilmeyen sınıf bir küçüğünün değerini alır.
- **Kısa yazım.** Bir görünümün, pencerenin kendisi gerekmeden istediği bir değere `PantrixWindow`'un bir uzantısında ad verilir ve değer o adla okunur: `@Environment(\.pantrixWindow.formColumns)`.
- **Sayfanın ölçüleri.** `theme.layout(for: window)` sayfanın kenar boşluğunu (`margin`), sütun arasını (`gutter`), ızgarasının sütun sayısını (`columns`) ve içeriğin en fazla genişliğini (`maxContentWidth`) pencerenin sınıfına göre verir; temanın yoğunluğu boşlukları ölçekler, sütun sayısını ve en fazla genişliği değil.
- **Sütunlara yayılmak.** `layout.spanWidth(available:span:)` birkaç sütunluk bir parçanın genişliğidir; `.maxContentWidth()` içeriği temanın en fazla genişliğinde tutar, başta ya da ortada.
- **Kendi eşiğin.** Sınıfların başlamadığı bir genişlik `size.width`'e sorulur. Kısa yazımdaki gibi bir adla okununca, görünümü yalnızca pencere o genişliği geçerken yeniden çizer.
- **Yeniden çizilme.** `\.pantrixWindow`'u bütünüyle okuyan görünüm pencerenin her değişiminde, boyutu değişince de, yeniden çizilir; bir parçasını, `\.pantrixWindow.widthClass`'ı okuyan yalnızca o parça değişince.
- **Katlanma duruşu.** `posture` cihazın nasıl katlandığını söyler: kitap gibi (`isBook`), masadaki bir dizüstü gibi (`isTabletop`) ya da düz. Tema onu katlanan bir iPhone'da, iOS 27.1'den itibaren, sistemden okur; başka her cihazda duruş düzdür.
- **Dikey bar.** `verticalBar`, sistemin pencerenin bir kenarı boyunca dik duran bar'lar için ayırdığı sütundur: iPhone Duo'nun dış ekranında, iOS 27.1'den itibaren. Sistemin sütun ayırmadığı yerde nil'dir. `PantrixVerticalBarReader` sütunu içeriğinin kendi koordinatlarında verir; `PantrixScaffold` gezinmeyi ve üst bar'ın düğmelerini oraya koyar.
- **Kendi sınırların.** Sınıfların başladığı yer `PantrixBreakpoints`'tir; yukarıdaki genişlikler ve yükseklikler onun `standard`'ıdır. Ürün, kendi sınırlarını taşıyan pencereyi bir temaya verir: `PantrixTheme(window:)`.

## AdaptiveWindowClasses: Genişlik ve yükseklik sınıfı
Pencere ortamdadır, `\.pantrixWindow`; bir düzen onun sınıfına sorar. Dikey tutulan bir telefonda genişlik `compact`'tır; yatay çevrilince çoğu telefonda genişlik `expanded`, yükseklik `compact` olur. Bir iPad penceresi 1200 puntodan itibaren `large`'dır: daraltınca sınıflar sırayla değişir. Karttaki pencere seçicisinde "Dar" `compact`, "Orta" `medium`, "Kısa" `expanded`, "Geniş" `large` genişlik yazar; yükseklik "Kısa"da `compact`, "Orta"da `expanded`, öteki ikisinde `medium`'dur.

Bu görünüm pencereyi bütünüyle değil iki sınıfı okur; bu yüzden yalnızca bir sınıf değişince yeniden çizilir: pencere bir sınıfın içinde büyüyüp küçülürken örnek yerinde durur. Son satır yükseklik sınıfına bakar: yüksekliği `compact` olan bir pencerede altta bir bar için yer yoktur.

## AdaptiveWindowNarrowAndShort: Dar mı, kısa mı
`isNarrow` genişlik sınıfının `compact` olduğunu söyler: dikey tutulan telefon böyledir, tek panelli ve gezinmesi altta olan düzenin sorusudur. `isShort` yükseklik sınıfının `compact` olduğunu söyler: yatay tutulan telefon böyledir; çoğu zaman geniştir ama alta bar dizecek yüksekliği yoktur.

Dikey telefonda ilki evet, ikincisi hayır yazar; telefonu yatay çevirince çoğu telefonda tersi olur. iPad'de pencereyi 600 puntodan dar yapınca ilk cevap değişir. Karttaki pencere seçicisinde "Dar" ilkine, "Kısa" ikincisine evet yazar; "Orta" ve "Geniş" ikisine de hayır. "Şu genişlikten itibaren" için sınıf karşılaştırılır: `widthClass >= .expanded`.

## AdaptiveWindowColumns: Sınıfa göre sütun sayısı
`byWidth` pencerenin genişlik sınıfına göre bir değer seçer. Burada sütun sayısı: `byWidth(compact: 2, medium: 4)` ile dar pencerede kutular ikişer, 600 puntodan itibaren dördü yan yana durur. Verilmeyen sınıf bir küçüğünün değerini alır: `expanded` ve sonrası da 4'tür. Karttaki pencere seçicisinden "Dar" ve "Geniş"i dene, telefonu çevir ya da bir iPad penceresini 600 puntonun altına daralt: dizilim değişir.

Kutuların arası, yanlarda da altta da, temanın sütun arasıdır: `theme.layout(for: window).gutter`.

## AdaptiveWindowBarHeight: Yüksekliğe göre değer
`byHeight` aynı işi yükseklik sınıfıyla yapar: yüksekliğin kıt olduğu yerde bir değeri küçültür. Burada bir barın yüksekliği: kısa pencerede 44 punto, ötekilerde 56 punto. Karttaki pencere seçicisinden "Kısa"yı seçince ya da telefonu yatay çevirince bar alçalır.

## AdaptiveWindowResponsive: Kısa yazım: adıyla okunan değer
Bir görünümün, pencerenin kendisi gerekmeden istediği bir değere `PantrixWindow`'un bir uzantısında ad verilir; görünüm onu o adla, tek satırda okur: `@Environment(\.pantrixWindow.formColumns)`. Burada bir formun sütun sayısı: `compact`'ta 1, `medium`'dan itibaren 2, `large`'dan itibaren 3. `expanded` verilmedi, `medium`'un değerini alır; `extraLarge` da `large`'ınkini. Karttaki pencere seçicisinde "Dar" 1, "Orta" ve "Kısa" 2, "Geniş" 3 sütun yazar.

Görünüm değer değişince yeniden çizilir; pencere sınıfın içinde boyut değiştirirken çizilmez. Aynı formu dizen her görünüm bu adı okuyabilir, kural tek bir yerde durur.

## AdaptiveWindowMeasures: Düzen ölçüleri
`theme.layout(for: window)` sayfanın ölçülerini bu pencerenin sınıfı için verir; elle seçilmez. `margin` sayfanın yanlardaki boşluğudur: telefonda 16, 600 puntodan itibaren 24, 1200 puntodan itibaren 32. Bu uygulamanın her sayfası içeriğini onunla içeri alır; pencere büyüdükçe sayfanın kenarları açılır. `gutter` sütunların ve yan yana panellerin arasındaki boşluktur: 16, 840 puntodan itibaren 24. `columns` ızgaranın sütun sayısıdır: 4, 600 puntodan itibaren 8, 840 puntodan itibaren 12. `maxContentWidth` içeriğin en fazla genişliğidir: 1200 puntoya kadar nil, yani sınırsız, sonra 1040. Karttaki pencere seçicisinden "Dar" ve "Geniş"i dene: sayılar büyür.

Kenar boşluğu ile sütun arası boşluktur: temanın yoğunluğu onları boşluk ölçeğiyle birlikte ölçekler. Sütun sayısı bir sayı, en fazla genişlik içeriğin ölçüsüdür; yoğunluk onları değiştirmez. "Ayarlar"dan yoğunluğu değiştir: ilk iki sayı değişir.

## AdaptiveWindowGrid: Sütun ızgarası
Sayfanın ızgarası: her şerit bir sütun, aralarında temanın sütun arası. `layout.columns` telefonda 4, 600 puntodan itibaren 8, 840 puntodan itibaren 12'dir; sütunlar sayfanın kenar boşluğunun içindeki yeri paylaşır. Karttaki pencere seçicisinden "Dar", "Orta" ve "Geniş"i dene: şeritlerin sayısı değişir.

## AdaptiveWindowSpans: Sütunlara yayılan parçalar
`layout.spanWidth(available:span:)` birkaç sütunluk bir parçanın genişliğini verir: sütunları ve aralarındaki sütun aralarıyla birlikte. Burada bir makale ve yanındaki bağlantılar. Telefonda ikisi de 4 sütundur, alt alta durur; 600 puntodan itibaren 5 ve 3 sütun, 840 puntodan itibaren 8 ve 4 sütun yan yana. Yan yana iki parça ve aralarındaki sütun arası satırı tam doldurur. Hangi parçanın kaç sütun olduğunu `byWidth` seçer.

## AdaptiveWindowContentWidth: İçeriğin en fazla genişliği
`.maxContentWidth()` içeriği temanın en fazla genişliğinde tutar: 1200 punto ya da daha geniş bir pencerede 1040 punto, daha darında sınırsız. Büyük bir ekran boyunca uzanan satır zor okunur; geri kalan yer içeriğin yanında boş kalır. İçerik başa ya da ortaya hizalanır: başta, başlığıyla aynı hizada; ortada, iki yanında eşit boşlukla. Karttaki pencere seçicisinden "Geniş"i seç: yazı 1040 puntoda durur, çerçeve onun ötesine uzanır. "Orta"da yazı çerçeve kadar geniştir.

## AdaptiveWindowOwnThreshold: Sınıflara uymayan bir eşik
Pencere en az 1000 punto geniş mi: 840'ta başlayan `expanded`'ın da 1200'de başlayan `large`'ın da karşılamadığı, bir ekrana özgü eşik. Pencerenin `size`'ına sorulur ve `PantrixWindow`'un bir uzantısında ad verilir. Bir iPad'de pencereyi 1000 puntodan dar ve geniş yap: cevap orada değişir. Karttaki pencere seçicisinde "Dar", "Orta" ve "Kısa" hayır, "Geniş" evet yazar.

Görünüm cevabı adıyla okur, `\.pantrixWindow.fitsThreeColumns`, ve yalnızca pencere 1000 puntoyu geçerken yeniden çizilir; pencereyi okuyup görünümün içinde `window.size.width >= 1000` diye sormak onu her boyutta yeniden çizerdi.

## AdaptiveWindowSize: Pencerenin boyutu
`size` pencerenin punto cinsinden boyutudur. Onu okuyan her değişimi izler: telefon dönerken ve sürüklenen iPad penceresi kenarının her adımında yeniden çizilir. Bu yüzden bir düzen kararı için okunmaz. Burada yalnızca gösterilir; bu örnek kendi görünümünde okuduğu için sayfanın gerisi pencere sürüklenirken yerinde durur.

`isSizeKnown`, pencere ekrana gelene kadar false'tur. Boyut ilk görüntü çizilmeden gelir, ama içerik ondan önce bir kez kurulur ve o an pencere iki yönde de `compact` okunur. Bir kez verilip saklanan bir karar, bir başlangıç sayfası gibi, bunu bekler.

Karttaki pencere seçicisinin "Dar", "Orta", "Kısa" ve "Geniş" pencereleri sabit birer boyuttur: burada o boyut yazar ve baştan bilinir.

## AdaptiveWindowPosture: Katlanma duruşu
`posture` cihazın nasıl katlandığını söyler. Düzen iki duruş için yazılır: `isBook` yarı açık ve kat yeri dikey (yan yana iki panel, kat yerinden bölünmüş), `isTabletop` yarı açık ve kat yeri yatay (bakılacaklar üstte, kontroller altta). Düz açılmış bir iPhone Duo'da kat yeri yine vardır ama hiçbir şeyi ayırmaz: `separatingFold` nil'dir.

`byPosture` duruşa göre bir değer seçer; verilmeyen duruş `flat`'in değerini alır, yani katlanmayan cihazda hiçbir şey değişmez. Katlanmayan bir telefonda ve iPad'de burada "Düz" ve "tek parça" yazar; ötekiler iPhone Duo'da, iOS 27.1'den itibaren görülür. Karttaki pencere seçicisinden "Kitap" ile "Masa"yı seç: ikisi de yarı açık bir kat yeri olan sabit bir penceredir.

Her kat yeri bir `PantrixWindowFold`'dur: yönü, yarı açık olup olmadığı, pencereyi ayırıp ayırmadığı, altına çizileni örtüp örtmediği ve çevresinde boş bırakılacak yer (`clearance`). Tema kat yerlerini sistemden kendisi okur.

## AdaptiveWindowVerticalBar: Sistemin dikey bar'ı
iPhone Duo'nun dış ekranında, iOS 27.1'den itibaren, sistem pencerenin bir kenarı boyunca dik duran bar'lar için bir sütun ayırır: tepesinde durum çubuğu, altında uygulamanın bar'ları. Pencere bunu `verticalBar` ile söyler, bir `PantrixWindowVerticalBar`: sütunun kendisi (`bounds`) ve bar'ların yeri (`barBounds`), pencerenin puntolarıyla. Sistemin sütun ayırmadığı yerde nil'dir. Karttaki pencere seçicisinden "Kapak"ı seç.

Bir düzen sütunun kendine göre nerede olduğunu `PantrixVerticalBarReader` ile sorar: içeriğine sütun, içeriğin kendi koordinatlarında verilir; içerik sütuna uzanmıyorsa nil verilir. Kutuda sütun soluk bir dolguyla, bar'ların yeri bir çerçeveyle çizilir. `PantrixScaffold` gezinmeyi ve üst bar'ın düğmelerini oraya böyle koyar.

Bir önizleme ya da test, sütunu olan bir ekranı `PantrixWindow(size:verticalBar:)` ile kurar; karttaki "Kapak" böyle kurulmuştur.

## AdaptiveWindowLayoutChoice: Bu pencerede bir düzenin seçeceği
Yardımcılar bir araya gelince: bir düzen bu pencerede neyi seçerdi. Gezinmenin yeri, panel sayısı ve ana eylemin yeri. Kurallar bu örneğin kodundadır ve bir ürünün düzeni için örnektir; kütüphanenin kuralı değildir.

Dikey telefonda altta sekme bar'ı, tek panel ve altta sabit bir eylem bar'ı yazar. Yatay çevrilince gezinme yana geçer ve eylem başlığa çıkar: kısa pencerede alta bar dizilmez. 840 puntodan itibaren liste ve detay yan yana gelir; 1200 puntodan itibaren gezinme bir sidebar olur ve ikisinin yanına üçüncü bir panel gelir. Karttaki pencere seçicisinden "Dar", "Orta", "Kısa" ve "Geniş"i dene: dördünde de başka bir düzen yazar. Kitap duruşunda iki panel tam kat yerinden ayrılır.

## AdaptiveWindowBreakpoints: Kendi sınırlarıyla sınıflanan pencere
Sınıfların sınırları `PantrixBreakpoints`'tir. `standard`'ı sınıfları genişlikte 600, 840, 1200 ve 1600, yükseklikte 480 ve 900 puntoda başlatır. Düzenleri başka genişliklerde değişen bir ürün, kendi sınırlarını taşıyan pencereyi bir temaya verir, `PantrixTheme(window:)`, ve içeride sorulan her yardımcı onlara uyar.

Burada aynı genişlik iki sınırla sınıflanır: temanın penceresininkilerle ve `medium`'u 360 puntoda başlayan bir ürününkilerle. Dikey tutulan, en az 360 punto genişliğindeki bir telefon ilkinde `compact`, ikincisinde `medium`'dur; 600 puntodan itibaren ikisi aynı cevabı verir. Karttaki pencere seçicisinde "Dar" böyle bir telefondur; "Geniş"te iki satır da `large` yazar.

## AdaptiveWindowOwnLayouts: Kendi sınırların ve düzen ölçülerin
Bir ürünün kendi sınırları ve kendi düzen ölçüleri, bir temada. İçteki temaya, çevresindeki pencere `medium`'u 360 puntoda başlar hâlde ve `PantrixLayouts(…)` ile kendi kenar boşlukları verildi: 360 punto genişliğindeki bir telefon orada `medium`'dur ve sayfanın kenarı 28 puntodur. Son satır kütüphanenin aynı sınıf için kendi ölçülerini okur, `PantrixLayouts().forWidth(_:)`.

Yalnızca sınırlar değişti: boyut, kat yerleri ve dikey bar yine çevredeki pencereninkidir. Karttaki pencere seçicisinden "Dar", "Kısa" ve "Geniş"i dene: içteki tema da uyar. `large` olan bir pencere `PantrixLayouts`'un `large`'ını alır; o verilmedi, kütüphanenin kendisininkidir.
