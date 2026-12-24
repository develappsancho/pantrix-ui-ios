Bir bütünün parçaları, bir dairenin dilimleri olarak: her dilim, değerinin toplamdaki payı kadar yer tutar. Ortası oyulunca (`hole`) bir halka olur ve oyukta bir toplam ya da bir başlık için yer açılır.

Grafik dilimlerini alır: her `PantrixPieSlice` bir anahtar, bir ad ve bir değerdir. Dilimler verildikleri sırayla, saat on ikiden başlayıp saat yönünde dizilir; her biri, kendi rengini söylemedikçe, temanın sıradaki grafik rengiyle çizilir. Lejant, tooltip ve durum, eksenli grafiklerle aynı parçalardır ve "Chart" sayfasında anlatıldığı gibi verilir.

- **Açı.** `startAngle` ilk dilimin başladığı yerdir, saat on ikiden saat yönünde derece; `sweepAngle` dilimlerin birlikte tuttuğu dönüştür: 360 tam pasta, 180 yarım pasta. Yarım pasta kutusunun izin verdiği kadar geniştir.
- **Sıra ve küçük dilimler.** `sort` dilimleri verildikleri gibi, büyükten küçüğe ya da küçükten büyüğe dizer. `others` bütünün bir payından küçük dilimleri sonda tek bir dilimde toplar; o dilimin tooltip'i ve VoiceOver'ın onun için duyduğu, içindekileri tek tek söyler.
- **Değerler.** Bir dilimin değeri bir miktardır; payını grafik hesaplar. Değeri olmayan ya da sıfırı aşmayan dilimin pastada yeri yoktur, lejantta adı durur.
- **Halka.** `hole` yarıçapın ne kadarının oyulacağını söyler: sıfır tam bir pasta, onda altı içine yazı sığan bir halka. `center` oyuğun içinde, oyuğa sığan en büyük kutuda durur; yarım halkada çizilen yarının oyuğunda.
- **Gösterilen dilim.** Dokunulan ya da imlecin altındaki dilim pastanın kenarından dışarı taşar ve tooltip değerini ve payını yazar. Parmakla, gösterilen dilime yeniden dokunmak onu bırakır.
- **Klavye.** Bağlı bir klavye için pasta tek duraktır: oklar dilimden dilime geçer ve son dilimden sonra yine ilkine döner; Home ve End ilk ve son dilime gider, Escape bırakır, Return ve boşluk gösterilen dilime basar. İmleçle pastaya tıklamak odağı ona verir: ardından gelen oklar bu pastada gezer.
- **Lejant.** Dilimlerin adları, her biri kendi renginin yanında. Bir kayda basmak dilimi pastadan çıkarır; kalan dilimler bütünü yeniden paylaşır.
- **Etiketler.** `labels` her dilimin payını dilimin üstüne yazar, dilimin renginde daha iyi okunan siyahla ya da beyazla; `format` verilirse değerini. Yazısı sığmayan dilimin etiketi dışarıya, dilimin adıyla yazılır ve dilimin renginde bir çizgi onu dilimine bağlar. `position` bunu değiştirir: `.outside` hepsini dışarıya, `.center` yalnızca içeriye yazar. Pasta dışarıdaki yazılara iki yanında yer açar; o yer pastayı yarısından küçük bırakacaksa yazılar yalnızca içeride kalır.
- **Ekran okuyucu.** VoiceOver önce grafiğin `accessibilityLabel`'ını, ardından her dilimi adı, değeri ve payıyla duyar. Lejantın kayıtları birer anahtardır.
- **Yön.** Pasta sağdan sola okunan dilde de saat yönünde döner; lejantı okuma yönüne uyar.
- **Dışa aktarma.** `export` grafiğin üstüne bir düğme koyar: grafik ekrandaki hâliyle, gösterilen yer ve tooltip olmadan, PNG, SVG ya da PDF dosyası olarak üretilir ve uygulamaya verilir.
- **Otomasyon.** Grafik `PieChart_<tagKey>`; pasta `.Plot`, dilimler `.Slice_<sıra>`, lejantın kayıtları `.Legend_<dilimin anahtarı>`, tooltip `.Tooltip`.

## PieChartPlain: Bir bütünün payları
En yalın hâli: dilimler, her biri anahtarı, adı ve değeriyle. İlk dilim saat on ikiden başlar, ötekiler saat yönünde onu izler; lejant grafiğin altında durur.

