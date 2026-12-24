Arayüzün yoğunluğu: bir ekranın ne kadar havası olduğu. Yoğunluk bileşenlerin yüksekliklerini, iç boşluklarını ve aralıklarını, temanın boşluk ölçeğini ve sayfa kenarlarını birlikte çarpar; çizgiler, kenarlar, ikonlar ve gölgeler olduğu gibi kalır.

- **Üç yoğunluk.** `compact` 0,85, `comfortable` 1, `spacious` 1,15 kat (`scale`). Varsayılanı `comfortable`'dır; bir imleçle kullanılan ekran sıkı yoğunluğu kaldırır.
- **Bir temanın tamamı.** `PantrixTheme(density:)` yoğunluğu içindeki her şeye verir: bir ayarlar ekranı ya da bir veri tablosu sıkı, bir karşılama ekranı ferah olabilir. `theme.density` en yakın temanınkidir.
- **Dokunma alanı.** Ferah yoğunluk dokunma alanını büyütür, sıkı yoğunluk onu küçültmez.
- **Kendi ölçün.** Uygulamanın kendi ölçüsü de yoğunlukla çarpılabilir: `theme.density.scale`.

## DensityThree: Üç yoğunluk
Aynı form üç yoğunlukta. Bir yoğunluk seç: içteki tema onu metin alanına, onay kutusuna, düğmelere ve aralarındaki boşluğa birlikte verir. Yazılar ve ikonlar aynı boyda kalır; değişen, aralarındaki havadır.

## DensityOwnMeasure: Kendi ölçün de
Uygulamanın kendi satırı da yoğunluğa uyar: yüksekliği 56 puntodur ve `theme.density.scale` onu en yakın temanın yoğunluğuyla çarpar. İlk tema sıkı, ikincisi kütüphanenin varsayılanında, `comfortable`'da, sonuncusu ferah.
