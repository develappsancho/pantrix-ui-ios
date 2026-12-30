## PantrixSidebar

> The column at the start of a wide window with all of the app's destinations, in groups and sections that open.
Geniş bir pencerenin başlangıç kenarında, uygulamanın bütün hedeflerini gruplar ve açılan bölümler hâlinde tutan sütun.

> Where the room beside it would be narrower than an expanded window the sidebar is a rail of icons, unless `adaptive` is false: a section of the rail shows its destinations in a card or in a column of its own. The room is that of the window, or of the `PantrixScaffold` or the pane the sidebar stands in. In a box of the app's own a `PantrixWindowFrame` says how large that is.
Yanında geniş bir pencere kadar yer kalmayacaksa sidebar ikonlardan bir raydır, `adaptive` false olmadıkça: rayın bir bölümü hedeflerini bir kartta ya da kendi sütununda gösterir. Bakılan yer pencereninkidir, ya da sidebar'ın içinde durduğu `PantrixScaffold`'un ya da panelinki. Uygulamanın kendi kutusunda o yerin ne kadar olduğunu bir `PantrixWindowFrame` söyler.

> The up and the down arrow of a keyboard take the focus from one row to the next, the ones that stay in view after the rest, and Home and End to the first and the last. None of them chooses a row.
Bir klavyenin yukarı ve aşağı oku odağı bir satırdan sonrakine taşır, hep görünen satırlar ötekilerin ardından gelir; Home ve End ilk ve son satıra götürür. Hiçbiri bir satırı seçmez.

### adaptive

> Whether it becomes a rail by itself where the room beside it would be too narrow.
Yanındaki yer çok dar kalacaksa kendiliğinden raya inip inmediği.

### collapsed

> Whether the sidebar is a rail of icons whatever its room.
Sidebar'ın, yeri ne kadar olursa olsun, ikonlardan bir ray olup olmadığı.

### colors

> The sidebar's own colours, in place of the theme's.
Sidebar'ın kendi renkleri, temanınkilerin yerine.

### flyout

> How a section of the rail shows its destinations.
Rayın bir bölümünün hedeflerini nasıl gösterdiği.

### footer

> What stands under them, given the same: who is signed in.
Onların altında duran; ona da aynısı verilir: oturum açan kişi.

### footerItems

> Destinations that stay in view under the rows, such as the settings. None of them is a section.
Satırların altında hep görünür kalan hedefler, ayarlar gibi. Hiçbiri bölüm değildir.

### groups

> The rows, in groups.
Satırlar, gruplar hâlinde.

### header

> What stands over the rows, given whether the sidebar is a rail: the app's name, a picker of the workspace. A line sets it off, unless the style's `headerDivider` says no.
Satırların üstünde duran; ona sidebar'ın ray olup olmadığı verilir: uygulamanın adı, bir çalışma alanı seçici. Stilin `headerDivider`'ı hayır demedikçe onu bir çizgi ayırır.

### style

> This sidebar's own changes to the theme's `PantrixSidebarStyle`.
Bu sidebar'ın, temanın `PantrixSidebarStyle`'ında yaptığı değişiklikler.

### tagKey

> The sidebar's automation key: it is `Sidebar_<tagKey>`, its destinations `Item_<key>` inside it and its sections `Section_<key>`.
Sidebar'ın otomasyon anahtarı: sidebar `Sidebar_<tagKey>`, içindeki hedefler `Item_<key>`, bölümler `Section_<key>` olur.

### textStyle

> What the rows are set in: the theme's `label` unless given.
Satırların yazı stili: verilmezse temanın `label`'ı.

### titleTextStyle

> What the groups' titles are set in: the theme's `caption` in bold unless given.
Grup başlıklarının yazı stili: verilmezse temanın `caption`'ı, kalın.

## PantrixSidebarGroup

> Rows of a `PantrixSidebar` that belong together, under a title or past a line.
Bir `PantrixSidebar`'ın birbirine ait satırları, bir başlığın altında ya da bir çizginin ardında.

### items

> The rows, in order.
Satırlar, sırasıyla.

### title

> What the group is called, or nil for a line in its place.
Grubun adı; yerinde bir çizgi olması için nil.

> Makes a group with no title.
Başlığı olmayan bir grup oluşturur.

## PantrixSidebarItem

> A row of a `PantrixSidebar`: a destination, or a section that opens its own destinations.
Bir `PantrixSidebar`'ın satırı: bir hedef ya da kendi hedeflerini açan bir bölüm.

### badge

> A count or a dot at the row's end, or nil for none.
Satırın sonunda bir sayı ya da nokta; olmayacaksa nil.

### children

> The destinations a section opens.
Bir bölümün açtığı hedefler.

### detail

> A word at the row's end in a section's own card or column.
Satırın sonunda, bir bölümün kendi kartında ya da sütununda yazan bir söz.

### enabled

> Whether the row can be pressed.
Satıra basılıp basılamadığı.

### label

> The row's name.
Satırın adı.

### key

> What names the row, the same in every language and one to a sidebar.
Satırı adlandıran değer: her dilde aynıdır ve bir sidebar'da tektir.

### icon

> Its icon, or nil for none. A rail stands the name's first letter in its place.
Satırın ikonu; olmayacaksa nil. Ray onun yerine adın baş harfini koyar.

### children

> The destinations a section opens. A row with none is a destination itself.
Bir bölümün açtığı hedefler. Hiç hedefi olmayan satırın kendisi bir hedeftir.

