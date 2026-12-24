Bir dizi yer boyunca değerler: her serinin her yerdeki değerinden geçen çizgiler ve dolgulu alanlar, altlarında yerlerin, yanlarında değerlerin ekseniyle. Bir ölçümün aylar içindeki seyri, iki şeyin yan yana gidişi böyle gösterilir.

Grafik serilerini alır ve her seri kendi satırlarını taşır: neyden çizildiğini, bir satırın nerede durduğunu ve değerinin ne olduğunu. Eksenler, lejant ve tooltip grafiğin parçalarıdır: her biri kendisini tarif eden değerle verilir, nil ile kaldırılır. Grafikler ayrı bir üründür: `PantrixCharts`.

- **Seriler.** Bir `PantrixLineSeries` bir çizgidir; `fill` ile çizginin altı dolar ve bir alan olur. Bir `PantrixBarSeries` her yerde bir çubuktur. Her seri bir anahtar (`key`), bir ad, satırları ve o satırlardan iki şeyi okuyan iki closure alır: `x` satırın yerini, `y` değerini. Değeri olmayan satır nil verir. Farklı türden seriler aynı grafikte çizilir: çubukların üstünde bir çizgi.
- **Yığma.** Aynı `stack` adını veren seriler her yerde üst üste durur: çubuklar tek bir çubukta, alanlar birbirinin üstünde. Ad vermeyen seri sıfırın üstünde tek başına durur.
- **Yerler.** Yer, satırın `x`'inin verdiği şeydir: bir ad, bir gün, kendisine eşit olan herhangi bir şey. Grafik, serilerinden herhangi birinin adını verdiği her yeri, ilk verildiği sırayla dizer. Seriler aynı listeden okunmak zorunda değildir ve aynı yerlerde durmak zorunda da değildir.
- **Zaman ekseni.** Her yeri bir an (`Date`) olan grafik yerlerini zamana göre dizer: satırların sırası ne olursa olsun zaman sırasıyla, anları ne kadar uzaksa o kadar aralıklı. Eksen yuvarlak anlara işaretlenir (saat, gün, ay) ve bir yer tarih olarak yazılır: cihazın saatiyle ve temanın diliyle, `xAxis`'in `time`'ı (`PantrixChartTime`) başka söylemedikçe.
- **Eksenler.** `xAxis` yerlerin, `yAxis` değerlerin eksenidir. Bir `PantrixChartAxis` başlığını, yazılıp yazılmayacağını, çizgisini ve kılavuz çizgilerini söyler; değerlerin ekseni ayrıca en azını, en çoğunu, sıfırdan başlayıp başlamayacağını ve kaç değerin işaretleneceğini. Değerler yuvarlak sayılara işaretlenir.
- **Bir yerin kendi yazısı.** `xAxis`'in `placeLabel`'ı her yer için bir `PantrixChartPlaceLabel` verir: adını, altında daha küçük ikinci bir satırı, kendi rengini ve kalınlığını. İki satırlı ad tek bir yer sayılır; eğik yazılınca ya da yatay grafiğin yanında iki satır tek satıra iner. Tooltip ve VoiceOver iki satırı birlikte söyler.
- **İkinci eksen.** İki türden değeri olan grafikte (bir sayı ve bir oran) `axis: .second` diyen seri kendi ölçeğiyle çizilir; o ölçeğin ekseni (`secondYAxis`) grafiğin öbür yanında yazılır ve işaretleri ilk eksenin kılavuz çizgilerinin üstünde durur. Her değer kendi ekseninin yazımıyla yazılır. Bir yığın tek bir eksenin serilerinden oluşur.
- **Yazım.** Değerler temanın diliyle yazılır: eksenin yanında on binden itibaren kısa (`12 B`), tooltip'te tam. `format` bir eksenin değerlerinin, `label` yerlerinin nasıl yazılacağını söyler.
- **İşaretler.** `marks`, serilerin neye göre okunacağını çizer: bir değerde ya da bir yerde bir çizgi (`PantrixChartReferenceLine`), iki değer ya da iki yer arasında gölgeli bir bant (`PantrixChartReferenceBand`). Bir değerdeki işaret eksenini kendisini gösterecek kadar uzatır. Etiketi olan işaret VoiceOver'a da söylenir.
- **Değer etiketleri.** Bir serinin `labels`'ı değerlerini işaretlerinin yanına yazar: çizginin noktasının üstüne, çubuğun ucuna, yığının çubuğunun içine. Yeri olmayan etiket atlanır.
- **Lejant.** Serilerin adları, her biri serinin nasıl çizildiğini gösteren bir örneğin yanında. Tek serili grafiğin lejantı yoktur. Bir kayda basmak seriyi grafikten çıkarır, yeniden basmak geri getirir; eksen kalan serilere göre yeniden kurulur. Lejant grafiğin dört yanından birinde durur.
- **Tooltip.** Gösterilen yerdeki değerler, yerin yanında küçük bir kartta. `shared` ile o yerdeki bütün serilerin değerleri birlikte, kapalıyken yalnızca parmağa ya da işaretçiye en yakın serinin değeri gösterilir. `format` kartın değerleri nasıl yazacağını söyler; verilmezse eksenin `format`'ı yazar. `content` kartın içini ekrana bırakır. Yanında yeri olmayan dar bir grafikte kart yerin üstünde, değerlerin olmadığı uçta durur. `pin` ile basılan yerin kartı açık kalır: işaretçi gidince kaybolmaz, başında bir kapatma düğmesi olur, başka bir yere basınca oraya geçer; ekranın `PantrixChartState.selection` ile seçtiği yer de böyle açık durur.
- **Bir yeri göstermek.** Parmak dokunarak ya da grafik boyunca sürüklenerek gösterir; gösterdiği yere yeniden dokununca bırakır. Grafiğin üstündeki işaretçi en yakın yeri gösterir. Yer bir çizgiyle işaretlenir; çubuğu olan grafikte yerin bandı gölgelenir.
- **Klavye.** Grafik bağlı bir klavye için tek bir duraktır. Ok tuşları yerden yere gider, Home ve End ilk ve son yere, Escape bırakır; Return ve boşluk gösterilen değere basar. Tooltip serileri ayırıyorsa yukarı ve aşağı oklar bir serinin değerinden ötekine geçer.
- **Durum.** `PantrixChartState` okuyucunun gizlediği serileri ve gösterdiği yeri tutar. Ekran onu `@State`'inde tutup grafiğe verirse ikisini de okur ve söyler; aynı durumu alan iki grafik birlikte davranır.
- **Yakınlaştırma.** `zoom` verilen grafik (`PantrixChartZoom`) yerlerinin bir kısmını çizim alanının genişliğinde gösterir ve geri kalanı boyunca kaydırılır. İki parmak açılarak yakınlaştırır, birlikte kaydırılarak yerleri taşır; tek parmak her grafikteki gibi bir yeri gösterir. İşaretçiyle: izleme dörtgeninde iki parmağı açmak ya da Command veya Control basılıyken tekerlek, işaretçinin altındaki yere yakınlaşır; yana çevrilen tekerlek ve sürükleme yerler boyunca kaydırır, tekerleğin başka her dönüşü sayfanındır. Klavyede artı ve eksi yakınlaştırıp uzaklaştırır, sıfır bütün yerleri geri getirir, oklar gittikleri yeri görünüme getirir. Bunların hiçbirini kullanmayan için düğmeler (`buttons`) ve çizim alanının altında bütün yerlerin durduğu gezgin şeridi (`navigator`) vardır. Görünen kısım `PantrixChartState`'tedir (`window`, `zoom(to:)`, `resetZoom()`): aynı durumu alan iki grafik birlikte yakınlaşır. Değer eksenleri bütün değerlere göre kalır ve kaydırırken oynamaz; `fitValues: true` onları görünen yerlerin değerlerine göre yeniden kurar, gezgin şeridi yine bütün değerlerin ekseninde kalır. `zoom` verilmeyen grafik bunların hiçbirini yapmaz.
- **Dışa aktarma.** `export` verilen grafik (`PantrixChartExport`) düğmelerinin arasına bir dışa aktarma düğmesi koyar: okuyucu türü seçer (PNG, SVG, PDF), grafik dosyayı üretir ve `onExport`'a verir. Dosyanın nereye gideceğini uygulama söyler. Dosya grafiği ekrandaki hâliyle gösterir: çıkarılan seri çıkmıştır, yakından bakılan grafiğin görünen kısmı vardır; gösterilen yer, tooltip ve düğmeler yoktur, lejant çizimin altındadır. SVG ve PDF çizgi ve şekildir, her boyutta keskindir; bir SVG'nin yazıları dosyayı açanın yazı tipiyle yazılır. `export` verilmeyen grafikte düğme de yoktur.
- **Çok nokta.** Görünen noktaları çizim alanının genişliğinin iki katından çok olan çizgi seyreltilir (`decimation`, `PantrixChartDecimation`): varsayılan `.minMax` çizim alanının her dar kolonunun ilk, en yüksek, en düşük ve son noktasından geçer, hiçbir tepe ve çukur kaybolmaz, çok daha az iş yapar; `.lttb` çizim alanının genişliği kadar nokta tutar ve çizginin şeklini korur. `threshold` kaç noktadan sonra seyreltileceğini söyler; `decimation: nil` her noktayı çizer. Seyrelen çizgi düz çizilir ve noktalarının işaretleri çizilmez. Yakından bakılan grafik yalnızca görünen yerlerini çizer.
- **Boyut.** Grafik kendisine verilen genişliği doldurur. `.frame(height:)` ile verilen yükseklik grafiğin tamamınındır; yükseklik vermeyen, kayan bir sayfada çizim alanı stilin söylediği kadar yüksektir ve üstteki ya da alttaki lejant ona eklenir. Yazılacak yeri kalmayan yer adları bir kuralla atlanır: her ikinci, her üçüncü yazılır.
- **Hareket.** Grafik yerlerin başladığı yandan çizilerek gelir; değerler değişince her biri eski yerinden yenisine gider. Sistem hareketi azaltmayı istiyorsa hiçbiri oynamaz.
- **Renk.** Bir seri kendi rengini söylemezse temanın grafik renklerinden sırasındakini alır; gizlenen seri yerini ve rengini korur. Kılavuz çizgileri ve yazılar temanındır; grafik bir dolgunun üstünde duruyorsa orada okunan renkten türerler.
- **Desenler.** `PantrixChartStyle(patterns: true)` serileri renkten başka bir şeyle de ayırır: ilk seri düz kalır, ötekilerin dolgusuna sırayla bir desen oyulur (`PantrixChartPattern`), çizgiler sırayla kesik ve noktalı çizilir, dördüncü çizgiden itibaren noktalarına işaret konur. Şelalenin götüren adımı ve düşen mum da desen alır. Lejant, tooltip ve dışa aktarılan dosya aynı deseni gösterir. Söylenmezse sistem ayarına uyulur: "Renksiz Ayırt Et" açıksa desenler de açıktır. Bir seri kendi desenini `pattern`, kendi kesiğini `dash` ile söyler; söylenen her zaman geçerlidir.
- **Yazı yönü.** Sağdan sola yazılan dilde yerler sağdan başlar ve değerler sağda yazılır.
- **VoiceOver.** Grafik önce `accessibilityLabel` ile verilen açıklamasını söyler, sonra her yeri, serilerin oradaki değerleriyle. Lejantın kayıtları birer anahtardır. İki yüzden çok yeri olan grafik yalnızca açıklamasıyla okunur.
- **Otomasyon.** `tagKey` ile grafik `Chart_<tagKey>`, çizim alanı `Chart_<tagKey>.Plot`, bir yeri `Chart_<tagKey>.Point_<numara>`, bir serinin lejant kaydı `Chart_<tagKey>.Legend_<serinin anahtarı>`, tooltip `Chart_<tagKey>.Tooltip` olur. Yakınlaştırma düğmeleri `Chart_<tagKey>.Zoom_in`, `.Zoom_out`, `.Zoom_all`, `.Zoom_back` ve `.Zoom_on`, gezgin şeridi `Chart_<tagKey>.Navigator`, dışa aktarma düğmesi `Chart_<tagKey>.Export` olur. Bir değere basmak `select`, bir lejant kaydına basmak `toggle`, bir yakınlaştırma düğmesine ya da tuşuna basmak `zoom`, bir dosya üretmek türüyle birlikte `export` olarak bildirilir; değerlerden hiçbir şey bildirilmez.

