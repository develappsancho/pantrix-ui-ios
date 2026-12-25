## PantrixPageScaffold

> A page of an app: its title with the way back and the page's actions, and what it holds under them.
Bir uygulamanın bir sayfası: geri dönüş yolu ve sayfanın eylemleriyle birlikte başlığı, altında gösterdikleri.

> The title stands in a bar at the top, or over the content where `titlePlacement` says so. Actions there is no room for go into a menu, the last given first. The page scrolls what it holds and keeps the theme's margins round it; with `scroll` as `.none` it stands still, for a list or a table that scrolls by itself. For many rows there is `PantrixLazyPageScaffold`.
Başlık üstteki bir bar'da ya da `titlePlacement` öyle diyorsa içeriğin üstünde durur. Yeri olmayan eylemler, son verilenden başlayarak bir menüye geçer. Sayfa gösterdiklerini kaydırır ve çevrelerinde temanın kenar boşluklarını bırakır; `scroll` `.none` iken sabit durur: kendisi kayan bir liste ya da tablo için. Çok satır için `PantrixLazyPageScaffold` vardır.

### actions

> What can be done on the page, the most important first.
Sayfada yapılabilenler, en önemlisi başta.

### colors

> The page's own colours, in place of the theme's.
Sayfanın kendi renkleri, temanınkilerin yerine.

### content

> What the page holds.
Sayfanın gösterdikleri.

### header

> What stands over the content and scrolls with it.
İçeriğin üstünde duran ve onunla kayan.

### heading

> What stands in the content in place of the title and its line.
Başlığın ve altındaki satırın yerinde, içerikte duran.

### largeTitle

> Whether a title in the bar is in a large type under it until the page scrolls.
Bar'daki bir başlığın, sayfa kayana kadar bar'ın altında büyük yazılıp yazılmadığı.

### onAction

> Runs the action whose key it is given.
Anahtarı verilen eylemi çalıştırır.

### onBack

> Goes back, or nil for a page with no way back. In a `NavigationStack` whose own bar is hidden a swipe from the edge goes back from a page that has it, without asking it: see `swipeBackDisabled(_:)`.
Geri döner; geri dönüş yolu olmayan bir sayfa için nil. Kendi bar'ı gizlenmiş bir `NavigationStack`'te, bu verilen bir sayfadan kenardan kaydırarak da dönülür ve kaydırma buna sormaz: `swipeBackDisabled(_:)`'a bak.

### overline

> What stands over the title in the content: a `PantrixBreadcrumb`.
İçerikteki başlığın üstünde duran: bir `PantrixBreadcrumb`.

### scroll

> Whether the page scrolls it.
Sayfanın içeriği kaydırıp kaydırmadığı.

### stickyHeader

> What stands under the bar and stays as the page scrolls: a search field, a row of tabs.
Bar'ın altında duran ve sayfa kayarken orada kalan: bir arama alanı, bir sekme satırı.

### style

> This page's own changes to the theme's `PantrixPageScaffoldStyle`.
Bu sayfanın, temanın `PantrixPageScaffoldStyle`'ında yaptığı değişiklikler.

### subtitle

> A line under it, or nil for none.
Başlığın altında bir satır; yoksa nil.

### subtitleStyle

> What the line under that title is set in: the theme's `body` unless given.
O başlığın altındaki satırın yazısı: verilmezse temanın `body`'si.

### tagKey

> The page's automation key: it is `PageScaffold_<tagKey>`, its actions `Action_<key>` inside it, and what the page holds is tagged after it.
Sayfanın otomasyon anahtarı: sayfa `PageScaffold_<tagKey>`, onun içinde eylemleri `Action_<key>` olur; sayfanın gösterdikleri de onun ardından etiketlenir.

### title

> The page's name, which a screen reader says as the page comes.
Sayfanın adı; sayfa gelirken ekran okuyucu onu söyler.

### titlePlacement

> Where the title stands.
Başlığın nerede durduğu.

### titleStyle

> What a title over the content is set in: the theme's `headline` unless given.
İçeriğin üstündeki bir başlığın yazısı: verilmezse temanın `headline`'ı.

### trailing

> What stands after the actions.
Eylemlerin ardında duran.

### width

> How wide what the page holds is.
Sayfanın gösterdiklerinin ne kadar geniş olduğu.

## PantrixLazyPageScaffold

