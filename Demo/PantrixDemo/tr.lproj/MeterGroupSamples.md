Bir bütünün birkaç miktarı, tek bir çubukta yan yana: bir depolamanın neyle dolduğu, bir bütçenin nereye gittiği. Parçalar birbirine ve kalana göre okunur.

Çubuk `max` kadar uzundur. Her `PantrixMeterItem` çubuktan değeri kadar yer alır; parçalar satırın başından sırayla dizilir ve her biri, kendi rengini söylemedikçe, temanın sıradaki grafik rengiyle çizilir. Hiçbir parçanın almadığı yer çubuğun izini gösterir.

- **Değerler.** Bir parçanın değeri `max` ile aynı birimdendir. Değeri olmayan ya da sıfırı aşmayan parça çubukta yer almaz, lejantta adı durur. Parçaların toplamı `max`'i aşarsa fazlası çubuğun ucunda kesilir.
- **Lejant.** Her parçanın adını, ardından değerini, renginin yanında yazar. Çubuğun üstünde ya da altında durur: başta duran lejant üstte, sonda duran altta sayılır. Kayıtları burada anahtar değildir: çubuk kendisine verileni gösterir.
- **Yazım.** `format` bir değerin lejantta nasıl yazılacağını söyler; verilmezse temanın diliyle sayı olarak yazılır.
- **Ekran okuyucu.** VoiceOver için çubuk `accessibilityLabel`'ıyla bir resimdir; parçaları lejantın kayıtları söyler. Lejantı olmayan çubuk parçalarını kendisi söyler.
- **Yön.** Sağdan sola okunan dilde ilk parça sağda durur.
- **Dışa aktarma.** `export` çubuğun üstüne bir düğme koyar: çubuk ekrandaki hâliyle PNG, SVG ya da PDF dosyası olarak üretilir ve uygulamaya verilir.
- **Otomasyon.** `MeterGroup_<tagKey>`; çubuk `.Bar`, lejantın kayıtları `.Legend_<parçanın anahtarı>`.

## MeterGroupPlain: Bir bütünü dolduranlar
En yalın hâli: altmış dört gigabaytlık bir depolamayı dolduran dört şey. Çubuğun dolmayan ucu boş kalan yeri gösterir; lejant her parçayı değeriyle yazar.

## MeterGroupLegendAbove: Lejant üstte
Lejant çubuğun üstünde ve satırın başında (`PantrixChartLegend(position: .top, alignment: .start)`). Değerler bütünün payı olarak, temanın diliyle yazılıyor.

## MeterGroupBarOnly: Yalnızca çubuk
Lejantsız bir çubuk (`legend: nil`): bir satırın içinde, yanındaki yazı neyi gösterdiğini zaten söylerken. VoiceOver parçaları çubuğun kendisinden duyar.

## MeterGroupOwnLook: Kendi renklerin ve ölçülerin
Bir çubuğun kendi görünüşü: her parça kendi rengini söylüyor, çubuk daha kalın (`meterHeight`), uçları köşeli (`barRadius`) ve parçaların arası kapalı (`sliceGap`). Verilmeyen alan temanınki kalır.

## MeterGroupExported: Dışa aktarma
`export: PantrixChartExport(…)` çubuğun üstüne bir dışa aktarma düğmesi koyar: bas ve türü seç (PNG, SVG ya da PDF). Çubuk dosyayı üretir ve `onExport`'a verir; altta adı ve boyu, PNG ise resmi görünür, "Dosyayı kaydet" onu sistemin kendi penceresiyle verir.

Dosyada çubuk ve altında lejant durur: her parçanın adı ve değeri.