## ChartTwoSeries: İki seri
En yalın hâli: aynı satırlardan okunan iki seri. Her `PantrixLineSeries` anahtarını, adını, satırları ve o satırlardan yeri (`x`) ve değeri (`y`) okuyan iki closure'ı alır.

Gerisi kendiliğinden gelir: altta ayların, yanda yuvarlak değerlerin ekseni, değerlerde kılavuz çizgileri, iki seri olduğu için bir lejant ve gösterilen yerin tooltip'i. Grafiğe dokun ya da parmağını grafik boyunca sürükle; lejanttaki bir ada basıp seriyi çıkar.

## ChartOwnRows: Kendi satırlarından seriler
Seriler aynı listeden okunmak zorunda değildir. Burada ölçülen değerler bir listeden, tahmin başka bir listeden gelir ve ikisi yalnızca Eylül'de buluşur. Grafik, serilerinden herhangi birinin adını verdiği her yeri ilk verildiği sırayla dizer; bir serinin değer vermediği yerde çizgisi yoktur.

Tahmin kesik çizgiyle çizildi (`dash`) ve noktaları işaretlendi (`marker`): ölçülenden renginden fazlasıyla ayrılır.

## ChartBarsAndLine: Çubukların üstünde bir çizgi
Türler aynı grafikte karışır: her ayın siparişi bir çubuk (`PantrixBarSeries`), üç aylık ortalaması bir çizgi (`PantrixLineSeries`). Çubuğu olan grafikte her yerin bir bandı vardır ve çizgi bantların ortasından geçer. Sonra verilen seri öncekinin üstüne çizilir: çizgiyi çubuklardan sonra ver.