Bir dilime dokun ya da imleci üstüne getir: dilim dışarı taşar ve tooltip ziyaret sayısını ve toplamdaki payını yazar. Lejanttaki bir ada bas: dilim çıkar ve kalanlar bütünü yeniden paylaşır.

## PieChartRing: Ortasında toplamı olan halka
Ortası oyulmuş pasta bir halkadır: yarıçapın onda altısı oyuldu (`hole`) ve oyuğa toplam yazıldı (`center`).

Lejanttan bir dilimi çıkar: ortadaki sayı kalan dilimlerin toplamı olur. Ekran grafiğin durumunu kendisi tutuyor (`PantrixChartState`) ve gizlenen dilimleri ondan okuyor.

## PieChartLabels: Payları dilimlerin üstünde
Paylar dilimlerin üstünde (`labels`): her dilime toplamdaki payı yazılır, dilimin renginde daha iyi okunan siyahla ya da beyazla. Anahtarı çevir: etiketler payı değil değeri yazar (`PantrixChartDataLabels(format: …)`).

Yazısı dilime sığmayan etiket dışarıya, dilimin adıyla yazılır; bir çizgi onu dilimine bağlar.

## PieChartLabelPlace: Etiketlerin yeri
Etiketlerin yeri (`PantrixChartDataLabels(position: …)`). "Otomatik" (`.auto`) her payı dilimin üstüne, sığmayanı dışarıya yazar; "Dışarıda" (`.outside`) her dilimin adını ve payını pastanın yanına yazar; "İçeride" (`.center`) sığmayanı atlar. Dışarıdaki yazıyı dilimine kendi renginde bir çizgi bağlar ve pasta onlara iki yanında yer açar.

## PieChartHalf: Yarım halka
Yarım bir halka: dilimler saat dokuzdan başlar (`startAngle: 270`) ve dönüşün yarısını tutar (`sweepAngle: 180`). Halka kutusunun izin verdiği kadar geniştir ve toplam, çizilen yarının oyuğunda durur.

## PieChartGathered: Sıralama ve küçük dilimler
Tarayıcılara göre ziyaret, büyükten küçüğe (`sort: .descending`). Bütünün yüzde beşinden küçük dilimler sonda tek bir dilimde toplanır (`others: PantrixPieOthers(share: 0.05)`); adı temanın sözcüğüdür. Toplanan dilime dokun ya da imleci üstüne getir: tooltip içindekileri tek tek yazar. Anahtarı kapat: bütün dilimler görünür.

## PieChartLegendPlace: Lejantın yeri
Lejant grafiğin dört yanından birinde durur. Üstte ve altta kayıtlar bir satıra dizilir ve sığmazsa alt satıra geçer; yanlarda alt alta dururlar ve genişliğin onda dördünden fazlasını almazlar. Pasta, lejanttan kalan yerin ortasında, oraya sığan en büyük dairedir.

## PieChartPressed: Bir dilime basmak
`onSelect`, basılan dilimi verir: anahtarını, adını, değerini ve grafiğin onu nasıl yazdığını. Bir dilime bas ya da klavyeyle bir dilime gidip Return'e bas: örneğin altındaki satır basılanı yazar.

## PieChartChanging: Değişen değerler
Değerler değişince dilimler eski yerlerinden yenilerine gider. Anahtarı çevir: grafik geçen yılın ziyaretlerini gösterir. Dilimleri anahtarları eşler: adı ya da değeri değişen dilim aynı dilimdir, rengini ve lejanttaki yerini korur.

## PieChartOwnLook: Kendi renklerin ve ölçülerin
Bir grafiğin kendi görünüşü. Her dilim kendi rengini söylüyor (`PantrixPieSlice(…, color: …)`): temanın grafik renkleri yerine paletten tek bir morun tonları. `PantrixChartStyle` ölçüleri verir: dilimlerin arası kapalı (`sliceGap`) ve grafik daha alçak (`height`). Verilmeyen alan temanınki kalır.

## PieChartExported: Dışa aktarma
`export: PantrixChartExport(…)` grafiğin üstüne bir dışa aktarma düğmesi koyar: bas ve türü seç (PNG, SVG ya da PDF). Grafik dosyayı üretir ve `onExport`'a verir; altta adı ve boyu, PNG ise resmi görünür, "Dosyayı kaydet" onu sistemin kendi penceresiyle verir.

Dosyada pasta ekrandaki hâliyle, lejant altında durur; gösterilen dilim ve tooltip'i dosyada yoktur. Oyuğa `center` ile konan da dosyaya çıkmaz.
