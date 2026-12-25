## PantrixSurface

> A themed background that gives everything inside it the content colour that reads on it.
İçindeki her şeye üstünde okunan içerik rengini veren, temalı bir zemin.

> What it holds draws in its `contentColor`, or else in the colour that reads on its `color` where that is a role's fill: a `PantrixText` or a `PantrixIcon` inside takes it without being told. On the theme's `surface`, on its `background` and on a colour the theme does not have, the surface gives none, whatever it stands on itself: each component inside draws in its own default, a text in `textPrimary` and an icon in `onSurface`.
İçindekiler `contentColor` ile çizilir; o verilmezse, `color` bir rolün dolgusu olduğunda onun üstünde okunan renkle: içindeki bir `PantrixText` ya da `PantrixIcon` bu rengi kendisine söylenmeden alır. Temanın `surface`'ı ve `background`'u üstünde ve temada olmayan bir renkte yüzey, kendisi neyin üstünde durursa dursun, renk vermez: içindeki her bileşen kendi varsayılanıyla çizilir, yazı `textPrimary`, ikon `onSurface` ile.

### border

> The colour of a line of one point round the surface, or nil for none.
Yüzeyin çevresindeki 1 puntoluk çizginin rengi; çizgi yoksa nil.

### color

> The surface's fill: the theme's `surface` unless given.
Yüzeyin dolgusu: verilmezse temanın `surface`'ı.

### content

> What the surface holds.
Yüzeyin içindekiler.

### contentColor

> The colour what it holds is drawn in: the one that reads on `color` unless given.
İçindekilerin çizildiği renk: verilmezse `color` üstünde okunan.

### elevation

> How far the surface stands off what is under it, which its shadow shows.
Yüzeyin altındakinden ne kadar yükseldiği; bunu gölgesi gösterir.

### shadow

> A shadow drawn as a web page draws one, offset, blurred and coloured. It goes with `elevation` or in its place, as the design writes its shadows.
Bir web sayfasının çizdiği gibi, kaydırılmış, bulanıklaştırılmış ve renklendirilmiş çizilen bir gölge. Tasarımın gölgelerini yazdığı gibi `elevation` ile birlikte ya da onun yerine gelir.

### shape

> The surface's outline, which its content is clipped to: the theme's `md` unless given.
Yüzeyin dış çizgisi; içeriği ona kırpılır: verilmezse temanın `md`'si.
