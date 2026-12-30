Bir kez verilen satırlardan bir çubuk grafiği: satırların adını verdiği her yerde, satırlardan okunan her değer için bir çubuk. Yer yer karşılaştırılan miktarlar içindir: ayların satışı, kanalların payı.

Serilerinin hepsi çubuk olan ve hepsi aynı satırlardan okunan bir `PantrixChart`'ın kısa yazılışıdır. Eksenler, lejant, tooltip, durum, klavye ve VoiceOver "Chart" sayfasında anlatıldığı gibidir.

- **Yan yana ya da yığılı.** Bir yerin çubukları yan yana durur; `stacking` verilince üst üste biner, `values`'ın sırasıyla. Yan yana, her yerde karşılaştırılan birkaç değere uyar; yığılı, bir bütünün parçalarına: bütün de okunur. Yığının tooltip'i değerlerin ardından toplamı yazar. `PantrixChartStyle(stackGap:)` parçaların arasına boşluk koyar: renkleri ayırt edemeyen bir göz de onları ayırır.
- **Paylar.** `stacking: .percent` her yığını yüzde yüz sayar: bütün değil, parçaların payı okunur. Eksen yüzde yazar, tooltip her değerin yanına payını ekler, etiket payı yazar.
- **Sıfır.** Çubuk grafiğinin değer ekseni sıfırdan başlar: bir çubuğun boyu miktar olarak okunur. Sıfırın altındaki değer sıfırdan aşağı iner; yığında, aşağı inen ötekilerin altına.
- **Bant.** Her yerin, grafiğin genişliğinden bir bandı vardır ve çubukları o bandın ortasında durur. Bir çubuk, ne kadar yeri olursa olsun belli bir genişliği aşmaz (`PantrixChartStyle(barMaxWidth:)`); dar yerde çubuklar incelir.
- **Yatay.** `orientation: .horizontal` yerleri grafiğin yanından aşağı dizer, çubuklar soldan (sağdan sola okunan dilde sağdan) uzanır: bir sıralama ya da uzun adlı yerler için. Her ad kendi satırında, yatay yazılır; kutunun üçte birinden geniş ad kısaltılır. Değerler grafiğin altına, ikinci eksen üstüne yazılır. Oklardan aşağı ve yukarı yerler arasında, tooltip serileri ayırıyorsa sağa ve sola değerler arasında gezer. Yakından bakılan yatay grafik (`zoom`) yerlerinde yukarı ve aşağı gider; gezgin şeridi grafiğin yanında, satırların bittiği tarafta dikey durur.
- **Gösterilen yer.** İmlecin ya da parmağın altındaki yerin bandı gölgelenir ve tooltip o yerin değerlerini gösterir. Tooltip serileri ayırıyorsa (`PantrixChartTooltip(shared: false)`) gösterilen çubuğun çevresine bir halka çizilir.
- **Çizgiyle birlikte.** Çubukların üstünde bir çizgi isteyen grafik bir `PantrixChart`'tır: her çubuk dizisi için bir `PantrixBarSeries`, çizgi için bir `PantrixLineSeries` alır. Örneği "Chart" sayfasındadır.
- **Değer etiketleri.** `labels` değerleri çubukların ucuna, yığılı çubuklarda içine yazar; `position` başka bir yer söyler, `total` yığının toplamını ucunun ötesine yazar. Yeri olmayan etiket atlanır.
- **İşaretler.** `marks` bir hedef çizgisini ya da bir aralığın bandını çizer; "Chart" sayfasında anlatıldığı gibidir.
- **Otomasyon.** Grafik, olduğu `PantrixChart` gibi etiketlenir: `Chart_<tagKey>`.

## BarChartPlain: Tek bir miktar
En yalın hâli: satırlar, satırın yerini veren `x` ve tek bir değer. Tek serili grafiğin lejantı yoktur.

İmleci bir ayın üstüne getir ya da aya dokun: ayın bandı gölgelenir ve tooltip o ayın satışını yazar.

## BarChartStacked: Yan yana ya da yığılı
Üç satış kanalı, her ay yan yana: her ayda hangisinin önde olduğu okunur. Anahtarı çevir: çubuklar üst üste biner (`stacking`) ve her ayın toplamı da okunur; kanalların payı renklerden görülür. Parçaların arasında 2 punto boşluk var (`PantrixChartStyle`'ın `stackGap`'i): verilmezse birbirine değerler.

Lejanttaki bir ada bas: kanal çıkar, kalan çubuklar genişler ya da yığın alçalır.

## BarChartBelowZero: Sıfırın altına inen değerler
Sıfırın iki yanında değerler: bir ayın kârı ya da zararı. Kâr sıfırdan yukarı, zarar sıfırdan aşağı iner; sıfırda bir çizgi çizilir. Değerler kısa yazılıyor (`format`).

## BarChartOneByOne: Tek tek okunan çubuklar
Tooltip serileri ayırıyor (`shared: false`): gösterilen çubuk bir halkayla işaretlenir ve tooltip yalnızca onun değerini yazar. Klavyede yukarı ve aşağı oklar bir çubuktan ötekine geçer. Bir çubuğa bas: kartın "Son olay" satırı basılanı yazar.

## BarChartManyPlaces: Çok yer
Otuz gün. Her günün bandı dardır ve çubuklar ona göre incelir; günlerin bir kısmının adı bir kuralla atlanır. Değerlerin hepsi yerinde durur: imleçle ya da parmakla her günün değeri gösterilir.

