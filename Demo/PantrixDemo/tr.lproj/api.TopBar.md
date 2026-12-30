## PantrixTopBar

> The bar at the top of a screen: the screen's title, with a navigation icon before it and actions after it.
Bir ekranın üstündeki bar: ekranın başlığı, önünde bir gezinme ikonu, arkasında eylemler.

> Its fill runs behind the status bar. Given a `state` its title collapses as the content under it scrolls.
Dolgusu durum çubuğunun arkasına uzanır. `state` verilen bar'ın başlığı, altındaki içerik kaydıkça çöker.

> Makes the bar with something of the app's own in its title's place: a logo, a search that opens a command palette, a picker of the workspace.
Bar'ı, başlığının yerinde uygulamanın kendi içeriğiyle kurar: bir logo, bir komut paletini açan arama, bir çalışma alanı seçicisi.

> On the outer screen of an iPhone Duo a scaffold's bar hands its buttons over to the narrow column the system keeps for bars. The column has no room for a button's words: `EnvironmentValues.pantrixBarUpright` tells the buttons that they stand in it.
Bir iPhone Duo'nun dış ekranında bir scaffold'un çubuğu düğmelerini, sistemin çubuklar için ayırdığı dar sütuna bırakır. Sütunda bir düğmenin sözlerine yer yoktur: düğmelere orada durduklarını `EnvironmentValues.pantrixBarUpright` söyler.

### actions

> What stands after the title, side by side: icon buttons, the most used first.
Başlığın arkasında yan yana duran: ikon düğmeleri, en çok kullanılan başta.

### colors

> The bar's own colours, in place of the theme's.
Bar'ın kendi renkleri, temanınkilerin yerine.

### navigationIcon

> What stands before the title: a `PantrixBackButton`, or a button that opens a menu.
Başlığın önünde duran: bir `PantrixBackButton` ya da bir menüyü açan düğme.

### scrolled

> Whether a line is drawn along the bar's bottom edge, to part it from what is under it.
Bar'ın alt kenarına, onu altındakinden ayıran bir çizginin çizilip çizilmediği.

### style

> This bar's own changes to the theme's `PantrixTopBarStyle`.
Bu bar'ın, temanın `PantrixTopBarStyle`'ında yaptığı değişiklikler.

### tagKey

> The bar's automation key: it is `TopBar_<tagKey>`. Without one it has no tag.
Bar'ın otomasyon anahtarı: bar `TopBar_<tagKey>` olur. Anahtar verilmezse etiketi yoktur.

### title

> What stands in the title's place.
Başlığın yerinde duran.

> Makes the bar with the screen's name in it.
Bar'ı, içinde ekranın adıyla kurar.

### expandedTitleStyle

> What the large title of a collapsing bar is set in: the theme's `headline` unless given.
Çöken bir bar'ın büyük başlığının yazısı: verilmezse temanın `headline`'ı.

### scrolled

> Whether a line is drawn along the bar's bottom edge, to part it from what is scrolled under it.
Bar'ın alt kenarına, onu altından kayandan ayıran bir çizginin çizilip çizilmediği.

### state

> Gives the bar a collapsing title, by the scroll of content that carries `topBarScroll(_:)`. Nil is a bar of one height.
Bar'a, `topBarScroll(_:)` taşıyan içeriğin kaydırmasıyla çöken bir başlık verir. nil, tek yükseklikte bir bar'dır.

### subtitle

> A line under it in a smaller type, a count or a state, or nil for none.
Başlığın altında daha küçük yazılan bir satır, bir sayı ya da bir durum; yoksa nil.

### subtitleStyle

> What the subtitle is set in: the theme's `footnote` unless given.
Alt başlığın yazısı: verilmezse temanın `footnote`'u.

### tagKey

> The bar's automation key: it is `TopBar_<tagKey>`, and the large title of a collapsing one `TopBar_<tagKey>.Title_large`.
Bar'ın otomasyon anahtarı: bar `TopBar_<tagKey>`, çöken bir bar'ın büyük başlığı `TopBar_<tagKey>.Title_large` olur.

### title

> The screen's name, on one line.
Ekranın adı, tek satırda.

### titleStyle

> What the title is set in, in the row: the theme's `title` unless given.
Satırdaki başlığın yazısı: verilmezse temanın `title`'ı.

## PantrixBackButton

> A button that goes back to the screen before, for a `PantrixTopBar`'s navigation icon. A screen reader calls it "Back" in the theme's language.
Önceki ekrana dönen bir düğme, bir `PantrixTopBar`'ın gezinme ikonu için. Ekran okuyucu ona temanın dilinde "Geri" der.

### action

> Goes back to the screen before.
Önceki ekrana döner.

### tagKey

> The button's automation key: it is `IconButton_<tagKey>`. Without one it has no tag.
Düğmenin otomasyon anahtarı: düğme `IconButton_<tagKey>` olur. Anahtar verilmezse etiketi yoktur.

## PantrixTopBarState

> How far a `PantrixTopBar` with a collapsing title has collapsed, and the scroll that collapses it.
Çöken başlıklı bir `PantrixTopBar`'ın ne kadar çöktüğü ve onu çökerten kaydırma.