Tooltip yerin iki değerini birlikte yazar; lejantta çubuk bir yama, çizgi işaretli kısa bir çizgidir.

## ChartTwoAxes: İki eksen
İki türden değer tek grafikte: her ayın siparişi bir sayı, iade oranı bir pay. Aynı eksende çizilseler oran sıfıra yapışırdı. `axis: .second` diyen seri ikinci eksenle okunur; o eksen grafiğin öbür yanında yazılır (`secondYAxis`) ve işaretleri ilk eksenin kılavuz çizgilerinin üstünde durur.

Her değer kendi ekseninin yazımıyla yazılır: tooltip'te sipariş bir sayı, oran bir yüzdedir; VoiceOver da öyle söyler. `secondYAxis: nil` ekseni çizmez, seri yine kendi ölçeğiyle durur.

## ChartMarks: Hedef çizgisi ve bantlar
Seriler bir şeye göre okunur: bir hedefe, olağan bir aralığa, bir kampanyanın aylarına. `marks`, grafiğin serilerin yanında çizdiği işaretleri alır.

- `PantrixChartReferenceLine(y:)` bir değerde çizim alanı boyunca bir çizgi, `PantrixChartReferenceLine(x:)` bir yerde yukarı doğru bir çizgidir.
- `PantrixChartReferenceBand(y1:y2:)` iki değerin, `PantrixChartReferenceBand(x1:x2:)` iki yerin arasında gölgeli bir banttır. Tek ucu verilen bant eksenin sonuna kadar gider.

