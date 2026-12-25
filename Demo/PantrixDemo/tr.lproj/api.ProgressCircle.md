## PantrixProgressCircle

> How far something is, as a ring that fills from twelve o'clock on, with what it says in the middle.
Bir şeyin ne kadar ilerlediği, saat on ikiden başlayarak dolan bir halka olarak; ortasında söylediğiyle.

### accessibilityLabel

> What it is the progress of, for a screen reader, which hears the share after it.
Neyin ilerlemesi olduğu, ekran okuyucu için; ekran okuyucu ardından payı duyar.

### color

> The ring's colour, or nil for the content colour of where it stands, or the brand's.
Halkanın rengi; durduğu yerin içerik rengi, o yoksa markanınki için nil.

### content

> What stands in the middle.
Ortada duran.

### max

> How much the whole is.
Bütünün ne kadar olduğu.

### style

> This circle's own changes to the theme's `PantrixProgressCircleStyle`.
Bu halkanın, temanın `PantrixProgressCircleStyle`'ında yaptığı değişiklikler.

### tagKey

> The circle's automation key: it is `ProgressCircle_<tagKey>`. Without one it has no tag.
Halkanın otomasyon anahtarı: halka `ProgressCircle_<tagKey>` olur. Anahtar verilmezse etiketi olmaz.

### trackColor

> The colour of what is left, or nil for a share of the ring's.
Geriye kalanın rengi; halkanınkinin bir payı için nil.

### value

> How much there is. Less than nothing is drawn as nothing, and more than the whole as the whole.
Ne kadarının olduğu. Sıfırdan azı sıfır, bütünden fazlası bütün olarak çizilir.

### exporting

> Lets the reader take the circle out of the app as a PNG, an SVG or a PDF: a button over it, at the side lines end at, makes the file of it as it is and hands it over. The circle keeps its size, and the row of the button is added to it. What stands in the middle is not in the file.
Okuyucunun halkayı uygulamadan bir PNG, bir SVG ya da bir PDF olarak çıkarmasını sağlar: üstünde, satırların bittiği yandaki bir düğme halkanın o anki hâliyle dosyasını üretir ve teslim eder. Halka boyutunu korur, düğmenin satırı ona eklenir. Ortada duran dosyada yoktur.

### exporting export

> What the file is and who is handed it, or nil for no such button.
Dosyanın ne olduğu ve kime teslim edildiği; böyle bir düğme istenmiyorsa nil.

## PantrixProgressCircleStyle

> `PantrixProgressCircle`'s geometry.
`PantrixProgressCircle`'ın geometrisi.

> A style that sets what it is given of `size` and `strokeWidth`.
Şunlardan verilenleri belirleyen bir stil: `size` ve `strokeWidth`.

### size

> The circle's width and height, its ring included: 56 points unless a brand or a theme sets another.
Halkanın genişliği ve yüksekliği, çizgisi de içinde: bir marka ya da bir tema başkasını vermedikçe 56 punto.

### strokeWidth

> How thick the ring is.
Halkanın ne kadar kalın olduğu.

### scaled

> Nothing here is air: the ring is a mark, and as large at any density.
Burada hava yoktur: halka bir işarettir ve her yoğunlukta aynı büyüklüktedir.
