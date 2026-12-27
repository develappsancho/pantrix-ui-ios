## PantrixNavigationBar

> The bar along the bottom of a window as narrow as a phone, with three to five of the app's main destinations.
Telefon kadar dar bir pencerenin alt kenarındaki bar; uygulamanın ana hedeflerinden üç ile beşini tutar.

> Its fill runs behind the home indicator. Choosing the destination that is shown asks for it again, which is where an app goes back to that destination's top.
Dolgusu ana ekran çizgisinin arkasına uzanır. Bulunulan hedefi seçmek onu bir kez daha ister; bir uygulama orada o hedefin başına döner.

> The arrows of a keyboard take the focus from one destination to the next, and Home and End to the first and the last. None of them chooses one.
Klavyenin okları odağı bir hedeften ötekine, Home ve End ilk ve son hedefe taşır. Hiçbiri bir hedefi seçmez.

### items

> The destinations, in order.
Hedefler, sırayla.

### labelStyle

> What the names are set in: the theme's `footnote` unless given.
Adların yazısı: verilmezse temanın `footnote`'u.

### labels

> Which destinations write their name under their icon: along the bottom every one and upright none, unless given. A name that is not written is in a tooltip.
Hangi hedeflerin adını ikonunun altına yazdığı: verilmezse alt kenarda hepsi, dik dururken hiçbiri. Yazılmayan bir ad tooltip'te görünür.

### orientation

> Which way the bar runs.
Bar'ın hangi yöne uzandığı.

### selected

> The key of the destination that is shown, or nil while none of them is.
Bulunulan hedefin anahtarı; hiçbirinde değilken nil.

### style

> This bar's own changes to the theme's `PantrixNavigationBarStyle`.
Bu bar'ın, temanın `PantrixNavigationBarStyle`'ında yaptığı değişiklikler.

### tagKey

> The bar's automation key: it is `NavigationBar_<tagKey>`, and its destinations `Item_<key>` inside it.
Bar'ın otomasyon anahtarı: bar `NavigationBar_<tagKey>`, içindeki hedefler `Item_<key>` olur.

> Makes a bar one of whose destinations is always shown.
Hedeflerinden birinde her zaman bulunulan bir bar kurar.

### labels

> Which destinations write their name under their icon.
Hangi hedeflerin adını ikonunun altına yazdığı.

### selected

> The key of the destination that is shown.
Bulunulan hedefin anahtarı.

## PantrixNavigationItem

> A destination of a bar or a rail: where it leads, and how it is shown.
Bir bar'ın ya da rayın bir hedefi: nereye götürdüğü ve nasıl gösterildiği.

### badge

> A count or a dot on the icon, or nil for none.
İkonun üstünde bir sayı ya da bir nokta; yoksa nil.

### enabled

> Whether it can be chosen.
Seçilip seçilemeyeceği.

### icon

> Its icon.
İkonu.

### key

> What the bar's `selected` holds for this destination.
Bar'ın `selected`'ının bu hedef için tuttuğu.

### label

> The destination's name.
Hedefin adı.

### selectedIcon

> Its icon while it is shown, or nil for the same one.
Bulunulan hedefken ikonu; aynısı için nil.

### key

> What the bar's `selected` holds for this destination, the same in every language.
Bar'ın `selected`'ının bu hedef için tuttuğu; her dilde aynıdır.

### tagKey

> Its automation key, where it is not `key`: it is `Item_<tagKey>` inside the tag of a bar that has a key.
Otomasyon anahtarı, `key`'den başkaysa: hedef, anahtarı olan bir bar'ın etiketinin içinde `Item_<tagKey>` olur.

## PantrixNavigationIndicator

> How a bar or a rail marks the destination that is shown.
Bir bar'ın ya da rayın bulunulan hedefi nasıl işaretlediği.

### pill

> A pill behind the destination's icon.
Hedefin ikonunun arkasında bir hap.

### none

> Nothing but its colour.
Renginden başka hiçbir şey.

### underline

> A short line under its label, and its colour.
Etiketinin altında kısa bir çizgi ve rengi.

## PantrixNavigationBarStyle

> `PantrixNavigationBar`'s geometry, and how it marks the destination that is shown.
`PantrixNavigationBar`'ın geometrisi ve bulunulan hedefi nasıl işaretlediği.

> A style that sets what it is given of `height`, `indicatorWidth`, `indicatorHeight`, `iconSize`, `labelGap`, `indicator`, `divider`, `uprightIndicatorWidth`, `underlineWidth` and `underlineThickness`.
Şunlardan verilenleri belirleyen bir stil: `height`, `indicatorWidth`, `indicatorHeight`, `iconSize`, `labelGap`, `indicator`, `divider`, `uprightIndicatorWidth`, `underlineWidth` ve `underlineThickness`.

### height