Çizgiler serilerin üstüne, bantlar arkasına çizilir; `inFront` bunu değiştirir. Bir değerdeki işaret eksenini kendisini gösterecek kadar uzatır: buradaki hedef, ziyaretlerin hiçbirinin ulaşmadığı 450'de. Etiketi olan işareti VoiceOver grafiğin açıklamasından sonra okur.

İşaretin yazısı serilerin üstünde, tooltip renginde bir zeminin üstüne yazılır: bir çizginin ya da çubuğun üstünde de okunur. `labelPosition` yazının işaret boyunca yerini söyler: çizginin yazısı kendiliğinden sonundadır, bandınki başında. Burada "Olağan" bandın sonunda, "Yeni site" çizginin dibinde.

Çizgilerin kalınlığı ve bantların tonu stilin: burada iki punto ve rengin beşte biri (`markLineWidth`, `markBandOpacity`).

## ChartAxes: Eksenler
Bir eksen `PantrixChartAxis` ile tarif edilir. Burada değerlerin ekseninin bir başlığı var ve değerlerini temanın diliyle kısa yazıyor (`format`); yerlerin ekseninin de bir başlığı var.

Çizgilerden oluşan bir grafiğin ekseni sıfırdan başlamaz: okunan, çizginin inişi ve çıkışıdır. `startFromZero` ekseni sıfıra indirir; anahtarı çevir, aynı değerlerin iki eksende nasıl göründüğüne bak. Dolgulu bir serisi olan grafik kendiliğinden sıfırdan başlar: bir alanın yüksekliği miktar olarak okunur.

