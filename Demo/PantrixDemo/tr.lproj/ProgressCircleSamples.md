Bir iş ilerledikçe dolan bir halka: bir yüklemenin ne kadarının gittiği, bir kurulumun kaç adımının geride kaldığı, bir kotanın ne kadarının kullanıldığı. Sonu bilinen bir bütünün payını gösterir; sonu bilinmeyen iş için spinner vardır.

- **Değer.** Halka saat on ikiden başlar ve saat yönünde, `value`'nun `max`'e oranı kadar dolar; bütünü soluk bir halka gösterir. Sıfırın altındaki değer sıfır, `max`'i aşan değer bütündür.
- **Ortası.** `content` halkanın ortasında durur: pay bir sayı olarak, bir ikon.
- **Renk.** Halka `color` ile, verilmezse durduğu yerin içerik rengiyle (dolu bir kartın üstünde olduğu gibi), o da yoksa birincil renkle çizilir; izi aynı rengin soluk bir payıdır (`trackColor` başka söylemedikçe).
- **Ölçüler.** `PantrixProgressCircleStyle` halkanın boyunu ve kalınlığını verir, verilmezse 56 ve 6 punto. Boy yalnızca stilindir: halkanın çevresindeki bir `.frame` yalnızca yer bırakır.
- **Hareket.** Değer değişince halka yeni değere gider; sistem azaltılmış hareket istiyorsa gitmez, orada olur.
- **Ekran okuyucu.** VoiceOver halkayı tek bir öğe olarak okur: adı `accessibilityLabel`, değeri ulaştığı paydır. Ortasında duran okunmaz.
- **Yön.** Halka sağdan sola okunan dilde de saat yönünde dolar.
- **Dışa aktarma.** `PantrixCharts`'ın `exporting(_:)`'i halkanın üstüne bir düğme koyar: halka PNG, SVG ya da PDF dosyası olarak üretilir ve uygulamaya verilir.
- **Otomasyon.** `ProgressCircle_<tagKey>`.

## ProgressCirclePlain: Bir bütünün payı
En yalın hâli: yüzde yetmiş ikisi tamamlanmış bir iş. `max` verilmezse yüzdür.

## ProgressCircleWithShare: Ortasında payıyla
Pay halkanın ortasına yazılı ve düğmelerle değişiyor: halka yeni değere gider. Ortadaki yazıyı VoiceOver'dan gizlemek gerekmez: payı halkanın kendisi söyler, içinde duran okunmaz.

## ProgressCircleSizes: Boyutlar
Üç boy, `PantrixProgressCircleStyle` ile: bir satırın içinde küçük, bir kartta orta, bir özetin başında büyük. Halkanın kalınlığı da boyuyla birlikte verilir.

## ProgressCircleColors: Renkler
Halkanın rengi neyi gösterdiğini söyleyebilir: az kalan kota uyarı renginde, dolan kota tehlike renginde. Dolu bir yüzeyin üstünde renk verilmeyen halka, yüzeyin içerik rengiyle çizilir.

## ProgressCircleExported: Dışa aktarma
`.exporting(PantrixChartExport(…))` halkanın üstüne bir dışa aktarma düğmesi koyar: bas ve türü seç (PNG, SVG ya da PDF). Halka dosyayı üretir ve `onExport`'a verir; altta adı ve boyu, PNG ise resmi görünür, "Dosyayı kaydet" onu sistemin kendi penceresiyle verir.

Dosyada halka dolduğu kadarıyla çizilir; ortasına `content` ile konan dosyaya çıkmaz. `exporting(_:)` grafiklerin bulunduğu üründe, `PantrixCharts`'tadır: dışa aktarılmayan bir halkaya yalnızca `PantrixComponents` yeter.
