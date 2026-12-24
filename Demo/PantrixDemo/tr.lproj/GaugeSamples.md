Bir ölçekte tek bir değer: bir yayın ne kadarını doldurduğuyla okunur. Bir hız, bir yük, bir kotanın kullanılan payı: en azına ve en çoğuna göre okunan bir ölçüm.

Ölçek, turun dörtte üçü boyunca saat yönünde döner: sol altta `min`, sağ altta `max`; ikisi de uçların altına yazılır. Değer, yayı ölçeğin başından kendisine kadar doldurur ve göstergenin ortasına yazılır.

- **Ölçek.** `min` ve `max` ölçeğin uçlarıdır, verilmezse sıfır ve yüz. Ucu aşan değer o uçta durur ve olduğu gibi yazılır. Değeri olmayan gösterge (`nil`) yalnızca ölçeğini gösterir.
- **Aralıklar.** `segments`, ölçeğin parçalarına bir renk ve bir ad verir: iyi olan aralık, fazla olan aralık. Her `PantrixGaugeSegment` nerede bittiğini söyler (`upTo`); ilki ölçeğin başından başlar, ötekiler bir öncekinin bittiği yerden. Yay, değerin ulaştığı aralığın rengiyle dolar; aralıkların kendisi soluk renkleriyle altında durur.
- **İbre.** `needle` ile ortadan değere bir ibre uzanır ve değer ibrenin altına yazılır. Hem ibresi hem aralıkları olan göstergede aralıklar tam renkleriyle çizilir ve yay dolmaz: ibre onlara göre okunur.
- **Yazım.** `format` değerin ve ölçeğin iki ucunun nasıl yazılacağını söyler; verilmezse temanın diliyle sayı olarak yazılırlar. `center` değerin yazısının yerine kendi içeriğini koyar.
- **Ekran okuyucu.** VoiceOver için gösterge tek bir şeydir: `accessibilityLabel`'ı, ardından yazıldığı gibi değer ve, adı varsa, içinde olduğu aralığın adı.
- **Boyut ve hareket.** Gösterge kendisine verilen yeri doldurur, kayan bir sayfada grafik stilinin söylediği kadar yüksektir; yay bu yere sığan en büyük yaydır. Değer değişince yay ve ibre yeni değere gider; sistem azaltılmış hareket istiyorsa gitmez, orada olur.
- **Yön.** Ölçek sağdan sola okunan dilde de aynı yöne döner.
- **Dışa aktarma.** `export` göstergenin üstüne bir düğme koyar: gösterge ulaştığı değerle PNG, SVG ya da PDF dosyası olarak üretilir ve uygulamaya verilir.
- **Otomasyon.** `Gauge_<tagKey>`.

## GaugePlain: Bir ölçekte bir değer
En yalın hâli: bir değer ve ölçeğin sonu. Elli gigabaytlık bir depolamanın otuz ikisi dolu; `format` değeri ve ölçeğin iki ucunu birimiyle yazar.

## GaugeSegments: Aralıklar
Ölçeğin üç aralığı var: altmışa kadar olağan, seksen beşe kadar yüksek, ondan sonra kritik. Yay, değerin ulaştığı aralığın rengiyle dolar; aralıklar soluk renkleriyle altında görünür.

Bir değer seç: yay oraya gider ve rengi ulaştığı aralığa göre değişir. VoiceOver değerden sonra aralığın adını da söyler: "%72, Yüksek". Değeri `format` temanın diliyle yazıyor (`theme.strings.percent`).

Aralıklar burada renklerini kendileri söylüyor: temanın başarı, uyarı ve tehlike renkleri. Rengi verilmeyen aralık temanın sıradaki grafik rengini alır; o renkler bir anlam taşımaz.

## GaugeNeedle: İbre
İbreli gösterge: ortadan değere bir ibre uzanır, değer ibrenin altına yazılır. Aralıklar tam renkleriyle çizilir ve yay dolmaz: ibre onlara göre okunur.

## GaugeBelowZero: Sıfırdan başlamayan ölçek
Aralıksız, ibreli bir gösterge: yay değere kadar dolar ve ibre de değeri gösterir. Ölçek sıfırdan başlamak zorunda değildir: bu termometre eksi yirmiden kırka gider.

## GaugeOwnCenter: Ortada kendi içeriğin
`center`, değerin yazısının yerine kendi içeriğini koyar: burada değerin altında birimi. İçeriğin yeri, yayın ortasında bıraktığı yerdir.

VoiceOver değeri göstergenin kendisinden duyar (`accessibilityLabel` ve `format`); ortadaki yazılar gözün içindir.

## GaugeOwnLook: Kendi ölçülerin
Bir göstergenin kendi ölçüleri: yay daha ince (`gaugeWidth`) ve gösterge daha alçak (`height`). Aralıkların arası kapalı (`sliceGap`). Verilmeyen alan temanınki kalır.

## GaugeExported: Dışa aktarma
`export: PantrixChartExport(…)` göstergenin üstüne bir dışa aktarma düğmesi koyar: bas ve türü seç (PNG, SVG ya da PDF). Gösterge dosyayı üretir ve `onExport`'a verir; altta adı ve boyu, PNG ise resmi görünür, "Dosyayı kaydet" onu sistemin kendi penceresiyle verir.

Ortadaki değer dosyada da yazılıdır; ortaya `center` ile konan bir içerik ise dosyaya çıkmaz.
