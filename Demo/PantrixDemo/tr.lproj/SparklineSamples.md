Bir sayının gidişi, bir sözcüğün yerinde: ait olduğu sayının yanında durur. Ekseni, lejantı ve gösterilecek bir yeri yoktur: sayının ne yöne gittiğini gösterir, gerisini bir grafik gösterir.

- **Değerler.** Değerler satırın başından sonuna eşit adımlarla dizilir. Çizgi ve alan, değerlerin en azı ile en çoğu arasında çizilir: gidiş, sahip olduğu yüksekliği doldurur. Çubuklar sıfırdan çizilir.
- **Uçlar.** `min` yüksekliğin dibindeki, `max` tepesindeki değerdir: birkaç gidiş aynı ölçekte okunur. Uçların dışında kalan değer kutunun kenarında kesilir. Verilmeyen uç değerlerden ve referans çizgisinden gelir.
- **Eğri.** `curve` çizginin ve alanın bir değerden ötekine nasıl gittiğini söyler (`PantrixChartCurve`): düz, değerlerin dışına taşmadan yuvarlak ya da basamaklı. Çubukların eğrisi yoktur.
- **Son değer.** `markLast: true` son değeri işaretler: çizgide ve alanda bir nokta, çubuklarda son çubuk tam renkte, ötekiler daha soluk. Son değer, sayı olan son değerdir.
- **Referans çizgisi.** `reference` değerlerin arkasına, grafiklerin yazı renginde kesikli bir çizgi çizer: bir hedef ya da gidişin başladığı yer.
- **Stil.** `style` temanın ölçülerinin üstüne konur: çizginin kalınlığı (`lineWidth`), çubukların arası (`barGap`), son değerin noktası (`markerSize`), referans çizgisinin kalınlığı (`markLineWidth`).
- **Tür.** `.line` bir çizgi, `.area` altı soluk dolu bir çizgi, `.bar` her değer için bir çubuktur (`PantrixSparklineKind`).
- **Eksik değer.** `nil` olan ya da sayı olmayan değer çizgide bir boşluk, çubuklarda boş bir yerdir.
- **Boyut ve renk.** `size` başka söylemedikçe 96 punto genişliğinde ve 32 punto yüksekliğindedir, `size: nil` ile kendisine verilen yer kadar; `color` ile, verilmezse temanın ilk grafik rengiyle çizilir.
- **Ekran okuyucu.** `accessibilityLabel` verilirse VoiceOver için o adla bir resimdir; verilmezse hiç okunmaz: aynı şeyi söyleyen bir sayının yanındaki gidiş için uygun olan budur.
- **Yön.** Sağdan sola okunan dilde ilk değer sağda durur.
- **Dışa aktarma.** `export` gidişin üstüne bir düğme koyar: gidiş ekrandaki hâliyle PNG, SVG ya da PDF dosyası olarak üretilir ve uygulamaya verilir.
- **Otomasyon.** `Sparkline_<tagKey>`.

## SparklinePlain: Bir sayının yanında
En yalın hâli: bir sayının yanında, o sayının son on iki haftadaki gidişi. Sayı ve adı yanında yazdığı için gidişin VoiceOver'a ayrıca söyleyeceği bir şey yok: ona `accessibilityLabel` verilmedi.

## SparklineKinds: Çizgi, alan, çubuk
Aynı değerler üç türde: çizgi, altı dolu çizgi ve çubuklar. Çubuklar sıfırdan başlar; çizgi en az değerden.

## SparklineGapsAndBelowZero: Eksik değerler ve sıfırın altı
Ölçüm gelmeyen haftalar (`nil`) çizgide bir boşluktur; öncesi ve sonrası olmayan tek değer bir noktadır. Sıfırın altına inen değerlerin çubukları sıfırdan aşağı iner.

## SparklineOwnLook: Kendi boyutun ve rengin
Boyutu `size` verir, rengi `color`: yükselen bir gidiş başarı renginde, düşen bir gidiş tehlike renginde, daha geniş bir yerde.

## SparklineCurveAndTarget: Eğri, son değer ve hedef
`curve` çizginin bir değerden ötekine nasıl gittiğini söyler: `.smooth` değerlerin dışına taşmadan yuvarlar, `.stepAfter` her değeri bir sonrakine kadar tutar. `markLast: true` son değeri bir noktayla işaretler; çubuklarda son çubuk tam renkte, ötekiler daha soluk çizilir. `reference` arkaya kesikli bir çizgi çizer: burada sıcaklıkta 20 derece, siparişte günlük hedef.

## SparklineSharedScale: Ortak ölçek ve kendi stili
`min` ve `max` yüksekliğin uçlarını verir: iki sunucunun işlemci kullanımı aynı ölçekte, sıfırdan yüze. Biri az çalışıyor, öteki dolu; uçlar verilmeseydi her biri kendi ölçeğinde durur, ikisi birbirine göre okunamazdı. Kesikli çizgi ikisinde de yüzde seksendeki uyarı eşiği (`reference`). `style` çizgiyi kalınlaştırır, son değerin noktasını büyütür.

## SparklineExported: Dışa aktarma
`export: PantrixChartExport(…)` gidişin üstüne bir dışa aktarma düğmesi koyar: bas ve türü seç (PNG, SVG ya da PDF). Gidiş dosyayı üretir ve `onExport`'a verir; altta adı ve boyu, PNG ise resmi görünür, "Dosyayı kaydet" onu sistemin kendi penceresiyle verir.

Küçük bir çizgi de dışa aktarılır: düğme çizginin üstünde durur, dosya yalnızca çizgidir.
