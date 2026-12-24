Bir şeyin birkaç ölçüsü, bir ortanın çevresindeki kollara dizilir ve bir ağ olarak birleştirilir: biçimi bir bakışta okunur, iki şey biçimleriyle ayrılır. İki kişinin becerileri, bir ürün ile rakibi, bu yıl ile geçen yıl.

Grafiğe serileri verilir; her `PantrixRadarSeries` kendi satırlarını taşır: satırın durduğu kol (`x`) ve oradaki değeri (`y`). Kollar, serilerin adlandırdığı sırayla, saat on ikiden başlayıp saat yönünde dizilir. Bütün kollar tek bir değer ekseniyle okunur: ortadan dışarı, sıfırdan değerlerin üstündeki yuvarlak bir sayıya.

- **Ağ.** Her seri bir ağdır: çizgisi, renginin bir payıyla dolgusu (`filled`; payı `fillOpacity`, verilmezse beşte bir) ve her değerinde bir işaret (`marker`). Çizgi kesikli ya da noktalı olabilir (`dash`): bir hedefi ölçülenden ayırmak için. Bütün dolgular bütün çizgilerin altında durur.
- **Halkalar.** `grid`, değer halkalarının koldan kola düz mü (ağ gibi) yoksa yuvarlak mı çizileceğini söyler.
- **Eksenler.** `xAxis` kollardır: adları yazılsın mı (`labels`), nasıl yazılsın (`label`), kollar çizilsin mi (`line`). `yAxis` değer eksenidir: uçları (`min`, `max`), yaklaşık kaç değer işaretleyeceği (`ticks`), yazımı (`format`), değerler yazılsın mı (`labels`) ve halkalar çizilsin mi (`grid`). Değer ekseni, başka söylenmedikçe sıfırdan başlar.
- **Gösterilen kol.** Dokunulan ya da imlecin en yakın olduğu kol gösterilir: kol belirginleşir, üstündeki değerler büyür ve tooltip serilerin oradaki değerlerini yazar. `PantrixChartTooltip(shared: false)` ile tooltip yalnızca dokunulan yere ya da imlece en yakın serinin değerini yazar.
- **Klavye.** Bağlı bir klavye için grafik tek duraktır: oklar koldan kola grafiğin çevresinde döner, sondan sonra başa gelir; Home ve End ilk ve son kola gider, Escape bırakır, Return ve boşluk gösterilen değere basar.
- **Ekran okuyucu.** VoiceOver grafiğin `accessibilityLabel`'ını, ardından her kolu serilerin oradaki değerleriyle duyar.
- **Yön.** Grafik sağdan sola okunan dilde de aynı yöne döner.
- **Dışa aktarma.** `export` grafiğin üstüne bir düğme koyar: grafik ekrandaki hâliyle, gösterilen yer ve tooltip olmadan, PNG, SVG ya da PDF dosyası olarak üretilir ve uygulamaya verilir.
- **Otomasyon.** `RadarChart_<tagKey>`; çizim alanı `.Plot`, kollar `.Point_<sıra>`, lejant kayıtları `.Legend_<seri>`, tooltip `.Tooltip`.

## RadarChartPlain: İki ağ
İki kişinin altı becerideki puanı, on üzerinden. İki ağın biçimi kimin nerede güçlü olduğunu gösterir.

Bir kola dokun ya da imleci yakınına getir: tooltip iki kişinin o becerideki puanını yazar. Lejanttaki bir kayda basmak o kişiyi grafikten çıkarır.

## RadarChartTarget: Hedefe karşı
Ölçülen ile hedef: ölçülen dolu bir ağ, hedef kesikli bir çizgi (`filled: false`, `dash`), işaretsiz. Halkalar burada yuvarlak (`grid: .circle`).

## RadarChartApart: Serileri ayrı göstermek
`PantrixChartTooltip(shared: false)` ile tooltip kolun bütün serilerini değil, dokunulan yere ya da imlece en yakın olanı yazar. Klavyede yukarı ve aşağı oklar aynı koldaki serilerden birinden ötekine geçer.

## RadarChartFills: Dolgunun koyuluğu
Ada'nın ağı daha koyu doldurulmuş (`fillOpacity: 0.5`), Lin'inki daha açık (`0.08`): biri öne çıkar, öteki arkada kalır. Lin'in çizgisi yine Ada'nın dolgusunun üstünde.

## RadarChartPressed: Bir değere basmak
`onSelect`, basılan değeri verir: bir kola bas ya da klavyeyle bir kola gidip Return'e bas, örneğin altındaki satır basılanı yazar.

## RadarChartExported: Dışa aktarma
`export: PantrixChartExport(…)` grafiğin üstüne bir dışa aktarma düğmesi koyar: bas ve türü seç (PNG, SVG ya da PDF). Grafik dosyayı üretir ve `onExport`'a verir; altta adı ve boyu, PNG ise resmi görünür, "Dosyayı kaydet" onu sistemin kendi penceresiyle verir.

Dosyada halkalar, adlar ve iki ağ durur; lejant altlarındadır.
