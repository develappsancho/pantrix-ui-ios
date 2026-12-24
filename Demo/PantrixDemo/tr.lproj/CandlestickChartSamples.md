Bir şeyin her yerde neyle açıldığını, neyle kapandığını ve arada vardığı en yüksek ve en düşük değeri gösteren grafik: bir fiyatın işlem günü, bir sıcaklığın günü, bir ölçümün vardiyası.

Tek bir `PantrixCandlestickSeries` taşıyan bir `PantrixChart`'ın kısa yazılışıdır. Eksenler, tooltip, durum, klavye ve VoiceOver "Chart" sayfasında anlatıldığı gibidir.

- **Mum.** Her yerin açılışından kapanışına bir gövdesi, gövdenin ortasından en düşükten en yükseğe giden ince bir fitili vardır. Açılışının üstünde kapanan mum grafiğin `rising` renginde, altında kapanan `falling` renginde çizilir: temanın `success` ve `danger` renkleri, `colors` başka söylemedikçe. Açıldığı yerde kapanan mum bir yatay çizgidir ve serinin kendi rengindedir (`color`).
- **OHLC çubuğu.** `kind: .ohlc` gövde yerine bir çizgi çizer: en düşükten en yükseğe, açılışta satırların geldiği yana, kapanışta gittiği yana birer çentikle. Mumların sıkıştığı yerde ayrık kalır.
- **İçi boş mum.** `hollow: true` yukarı kapanan mumun gövdesini yalnız çerçevesiyle çizer, fitil gövdenin dışında kalır: yön renksiz de okunur. Aşağı kapanan mum dolu kalır.
- **Mumun kendi rengi.** `colorOf` bir satırın mumuna kendi rengini verir (bir haber günü); nil verdiği satırın mumu yönünün renginde kalır.
- **Lejant.** Bir `PantrixChart`'ın lejantında mum serisi iki yarılı bir örnektir: yükselişin ve düşüşün rengi.
- **Hacim.** `behind: true` olan bir `PantrixBarSeries` her yerde mumun arkasında, onun genişliğinde durur: günün işlem hacmi. İkinci eksene göre okunur ve o eksenin üst sınırı çubukları grafiğin altında tutar.
- **Dört değer.** Bir satırın dört değeri de vardır ya da mumu yoktur. Fitil gövdeden kısa olmaz: kapanışın altında verilen bir en yüksek, kapanış sayılır.
- **Sıfır.** Değer ekseni sıfırı kendiliğinden içine almaz: okunan, değerin büyüklüğü değil hareketidir.
- **Tooltip ve VoiceOver.** Bir mum dört değeriyle yazılır, her biri temanın dilindeki adıyla: açılış, en yüksek, en düşük, kapanış. Bir basış, noktanın `value`'sunda kapanışı, `from`'unda açılışı, `high` ve `low`'unda fitilin iki ucunu alır.
- **Başka serilerle.** Mumlar bir `PantrixChart`'ta çizgilerle birlikte durur: bir hareketli ortalama, bir hedef.
- **Zaman ekseni.** Satırların `x`'i bir an, bir `Date` verdiğinde mumlar anlarının olduğu yerde durur: satırı olmayan gün bir boşluktur, eksen de günlere değil yuvarlak tarihlere işaretlenir.
- **Otomasyon.** Grafik, olduğu `PantrixChart` gibi etiketlenir: `Chart_<tagKey>`. Tek serisinin anahtarı `candles`'tır.

## CandlestickChartPlain: Bir fiyatın üç haftası
Bir hissenin üç haftası, işlem günü işlem günü. Yukarı kapanan günler bir renkte, aşağı kapananlar öbüründe; on dördüncü gün açıldığı yerde kapanmış ve bir çizgi olarak duruyor.

Bir muma dokun ya da imleci üstünde tut: tooltip dört değeri adlarıyla yazar.

## CandlestickChartOhlc: OHLC çubukları
Aynı günler OHLC çubuklarıyla: en düşükten en yükseğe bir çizgi, solunda açılışın, sağında kapanışın çentiği. Anahtarı çevir: çubuklar muma döner.

## CandlestickChartOwnColors: Kendi renklerin ve bir seviye
İki yönün rengi grafiğin renklerinden gelir (`PantrixChartColors`'ın `rising` ve `falling`'i), açıldığı yerde kapanan mumun rengi serinin kendisinden (`color`). Bir de fiyatın üç kez dönüp geldiği seviye: bir referans çizgisi.

Renk tek başına anlam taşımamalı: bir mumun yönü tooltip'teki açılış ve kapanış değerlerinden de okunur.

## CandlestickChartWithAverage: Mumlar ve bir ortalama çizgisi
Mumlar bir `PantrixChart`'ın serilerinden biridir ve çizgilerle birlikte durur: burada kapanışların üç günlük ortalaması, kesikli bir çizgi olarak. İki seri olduğu için lejant kendiliğinden gelir; tooltip ikisini birlikte yazar.

## CandlestickChartWithVolume: İçi boş mumlar ve hacim
Mumların arkasında günün işlem hacmi: `behind: true` olan bir `PantrixBarSeries` her yerde mumun arkasında, onun genişliğinde durur, mumlardan sonra verildiği hâlde. İkinci eksene göre okunur (`axis: .second`); o eksen hacmin en çoğunun üç katına kadar gider, çubuklar da grafiğin alt üçte birinde kalır.

Mumlar içi boş (`hollow`): yukarı kapanan günün gövdesi yalnız çerçevesidir. Bir haber günü olan 11'inin mumu kendi renginde (`colorOf`). Lejantta mum serisi iki yarılı bir örnektir: yükselişin ve düşüşün rengi.

## CandlestickChartInTime: Takvimdeki günler
Aynı üç hafta, bu kez günleri birer an olarak: Haziran 2026'nın ilk üç haftası. Mumlar takvimdeki yerlerinde durur, iki hafta sonu birer boşluk olarak görünür, ve eksen yuvarlak tarihlere işaretlenir: grafik bir telefondaki kadar darken haftaların başına.

Anahtarı aç (`PantrixChartTime(gapless: true)`): borsanın kapalı olduğu hafta sonları kapanır, mumlar eşit aralıklarla yan yana durur ve eksen yine günlere ya da haftalara, her birinin ilk mumuna işaretlenir.

Günler UTC'nin günleri olduğu için eksen de UTC'ye göre okunuyor (`PantrixChartTime`'ın `offset`'i): cihazın saati ne olursa olsun bir mum kendi gününde durur.

## CandlestickChartPress: Bir muma basmak
Bir basış mumu alır: noktanın `value`'su kapanış, `from`'u açılış, `high` ve `low`'u fitilin iki ucudur. Bir muma bas: alttaki satır günün ne kadar oynadığını ve nasıl kapandığını yazar.
