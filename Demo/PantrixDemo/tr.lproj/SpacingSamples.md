Boşluk ölçeği: bir ekranın aralıkları ve iç boşlukları bu yedi adımdan kurulur. Bileşenlerin kendi boşlukları stillerindedir; ölçek ekranın kendi düzeni içindir: bir kartın iç boşluğu, iki satırın arası, bir sütunun kenarı.

- **Adımlar.** `none` 0, `xs` 4, `sm` 8, `md` 12, `lg` 16, `xl` 24, `xxl` 32 punto. `theme.spacing` en yakın temanın ölçeğidir.
- **Yoğunluk.** Tema ölçeği yoğunlukla çarpar (`scaled(by:)`): sıkı yoğunlukta her adım 0,85 katı, ferah yoğunlukta 1,15 katıdır; `none` sıfır kalır.
- **Kendi ölçeğin.** `PantrixTheme(spacing:)` adımların bir kısmını ya da hepsini değiştirir; verilmeyen adım varsayılanındadır. `PantrixSpacing()` kütüphanenin kendi ölçeğidir.

## SpacingSteps: Yedi adım
Ölçeğin yedi adımı, temanın verdiği gibi: her çubuk bir adımın genişliğindedir. Adımları bir yoğunluk ölçekler; "Yoğunluk" sayfasında sıkı ya da ferah bir temanın içinde aynı çubuklar kısalır ya da uzar.

## SpacingOwnScale: Kendi ölçeğin
Aynı kart iki ölçekle. Kartın kendisi yalnızca ölçeğin adımlarını adıyla okur: iç boşluğu `lg`, satır arası `sm`, düğmesinin önü `md`. İlki kütüphanenin kendi ölçeğindedir (`PantrixSpacing()`); ikincinin teması iki adımı değiştirir, `PantrixSpacing(sm: 12, lg: 24)`, ve kart başka bir şey yapmadan ferahlar.