## ChartLegendPlace: Lejantın yeri
Lejant grafiğin dört yanından birinde durur, söylenmezse altında. Üstte ve altta kayıtlar bir satıra dizilir ve sığmazsa alt satıra geçer; yanlarda alt alta dururlar. `alignment` lejantın kendi yanındaki yerini söyler.

Her kayıt serisinin bir anahtarıdır: basınca seri grafikten çıkar ve eksen kalanlara göre yeniden kurulur, kayıt soluk çizilerek yerinde kalır. Çıkan seri rengini korur; ötekilerin rengi de değişmez.

## ChartTooltipKinds: Tooltip: birlikte ya da tek tek
Tooltip iki türlü okur. `shared` açıkken gösterilen yerdeki bütün serilerin değerleri birlikte gelir: grafik bir yerde böyle okunur ve parmağın nişan alması gerekmez. Kapalıyken tooltip yalnızca parmağa ya da işaretçiye en yakın serinin değeridir; bağlı bir klavyede yukarı ve aşağı oklar bir serinin değerinden ötekine geçer.

`crosshair` gösterilen yerden geçen çizgidir. Tooltip'in yerine nil verilirse kart hiç gösterilmez; yer yine işaretlenir ve grafiğin durumuna yazılır.

## ChartOwnTooltip: Kendi tooltip'in
Kartın içi ekranın olabilir: `content`, gösterilen yerdeki değerleri alır ve onlardan istediğini çizer. Burada iki serinin değeri toplanıyor ve mobilin payı yüzde olarak yazılıyor; ikisi de temanın sayı biçimiyle.

Kartın kendisi, dolgusu, kenarı ve yeri grafiğin kalır.

## ChartSharedState: Durumu paylaşan iki grafik
`PantrixChartState` okuyucunun gizlediği serileri ve gösterdiği yeri tutar. Ekran onu `@State`'inde tutup grafiğe verirse ikisini de okur: alttaki satır gösterilen ayı durumdan yazıyor.

Aynı durumu alan iki grafik birlikte davranır. Üsttekinde bir ayı göster: alttaki de aynı ayı işaretler. Birinin lejantında gizlenen seri ötekinde de gizlenir, çünkü iki grafiğin serileri aynı anahtarları taşır.

