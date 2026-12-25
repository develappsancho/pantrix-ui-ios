## PantrixBreadcrumb

> The trail of pages that leads to the one that is shown, each a link back but the last.
Ekrandaki sayfaya götüren sayfaların izi; sonuncusu dışında her biri geri dönen bir bağlantı.

> Where the trail is wider than its room the pages after the first go into a menu behind a "…", and names are cut short once only the first and the last are left.
İz yerinden genişse ilk sayfadan sonrakiler bir "…" düğmesinin arkasındaki menüye geçer; yalnızca ilk ve son sayfa kalınca da adlar kısaltılır.

### colors

> The trail's own colours, in place of the theme's.
İzin kendi renkleri, temanınkilerin yerine.

### items

> The pages, from the first to the one that is shown.
Sayfalar, ilkinden ekrandakine.

### maxItems

> The most pages the trail shows, two at the least.
İzin en çok kaç sayfa gösterdiği, en az iki.

### onSelect

> Goes to the page whose key it is given.
Anahtarı verilen sayfaya gider.

### style

> This trail's own changes to the theme's `PantrixBreadcrumbStyle`.
Bu izin, temanın `PantrixBreadcrumbStyle`'ında yaptığı değişiklikler.

### tagKey

> The trail's automation key: it is `Breadcrumb_<tagKey>`, its pages `Item_<key>` inside it and its "…" `More_pages`.
İzin otomasyon anahtarı: iz `Breadcrumb_<tagKey>`, onun içinde sayfaları `Item_<key>`, "…" düğmesi `More_pages` olur.

### textStyle

> What the names are set in: the theme's `label` unless given.
Adların yazısı: verilmezse temanın `label`'ı.

## PantrixBreadcrumbItem

> A page of a `PantrixBreadcrumb`'s trail.
Bir `PantrixBreadcrumb`'ın izindeki bir sayfa.

### icon

> What stands before the name, or nil for nothing.
Adın önünde duran; bir şey yoksa nil.

### iconOnly

> Whether the icon stands for the name.
İkonun adın yerine geçip geçmediği.

### key

> What names the page.
Sayfayı adlandıran.

### label

> The page's name.
Sayfanın adı.

### tagKey

> The page's automation key, where it is not `key`.
Sayfanın otomasyon anahtarı, `key`'den başkaysa.

### key

> What names the page, the same in every language and one to a trail.
Sayfayı adlandıran; her dilde aynıdır ve bir izde bir tanedir.

### iconOnly

> Whether the icon stands for the name, which a screen reader still says: the home page's house.
İkonun, ekran okuyucunun yine söylediği adın yerine geçip geçmediği: ana sayfanın evi gibi.

### tagKey

> The page's automation key, where it is not `key`: it is `Item_<tagKey>` inside the tag of a trail with a key.
Sayfanın otomasyon anahtarı, `key`'den başkaysa: sayfa, anahtarı olan bir izin etiketinin içinde `Item_<tagKey>` olur.

## PantrixBreadcrumbStyle

> `PantrixBreadcrumb`'s geometry.
`PantrixBreadcrumb`'ın geometrisi.

> A style that sets what it is given of `itemGap`, `separatorSize`, `iconSize`, `minHeight` and `separator`.
Şunlardan verilenleri belirleyen bir stil: `itemGap`, `separatorSize`, `iconSize`, `minHeight` ve `separator`.

### itemGap

> The room between a page and the mark beside it, and between a page's icon and its name.
Bir sayfa ile yanındaki işaret ve bir sayfanın ikonu ile adı arasındaki boşluk.

### separatorSize

> How large the mark between two pages is.
İki sayfa arasındaki işaretin ne kadar büyük olduğu.

### iconSize

> The size of a page's icon.
Bir sayfanın ikonunun boyutu.

### minHeight

> The least the trail is tall: what a finger needs unless given.
İzin en az yüksekliği: verilmezse bir parmağa gereken.

### separator

> What stands between two pages.
İki sayfa arasında duran.

## PantrixBreadcrumbSeparator

> What stands between two pages of a `PantrixBreadcrumb`.
Bir `PantrixBreadcrumb`'ın iki sayfası arasında duran.

### chevron

> A chevron that points on.
İleriyi gösteren bir ok başı.

### slash

> A slash.
Bir eğik çizgi.

## PantrixBreadcrumbColors

> What a `PantrixBreadcrumb` is painted with, for one that does not take the theme's colours: a colour that is set is used, and one that is left out stays the theme's.
Temanın renklerini almayan bir `PantrixBreadcrumb`'ın boyandığı renkler: verilen renk kullanılır, verilmeyen temanınki kalır.

> Colours that set what they are given of `link`, `current` and `separator`.
`link`, `current` ve `separator` renklerinden verilenleri belirleyen renkler.

### link

> The pages that lead here: the theme's `primary`, or on a fill what is written there.
Buraya götüren sayfalar: temanın `primary`'si ya da bir dolgunun üstünde orada yazılanın rengi.

### current

> The page that is shown: the theme's `textPrimary`, or on a fill what is written there.
Ekrandaki sayfa: temanın `textPrimary`'si ya da bir dolgunun üstünde orada yazılanın rengi.

### separator

> The marks between the pages: the theme's `textSecondary`, or on a fill what is written there.
Sayfaların arasındaki işaretler: temanın `textSecondary`'si ya da bir dolgunun üstünde orada yazılanın rengi.