## BarChartLongNames: Uzun adlar
Uzun adlı yerler: bir mağazanın en çok satan sekiz ürünü. Adlar yan yana sığmayınca, eğik yazıldıklarında daha çoğu sığıyorsa sekizde bir tur eğik yazılır ve uçları yerlerinin altında durur; eğik de sığmayan olursa her ikinci, her üçüncü yazılır. İlk ve son ad hep yazılır. Çok uzun bir ad, grafiğin yüksekliğinin üçte birinden aşağı inmeyecek kadar, kutunun kenarına gelen ad da kutuda kalacak kadar kısaltılır. Kısa adlar düz kalır.

## BarChartHorizontal: Yatay çubuklar
Aynı sekiz ürün, yatay çubuklarla (`orientation: .horizontal`): adlar grafiğin yanında, her biri kendi satırında, yatay yazılır; çubuklar soldan uzanır ve değerleri uçlarına yazılır (`labels`). Hedef çizgisi (`marks`) değer ekseninde durduğu için grafiği yukarıdan aşağı keser.

İmleci bir ürünün üstüne getir ya da ürüne dokun: satırı gölgelenir ve tooltip değerini yazar. Klavyede grafiğe gelince aşağı ve yukarı oklar ürünler arasında gezer.

## BarChartHorizontalStacked: Yatay ve yığılı
Yatay çubuklar da yan yana ya da yığılı durur: burada üç kanalın aylık satışı, yığılı. Lejant bir kanalı çıkarır; yığının toplamı her çubuğun ucuna yazılır (`total`).

## BarChartLongRanking: Uzun bir sıralama
Kırk ilin mağaza sayısı, büyükten küçüğe: bu kadar satır grafiğin yüksekliğine sığmaz. Yakından bakılan yatay grafikte (`zoom`) ilk on il çizim alanını doldurur (`PantrixChartState.zoom(to:)`); gezgin şeridi (`navigator: true`) grafiğin sağında dikey durur ve bütün illeri gösterir, görünen kısım şeritte sürüklenir ya da uçlarından büyütülür.

Grafiği iki parmakla yukarı aşağı kaydır ya da iki parmağı açıp kapayarak yakınlaş ve uzaklaş; tek parmak sayfayı kaydırır. İmleç grafiği sürükler, tekerlek kaydırır; Control ya da Command basılıyken tekerlek yakınlaştırır ve uzaklaştırır. Düğmeler yukarı ve aşağı götürür, uzaklaştırır, yakınlaştırır ve bütün illeri yeniden gösterir. Klavyede aşağı ok bir sonraki ile gider; görünmeyen bir ile gelince görünen kısım kayar.

## BarChartLabels: Değerleri çubukların üstünde
Değerler çubukların yanına yazılır (`labels`): tek başına duran çubuğun ucunun üstüne, sıfırın altına inen çubuğun altına. Anahtarı çevir: yığılı çubuklarda değer çubuğun içine, çubuğun renginde daha iyi okunan siyahla ya da beyazla yazılır, yığının toplamı da ucunun üstüne (`total`). Çizgi, hiçbir ayın ulaşmadığı bir hedefi gösteriyor (`marks`); bir etiketin içinden geçtiği yerde etiket bir zeminin üstüne yazılır ve çizgi orada örtülür. Hedefin yazısı çizginin başında (`labelPosition`): sonunda, en yüksek ayların etiketlerinin yerini alırdı.

Düğmelerden biriyle etiketin yerini seç (`position`): "Kendi" yeri olan yerdir; ötekiler çubuğun dışı, ucu, ortası ve dibidir. Yığılı çubuğun dışı bir sonraki çubuktur: orada etiket kendi çubuğunun ucuna yazılır.

Bir etiket yeri olan yerde yazılır: başka bir etiketin üstüne gelecek, grafikten taşacak ya da çubuğuna sığmayacak etiket atlanır; değer tooltip'te ve VoiceOver'da durur. `PantrixChartDataLabels(format:)` değerin nasıl yazılacağını söyler; verilmezse eksenin yazımı geçerlidir.

## BarChartShares: Paylar olarak yığılı
Üç kanalın her aydaki payı: her ayın çubuğu yüzde yüzdür ve kanallar ondan paylarını alır (`stacking: .percent`). Satışın kendisi değil, nasıl paylaşıldığı okunur: hangi ayda internetin payı arttı. Eksen yüzde yazar, etiketler payı; tooltip her kanalın satışını payıyla birlikte, ardından da ayın toplamını yazar.

## BarChartSecondAxis: İkinci eksen
İki türlü bir değer: satış bin lira, internetin payı yüzde. Pay ikinci eksenle okunur (`PantrixChartValue(axis: .second)`); o eksen grafiğin öbür yanında, kendi yazımıyla durur (`secondYAxis`). İki eksen de sıfırdan başlar ve sıfırları aynı çizgidedir.

## BarChartOwnLook: Kendi ölçülerin
Bir grafiğin kendi ölçüleri: çubukların ucu köşeli (`barRadius`), en fazla yirmi dört punto genişliğinde (`barMaxWidth`), yan yana duranların arası açık (`barGap`) ve bir ayın bandının onda dokuzunu alıyorlar (`barBandShare`). Verilmeyen alan temanınki kalır.