Durum ekrandan da yazılır: düğme `state.selection`'a Mart'ın adıyla bir `PantrixChartSelection(x:)` verir ve iki grafik de onu gösterir.

## ChartPressed: Bir değere basmak
`onSelect`, basılan değeri verir: serisini, yerini, değerini ve grafiğin onu nasıl yazdığını. Bir değere bas ya da bağlı bir klavyeyle bir yere gidip Return'e bas: kartın altındaki satır basılanı yazar.

Tooltip burada serileri ayırıyor (`shared: false`), böylece basılan, gösterilen serinin değeridir. Seriler birlikte gösterilirken basılan, basışa en yakın serinin değeridir.

## ChartMissingValues: Eksik değerler
Değeri olmayan bir satırda çizginin ne yapacağını `missing` söyler. Bu sensör Nisan'da ve Ağustos'ta ölçüm vermedi. `.gap` çizgiyi orada keser: eksik olanın eksik olduğu görülür. `.connect` bir önceki noktadan bir sonrakine sürer. `.zero` satırı sıfır sayar.

Öncesinde ve sonrasında nokta olmayan bir değer, işareti verilmemiş olsa da bir noktayla çizilir: tek bir noktadan geçen çizginin gösterecek bir şeyi yoktur.

## ChartWithNoData: Boş grafik
Değeri olmayan grafik, çizim alanının ortasına temanın sözünü ("Veri yok") yazar. `empty` o sözün yerine kendi içeriğini koyar: burada ne olduğunu söyleyen bir satır ve verileri getiren bir düğme. VoiceOver'a da "Veri yok" söylenmez; içerik kendini söyler. Değerler gelince içerik gider.

## ChartManyPlaces: Çok yer
Doksan gün. Günlerin adları yan yana sığmaz; grafik onları bir kuralla atlar, eğik yazınca daha çoğu sığıyorsa eğik yazar, ve genişliği değişince aynı kuralı yeniden kurar. Değerlerin hepsi yerinde durur: parmakla ya da işaretçiyle her günün değeri gösterilir.

Çizgi yumuşak geçiyor (`curve: .smooth`): noktalarının arasında kalır, değerlerin sahip olmadığı bir tepe ya da çukur göstermez.

## ChartTimeAxis: Zaman ekseni
Yerleri an olan bir grafik: bir sunucunun bir gün içinde düzensiz aralıklarla ölçülen yanıt süresi. Satırların `x`'i bir `Date` verdiği için grafik onları zamana göre dizer: sık ölçülen saatler sıkışık, seyrek ölçülenler aralıklı durur, ve eksen ölçümlere değil yuvarlak saatlere işaretlenir.

Çizgi ve bant da anlarda durur, bir satırın anı olsun olmasın: dağıtımın yapıldığı an ve bakım penceresi. Ölçümlerden sonraki bir işaret, ertesi sabahki bakım, ekseni kendisine kadar uzatır; bir değer eksenini uzatan hedef çizgisi gibi. Saatler UTC'ye göre okunuyor (`PantrixChartTime`'ın `offset`'i); verilmezse cihazın saatiyle okunur.

Anlar da uygulamanın kendi yazdığı gibi yazılıyor (`PantrixChartTime`'ın `format`'ı): eksenin saat başı işaretleri "saat 14" diye, bir ölçümün anı tooltip'te dakikasıyla. `format`'a verilen `PantrixChartTimeUnit` neyin yazıldığını söyler: eksenin işaretleri aralarındaki birimle, bir yer ise yerlerin ayrıldığı en ince birimle sorulur.

## ChartZoomed: Yakınlaştırma
`zoom: PantrixChartZoom()` grafiğe yakından bakmayı açar: doksan günün bir kısmı çizim alanının tamamını doldurur ve geri kalanı boyunca kaydırılır. Çizim alanının üstündeki düğmeler sırayla geri ve ileri kaydırır, uzaklaştırır, yakınlaştırır ve bütün günleri geri getirir; yapacak işi olmayan düğme soluk durur.

