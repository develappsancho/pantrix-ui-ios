## PantrixBadge

> A small mark on something: a dot that says there is something new, or how many.
Bir şeyin üstünde küçük bir işaret: yeni bir şey olduğunu ya da kaç tane olduğunu söyleyen bir nokta ya da sayı.

### accessibilityLabel

> What a screen reader says for the badge: "3 unread", or "Unread", after which it reads the number. A badge without it is hidden from them, for one whose meaning is in the name of what it stands on.
Ekran okuyucunun rozet için söylediği: "3 okunmamış", ya da "Okunmamış"; ikincisinin ardından sayıyı okur. Bu verilmeyen rozet ekran okuyucudan gizlenir; anlamı, üstünde durduğu şeyin adında olan bir rozet içindir.

### colors

> The badge's own colours, in place of its tone's.
Rozetin kendi renkleri, tonununkilerin yerine.

### compact

> Whether a large number is written short, `1.2K`, in place of `99+`.
Büyük bir sayının `99+` yerine kısa, `1.2K` diye yazılıp yazılmadığı.

### count

> The number the badge shows, or nil for a dot. One under nought is shown as nought.
Rozetin gösterdiği sayı; bir nokta için nil. Sıfırın altındaki bir sayı sıfır olarak gösterilir.

### maxCount

> The largest number that is written out. A larger one is written `99+`.
Tam yazılan en büyük sayı. Daha büyüğü `99+` diye yazılır.

### pulse

> Whether a dot has a ring that grows out from it, for something that is going on now.
Bir noktanın, şu an süren bir şey için, kendisinden dışarı büyüyen bir halkası olup olmadığı.

### style

> This badge's own changes to the theme's `PantrixBadgeStyle`.
Bu rozetin, temanın `PantrixBadgeStyle`'ında yaptığı değişiklikler.

### tagKey

> The badge's automation key: the badge is `Badge_<tagKey>`. Without one it has no tag.
Rozetin otomasyon anahtarı: rozet `Badge_<tagKey>` olur. Anahtar verilmezse etiketi olmaz.

### tone

> What the badge says by its colour.
Rozetin rengiyle ne söylediği.

## PantrixBadgedBox

> Something with a badge on its corner. The badge takes no room: the box is as large as what it stands on.
Köşesinde bir rozet olan bir şey. Rozet yer kaplamaz: kutu, rozetin üstünde durduğu şey kadar büyüktür.

### alignment

> The corner the badge stands on, or the edge.
Rozetin üstünde durduğu köşe ya da kenar.

### badge

> The badge.
Rozet.

### content

> What the badge stands on.
Rozetin üstünde durduğu.

### overlap

> The shape of what it stands on.
Rozetin üstünde durduğu şeyin şekli.

## PantrixBadgeTone

> What a badge says by its colour.
Bir rozetin rengiyle ne söylediği.

### primary

> The brand's: something new.
Markanınki: yeni bir şey.

### info

> Something to know.
Bilinmesi gereken bir şey.

### success

> Something went well, or is on.
Bir şey iyi gitti ya da açık.

### warning

> Something needs a look.
Bir şeye bakılması gerekiyor.

### danger

> Something waits for an answer: the tone of a count of unread messages.
Bir şey yanıt bekliyor: okunmamış mesaj sayısının tonu.

### neutral

> Nothing more than its number.
Sayısından başka hiçbir şey.

## PantrixBadgeOverlap

> The shape of what a badge stands on, which says where its corner is.
Bir rozetin üstünde durduğu şeyin şekli; köşesinin nerede olduğunu söyler.

### rectangular

> A rectangle: the badge stands on its very corner.
Bir dikdörtgen: rozet tam köşesinde durur.

### circular

> A circle: the badge stands on its line, nearer to the middle than the corner of its room is.
Bir daire: rozet çizgisinin üstünde, kapladığı yerin köşesinden ortaya daha yakın durur.

## PantrixBadgeStyle

> `PantrixBadge`'s geometry.
`PantrixBadge`'in geometrisi.

> A style that sets what it is given of `dotSize`, `height`, `minWidth` and `horizontalPadding`.
Şunlardan verilenleri belirleyen bir stil: `dotSize`, `height`, `minWidth` ve `horizontalPadding`.

### dotSize

> The width and height of a badge without a number.
Sayısı olmayan bir rozetin genişliği ve yüksekliği.

### height

> The least a badge with a number is tall.
Sayısı olan bir rozetin en az yüksekliği.

### minWidth

> The least it is wide.
En az genişliği.

### horizontalPadding

> The room on each side of a number of two digits or more. One digit sits in a circle.
İki ya da daha çok haneli bir sayının her yanındaki boşluk. Tek hane bir dairenin içinde durur.

### scaled

> The room round a number is air. A dot is a mark, and as large at any density.
Bir sayının çevresindeki yer havadır. Nokta bir işarettir ve her yoğunlukta aynı büyüklüktedir.

## PantrixBadgeColors

> What a `PantrixBadge` is painted with, for one that does not take its tone's: a colour that is set is used, and one that is left out stays the tone's.
Tonununkileri almayan bir `PantrixBadge`'in boyandığı renkler: verilen renk kullanılır, verilmeyen tonunki olarak kalır.

> Colours that set what they are given of `container` and `content`.
Şunlardan kendilerine verilenleri ayarlayan renkler: `container` ve `content`.

### container

> The fill: the tone's `color`.
Dolgu: tonun `color`'ı.

### content

> The number's colour: the tone's `onColor`, or the colour that reads on a `container` that is given.
Sayının rengi: tonun `onColor`'ı, ya da verilen bir `container`'ın üstünde okunan renk.
