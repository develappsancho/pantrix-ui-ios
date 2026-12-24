Hücrelerden bir ızgara: her hücre, değerinin ne kadar olduğunu söyleyen bir tonda. İki adı ve bir sayısı olan şeye yakışır: haftanın günlerinin saatleri, birkaç yılın ayları, bir listenin ötekiyle karşılaştırılması. Neyin çok, neyin az olduğu bir bakışta görülür; aynı sayıların tablosunu ise okumak gerekir.

Grafiğe verisi ve bir veriyi okumanın üç yolu verilir: durduğu kolon (`x`), satırı (`y`) ve değeri (`value`). Kolonlar ve satırlar verinin adlandırdıklarıdır, ilk adlandırıldıkları sırayla. Değeri olmayan veri hücre doldurmaz; hiçbir verinin doldurmadığı hücre soluk çizilir.

- **Ölçek.** `PantrixChartColorScale` bir değerin tona nasıl çevrileceğini söyler: iki ucu (`min`, `max`; verilmezse değerlerin en küçüğü ve en büyüğü), kaç tonu olduğu (`steps`; sıfırsa her değerin kendi tonu) ve rengi (`color`). Tek renkte ton, rengin grafiğin durduğu zeminin üstündeki payıdır: açık temada da koyu temada da okunur. `low` verilirse ölçek en küçüğün rengi `low`'dan `color`'a gider; aradaki tonlar iki rengin Oklab'da karışımıdır, her adım bir öncekiyle aynı ölçüde değişir.
- **Bantlar.** `PantrixChartColorScale(bands:)` ölçeği adı ve rengi olan bantlara böler (`PantrixChartColorBand`): bir değer, eriştiği son bandın rengini alır; lejant her bandın adını renginin yanına yazar.
- **Gölgesiz sütun.** `plainColumns`'taki sütunların hücreleri gölgelenmez: zeminde durur, değeri yazılır ve ölçeğe katılmaz; bir elde tutma ızgarasında kohortun büyüklüğü gibi.
- **Hücredeki değer.** `labels` ile her hücreye değeri yazılır, tonunun üstünde daha iyi okunan siyah ya da beyazla; sığmadığı hücrede yazılmaz.
- **Ölçek çubuğu.** `legend`, ton ölçeğinin nerede duracağını söyler: uçlarında en küçük ve en büyük değer yazar.
- **Adlar.** `xAxis` kolonların, `yAxis` satırların adlarıdır: yazılsın mı (`labels`), nasıl yazılsın (`label`). Sığmayan ad bir kuralla atlanır.
- **Gösterilen hücre.** Dokunulan ya da imlecin altındaki hücre çerçevelenir ve tooltip kolonunu, satırını ve değerini yazar. Hücreye ikinci dokunuş onu bırakır.
- **Klavye.** Bağlı bir klavyede grafik tek bir duraktır: oklar hücreden hücreye gider, boş hücreleri atlar; Home ve End ilk ve son hücreye gider, Escape bırakır, Return ve boşluk gösterilen hücreye basar.
- **Durum ve basmak.** Gösterilen hücre `PantrixChartState`'te, `x`'i verinin listedeki yeri olan bir seçim olarak durur. `onSelect` basılan hücreyi verir: `label` kolonu, `name` satırı, `value` değeri.
- **VoiceOver.** Grafik `accessibilityLabel`'ını, ardından satır satır her hücreyi kolonu, satırı ve değeriyle söyler. İki yüzden çok hücresi olan grafik yalnızca etiketiyle anlatılır.
- **Yön.** Sağdan sola okunan dilde kolonlar sağdan başlar, satır adları sağa yazılır.
- **Dışa aktarma.** `export` grafiğin üstüne bir düğme koyar: grafik ekrandaki hâliyle, gösterilen hücre ve tooltip'i olmadan, PNG, SVG ya da PDF dosyası olarak üretilir ve uygulamaya verilir.
- **Otomasyon.** `Heatmap_<tagKey>`; hücreler `.Plot`, bir hücre `.Cell_<sıra>`, ölçek `.Legend`, tooltip `.Tooltip`.

## HeatmapPlain: Haftanın saatleri
Bir mağazanın bir haftalık ziyaretçisi, günlere ve günün dilimlerine göre. Koyu hücre kalabalık saattir.

Bir hücreye dokun ya da imleci üstünde tut: tooltip o günün o saatindeki ziyaretçiyi yazar.

## HeatmapSteps: Beş ton, değerler yazılı
Sınav puanları, yüz üzerinden. Ölçeğin beş tonu var (`steps`): her yirmi puan bir ton. Değerler hücrelere yazılı (`labels`) ve ölçek grafiğin yanında duruyor. Sınava girmeyenin hücresi boş.

## HeatmapTwoColours: İki renkli ölçek
İki renkli bir ölçek, sıcaklık gibi: en az ziyaret `low` renginde (uyarı renginin kabı), en çoğu `color` renginde (tehlike rengi); aradaki tonlar iki rengin Oklab'da karışımı. Renkler temadan alındığı için ölçek açık temada da koyu temada da okunur.

## HeatmapPressed: Bir hücreye basmak
`onSelect`, basılan hücreyi verir: bir hücreye bas ya da bir klavyenin oklarıyla bir hücreye gidip Return'e bas, grafiğin altındaki satır basılanı yazar. Ölçeğin kendi rengi var (`PantrixChartColorScale(color:)`) ve ölçek çubuğu yok (`legend: nil`).

## HeatmapExported: Dışa aktarma
`export: PantrixChartExport(…)` grafiğin üstüne bir dışa aktarma düğmesi koyar: bas ve türü seç (PNG, SVG ya da PDF). Grafik dosyayı üretir ve `onExport`'a verir; altta adı ve boyu, PNG ise resmi görünür, "Dosyayı kaydet" onu sistemin kendi penceresiyle verir.

Dosyada hücreler ve kenarlardaki adlar durur; renk ölçeği, ekranda nerede durursa dursun, dosyada hücrelerin altındadır.

## HeatmapBands: Eşik bantları ve gölgesiz sütun
Bir elde tutma ızgarası: her satır bir aylık kohort, ilk sütun kohortun büyüklüğü, sonrakiler haftalar sonra geri dönenlerin payı. `PantrixChartColorScale(bands:)` payları üç banda böler, her bandın kendi rengi ve adı var: hedefte, izle, aşım; lejant bantları adlarıyla yazar. `plainColumns` büyüklük sütununu gölgelemez: hücreleri grafiğin zemininde durur, sayıları yazılır ve ölçeğin en küçüğüne ve en büyüğüne katılmaz.