İki parmağını aç, sonra birlikte kaydır; tek parmak yine bir günü gösterir. Bir işaretçiyle, izleme dörtgeninde iki parmağını aç ya da Command veya Control basılıyken tekerleği çevir: işaretçinin altındaki gün yerinde kalır. Yakınlaşınca grafiği sürükle. Bağlı bir klavyede grafiğe gelip artı, eksi ve sıfıra bas. Yakınlaşınca daha çok günün adı yazılacak yer bulur.

## ChartNavigated: Gezgin şeridi
Gezgin şeridi (`navigator: true`) çizim alanının altında durur ve bütün yerleri taşır: seriler üstünde küçük çizilir, görünen kısım işaretlidir. İşaretli kısmı ortasından tutup sürükle; iki ucundaki tutamaklarla genişlet ya da daralt; şeridin başka bir yerine bas, kısım oraya gelsin. Bağlı bir klavyede şeride gelince oklar kısmı kaydırır, Home ve End başa ve sona götürür.

Yerler burada an: altmış günün saatlik ölçümleri. Yakınlaştıkça eksenin işaretleri haftalardan günlere, günlerden saatlere iner. VoiceOver şeridi "görünen aralık" olarak, görünen ilk ve son anla söyler; yukarı ya da aşağı kaydırmak onu oynatır.

## ChartZoomedTogether: Birlikte yakınlaşan iki grafik
Aynı `PantrixChartState`'i alan iki grafik birlikte yakınlaşır: görünen kısım durumda tutulur ve ikisi de onu gösterir. Üstteki grafiği yakınlaştır ya da alttakinin gezgin şeridini sürükle: öteki de aynı günleri gösterir. Bir günü göstermek de ortaktır.

Düğmeler üstteki grafikte, şerit alttakinde: `PantrixChartZoom(buttons: false, navigator: true)`. İki grafiğin yerleri aynı olduğu için aynı kısım aynı günlerdir.

## ChartZoomFromScreen: Ekranın kendi düğmeleri
Görünen kısmı ekran da söyler: `PantrixChartState`'in `zoom(to:)`'su, yerlerin başından sonuna sıfırdan bire iki pay alır, `resetZoom()` hepsini geri getirir. Buradaki üç seçenek grafiğin kendi düğmelerinin yerine geçiyor (`PantrixChartZoom(buttons: false)`); parmak, işaretçi ve klavye yine çalışır.

Durum okunur da: alttaki satır `state.window`'u yazıyor. Görünen kısım ve gizlenen seriler, ekran durumu tuttuğu sürece korunur: cihazı döndürmek ikisini de değiştirmez.

## ChartManyPoints: On binlerce nokta
Elli bin nokta: bir sensörün otuz beş gün boyunca dakikada bir ölçtüğü değer. Çizim alanının genişliğinden kat kat çok oldukları için çizgi, çizim alanının her dar kolonunun ilk, en yüksek, en düşük ve son noktasından geçer: ekrandaki çizgi bütün noktalardan geçenin kapladığı yeri kaplar, tepeler ve çukurlar kaybolmaz.

Yakınlaştır: yalnızca görünen dakikalar çizilir, ve yeterince azı kalınca her nokta kendisi çizilir. `closest` grafiğe en çok ne kadar yakından bakılacağını söyler: burada bin kat, yani elli dakika.

"LTTB ile seyrelt" (`PantrixChartDecimation(algorithm: .lttb)`) çizgiyi çizim alanının genişliği kadar noktadan geçirir ve şeklini korur; tutulan iki nokta arasında kalan bir dakikalık titreme çizilmez, çizgi daha yumuşak görünür. "Eksen görünen kısma otursun" (`PantrixChartZoom(fitValues: true)`) yakınlaşınca değer eksenini yalnızca görünen dakikalara göre kurar: birkaç saatin bir iki derecelik değişimi çizim alanını doldurur. Kapalıyken eksen bütün günlere göre kalır ve kaydırırken oynamaz.