> How tall the bar is, over the home indicator.
Bar'ın, ana ekran çizgisinin üstündeki yüksekliği.

### indicatorWidth

> How wide the pill behind an icon is.
Bir ikonun arkasındaki hapın genişliği.

### indicatorHeight

> How tall the pill is.
Hapın yüksekliği.

### iconSize

> The size of a destination's icon.
Bir hedefin ikonunun boyutu.

### labelGap

> The room between the pill and the label.
Hap ile etiket arasındaki boşluk.

### indicator

> What marks the destination that is shown.
Bulunulan hedefi işaretleyen.

### divider

> Whether a hairline parts the bar from what is over it.
Bar'ı üstündekinden ince bir çizginin ayırıp ayırmadığı.

### uprightIndicatorWidth

> How wide the pill is in a bar that stands upright.
Dik duran bir bar'da hapın genişliği.

### underlineWidth

> How long the line under a label is, where that is the mark: 24 points unless given.
İşaret oysa, bir etiketin altındaki çizginin uzunluğu: verilmezse 24 punto.

### underlineThickness

> How thick that line is: 3 points unless given.
O çizginin kalınlığı: verilmezse 3 punto.

## PantrixNavigationBarOrientation

> Which way a `PantrixNavigationBar` runs.
Bir `PantrixNavigationBar`'ın hangi yöne uzandığı.

### horizontal

> Along the bottom of the window.
Pencerenin alt kenarı boyunca.

### vertical

> Upright, as a capsule in the column a folding iPhone's outer screen keeps for bars.
Dik, katlanan bir iPhone'un dış ekranının bar'lar için ayırdığı sütunda bir kapsül olarak.

## PantrixNavigationLabels

> Which destinations of a navigation bar or a rail write their name under their icon.
Bir navigation bar'ın ya da rayın hangi hedeflerinin adını ikonunun altına yazdığı.

> A destination that does not write its name is still called by it: a screen reader says it, and a tooltip shows it while a pointer rests on the icon and after a long press.
Adını yazmayan bir hedef yine onunla anılır: ekran okuyucu onu söyler, işaretçi ikonun üstünde beklerken ve uzun basıştan sonra da bir tooltip gösterir.

### always

> Every destination writes its name: what a bar along the bottom and a rail do unless told otherwise.
Her hedef adını yazar: başkası söylenmedikçe alt kenardaki bir bar'ın ve bir rayın yaptığı.

### selected

> Only the destination that is shown writes its name, which comes in as its icon moves up to make room for it. Every destination keeps the room of a name, so that nothing beside them moves.
Yalnızca bulunulan hedef adını yazar; ikonu ona yer açmak için yukarı çıkarken ad belirir. Her hedef bir adın yerini korur, böylece yanlarındaki hiçbir şey kımıldamaz.

### never

> No destination writes its name: the icons alone, as an upright bar has them unless told otherwise.
Hiçbir hedef adını yazmaz: yalnızca ikonlar, başkası söylenmedikçe dik bir bar'da olduğu gibi.

## PantrixNavigationColors

> What a `PantrixNavigationBar` or a `PantrixNavigationRail` is painted with, for one that does not take the theme's colours: a colour that is set is used, and one that is left out stays the theme's.
Temanın renklerini almayan bir `PantrixNavigationBar`'ın ya da `PantrixNavigationRail`'in boyandığı renkler: verilen renk kullanılır, verilmeyen temanınki kalır.

> Colours that set what they are given of `container`, `content`, `selectedContainer`, `selectedContent`, `selectedTint` and `divider`.
`container`, `content`, `selectedContainer`, `selectedContent`, `selectedTint` ve `divider` renklerinden verilenleri belirleyen renkler.

### container

> The bar's fill: the theme's `surface`.
Bar'ın dolgusu: temanın `surface`'ı.

### content

> The label of the current destination, under its pill: the theme's `textPrimary`. Given, the other destinations are drawn in it too.
Bulunulan hedefin hapın altındaki etiketi: temanın `textPrimary`'si. Verilirse öteki hedefler de bu renkte çizilir.

### selectedContainer

> The pill behind the current destination's icon: the primary role's `container`.
Bulunulan hedefin ikonunun arkasındaki hap: birincil rolün `container`'ı.

### selectedContent

> The current destination's icon on the pill, and its label where a rail's pill goes round that too: the primary role's `onContainer`.
Bulunulan hedefin hapın üstündeki ikonu, bir rayın hapı etiketi de sarıyorsa etiketi: birincil rolün `onContainer`'ı.

### selectedTint

> The current destination where there is no pill: the primary role's `color`.
Hapın olmadığı yerde bulunulan hedef: birincil rolün `color`'ı.

### divider

> The line at the bar's edge: the theme's `divider`.
Bar'ın kenarındaki çizgi: temanın `divider`'ı.
