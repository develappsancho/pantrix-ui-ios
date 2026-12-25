## PantrixIconButton

> A button that shows only an icon: square, as tall as a text button of its size, round unless told, with the room a finger needs around it.
Yalnızca bir ikon gösteren düğme: karedir, aynı boyuttaki bir metin düğmesi kadar yüksektir, başka bir şey söylenmedikçe yuvarlaktır ve çevresinde bir parmağın istediği kadar yer vardır.

> Makes a button that shows something else than an icon of the library's: a symbol of Apple's, an icon that moves, or one with a badge.
Kütüphanenin ikonlarından başka bir şey gösteren bir düğme kurar: Apple'ın bir simgesi, hareketli bir ikon ya da rozetli bir ikon.

> What it shows is a picture of what its name says, and a screen reader hears the name alone: a badge's count belongs in it, "Inbox, 3 unread".
Gösterdiği, adının söylediği şeyin resmidir ve ekran okuyucu yalnızca adı duyar: bir rozetin sayısı ada yazılır, "Gelen kutusu, 3 okunmamış".

### accessibilityLabel

> What the button does, "Close" and not "X". A button without a name is hidden from screen readers, for one that does what something beside it does too.
Düğmenin ne yaptığı: "X" değil, "Kapat". Adı olmayan bir düğme ekran okuyuculardan gizlenir; yanındaki bir şeyin yaptığını yineleyen düğme içindir.

### content

> What the button shows.
Düğmenin gösterdiği.

### shape

> The button's shape: fully round unless given.
Düğmenin şekli: verilmezse tam yuvarlak.

### size

> How large the button is.
Düğmenin ne kadar büyük olduğu.

### style

> This button's own changes to the theme's `PantrixIconButtonStyle`.
Bu düğmenin, temanın `PantrixIconButtonStyle`'ında yaptığı değişiklikler.

### tagKey

> The button's automation key: the button is `IconButton_<tagKey>`. Without one it has no tag.
Düğmenin otomasyon anahtarı: düğme `IconButton_<tagKey>` olur. Anahtar verilmezse etiketi olmaz.

### variant

> The button's colours: with no container unless told.
Düğmenin renkleri: başka bir şey söylenmedikçe dolgusuz.

### icon

> The icon the button shows.
Düğmenin gösterdiği ikon.

## PantrixIconButtonStyle

> `PantrixIconButton`'s geometry: how large the button is at each size, and how large its icon, apart from `PantrixButtonStyle`, which a text button reads.
`PantrixIconButton`'ın geometrisi: her boyutta düğmenin ve ikonunun ne kadar büyük olduğu; bir metin düğmesinin okuduğu `PantrixButtonStyle`'dan ayrıdır.

> A style that sets what it is given of the sizes `extraSmall`, `small`, `medium`, `large` and `extraLarge`.
Şu boyutlardan kendisine verilenleri ayarlayan bir stil: `extraSmall`, `small`, `medium`, `large` ve `extraLarge`.

### extraSmall

> 24 points wide, its icon the icon size scale's `md`.
24 punto genişliğinde, ikonu ikon boyutu ölçeğinin `md`'si.

### small

> 32 points wide, its icon the scale's `lg`.
32 punto genişliğinde, ikonu ölçeğin `lg`'si.

### medium

> 40 points wide, its icon the scale's `xl`.
40 punto genişliğinde, ikonu ölçeğin `xl`'i.

### large

> 48 points wide, its icon 28, past the scale's largest step.
48 punto genişliğinde, ikonu ölçeğin en büyük adımının ötesinde, 28.

### extraLarge

> 56 points wide, its icon 32, past the scale's largest step.
56 punto genişliğinde, ikonu ölçeğin en büyük adımının ötesinde, 32.

## PantrixIconButtonSizeStyle

> One button size's geometry for an icon button.
Tek bir düğme boyutunun bir ikon düğmesi için geometrisi.

> A style that sets what it is given of `size` and `iconSize`.
Şunlardan verilenleri belirleyen bir stil: `size` ve `iconSize`.

### size

> The button's width and height, which the density scales.
Düğmenin genişliği ve yüksekliği; yoğunluk onları ölçekler.

### iconSize

> The icon's size, which the density does not scale.
İkonun boyutu; yoğunluk onu ölçeklemez.