## ChartExported: Dışa aktarma
`export: PantrixChartExport(…)` grafiğin düğmelerinin arasına bir dışa aktarma düğmesi koyar. Bas ve türü seç: grafik dosyayı üretir ve `onExport`'a verir. Dosyanın nereye gideceği uygulamanındır: bu örnek adını, türünü ve boyunu söyler, PNG ise resmi altında geri gösterir, ve "Dosyayı kaydet" onu sistemin kendi penceresiyle verir, pencere de Dosyalar'a kaydeder (`pantrixFileSaver`).

Dosya grafiği ekrandaki hâliyle gösterir: lejanttan bir seriyi çıkar ve yeniden dışa aktar. Gösterilen yer ve tooltip'i dosyada yoktur; lejant çizimin altında durur. SVG ve PDF her boyutta keskindir ve küçüktür.

## ChartExportedPart: Görünen kısım, tek tür
Tek bir tür verilince düğme seçim açmaz: basınca o dosyayı üretir. Burada yalnızca PNG, punto başına üç pikselle (`scale: 3`) ve beyaz bir zeminde (`background`); zemin verilmezse temanın zeminidir, koyu temada koyu.

Grafik yakınlaştırılabiliyor: yakınlaş ve dışa aktar. Dosyaya görünen kısım çıkar, gezgin şeridi ve düğmeler çıkmaz. Üretilen resim altta gösteriliyor; grafiğin çevresindeki boşluk dosyanın kendi payıdır (`padding`).

## ChartPatterns: Renk körlüğü için desenler
Renk körlüğü için desenler (`PantrixChartStyle(patterns: true)`): ilk seri düz kalır, ötekilerin çubuklarına sırayla bir desen oyulur ve çizgiler sırayla kesik ve noktalı çizilir; lejant ve tooltip aynı deseni gösterir. Anahtarı kapat: desenler gider, seriler yalnızca renkleriyle ayrılır.

Bir seri kendi desenini `pattern` ile söyleyebilir (`PantrixChartPattern`); söylenen desen anahtar kapalıyken de çizilir: burada tabletin çubuklarındaki noktalar.

## ChartOwnLook: Kendi renklerin ve ölçülerin
Bir grafiğin kendi renkleri ve ölçüleri. `PantrixChartColors(series:)` serilere sırayla dağıtılan renkleri taşır; burada temanın grafik renkleri yerine paletten bir mor ve bir pembe. Kılavuz çizgileri de bu grafikte daha soluk.

`PantrixChartStyle` ölçüleri verir: çizgi daha kalın, işaretler daha büyük. Verilmeyen alan temanınki kalır. Bütün grafikler için aynı şey temaya verilir: renkler `PantrixColors`'ın `chart`'ı ile, ölçüler temanın `styles`'ı ile.

## ChartPlaceLabels: Günler ve haftanın günü
İki haftanın günlük siparişleri: hafta içi ve hafta sonu, üst üste. Her günün numarasının altında haftanın günü daha küçük yazılır, hafta sonunun günleri çubuklarının renginde (`placeLabel`, `PantrixChartPlaceLabel`). İki satırlı ad tek bir yer sayılır: dar bir grafikte günler her ikinci, her üçüncü yazılır ya da eğik, tek satırda yazılır. Bir güne dokun: tooltip günü haftanın günüyle birlikte yazar.

## ChartPinnedTooltip: Basılınca açık kalan tooltip
Basılan yerin kartı açık kalır (`PantrixChartTooltip(pin: true)`): işaretçi aydan ya da grafikten çıkınca gitmez. Başka bir aya basınca kart oraya geçer; başındaki kapatma düğmesi, aya yeniden dokunmak ya da Escape onu kapatır. Grafik mart ayı açık başlar: ekran `PantrixChartState.selection`'ı kendisi seçti.
