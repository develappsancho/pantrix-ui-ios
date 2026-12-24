Karolara bölünmüş bir kutu: her karo, değerinin bütüne oranı kadar büyük. Çok parçalı bir bütüne yakışır; pastanın okunamayacak kadar çok dilimi olacağı yerde: bir diskin klasörleri, kalemleriyle bir bütçe, şirketleriyle bir pazar. Büyük olan hemen görülür, küçük parçaların da yeri vardır.

Grafiğe öğeleri verilir. Her `PantrixTreemapItem` bir karodur ya da kendi öğeleri karoları olan bir gruptur (`children`). Bir grubun karoları bir blokta, grubun renginde, yer varsa grubun adı üstlerinde olarak birlikte durur. Bloklar en büyüğünden başlayarak dizilir, her blokta karolar da öyle.

- **Karodaki yazı.** `labels` ile her karoya adı ve altına değeri yazılır, renginin üstünde daha iyi okunan siyah ya da beyazla. Adına yer olmayan karoya ikisi de yazılmaz; tooltip ve VoiceOver ikisini de söyler.
- **Gruplar.** `children` veren öğe gruptur: değeri karolarının toplamıdır, kendisine verilen değer okunmaz.
- **Renk.** Verilen her öğe temanın grafik renklerinden sırasına düşeni alır; bir grubun karoları grubun rengindedir. `color` ile bir öğeye ya da bir karoya kendi rengi verilir.
- **Değere göre ton.** `scale` verilirse her karo, heatmap'in hücreleri gibi değerinin ölçekteki tonunda çizilir (`PantrixChartColorScale`): büyük karo ölçeğin ucuna daha yakındır. Öğenin ve grubun rengi o zaman okunmaz; bloklar ve grupların adları kalır. Ölçek çubuğu `legend`'ın söylediği yerde durur.
- **Gösterilen karo.** Dokunulan ya da bir iPad'in imlecinin üstünde durduğu karo çerçevelenir ve tooltip grubunu, adını, değerini ve bütündeki payını yazar. Karoya ikinci dokunuş onu bırakır.
- **Klavye.** Klavye bağlıyken grafik tek duraktır: bir ok, gösterdiği yöndeki en yakın karoya gider; Home ve End en büyük ve son karoya gider, Escape bırakır, Return ve boşluk tuşu gösterilen karoya basar.
- **Durum ve basmak.** Gösterilen karo `PantrixChartState`'te, `x`'i öğenin anahtarı olan bir seçim olarak durur. `onSelect` basılan karoyu verir.
- **VoiceOver.** Grafik `accessibilityLabel`'ını, ardından en büyük bloktan başlayarak her karoyu grubu, adı, değeri ve payıyla söyler. İki yüzden çok karosu olan grafik yalnızca `accessibilityLabel`'ıyla anlatılır.
- **Yön.** Sağdan sola okunan dilde en büyük karo sağda durur.
- **Dışa aktarma.** `export` grafiğin üstüne bir düğme koyar: grafik ekrandaki hâliyle, gösterilen yer ve tooltip olmadan, PNG, SVG ya da PDF dosyası olarak üretilir ve uygulamaya verilir.
- **Otomasyon.** `Treemap_<tagKey>`; karolar `.Plot`, bir karo `.Tile_<sıra>`, ölçek `.Legend`, tooltip `.Tooltip`.

## TreemapPlain: Diski dolduranlar
Bir diski dolduranlar, gigabayt olarak. Her klasör bir karo: en büyüğü en başta.

Bir karoya dokun ya da iPad'in imlecini üstüne getir: tooltip klasörün boyutunu ve diskteki payını yazar.

## TreemapGrouped: Gruplar
Bir bütçe, bölümlere ve bölümlerin kalemlerine göre. Her bölüm bir grup: kalemleri bir blokta, bölümün renginde ve bölümün adı üstlerinde durur.

## TreemapShaded: Değere göre ton
Aynı bütçe, karoları değerlerine göre tonlanmış (`scale`): ölçek temanın birincil renginin kabından birincil rengine gider, kalem büyüdükçe karosu birincil renge yaklaşır. Ölçek çubuğu grafiğin altında; grupların rengi bu durumda okunmaz.

## TreemapPressed: Bir karoya basmak
`onSelect`, basılan karoyu verir: bir karoya bas ya da klavyeyle bir karoya gidip Return'e bas, kartın "Son olay" satırı basılanı yazar. Değerler kendi biçimiyle yazılıyor: karolarda `PantrixChartDataLabels(format:)`, tooltip'te `PantrixChartTooltip(format:)`.

## TreemapExported: Dışa aktarma
`export: PantrixChartExport(…)` grafiğin üstüne bir dışa aktarma düğmesi koyar: bas ve türü seç (PNG, SVG ya da PDF). Grafik dosyayı üretir ve `onExport`'a verir; altta adı ve boyu, PNG ise resmi görünür, "Dosyayı kaydet" onu sistemin kendi penceresiyle verir.

Dosyada karolar ve adları durur; gösterilen karonun tooltip'i dosyada yoktur.
