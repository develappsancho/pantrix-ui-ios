## PantrixSpinner

> A spinning arc that says something is in progress. It keeps still while the system asks for less motion.
Bir işin sürdüğünü söyleyen, dönen bir yay. Sistem daha az hareket isterken yerinde durur.

> It is drawn in the colour it is given, or else in the content colour of where it sits, as in a solid button, or else in the brand's.
Kendisine verilen renkle çizilir; verilmezse, dolu bir düğmenin içindeki gibi durduğu yerin içerik rengiyle, o da yoksa markanınkiyle.

### accessibilityLabel

> What a screen reader says for it: "loading" in its language unless given. Inside something that says itself that it is loading, hide the spinner with SwiftUI's `.accessibilityHidden(true)`.
Ekran okuyucunun onun için söylediği: verilmezse kendi dilinde "yükleniyor". Yüklendiğini kendisi söyleyen bir şeyin içinde spinner'ı SwiftUI'ın `.accessibilityHidden(true)`'su ile gizle.

### color

> The arc's colour, or nil for the content colour of where it sits.
Yayın rengi; durduğu yerin içerik rengi için nil.

### size

> The spinner's width and height: the theme's `PantrixSpinnerStyle` unless given.
Spinner'ın genişliği ve yüksekliği: verilmezse temanın `PantrixSpinnerStyle`'ındaki.

### tagKey

> The spinner's automation key: the spinner is `Spinner_<tagKey>`. Without one it has no tag.
Spinner'ın otomasyon anahtarı: spinner `Spinner_<tagKey>` olur. Anahtar verilmezse etiketi olmaz.

## PantrixSpinnerStyle

> `PantrixSpinner`'s geometry.
`PantrixSpinner`'ın geometrisi.

> A style that sets the spinner's `size`, or leaves it.
Spinner'ın `size`'ını ayarlayan ya da olduğu gibi bırakan bir stil.

### size

> The spinner's width and height: 18 points unless a brand or a theme sets another.
Spinner'ın genişliği ve yüksekliği: bir marka ya da bir tema başkasını vermedikçe 18 punto.

### scaled

> Nothing here is air: a spinner is as large at any density.
Burada hava yoktur: bir spinner her yoğunlukta aynı büyüklüktedir.
