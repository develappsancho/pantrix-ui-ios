## PantrixTwoPane

> Two panes that share a room, side by side or one above the other, by a share or by a width of the first.
Bir yeri paylaşan iki panel, yan yana ya da alt alta; birincisi bir payla ya da bir genişlikle ölçülür.

> Where a fold runs through the room between them the panes take its two sides. Given a binding for the first pane's size, a handle between the two resizes it.
Yerin içinden, ikisinin arasından bir kat yeri geçiyorsa paneller onun iki yanını alır. Birinci panelin boyutu için bir bağ verilince ikisinin arasındaki bir tutamak onu yeniden boyutlandırır.

> What a pane holds reads the pane's own room as its `pantrixWindow`, with the folds of the window around.
Bir panelin içindekiler panelin kendi yerini `pantrixWindow`'u olarak, çevredeki pencerenin kat yerleriyle birlikte okur.

### first

> The first pane.
Birinci panel.

### firstSize

> How much of the room the first pane takes: half unless given.
Birinci panelin yerin ne kadarını aldığı; verilmezse yarısı.

### gap

> The room between the panes: the layout's gutter unless given.
Paneller arasındaki boşluk; verilmezse düzenin sütun arası.

### orientation

> How the panes stand.
Panellerin nasıl durduğu.

### second

> The second.
İkincisi.

### tagKey

> The automation key: the panes are `TwoPane_<tagKey>`. Without one they have no tag.
Otomasyon anahtarı: paneller `TwoPane_<tagKey>` olur. Verilmezse etiketleri yoktur.

> Makes two panes with a handle between them that resizes the first.
Aralarında birincisini yeniden boyutlandıran bir tutamak olan iki panel kurar.

### firstSize

> How much of the room the first pane takes. It keeps the kind it was given as it is dragged.
Birinci panelin yerin ne kadarını aldığı. Sürüklenirken verildiği türü korur.

### handleColors

> The colours of the handle's bar, each one left out the theme's.
Tutamağın çubuğunun renkleri; verilmeyen her biri temanınkidir.

### tagKey

> The automation key: the panes are `TwoPane_<tagKey>` and the handle `TwoPaneHandle_<tagKey>`.
Otomasyon anahtarı: paneller `TwoPane_<tagKey>`, tutamak `TwoPaneHandle_<tagKey>` olur.

## PantrixTwoPaneOrientation

> How the panes of a `PantrixTwoPane` stand.
Bir `PantrixTwoPane`'in panellerinin nasıl durduğu.

### sideBySide

> Side by side, the first where a line of text starts.
Yan yana; birincisi bir satırın başladığı yanda.

### stacked

> One above the other, the first on top.
Alt alta; birincisi üstte.

## PantrixPaneSize

> How much of the room a pane takes along the split.
Bir panelin, bölünme yönünde yerin ne kadarını aldığı.

### fraction

> A share of the room, from 0 to 1.
Yerin bir payı, 0'dan 1'e.

### fixed

> So many points.
Verilen sayıda punto.

## PantrixPaneHandleColors

> The colours of the handle between two panes, where they are not the theme's.
İki panelin arasındaki tutamağın renkleri, temanınkiler olmadıkları yerde.

> Colours that set what they are given of `bar`, `hoveredBar` and `focusedBar`.
`bar`, `hoveredBar` ve `focusedBar`'dan verilenleri belirleyen renkler.

### bar

> The bar at rest: the theme's `textSecondary` at 40 %.
Dururken çubuk: temanın `textSecondary`'si, %40 ile.

### hoveredBar

> The bar under a pointer and while it is dragged: the theme's `textSecondary`.
Bir imlecin altında ve sürüklenirken çubuk: temanın `textSecondary`'si.

### focusedBar

> The bar while it has the keyboard's focus: the theme's `focusRing`.
Klavyenin odağı ondayken çubuk: temanın `focusRing`'i.

## PantrixFoldsReader

> Gives its content the folds that run through it, measured from its own corner.
İçeriğine, içinden geçen kat yerlerini kendi köşesinden ölçülmüş olarak verir.

### content

> Draws by the folds that run through it: none until its place is known.
İçinden geçen kat yerlerine göre çizer: yeri bilinene kadar hiçbiri yoktur.
