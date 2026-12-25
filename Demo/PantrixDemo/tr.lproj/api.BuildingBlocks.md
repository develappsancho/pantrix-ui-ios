## PantrixModalLayer

> Tells the rest of a window that something modal stands over it: a dialog, a sheet, or a layer of an app's own.
Bir pencerenin geri kalanına üstünde modal bir şeyin durduğunu söyler: bir dialog, bir sheet ya da uygulamanın kendi katmanı.

> What stands under it draws no focus ring and knows that it cannot be reached. The library's own overlays say so by themselves; an app that draws a modal of its own puts its content in this.
Altında duran, odak halkası çizmez ve kendisine ulaşılamadığını bilir. Kütüphanenin kendi katmanları bunu kendiliğinden söyler; kendi modalını çizen bir uygulama içeriğini bunun içine koyar.

### content

> What stands over the window.
Pencerenin üstünde duran.

## EnvironmentValues.isUnderPantrixModal

> Whether something modal stands over the view: a dialog, a sheet, or a `PantrixModalLayer` of an app's own.
Görünümün üstünde modal bir şeyin durup durmadığı: bir dialog, bir sheet ya da uygulamanın kendi `PantrixModalLayer`'ı.

## View.pantrixTransient

> Makes the view one of those that come up by themselves, a tooltip or a hint: when another comes up in the window this one goes, and so it does on Escape.
Görünümü kendiliğinden çıkanlardan biri yapar, bir tooltip ya da bir ipucu gibi: pencerede bir başkası çıkınca bu kalkar, Escape'e basılınca da.

### isShown

> Whether the view is up.
Görünümün ekranda olup olmadığı.

### onDismiss

> Takes it away.
Onu kaldırır.

## PantrixPressIndication

> Shows a press by a light cover over what is pressed: black in a light theme, white in a dark one.
Bir basışı, basılanın üstünde hafif bir örtüyle gösterir: açık temada siyah, koyu temada beyaz.

> It is a button's style, for something of an app's own that is pressed as the library's cards and rows are: `Button { … } label: { … }.buttonStyle(PantrixPressIndication())`.
Bir düğme stilidir; kütüphanenin kartları ve satırları gibi basılan, uygulamanın kendi parçası için: `Button { … } label: { … }.buttonStyle(PantrixPressIndication())`.

### pressAlpha

> How much of what is pressed the cover hides.
Örtünün, basılanın ne kadarını gizlediği.

### pressColor

> The cover's colour, or nil for the one of the theme's tone.
Örtünün rengi; temanın tonununki için nil.

### shape

> The shape of what is pressed.
Basılanın şekli.

### makeBody

> Draws the button's `configuration` with the cover over it.
Düğmenin `configuration`'ını üstünde örtüyle çizer.