> A `PantrixPageScaffold` that makes its rows only as they come into view, for a page of many.
Satırlarını ancak göründükçe kuran bir `PantrixPageScaffold`, çok satırlı bir sayfa için.

### content

> The page's rows.
Sayfanın satırları.

### header

> What stands over the rows and scrolls with them.
Satırların üstünde duran ve onlarla kayan.

### overline

> What stands over the title in the content.
İçerikteki başlığın üstünde duran.

### pinnedViews

> Which headers and footers of the content's sections stay in view as their rows scroll.
İçeriğin bölümlerinin hangi başlıklarının ve altlıklarının, satırları kayarken görünür kaldığı.

### spacing

> The room between two rows.
İki satır arasındaki boşluk.

### stickyHeader

> What stands under the bar and stays as the page scrolls.
Bar'ın altında duran ve sayfa kayarken orada kalan.

## PantrixPageAction

> An action of a `PantrixPageScaffold`: a button in its bar, or a row of the bar's menu where there is no room for it.
Bir `PantrixPageScaffold`'un bir eylemi: bar'ında bir düğme ya da orada yeri yoksa bar'ın menüsünde bir satır.

### destructive

> Whether it takes something away.
Bir şeyi kaldırıp kaldırmadığı.

### enabled

> Whether it can be pressed.
Basılıp basılamayacağı.

### icon

> Its icon, or nil for none.
İkonu; yoksa nil.

### key

> What names the action.
Eylemi adlandıran.

### label

> Its name.
Adı.

### primary

> Whether it is what the page is for.
Sayfanın asıl bunun için olup olmadığı.

### tagKey

> The action's automation key, where it is not `key`.
Eylemin otomasyon anahtarı, `key`'den başkaysa.

### key

> What names the action, the same in every language and one to a page.
Eylemi adlandıran; her dilde aynıdır ve bir sayfada bir tanedir.

### label

> The action's name: a button's words, a row's in the menu, and what a screen reader says of an icon.
Eylemin adı: bir düğmenin sözleri, menüdeki satırın sözleri ve ekran okuyucunun bir ikon için söylediği.

### icon

> The action's icon. In a bar as narrow as a phone's an action is its icon alone, and one without an icon stands in the menu.
Eylemin ikonu. Telefonunki kadar dar bir bar'da bir eylem yalnız ikonudur; ikonu olmayan menüde durur.

### primary

> Whether it is what the page is for, and filled where it is written out.
Sayfanın asıl bunun için olup olmadığı; öyleyse sözleriyle yazıldığı yerde dolu çizilir.

### destructive

> Whether it takes something away, and is drawn in the destructive colours.
Bir şeyi kaldırıp kaldırmadığı; öyleyse silme renklerinde çizilir.

### tagKey

> The action's automation key, where it is not `key`: it is `Action_<tagKey>` inside the tag of a page that has a key.
Eylemin otomasyon anahtarı, `key`'den başkaysa: eylem, anahtarı olan bir sayfanın etiketinin içinde `Action_<tagKey>` olur.

## PantrixPageTitlePlacement

> Where a page's title stands.
Bir sayfanın başlığının nerede durduğu.

### bar

> In a bar at its top.
Üstündeki bir bar'da.

### adaptive

> In a bar, and in a page as wide as an expanded window over what it holds.
Bir bar'da; expanded bir pencere kadar geniş bir sayfada ise gösterdiklerinin üstünde.

### content

> Over what the page holds, which it scrolls with.
Sayfanın gösterdiklerinin üstünde; onlarla birlikte kayar.

## PantrixPageWidth

> How wide what a page holds is.
Bir sayfanın gösterdiklerinin ne kadar geniş olduğu.

### content

> As wide as the theme's content width at the most, at the page's leading edge.
En çok temanın içerik genişliği kadar, sayfanın başlangıç kenarında.

### full

> As wide as the page.
Sayfa kadar geniş.

### centered

> As wide as the theme's content width at the most, in the page's middle.
En çok temanın içerik genişliği kadar, sayfanın ortasında.

## PantrixPageScroll

> Whether a page scrolls what it holds.
Bir sayfanın gösterdiklerini kaydırıp kaydırmadığı.

### page

> The page scrolls.
Sayfa kayar.

### none