### detail

> A word at the row's end in a section's own card or column: how many there are.
Satırın sonunda, bir bölümün kendi kartında ya da sütununda yazan bir söz: kaç tane olduğu.

### tagKey

> The row's automation key, where it is not `key`: a destination is `Item_<tagKey>` and a section `Section_<tagKey>`, inside the tag of a sidebar that has a key.
Satırın otomasyon anahtarı, `key`'den başkaysa: anahtarı olan bir sidebar'ın etiketinin içinde bir hedef `Item_<tagKey>`, bir bölüm `Section_<tagKey>` olur.

## PantrixSidebarFlyout

> How a section of a sidebar that is a rail shows its destinations.
Ray olan bir sidebar'ın bir bölümünün hedeflerini nasıl gösterdiği.

### popup

> In a card beside the rail, over the page: while a pointer rests on the section, or from a press on until it is closed.
Rayın yanında, sayfanın üstünde duran bir kartta: bir işaretçi bölümün üstünde durdukça, ya da basıldıktan sonra kapatılana kadar.

### panel

> In a column of its own beside the rail, which moves the page.
Rayın yanında, sayfayı iten kendi sütununda.

## PantrixSidebarStyle

> `PantrixSidebar`'s geometry: how wide it is as a column and as a rail, its rows, and the marks it draws.
`PantrixSidebar`'ın geometrisi: sütun ve ray olarak genişliği, satırları ve çizdiği işaretler.

> A style that sets what it is given of `width`, `collapsedWidth`, `rowHeight`, `childRowHeight`, `shape`, `horizontalPadding`, `iconSize`, `collapsedIconSize`, `iconGap`, `childIndent`, `guideWidth`, `markerSize`, `columnMarker` and `headerDivider`.
Şunlardan verilenleri belirleyen bir stil: `width`, `collapsedWidth`, `rowHeight`, `childRowHeight`, `shape`, `horizontalPadding`, `iconSize`, `collapsedIconSize`, `iconGap`, `childIndent`, `guideWidth`, `markerSize`, `columnMarker` ve `headerDivider`.

### width

> How wide the sidebar is.
Sidebar'ın genişliği.

### collapsedWidth

> How wide it is as a rail.
Ray olarak genişliği.

### childRowHeight

> The least a row inside a section is tall.
Bir bölümün içindeki satırın en az yüksekliği.

### shape

> A row's corners.
Bir satırın köşeleri.

### horizontalPadding

> The room beside a row, and inside it before what it holds.
Bir satırın yanındaki ve kendi kenarıyla içindekiler arasındaki boşluk.

### iconSize

> The size of a row's icon.
Bir satırın ikonunun boyutu.

### collapsedIconSize

> The size of a rail's icon.
Raydaki bir ikonun boyutu.

### iconGap

> The room between a row's icon and its name.
Bir satırın ikonuyla adının arasındaki boşluk.

### childIndent

> How far a row inside a section stands in.
Bir bölümün içindeki satırın ne kadar içeride durduğu.

### guideWidth

> How thick the line is that ties a section's rows to it. Nought draws none.
Bir bölümün satırlarını ona bağlayan çizginin kalınlığı. Sıfır verilirse çizgi çizilmez.

### markerSize

> How thick the bar is that marks the current row at the sidebar's edge.
Bulunulan satırı sidebar'ın kenarında işaretleyen çubuğun kalınlığı.

### columnMarker

> Whether the column marks the current row with that bar as the rail does.
Sütunun da bulunulan satırı, ray gibi o çubukla işaretleyip işaretlemediği.

### headerDivider

> Whether a line parts the header from the rows under it, on the column and on the rail: it does unless this says no. The lines over the pinned rows and the footer are not told by it.
Üstteki alanı altındaki satırlardan, sütunda da rayda da bir çizginin ayırıp ayırmadığı: bu hayır demedikçe ayırır. Sabit satırların ve alttaki alanın üstündeki çizgilere karışmaz.

## PantrixSidebarColors

> What a `PantrixSidebar` is painted with, for one that does not take the theme's colours: a colour that is set is used, and one that is left out stays the theme's.
Temanın renklerini almayan bir `PantrixSidebar`'ın boyandığı renkler: verilen renk kullanılır, verilmeyen temanınki kalır.

> Colours that set what they are given of `container`, `content`, `selectedContainer`, `selectedContent`, `divider` and `marker`.
Şunlardan verilenleri belirleyen renkler: `container`, `content`, `selectedContainer`, `selectedContent`, `divider` ve `marker`.

### container

> The sidebar's fill: the theme's `surface`.
Sidebar'ın dolgusu: temanın `surface`'ı.

### content

> A section's name: the theme's `textPrimary`. On a fill of the caller's the other rows are drawn in it too.
Bir bölümün adı: temanın `textPrimary`'si. Çağıranın verdiği bir dolguda öteki satırlar da bu renkle çizilir.

### selectedContainer

> The fill of the current row: the primary role's `container`.
Bulunulan satırın dolgusu: birincil rolün `container`'ı.

### selectedContent

> What is written on it: the primary role's `onContainer`.
Onun üstüne yazılan: birincil rolün `onContainer`'ı.

### divider

> The lines: the theme's `divider`.
Çizgiler: temanın `divider`'ı.

### marker

> The bar that marks the current row at the edge: the primary role's `color`.
Bulunulan satırı kenarda işaretleyen çubuk: birincil rolün `color`'ı.
