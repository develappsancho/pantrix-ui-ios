Yükselti ölçeği: bir yüzeyin altındakinden ne kadar ayrıldığı, gölgesiyle. Bir kart, bir menü, bir dialog bu ölçeğin bir adımında durur; uygulamanın kendi yüzeyi de adımını buradan alır.

- **Adımlar.** `none` 0, `sm` 1, `md` 2, `lg` 4, `xl` 8 punto. `theme.elevation` en yakın temanın ölçeğidir.
- **Kendi ölçeğin.** `PantrixTheme(elevation:)` adımları değiştirir; verilmeyen adım varsayılanındadır. `PantrixElevation()` kütüphanenin kendi ölçeğidir.
- **Yoğunluk.** Yoğunluk gölgeleri ölçeklemez: sıkı bir ekran daha az havası olan bir ekrandır, gölgesi daha sığ olan değil.

## ElevationSteps: Beş adım
Ölçeğin beş adımı: her kare bir adımın yükseltisinde bir `PantrixSurface`'tir.

## ElevationOwnScale: Kendi ölçeğin
Aynı iki yüzey iki ölçekle. Yüzeyler yükseltilerini adıyla okur, `md` ve `xl`. İlk ikisi kütüphanenin kendi ölçeğindedir (`PantrixElevation()`); ötekilerin teması adımları iki katına çıkarır ve yüzeyler daha belirgin ayrılır.
