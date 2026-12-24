Bir ortanın çevresine dizilmiş çubuklar: her biri ortadan dışarı, değeri kadar uzun. Dönüp gelen şeylere yakışır: günün saatleri, yılın ayları, pusulanın yönleri; ve hangisinin ne kadar uzandığı bir bakışta karşılaştırılacak olana.

Grafiğe serileri verilir; her `PantrixPolarSeries` kendi satırlarını taşır: satırın durduğu dilim (`x`) ve oradaki değeri (`y`). Dilimler, serilerin adlandırdığı sırayla, saat on ikiden başlayıp saat yönünde dizilir ve turdan eşit pay alır. Değer ekseni ortadan dışarı gider: sıfırdan değerlerin üstündeki yuvarlak bir sayıya.

- **Yan yana ve üst üste.** Birkaç serinin çubukları bir dilimde yan yana durur; aynı `stack`'i söyleyen seriler orada tek bir çubuğu paylaşır, her biri bir öncekinin dışında.
- **Ortadaki boşluk.** `hole` ile çubuklar bir halkadan başlar: en kısası da görünür. En çok yarıçapın onda dokuzu.
- **Halkalar.** Değer halkaları yuvarlaktır: çubukların ucu da öyledir ve onlara göre okunur. `grid: .polygon` ile halkalar bir dilimin kenarından ötekine düz çizilir, çubukların ucu da düz olur. İşaretli değerler ilk dilimin başındaki çizginin üstüne, çubukların üzerine yazılır.
- **Dolgu.** `fillOpacity`, bir serinin çubuklarının renginin ne kadarıyla doldurulacağını söyler: birden azında arkadaki halkalar görünür. Lejant ve tooltip rengin tamamını gösterir.
- **Eksenler.** `xAxis` dilimlerdir: adları (`labels`, `label`) ve aralarındaki çizgiler (`line`). `yAxis` değer eksenidir: uçları (`min`, `max`), yaklaşık kaç değer işaretleyeceği (`ticks`), yazımı (`format`), değerler (`labels`) ve halkalar (`grid`).
- **Gösterilen dilim.** Dokunulan ya da imlecin üstünde olduğu dilim gölgelenir ve tooltip serilerin oradaki değerlerini yazar.
- **Klavye.** Bağlı bir klavye için grafik tek duraktır: oklar dilimden dilime grafiğin çevresinde döner, sondan sonra başa gelir; Home ve End ilk ve son dilime gider, Escape bırakır, Return ve boşluk gösterilen değere basar.
- **Ekran okuyucu.** VoiceOver grafiğin `accessibilityLabel`'ını, ardından her dilimi serilerin oradaki değerleriyle duyar.
- **Yön.** Grafik sağdan sola okunan dilde de aynı yöne döner.
- **Dışa aktarma.** `export` grafiğin üstüne bir düğme koyar: grafik ekrandaki hâliyle, gösterilen yer ve tooltip olmadan, PNG, SVG ya da PDF dosyası olarak üretilir ve uygulamaya verilir.
- **Otomasyon.** `PolarChart_<tagKey>`; çizim alanı `.Plot`, dilimler `.Point_<sıra>`, lejant kayıtları `.Legend_<seri>`, tooltip `.Tooltip`.

## PolarChartPlain: Günün saatleri
Bir mağazanın günün saatlerine göre ziyaretçisi, ikişer saatlik dilimlerle. Ortada bir boşluk var (`hole`): gece saatlerinin kısa çubukları da görünür.

Bir dilime dokun ya da imleci üstüne getir: dilim gölgelenir ve tooltip o saatlerin ziyaretçisini yazar.

## PolarChartGrouped: Yan yana iki seri
Hafta içi ve hafta sonu, her dilimde yan yana: aynı saatlerde ikisinin farkı okunur.

## PolarChartStacked: Üst üste
Aynı `stack`'i söyleyen iki seri her dilimde tek bir çubuğu paylaşır: çubuğun tamamı toplamı, parçaları nereden geldiğini gösterir.

## PolarChartPolygon: Düz halkalar
Düz halkalar (`grid: .polygon`): her halka bir dilimin kenarından ötekine düz, çubukların ucu da düz ve halkasının çizgisine oturur. Çubuklar renklerinin yüzde altmışıyla dolu (`fillOpacity`): arkalarındaki halkalar görünür.

## PolarChartOwnLook: Kendi görünüşü
Bir grafiğin kendi görünüşü: çubukların arası daha açık (`sliceGap`), dilimlerin arasında çizgi yok (`xAxis`'in `line`'ı) ve eksen yaklaşık dört değer işaretler (`yAxis`'in `ticks`'i). Verilmeyen alan temanınki kalır.

## PolarChartExported: Dışa aktarma
`export: PantrixChartExport(…)` grafiğin üstüne bir dışa aktarma düğmesi koyar: bas ve türü seç (PNG, SVG ya da PDF). Grafik dosyayı üretir ve `onExport`'a verir; altta adı ve boyu, PNG ise resmi görünür, "Dosyayı kaydet" onu sistemin kendi penceresiyle verir.

Dosyada halkalar, saatler ve çubuklar durur.
