## PantrixStatusBar

> The bar at the bottom of a window or of a pane that says how things stand: a document's validity and size at its start, the caret's line and the text's encoding at its end.
Bir pencerenin ya da bir bölmenin altında, işlerin nasıl durduğunu söyleyen bar: başında bir belgenin geçerliliği ve boyutu, sonunda imlecin satırı ve metnin kodlaması.

> Its buttons keep to the bar's height and are pressed past it. Where the bar is too narrow for its items, the ones of the lowest priority go into a menu behind a "…" at its end.
Düğmeleri bar'ın boyunda kalır ve onun dışından da basılır. Bar öğelerine dar geldiğinde en düşük öncelikliler, sonundaki "…" düğmesinin menüsüne gider.

### accessibilityLabel

> What a screen reader calls the bar: the theme's words for a status bar unless given.
Ekran okuyucunun bar'a verdiği ad: verilmezse temanın durum çubuğu sözü.

### style

> This bar's own changes to the theme's `PantrixStatusBarStyle`.
Bu bar'ın, temanın `PantrixStatusBarStyle`'ında yaptığı değişiklikler.

### tagKey

> The bar's automation key: it is `StatusBar_<tagKey>`, its items `Item_<key>` inside it and its "…" `More_items`.
Bar'ın otomasyon anahtarı: bar `StatusBar_<tagKey>`, onun içinde öğeleri `Item_<key>`, "…" düğmesi `More_items` olur.

## PantrixStatusBarItem

> What a `PantrixStatusBar` holds: words, a button, or something of the app's own.
Bir `PantrixStatusBar`'ın tuttuğu: sözcükler, bir düğme ya da uygulamanın kendi öğesi.

> Each has a key, the same in every language and one to a bar, and a priority: as the room runs short the items of the lowest go into the bar's menu first.
Her birinin, her dilde aynı ve bir bar'da bir tane olan bir anahtarı ve bir önceliği vardır: yer daraldıkça önce en düşük öncelikli öğeler bar'ın menüsüne gider.

### text

> Words that say how something stands: a caret's line and column, a text's encoding.
Bir şeyin nasıl durduğunu söyleyen sözcükler: imlecin satırı ve sütunu, bir metnin kodlaması.

### text key

> What names the item.
Öğeyi adlandıran.

### text live

> Whether a screen reader is told the words each time they change: for what the person waits on.
Sözcüklerin her değiştiğinde ekran okuyucuya söylenip söylenmediği: kullanıcının beklediği bir şey için.

### text priority

> How long it stays in the bar as the room runs short.
Yer daraldıkça bar'da ne kadar kaldığı.

### text tagKey

> Its automation key, where it is not `key`.
Otomasyon anahtarı, `key`'den başkaysa.

### text text

> Its words.
Sözcükleri.

### button

> A button with words, and an icon before them: a document's size that shows its summary.
Sözcüklü bir düğme, önünde bir ikon: özetini gösteren bir belgenin boyutu.

### button accessibilityLabel

> What a screen reader calls it, where its words alone do not say what it does.
Sözcükleri tek başına ne yaptığını söylemediği yerde, ekran okuyucunun ona verdiği ad.

### button enabled

> Whether it can be pressed now.
Şimdi basılıp basılamayacağı.

### button selected

> Whether what it shows is shown now.
Gösterdiğinin şimdi gösterilip gösterilmediği.

### item

> Something of the app's own, as a tag that says a document is valid.
Uygulamanın kendi öğesi, bir belgenin geçerli olduğunu söyleyen bir etiket gibi.

### item content

> What the bar draws.
Bar'ın çizdiği.

### item label

> What it says, in words, where it is folded into the menu.
Menüye katlandığı yerde sözcüklerle söylediği.

## PantrixStatusBarStyle

> `PantrixStatusBar`'s geometry: how tall the bar is, the room at its two ends and the room between two items.
`PantrixStatusBar`'ın geometrisi: bar'ın yüksekliği, iki ucundaki ve iki öğenin arasındaki boşluk.

> A style that sets what it is given of `height`, `horizontalPadding` and `gap`.
Şunlardan verilenleri belirleyen bir stil: `height`, `horizontalPadding` ve `gap`.

### height

> How tall the bar is, under its line.
Bar'ın, çizgisinin altındaki yüksekliği.

### horizontalPadding

> The room at the bar's leading and trailing edges.
Bar'ın başlangıç ve bitiş kenarlarındaki boşluk.

### gap

> The room between two items. A button that is narrower than a finger needs is pressed in half of it on either side.
İki öğenin arasındaki boşluk. Bir parmağa gerekenden dar bir düğme, iki yanında bu boşluğun yarısında da basılır.

## PantrixStatusBarColors

> A `PantrixStatusBar`'s own colours, where they are not the theme's.
Bir `PantrixStatusBar`'ın, temanınkiler olmadığı yerde kendi renkleri.

> Colours that set what they are given of `container`, `line`, `content` and `selected`.
`container`, `line`, `content` ve `selected` renklerinden verilenleri belirleyen renkler.

### container

> The bar's fill: the theme's `background`, a step from the `surface` of the panes over it.
Bar'ın dolgusu: temanın `background`'u, üstündeki bölmelerin `surface`'ından bir adım ayrı.

### line

> The line over the bar: the theme's `divider`.
Bar'ın üstündeki çizgi: temanın `divider`'ı.

### content

> Its words, a button's among them: the theme's `textSecondary`.
Sözcükleri, bir düğmeninkiler de: temanın `textSecondary`'si.

### selected

> The words of a button that is selected: the theme's `primary` colour.
Seçili bir düğmenin sözcükleri: temanın `primary` rengi.
