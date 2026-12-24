Bir miktarın adım adım nasıl oluştuğunu gösteren grafik: her çubuk bir öncekinin bittiği yerden başlar; satırın eklediği kadar yukarı, götürdüğü kadar aşağı gider. Bir dönemin nakit akışı, bir bütçenin kalemleri, bir stokun giriş ve çıkışları içindir.

Tek bir `PantrixWaterfallSeries` taşıyan bir `PantrixChart`'ın kısa yazılışıdır. Eksenler, tooltip, durum, klavye ve VoiceOver "Chart" sayfasında anlatıldığı gibidir.

- **Adımlar.** Satırın değeri eklediği miktardır; sıfırın altındaysa götürdüğü. Ekleyen adım grafiğin `rising` renginde, götüren adım `falling` renginde çizilir: temanın `success` ve `danger` renkleri, `colors` başka söylemedikçe.
- **Toplamlar.** `total`'ın toplam dediği satır sıfırın üstünde durur ve kendinden önceki adımların vardığı yeri gösterir; kendi değeri sorulmaz. Kendi değeri olan bir toplam, sayımın yeniden başladığı yerdir: ilk adımdan önceki açılış tutarı gibi. Toplamlar serinin kendi renginde çizilir (`color`).
- **Bağlantı çizgileri.** Her çubuğun ucundan bir sonrakinin başladığı yere ince bir çizgi gider (`connectors`).
- **Sıfır.** Değer ekseni sıfırı içine alır: toplamlar onun üstünde durur.
- **Tooltip ve VoiceOver.** Bir adım eklediğiyle, işaretiyle yazılır ("+310"); bir toplam vardığı yerle. Bir basış, noktanın `value`'sunda adımı, `from`'unda adımın başladığı seviyeyi alır.
- **Değer etiketleri.** `labels` her çubuğun neyi gösterdiğini ucuna yazar: yukarı gidenin üstüne, aşağı gidenin altına.
- **Yatay.** `orientation: .horizontal` kalemleri grafiğin yanından aşağı dizer; her çubuk üstündekinin bittiği yerden başlar, ekleyen sağa, götüren sola gider (sağdan sola okunan dilde tersi). Değerler grafiğin altına yazılır.
- **Otomasyon.** Grafik, olduğu `PantrixChart` gibi etiketlenir: `Chart_<tagKey>`. Tek serisinin anahtarı `steps`'tir.

## WaterfallChartPlain: Açılıştan kapanışa
Bir çeyreğin nakit akışı: açılış tutarı, gelirler, giderler ve kapanış. Açılış, kendi değeri olan bir toplamdır: sayım ondan başlar. Kapanışın değeri yoktur: adımların vardığı yeri gösterir.

İmleci bir çubuğun üstüne getir ya da çubuğa dokun: tooltip adımı işaretiyle yazar. Çubukların arasındaki ince çizgiler her adımın bir öncekinin bittiği yerden başladığını gösterir.

## WaterfallChartSubtotals: Ara toplamlar
Yolun ortasında ara toplamlar: her çeyreğin sonunda, o ana kadar varılan yer. Ara toplam sıfırın üstünde durur ve sayım ondan sonra kaldığı yerden sürer.

## WaterfallChartLabels: Değerler çubukların ucunda
Her çubuğun neyi gösterdiği ucuna yazılır (`labels`): ekleyen adımın üstüne, götüren adımın altına, işaretiyle; toplamın üstüne, olduğu gibi.

Yeri olmayan etiket atlanır; değer tooltip'te ve VoiceOver'da durur.

## WaterfallChartHorizontal: Yatay
Aynı çeyrek yatay (`orientation: .horizontal`): kalemler grafiğin yanından aşağı dizilir ve her çubuk üstündekinin bittiği yerden başlar. Kalemlerin adları uzun ya da kalemler çok olduğunda yatay şelale daha kolay okunur.

## WaterfallChartOwnColors: Kendi renklerin
Adımların iki rengi grafiğin renklerinden gelir (`PantrixChartColors(rising:falling:)`), toplamların rengi serinin kendisinden (`color`). Anahtarı çevir: çubukların arasındaki çizgiler kalkar (`connectors`).

Renk tek başına anlam taşımamalı: bir adımın yönü çubuğun nereden nereye gittiğinden ve değerinin işaretinden de okunur.

## WaterfallChartPress: Bir adıma basmak
Bir basış adımı ve başladığı seviyeyi alır: noktanın `value`'su adımın eklediği, `from`'u adımın başladığı seviyedir; ikisinin toplamı adımdan sonra varılan yerdir. Toplamın `from`'u yoktur. Bir çubuğa bas: kartın "Son olay" satırı basılanı yazar.

## WaterfallChartAsSeries: Uzun yazılış
Kısa yazılışın açtığı grafik: tek bir `PantrixWaterfallSeries` taşıyan bir `PantrixChart`. Uzun yazılışta seri anahtarını ve adını kendisi taşır; `orientation` iki yazılışta da aynıdır. Şelaleyi başka serilerle bir arada isteyen ekran bu yazılışı kullanır. Bir çizgi kapanış hedefini gösteriyor (`marks`).
