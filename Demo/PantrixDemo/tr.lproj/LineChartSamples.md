Bir kez verilen satırlardan bir çizgi grafiği: satırlardan okunan her değer (`values`) için bir çizgi, satırların adını verdiği yerler (`x`) boyunca.

Serilerinin hepsi çizgi olan ve hepsi aynı satırlardan okunan bir `PantrixChart`'ın kısa yazılışıdır. Eksenler, lejant, tooltip, durum, klavye ve VoiceOver "Chart" sayfasında anlatıldığı gibidir.

- **Satırlar ve değerler.** `data` satırları, `x` bir satırın yerini verir. Her `PantrixChartValue` bir seridir: anahtarı, adı ve satırdan değerini okuyan closure'ı.
- **Çizginin gidişi.** `curve` çizginin bir noktadan ötekine nasıl gittiğini söyler: düz, yumuşak ya da basamaklı. Yumuşak çizgi iki noktanın arasında kalır; değerlerin sahip olmadığı bir tepe ya da çukur göstermez.
- **Renkten fazlası.** Bir serinin `dash`'i çizgisini kesik ya da noktalı çizer, `marker`'ı noktalarına bir şekil koyar. İkisi de lejantta ve tooltip'te serinin örneğinde görünür.
- **Eksik değerler.** `missing`, değeri olmayan satırda çizginin ne yapacağını söyler: keser, birleştirir ya da sıfır sayar.
- **Sayı ekseni.** Yerler sayıysa ve `xAxis` `PantrixChartAxis(numeric: true)` ise noktalar sayıları kadar aralıklı durur ve eksen yuvarlak sayılara işaretlenir; verilmezse sayılar da birer addır, eşit aralıklarla dizilir.
- **Değer etiketleri ve işaretler.** `labels` değerleri noktaların üstüne yazar; hepsine yer yoksa hangilerinin önce yazılacağını `priority` söyler. `marks` bir hedef çizgisini ya da bir aralığın bandını çizer.
- **Ne zaman `PantrixChart`.** Serileri farklı listelerden gelen ya da farklı türden olan bir grafik için: her seri kendi `PantrixLineSeries`'ini alır.
- **Otomasyon.** Grafik, olduğu `PantrixChart` gibi etiketlenir: `Chart_<tagKey>`.

## LineChartPlain: Aynı satırlardan çizgiler
En yalın hâli: satırlar, satırın yerini veren `x` ve her seri için bir `PantrixChartValue`. Seri, anahtarını ve adını alır; sondaki closure satırdan değerini okur.

Üç seri temanın ilk üç grafik rengini alır. Lejanttaki bir ada bas: seri çıkar, kalanlar renklerini korur.

## LineChartNumeric: Sayı ekseni
Bir yürüyüş yolunun yüksekliği, yol üzerinde düzensiz aralıklarla ölçülmüş: yerler kilometre olarak birer sayı. `xAxis` olarak verilen `PantrixChartAxis(numeric: true)` ile noktalar sayıları kadar aralıklı durur: 0,8 km ile 1,2 km birbirine yakın, 7,5 km ile 9,6 km uzak; eksen yuvarlak kilometrelere işaretlenir ve yazımını `format` verir. Zirveyi 9,6 km'deki bir çizgi gösteriyor (`marks`).

Anahtarı kapat: sayılar birer ad olur ve eşit aralıklarla dizilir; yolun dikliği yanlış okunur.

## LineChartCurves: Çizginin gidişi
`curve` çizginin bir noktadan ötekine nasıl gittiğini söyler. `.linear` düz gider. `.smooth` noktalardan yuvarlak geçer ama onların arasında kalır: bir tepe ya da çukur uydurmaz. Basamaklı olanlar değeri bir noktadan ötekine düz taşır: `.stepAfter` değer değişene kadar yerinde durur, bir stok ya da bir fiyat gibi; `.stepBefore` bir sonraki değere önceden geçer; `.step` ikisinin ortasında basamak atar.

## LineChartToldApart: Renkten fazlasıyla ayrılan seriler
Renk tek başına her okuyucuya yetmez: kırmızıyla yeşili ayırmayan bir göze, siyah beyaz bir çıktıya, çok serili bir grafiğe. Burada her seri renginden fazlasıyla da ayrılıyor: biri düz çizgi ve daire, biri kesik çizgi ve kare, biri noktalı çizgi ve üçgen.

Aynı örnek lejantta ve tooltip'te da durur: seri orada da çizgisiyle ve şekliyle tanınır.

## LineChartLabelPriority: Hangi değer önce yazılır
İki ayın günlük siparişleri, değerleriyle. Her günün etiketine yer yok: önce yazılan yerini alır, onun üstüne gelecek olan atlanır. Hangisinin önce yazılacağını etiketlerin `priority`'si söyler.

Düğmelerden birini seç: "Sırayla" ilk günden başlar ve iki zirvenin değeri komşularının arasında kaybolabilir; "En büyük" en yüksek değerden aşağı iner, zirveler hep okunur; "En son" son günden geriye gider, bugünün değeri hep oradadır.

## LineChartBare: Eksensiz, küçük bir çizgi
Bir kartın köşesindeki altmış punto yüksekliğinde küçük bir çizgi: eksenleri yok (`nil`), tek serili bir grafik olduğu için lejantı da yok. Değerleri yine yerinde durur: imleçle ya da parmakla gösterilen günün değeri tooltip'te okunur, VoiceOver günleri tek tek söyler.

Ekseni olmayan grafik, değerlerinin nasıl yazılacağını tooltip'ine söyler (`PantrixChartTooltip(format:)`): burada sayının ardına neyin sayısı olduğu ekleniyor.
