## PantrixEmptyState

> What a place shows while it has nothing to show: a list before its first item, a search that found nothing, a pane that waits for a document. It says what the place is for and what to do there, in the middle across.
Bir yerin gösterecek bir şeyi yokken gösterdiği: ilk öğesinden önceki bir liste, hiçbir şey bulamayan bir arama, bir belge bekleyen bir bölme. Yerin ne için olduğunu ve orada ne yapılacağını, genişliğin ortasında söyler.

### action

> What is done about it, under the words: the app's own button.
Bunun için ne yapılacağı, sözlerin altında: uygulamanın kendi düğmesi.

### colors

> Its own colours, in place of the theme's.
Kendi renkleri, temanınkilerin yerine.

### description

> What to do there, in a line or two, or nil for the title alone.
Orada ne yapılacağı, bir iki satırda; yalnızca başlık için nil.

### icon

> What the place holds when it is not empty, drawn over the title in a circle, or nil for none.
Yerin boş değilken neyi tuttuğu, başlığın üstünde bir dairede çizilir; yoksa nil.

### style

> This empty state's own changes to the theme's `PantrixEmptyStateStyle`.
Bu boş hâlin, temanın `PantrixEmptyStateStyle`'ında yaptığı değişiklikler.

### tagKey

> Its automation key: it is `EmptyState_<tagKey>`. Without one it has no tag.
Otomasyon anahtarı: boş hâl `EmptyState_<tagKey>` olur. Anahtar verilmezse etiketi yoktur.

### title

> What the place has none of, or what it waits for.
Yerin neyi olmadığı ya da neyi beklediği.

## PantrixEmptyStateStyle

> `PantrixEmptyState`'s geometry: what its icon stands on, the room round what it holds and between its parts, the type of its words and how wide they run.
`PantrixEmptyState`'in geometrisi: ikonunun üstünde durduğu şey, içindekilerin çevresindeki ve parçalarının arasındaki boşluk, sözlerinin yazısı ve ne kadar geniş aktıkları.

> A style that sets what it is given of `iconSize`, `iconContainerSize`, `padding`, `iconGap`, `textGap`, `actionGap`, `maxTextWidth`, `iconShape`, `titleRole`, `titleWeight`, `descriptionRole` and `descriptionWeight`.
Şunlardan verilenleri belirleyen bir stil: `iconSize`, `iconContainerSize`, `padding`, `iconGap`, `textGap`, `actionGap`, `maxTextWidth`, `iconShape`, `titleRole`, `titleWeight`, `descriptionRole` ve `descriptionWeight`.

### iconSize

> The icon's own size.
İkonun kendi boyutu.

### iconContainerSize

> The width and height of what the icon stands in the middle of.
İkonun ortasında durduğu şeyin genişliği ve yüksekliği.

### padding

> The room between the edge of what the empty state stands in and what it holds.
Boş hâlin içinde durduğu yerin kenarı ile içindekiler arasındaki boşluk.

### iconGap

> The room between the circle and the title.
Daire ile başlık arasındaki boşluk.

### textGap

> The room between the title and the description.
Başlık ile açıklama arasındaki boşluk.

### actionGap

> The room between the words and the action under them.
Sözler ile altlarındaki eylem arasındaki boşluk.

### maxTextWidth

> How wide the title and the description run at the most: a line that runs across a whole window is not read.
Başlığın ve açıklamanın en çok ne kadar geniş aktığı: bütün bir pencere boyunca akan bir satır okunmaz.

### iconShape

> The corners of what the icon stands in: a circle unless given.
İkonun içinde durduğu şeyin köşeleri: verilmezse bir daire.

### titleRole

> The role of the type scale the title is set in: `title`.
Başlığın yazıldığı yazı ölçeği rolü: `title`.

### titleWeight

> The title's weight: its role's own unless given.
Başlığın ağırlığı: verilmezse rolünün kendi ağırlığı.

### descriptionRole

> The role of the type scale the description is set in: `callout`.
Açıklamanın yazıldığı yazı ölçeği rolü: `callout`.

### descriptionWeight

> The description's weight: its role's own unless given.
Açıklamanın ağırlığı: verilmezse rolünün kendi ağırlığı.

## PantrixEmptyStateColors

> What a `PantrixEmptyState` is painted with, where it is not the theme's: a colour that is set is used, and one that is left out stays the theme's.
Bir `PantrixEmptyState`'in, temanınkiler olmadığı yerde boyandığı renkler: verilen renk kullanılır, verilmeyen temanınki kalır.

> Colours that set what they are given of `icon`, `iconContainer`, `title` and `description`.
`icon`, `iconContainer`, `title` ve `description` renklerinden verilenleri belirleyen renkler.

### icon

> The icon: the `onContainer` of the theme's neutral role.
İkon: temanın nötr rolünün `onContainer`'ı.

### iconContainer

> The circle behind the icon: the `container` of the theme's neutral role.
İkonun arkasındaki daire: temanın nötr rolünün `container`'ı.

### title

> The title: the theme's `textPrimary`.
Başlık: temanın `textPrimary`'si.

### description

> The description: the theme's `textSecondary`.
Açıklama: temanın `textSecondary`'si.
