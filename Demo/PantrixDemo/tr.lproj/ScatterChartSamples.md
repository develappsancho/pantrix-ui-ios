İki değere göre dizilmiş noktalar: biri grafik boyunca, öteki yukarı doğru. İki şeyin birlikte nasıl gittiğini gösterir: sıcaklık arttıkça satış artıyor mu, fiyatı yüksek olanın puanı da yüksek mi. Her noktaya üçüncü bir değerle bir büyüklük verilirse bir balon grafiği olur.

Grafiğe serileri verilir; her `PantrixScatterSeries` kendi satırlarını taşır: satırın boyuna yeri (`x`), yukarı yeri (`y`) ve, balonlar için, büyüklüğü (`size`). İki eksen de değer eksenidir: her biri değerlerinin altındaki yuvarlak bir sayıdan üstündekine gider ve aradaki yuvarlak değerleri işaretler.

- **Balonlar.** `size` verilen serinin noktaları balondur. Bir balonun alanı, büyüklüğünün grafikteki en büyük büyüklüğe oranı kadardır: iki katı değer iki katı alan. En küçük ve en büyük balonun ölçüsü grafik stilindedir (`bubbleMinSize`, `bubbleMaxSize`). Balonlu grafik, eksenlerinin uçlarında en büyük balona yer bırakır.
- **Noktanın adı.** `label`, bir noktanın ne diye anıldığını söyler: bir ülke, bir ürün. Tooltip'in başlığı ve VoiceOver'ın söylediği odur.
- **Eksenler.** `xAxis` ve `yAxis`, yerleri olan grafiğin `PantrixChartAxis`'idir: başlık, biçim, uçlar, kılavuz çizgileri. Başlıklar tooltip'te değerlerin adı olur. `sizes` (`PantrixBubbleSizes`) büyüklüğün adını (`title`), yazımını (`format`) ve en büyük balonun karşıladığı değeri (`max`) söyler.
- **İşaretler.** `marks` ile bir değerde çizgi ya da iki değer arasında bant çizilir; burada bir işaretin `x`'i grafik boyunca uzanan eksenin bir değeridir.
- **Gösterilen nokta.** Parmakla dokunulan, imlecin altındaki ya da yakınındaki nokta gösterilir: çevresinde bir halka, içinden geçen iki çizgi ve değerlerini yazan tooltip. Üst üste duran noktalardan en küçüğü gösterilir. Noktaya ikinci dokunuş onu bırakır.
- **Klavye.** Bağlı bir klavyede grafik tek bir duraktır: sağ ve sol oklar serinin noktaları arasında grafik boyunca gider, yukarı ve aşağı oklar önceki ve sonraki seriye geçer, Home ve End serinin ilk ve son noktasına gider, Escape bırakır, Return ve boşluk gösterilen noktaya basar.
- **Durum ve basmak.** Gösterilen nokta `PantrixChartState`'te, `x`'i satırın serisindeki yeri ve `series`'i serinin anahtarı olan bir seçim olarak durur. `onSelect` basılan noktayı aynı yerle verir.
- **VoiceOver.** Grafik `accessibilityLabel`'ını, ardından seri seri her noktayı adı ve değerleriyle söyler. İki yüzden çok noktası olan grafik yalnızca etiketiyle anlatılır.
- **Yön.** Sağdan sola okunan dilde boyuna değerler sağdan başlar, yukarı değerler sağa yazılır.
- **Dışa aktarma.** `export` grafiğin üstüne bir düğme koyar: grafik ekrandaki hâliyle, gösterilen nokta ve tooltip'i olmadan, PNG, SVG ya da PDF dosyası olarak üretilir ve uygulamaya verilir.
- **Yakınlaşma.** `zoom` ile iki değere birden yakından bakılır: birbirinden ayrılan iki parmak, artı ve eksi tuşları, düğmeler ve Command ya da Control ile tekerlek yakınlaşır; grafik boyunca birlikte giden iki parmak ya da imleçle sürükleme görüneni her yöne taşır.
- **Otomasyon.** `ScatterChart_<tagKey>`; çizim alanı `.Plot`, noktalar `.Point_<seri>_<sıra>`, lejant kayıtları `.Legend_<seri>`, tooltip `.Tooltip`.

## ScatterChartPlain: İki değer, iki grup
Bir kafenin elli günü: günün sıcaklığı ve o gün satılan soğuk içecek. Hafta içi ve hafta sonu ayrı seriler; noktalar sıcaklıkla birlikte yukarı gidiyor, hafta sonları daha da yukarıda.

Bir noktaya dokun ya da imleci yakınına getir: tooltip günün iki değerini eksenlerin başlıklarıyla yazar. Lejanttaki bir kayda basmak o seriyi grafikten çıkarır.

## ScatterChartBubbles: Balonlar
Bir mağazanın ürünleri: fiyatı, puanı ve, balonun büyüklüğü olarak, ay içinde satılan adet. Her nokta ürünün adıyla anılıyor (`label`); `sizes` büyüklüğün ne olduğunu söylüyor.

Alan değere göre büyür: iki katı satan ürünün balonu iki katı alan kaplar, iki katı genişlik değil. Üst üste gelen balonların altındaki görünsün diye balonlar yarı saydam çizilir.

## ScatterChartMarks: Çizgiler ve bantlar
Noktaları okumaya yardım eden işaretler: ortalama sıcaklıkta bir çizgi (`.line(x:)`), günün hedefinde bir çizgi (`.line(y:)`) ve en sıcak günlerin üstünde bir bant (`.band(x1:)`). Bir işaretin `x`'i burada bir yer adı değil, grafik boyunca uzanan eksenin bir değeridir.

## ScatterChartMarkers: Biçimle ayırmak
Seriler yalnızca renkle değil biçimle de ayrılır: her seri kendi işaretiyle çizilir (`marker`). Renkleri ayırt edemeyen biri için de, siyah beyaz bir çıktıda da okunur.

## ScatterChartPressed: Bir noktaya basmak
`onSelect`, basılan noktayı verir: `x`'i satırın serisindeki yeridir, `label`'ı noktanın adı. Bir balona bas ya da bir klavyenin oklarıyla bir balona gidip Return'e bas, grafiğin altındaki satır basılan ürünü yazar.

## ScatterChartExported: Dışa aktarma
`export: PantrixChartExport(…)` grafiğin üstüne bir dışa aktarma düğmesi koyar: bas ve türü seç (PNG, SVG ya da PDF). Grafik dosyayı üretir ve `onExport`'a verir; altta adı ve boyu, PNG ise resmi görünür, "Dosyayı kaydet" onu sistemin kendi penceresiyle verir.

Dosyada eksenler, noktalar ve altında lejant durur; gösterilen nokta ve tooltip'i dosyada yoktur.

## ScatterChartZoomed: Yakınlaşma
`zoom: PantrixChartZoom()` iki değere birden yakından bakmayı sağlar: birbirinden ayrılan iki parmak aralarındaki noktaya, düğmeler ortaya, klavyede artı ve eksi gösterilen noktaya yakınlaşır; dokunmatik yüzeyde parmakları açmak ve Command ya da Control ile tekerlek imlecin olduğu yere yakınlaşır. Grafik boyunca birlikte giden iki parmak ya da imleçle sürükleme görüneni her yöne taşır; oklarla gidilen nokta görünüre gelir.

İki eksen görünen değerler için yeniden işaretlenir, çizim alanının kenarlarının dışı kesilir. Yataydaki kısım durumun `window`'u, dikeydeki `valueWindow`'udur.
