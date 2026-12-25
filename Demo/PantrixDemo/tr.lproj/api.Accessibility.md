## View.focusRing

> Draws the ring round the view while it has the keyboard's focus, past a gap as wide as the ring.
Görünüm klavyenin odağındayken halkayı çevresine, halka kadar geniş bir boşluğun ötesine çizer.

> Nothing is drawn under a modal: what stands there cannot be reached.
Bir modalın altında hiçbir şey çizilmez: orada durana ulaşılamaz.

### color

> The ring's colour, `theme.colors.focusRing`.
Halkanın rengi, `theme.colors.focusRing`.

### inset

> Whether the ring stands inside the view's edge, for a view that is clipped where it ends, such as a row.
Halkanın görünümün kenarının içinde durup durmadığı; bir satır gibi, bittiği yerde kırpılan bir görünüm için.

### isFocused

> Whether the view has the focus, as SwiftUI's `isFocused` or a `@FocusState` tells it.
Görünümün odakta olup olmadığı; SwiftUI'ın `isFocused`'ının ya da bir `@FocusState`'in söylediği gibi.

### shape

> The view's own shape, which the ring follows.
Görünümün kendi şekli; halka onu izler.

### width

> How thick the ring is, `theme.platform.focusRingWidth`. Nought draws none.
Halkanın ne kadar kalın olduğu, `theme.platform.focusRingWidth`. Sıfır kalınlıkta halka çizilmez.

## View.minTouchTarget

> Gives a control at least the room a finger needs, and has it pressed in all of it.
Bir kontrole en az bir parmağa gereken kadar yer verir ve onu bu yerin tamamında basılır kılar.

> The control is drawn at its own size in the middle. In a room smaller than that it lies over what is beside it: `checkTouchTarget(min:beyond:)` is what reports a control that is pressed in too little.
Kontrol, ortada kendi boyutunda çizilir. Bundan küçük bir yerde yanındakilerin üstüne taşar: çok küçük bir alanda basılan bir kontrolü bildiren `checkTouchTarget(min:beyond:)`'dır.

### min

> The least room, each way: `theme.platform.minTouchTarget`.
Her iki yönde en az yer: `theme.platform.minTouchTarget`.