> The page stands still, and what it holds is as tall as the room: a list or a table that scrolls by itself, which runs to the page's edges and keeps the page's margins round what it shows.
Sayfa sabit durur ve gösterdiği, yer kadar yüksektir: kendisi kayan, sayfanın kenarlarına uzanan ve gösterdiklerinin çevresinde sayfanın kenar boşluklarını bırakan bir liste ya da tablo.

## PantrixPageScaffoldStyle

> `PantrixPageScaffold`'s geometry: the room around what a page holds and between its parts.
`PantrixPageScaffold`'un geometrisi: bir sayfanın gösterdiklerinin çevresindeki ve parçalarının arasındaki boşluk.

> The room at the page's sides is the theme's page margin, which grows with the window, unless `horizontalPadding` sets one: the bar's title starts where the content does.
Sayfanın yanlarındaki boşluk, `horizontalPadding` bir tane vermedikçe temanın pencereyle büyüyen sayfa kenar boşluğudur: bar'ın başlığı içeriğin başladığı yerden başlar.

> A style that sets what it is given of `horizontalPadding`, `verticalPadding`, `sectionGap`, `actionGap`, `topBar`, `headingGap`, `subtitleMaxWidth`, `headingActionsAlignment` and `maxContentWidth`.
Şunlardan verilenleri belirleyen bir stil: `horizontalPadding`, `verticalPadding`, `sectionGap`, `actionGap`, `topBar`, `headingGap`, `subtitleMaxWidth`, `headingActionsAlignment` ve `maxContentWidth`.

### horizontalPadding

> The room between the page's sides and what it holds: the theme's page margin unless given.
Sayfanın yanları ile gösterdikleri arasındaki boşluk: verilmezse temanın sayfa kenar boşluğu.

### verticalPadding

> The room above what the page holds and below it.
Sayfanın gösterdiklerinin üstündeki ve altındaki boşluk.

### sectionGap

> The room between the page's title, its header and its content.
Sayfanın başlığı, üst kısmı ve içeriği arasındaki boşluk.

### actionGap

> The room between two actions.
İki eylem arasındaki boşluk.

### topBar

> The page's bar's own geometry, over the theme's.
Sayfanın bar'ının kendi geometrisi, temanınkinin üstünde.

### headingGap

> The room between a title in the page's content and the line under it: none unless given.
Sayfanın içeriğindeki bir başlık ile altındaki satır arasındaki boşluk: verilmezse hiç.

### subtitleMaxWidth

> The widest the line under that title is: as wide as there is room for unless given.
O başlığın altındaki satırın en geniş hâli: verilmezse yeri kadar geniş.

### headingActionsAlignment

> Where the actions after that title stand against its lines: in their middle unless given.
O başlıktan sonraki eylemlerin, başlığın satırlarına göre nerede durduğu: verilmezse ortalarında.

### maxContentWidth

> The widest a page that is not `full` is: the theme's content width unless given.
`full` olmayan bir sayfanın en geniş hâli: verilmezse temanın içerik genişliği.

## PantrixPageScaffoldColors

> What a `PantrixPageScaffold` is painted with, for one that does not take the theme's colours.
Temanın renklerini almayan bir `PantrixPageScaffold`'un boyandığı renkler.

> Colours that set `head`, where they are given one.
Verilmişse `head`'i belirleyen renkler.

### head

> The fill behind what stands over the content of a page that does not scroll, and behind a header that stays: the theme's `background`.
Kaymayan bir sayfanın içeriğinin üstünde duranın ve yerinde kalan bir üst kısmın arkasındaki dolgu: temanın `background`'u.

## View.swipeBackDisabled

> Keeps the pages in the view from being left with a swipe from the edge, which a `PantrixPageScaffold` that is given `onBack` goes back with in a navigation stack.
Görünümdeki sayfalardan kenardan kaydırarak çıkılmasını engeller; `onBack` verilen bir `PantrixPageScaffold`'dan bir gezinme yığınında böyle geri dönülür.

> The swipe is the stack's own, and `onBack` does not hear of it: this is for a page that asks something first, as a form with changes that are not saved does.
Kaydırma yığınındır ve `onBack` onu duymaz: bu, önce bir şey soran bir sayfa içindir, kaydedilmemiş değişiklikleri olan bir form gibi.

### isDisabled

> Whether the swipe is kept from the pages. One that is around another says so for both.
Kaydırmanın sayfalarda engellenip engellenmediği. Bir başkasının çevresinde duran, ikisi için de belirler.