> A bar given a state holds its title in a large type in a band under its row, until the content scrolls the band away and the title stands in the row. The bar stands over the content, one above the other:
Durum verilen bir bar, başlığını satırının altındaki bir bantta büyük yazar; içerik bandı kaydırıp götürünce başlık satırda durur. Bar içeriğin üstünde durur, ikisi alt alta:

### collapsedFraction

> How far the bar is collapsed to begin with: 0, all open, unless told.
Bar'ın başlangıçta ne kadar çökmüş olduğu: başkası söylenmedikçe 0, tümüyle açık.

> 0 while the bar is all open, 1 once it has collapsed. Set to 0, as a screen that has just gone back to its top does, it opens the bar.
Bar tümüyle açıkken 0, çöktüğünde 1. 0 verilince bar açılır; başına yeni dönmüş bir ekran böyle yapar.

## View.topBarScroll

> Hands the scroll of the content this is on, a `ScrollView` or a `List`, to a top bar's state: the bar over it collapses as the content scrolls up, and opens again once the content is back at its top. The content leaves the room of the bar's band above its first line.
Üzerinde durduğu içeriğin, bir `ScrollView`'un ya da `List`'in, kaydırmasını bir üst bar'ın durumuna verir: üstündeki bar içerik yukarı kaydıkça çöker, içerik başına dönünce yeniden açılır. İçerik ilk satırının üstünde bar'ın bandının yerini açık bırakır.

### state

> The state the bar was given.
Bar'a verilen durum.

## PantrixTopBarTitleAlignment

> Where a `PantrixTopBar` puts its title.
Bir `PantrixTopBar`'ın başlığını nereye koyduğu.

### start

> At the start, after the navigation icon.
Başta, gezinme ikonundan sonra.

### center

> In the middle of the bar, whatever stands beside it, while it fits there: the navigation bar of iOS.
Yanında ne durursa dursun, sığdığı sürece bar'ın ortasında: iOS'un gezinme çubuğu.

## PantrixBackButtonIcon

> The icon a `PantrixBackButton` draws.
Bir `PantrixBackButton`'ın çizdiği ikon.

### arrow

> An arrow.
Bir ok.

### chevron

> A chevron: the back button of iOS.
Bir ok başı: iOS'un geri düğmesi.

## PantrixTopBarStyle

> `PantrixTopBar`'s geometry, and the icon `PantrixBackButton` draws.
`PantrixTopBar`'ın geometrisi ve `PantrixBackButton`'ın çizdiği ikon.

> A style that sets what it is given of `height`, `expandedHeight`, `horizontalPadding`, `titleInset`, `titleGap`, `titleAlignment` and `backIcon`.
Şunlardan verilenleri belirleyen bir stil: `height`, `expandedHeight`, `horizontalPadding`, `titleInset`, `titleGap`, `titleAlignment` ve `backIcon`.

### height

> How tall the bar is, under the status bar.
Bar'ın, durum çubuğunun altındaki yüksekliği.

### expandedHeight

> How tall a bar with a collapsing title is before it collapses: `height`, and under it the band that holds the title in a large type.
Çöken başlıklı bir bar'ın çökmeden önceki yüksekliği: `height` ve altında başlığı büyük yazıyla tutan bant.

### horizontalPadding

> The room between the bar's edges and the navigation icon and the actions.
Bar'ın kenarları ile gezinme ikonu ve eylemler arasındaki boşluk.

### titleInset

> How far the title stands from an edge of the bar that has nothing beside it.
Başlığın, yanında bir şey olmayan bir bar kenarından ne kadar uzakta durduğu.

### titleGap

> The room between the navigation icon and the title, and between the title and the actions.
Gezinme ikonu ile başlık ve başlık ile eylemler arasındaki boşluk.

### backIcon

> What a `PantrixBackButton` draws.
Bir `PantrixBackButton`'ın çizdiği.

## PantrixTopBarColors

> What a `PantrixTopBar` is painted with, for one that does not take the theme's colours: a colour that is set is used, and one that is left out stays the theme's.
Temanın renklerini almayan bir `PantrixTopBar`'ın boyandığı renkler: verilen renk kullanılır, verilmeyen temanınki kalır.

### container

> The bar's fill, which runs behind the status bar: the theme's `surface`.
Bar'ın durum çubuğunun arkasına uzanan dolgusu: temanın `surface`'ı.

### content

> The title, the subtitle, and the icons that give no colour of their own: the theme's `textPrimary`, with the subtitle in `textSecondary`, or what the theme pairs with a role's fill.
Başlık, alt başlık ve kendi rengini vermeyen ikonlar: temanın `textPrimary`'si, alt başlık `textSecondary`'siyle; ya da temanın bir rolün dolgusuyla eşleştirdiği renk.

### divider

> The line along the bar's bottom edge while content is scrolled under it: the theme's `divider`.
İçerik altından kaymışken bar'ın alt kenarındaki çizgi: temanın `divider`'ı.

## EnvironmentValues.pantrixBarUpright

> Whether a bar's navigation icon and actions stand one above another in the narrow column an iPhone Duo keeps for bars on its outer screen: there is no room for a button's words there, and it shows its icon alone.
Bir çubuğun gezinme ikonu ile eylemlerinin, bir iPhone Duo'nun dış ekranında çubuklar için ayırdığı dar sütunda üst üste durup durmadığı: orada bir düğmenin sözlerine yer yoktur, düğme yalnızca ikonunu gösterir.
