## PantrixMenu

> A list of actions for one thing, in a panel beside it: what a "more" button opens, or the actions of a row.
Bir öğenin eylemlerini, yanındaki bir panelde listeler: bir "daha fazla" düğmesinin açtığı liste ya da bir satırın eylemleri.

> In a window as narrow as a phone the menu is a sheet from the bottom edge unless `presentation` says otherwise. The panel stands on `side` of its anchor while the window has room for it there and on the opposite side otherwise. It is as wide as its widest row, between the style's narrowest and widest, and scrolls where it has more rows than fit. A press outside it, Escape and choosing a row close it.
Telefon kadar dar bir pencerede menü, `presentation` başka bir şey söylemedikçe alt kenardan gelen bir sheet'tir. Panel, pencerede yer oldukça çapasının `side` ile verilen yanında, yer yoksa karşı yanda durur. En geniş satırı kadar geniştir, stilin en az ve en çok genişliği arasında; sığmayan satırlar olunca kayar. Dışına basmak, Escape ve bir satır seçmek onu kapatır.

### alignment

> How the panel lines up with the anchor along that side.
Panelin o yan boyunca çapayla nasıl hizalandığı.

### anchor

> What the menu belongs to: usually the button that opens it.
Menünün ait olduğu şey: çoğunlukla onu açan düğme.

### colors

> The menu's own colours, in place of the theme's.
Menünün kendi renkleri, temanınkilerin yerine.

### content

> The rows, with a `PantrixDivider` between groups of them.
Satırlar, gruplarının arasında birer `PantrixDivider` ile.

### presentation

> How the menu is shown: a sheet in a narrow window and a panel beside its anchor in a wider one, or always the one or the other.
Menünün nasıl gösterildiği: dar bir pencerede sheet, daha genişinde çapasının yanında bir panel; ya da her zaman ikisinden biri.

### side

> The side of the anchor the panel prefers.
Panelin çapanın hangi yanını tercih ettiği.

### style

> This menu's own changes to the theme's `PantrixMenuStyle`, which its rows are drawn with too.
Bu menünün, temanın `PantrixMenuStyle`'ında yaptığı değişiklikler; satırları da bununla çizilir.

### tagKey

> The menu's automation key: it is `Menu_<tagKey>`, and its rows are named inside it: `Menu_<tagKey>.MenuItem_<the row's key>`. Without one it has no tag.
Menünün otomasyon anahtarı: menü `Menu_<tagKey>` olur ve satırları onun içinde adlandırılır: `Menu_<tagKey>.MenuItem_<the row's key>`. Anahtar verilmezse etiketi yoktur.

### title

> What the menu's rows are for: a line over them in the panel, and the sheet's title. A screen reader says it as the menu opens. Nil for none.
Menünün satırlarının ne için olduğu: panelde onların üstünde bir satır, sheet'te başlık. Menü açılırken ekran okuyucu onu söyler. Olmayacaksa nil.

### titleTrailing

> What stands at the end of the title's line: how many there are of what the rows choose from.
Başlığın satırının sonunda duran: satırların arasından seçtiği şeyin kaç tane olduğu.

### visible

> Whether the menu is shown. It is set to false as the person closes it, as a row is chosen, and as the anchor is scrolled out of view.
Menünün gösterilip gösterilmediği. Kullanıcı kapatınca, bir satır seçilince ve çapa kaydırılıp görünmez olunca false yapılır.

## PantrixMenuItem

> One action in a `PantrixMenu`: a label, with an icon before it and a shortcut after it where it has them. Among rows that each choose one thing, a language or an order, the one in effect is `selected`, with a check at its end.
Bir `PantrixMenu`'nün tek bir eylemi: bir etiket, varsa önünde bir simge ve sonunda bir kısayol. Her biri tek bir şey seçen satırlar arasında, bir dil ya da bir sıra, geçerli olan `selected`'dır ve sonunda bir onay işareti durur.

### closes

> Whether choosing the row closes the menu. One that opens a part of the menu in its place keeps it open.
Satırı seçmenin menüyü kapatıp kapatmadığı. Menünün bir bölümünü onun yerinde açan bir satır menüyü açık tutar.

### destructive

> Whether the action deletes, or cannot be undone: the row is drawn in the menu's destructive colour.
Eylemin sildiği ya da geri alınamadığı: satır menünün silme renginde çizilir.

### leading

> What leads the row in place of an icon: a workspace's logo, a person's face.
Satırın başında, simgenin yerine duran: bir çalışma alanının logosu, bir kişinin yüzü.

### shortcut

> The keys that do the same thing, such as `⌘K`, after the label. It is shown and read, and never bound: that is the app's to do. A menu that is a sheet leaves it out.
Aynı işi yapan tuşlar, `⌘K` gibi; etiketten sonra durur. Gösterilir ve okunur, hiçbir zaman bağlanmaz: bağlamak uygulamanın işidir. Sheet olan bir menüde yazılmaz.

### supportingText

> A second line under the label, smaller and quieter: what the choice leads to.
Etiketin altında, daha küçük ve daha sessiz ikinci bir satır: seçimin neye götürdüğü.

### supportingTextStyle

> What that line is set in: the theme's `footnote` unless given.
O satırın yazı stili: verilmezse temanın `footnote`'u.

### tagKey

> The row's automation key: it is `MenuItem_<tagKey>`, inside the tag of a menu that has a key.
Satırın otomasyon anahtarı: anahtarı olan bir menünün etiketinin içinde satır `MenuItem_<tagKey>` olur.

### text

> What the action does, in a word or two.
Eylemin ne yaptığı, bir iki sözcükle.

### textStyle

> What the label is set in: the style's unless given.
Etiketin yazı stili: verilmezse stilinki.

### trailing

> What stands at the row's end, before the shortcut and the check: a count.
Satırın sonunda, kısayoldan ve onay işaretinden önce duran: bir sayı.

### trailingText

> A word or two at the row's end, in the quieter colour: what the choice gives.
Satırın sonunda, daha sessiz renkte bir iki sözcük: seçimin ne verdiği.

### trailingTextStyle

> What that is set in: the theme's `footnote` unless given.
Onun yazı stili: verilmezse temanın `footnote`'u.

## PantrixPopoverSide

> Which side of its anchor a popover prefers. It takes the opposite side where the window has no room for it.
Bir popover'ın çapasının hangi yanını tercih ettiği. Pencerede orada yer yoksa karşı yana geçer.

### top

> Over the anchor.
Çapanın üstünde.

### bottom

> Under the anchor.
Çapanın altında.

### start

> Where a line of text starts: on the left in English, on the right in Arabic.
Bir yazı satırının başladığı yanda: İngilizcede solda, Arapçada sağda.

### end

> Where a line of text ends.
Bir yazı satırının bittiği yanda.

## PantrixPopoverAlignment

> How a popover lines up with its anchor along the side it stands on.
Bir popover'ın, durduğu yan boyunca çapasıyla nasıl hizalandığı.

### start

> Their leading edges meet, or their top edges where the popover is beside its anchor.
Baş kenarları buluşur; popover çapasının yanındaysa üst kenarları.

### center

> In the middle of the anchor.
Çapanın ortasında.

### end

> Their trailing edges meet, or their bottom edges where the popover is beside its anchor.
Son kenarları buluşur; popover çapasının yanındaysa alt kenarları.

## PantrixMenuStyle

> `PantrixMenu`'s geometry: the panel it draws, how far that stands from its anchor and from the edges of the window, and the rows in it.
`PantrixMenu`'nün geometrisi: çizdiği panel, onun çapasından ve pencerenin kenarlarından ne kadar uzakta durduğu ve içindeki satırlar.

> A style that sets what it is given of `shape`, `minWidth`, `maxWidth`, `maxHeight`, `elevation`, `gap`, `margin`, `verticalPadding`, `itemHeight`, `itemHorizontalPadding`, `iconSize`, `iconGap`, `shadow`, `horizontalPadding`, `itemShape`, `labelRole`, `labelWeight` and `checksSelected`.
Şunlardan verilenleri belirleyen bir stil: `shape`, `minWidth`, `maxWidth`, `maxHeight`, `elevation`, `gap`, `margin`, `verticalPadding`, `itemHeight`, `itemHorizontalPadding`, `iconSize`, `iconGap`, `shadow`, `horizontalPadding`, `itemShape`, `labelRole`, `labelWeight` ve `checksSelected`.

### minWidth

> The narrowest the panel gets, however short its labels.
Panelin en az genişliği, etiketleri ne kadar kısa olursa olsun.

### maxWidth

> The widest the panel gets: a longer label is cut short.
Panelin en çok genişliği: daha uzun bir etiket kesilir.

### maxHeight

> The tallest the panel gets: more rows than fit scroll.
Panelin en çok yüksekliği: sığmayan satırlar kayar.

### gap

> The room between the anchor and the panel.
Çapayla panelin arasındaki boşluk.

### itemHorizontalPadding

> The room inside a row, before its icon and after its shortcut.
Bir satırın içinde, simgesinden önceki ve kısayolundan sonraki boşluk.

### iconGap

> The room between a row's icon and its label, and between its label and its shortcut.
Bir satırın simgesiyle etiketinin ve etiketiyle kısayolunun arasındaki boşluk.

### shadow

> The panel's shadow, drawn as a web page draws one, in place of `elevation`.
Panelin gölgesi, bir web sayfasının çizdiği gibi çizilir; `elevation`'ın yerine geçer.

### horizontalPadding

> The room at the panel's sides, between its edge and its rows: none unless given. A design whose rows are rounded sets it with `itemShape`.
Panelin yanlarında, kenarıyla satırları arasındaki boşluk: verilmezse yoktur. Satırları yuvarlak olan bir tasarım onu `itemShape` ile birlikte verir.

### itemShape

> A row's corners, which its fill and its focus ring take: square unless given.
Bir satırın köşeleri; dolgusu ve odak halkası onları alır: verilmezse kare.

### labelRole

> The role of the type scale a row's label is set in: `label` unless given.
Bir satırın etiketinin yazıldığı yazı ölçeği rolü: verilmezse `label`.

### labelWeight

> A row's label's weight: its role's own unless given.
Bir satırın etiketinin ağırlığı: verilmezse rolünün kendi ağırlığı.

### checksSelected

> Whether a chosen row has a check at its end: it has unless told not to. A screen reader is told that it is chosen either way.
Seçili bir satırın sonunda onay işareti olup olmadığı: başkası söylenmedikçe vardır. Ekran okuyucuya iki durumda da satırın seçili olduğu söylenir.

## PantrixMenuColors

> What a `PantrixMenu` is painted with, for one that does not take the theme's colours: a colour that is set is used, and one that is left out stays the theme's.
Temanın renklerini almayan bir `PantrixMenu`'nün boyandığı renkler: verilen renk kullanılır, verilmeyen temanınki kalır.

> A `container` that is one of the theme's role colours brings the colour the theme pairs with it for the rows, unless `content` is given too. A fill no role has does not: what reads on it is the caller's to give, and so is a `destructive` colour that reads on it.
Temanın rol renklerinden biri olan bir `container`, `content` ayrıca verilmedikçe satırlar için temanın onunla eşlediği rengi getirir. Hiçbir rolde olmayan bir dolgu bunu getirmez: üstünde okunan rengi çağıran verir, üstünde okunan bir `destructive` rengini de.

> Colours that set what they are given of `container`, `content`, `destructive`, `border`, `selectedContainer` and `selectedContent`.
Şunlardan verilenleri belirleyen renkler: `container`, `content`, `destructive`, `border`, `selectedContainer` ve `selectedContent`.

### content

> A row's label and icon: the theme's `textPrimary`. A row's shortcut is the theme's `textSecondary` on the theme's own grounds, and this colour on a fill of the caller's.
Bir satırın etiketi ve simgesi: temanın `textPrimary`'si. Bir satırın kısayolu temanın kendi zeminlerinde temanın `textSecondary`'sidir, çağıranın verdiği bir dolguda bu renktir.

### destructive

> The label and the icon of a row that deletes or cannot be undone: the theme's `danger` colour.
Silen ya da geri alınamayan bir satırın etiketi ve simgesi: temanın `danger` rengi.

### border

> The hairline round the panel: the theme's `divider` on the theme's own grounds, and a share of `content` on a fill. A clear colour draws none.
Panelin çevresindeki ince çizgi: temanın kendi zeminlerinde temanın `divider`'ı, bir dolguda `content`'in bir payı. Saydam bir renk verilirse çizgi çizilmez.

### selectedContainer

> The fill of the chosen row: none unless given, the check at its end telling it.
Seçili satırın dolgusu: verilmezse yoktur, seçimi sonundaki onay işareti söyler.

### selectedContent

> The chosen row's label, icon and check: what the theme pairs with `selectedContainer` where that is a role's colour, and `content` otherwise.
Seçili satırın etiketi, simgesi ve onay işareti: `selectedContainer` bir rolün rengiyse temanın onunla eşlediği renk, değilse `content`.

## PantrixOverlayPresentation

> How a popover, a menu or a list of choices is shown.
Bir popover'ın, bir menünün ya da bir seçenek listesinin nasıl gösterildiği.

### adaptive

> A sheet from the bottom edge in a window as narrow as a phone, and beside what it was opened from in a wider one. It is chosen as the overlay opens, and stays while it is open.
Telefon kadar dar bir pencerede alt kenardan gelen bir sheet, daha genişinde açıldığı şeyin yanında. Katman açılırken seçilir ve açık olduğu sürece kalır.

### popover

> Beside what it was opened from, whatever the window.
Pencere ne olursa olsun, açıldığı şeyin yanında.

### sheet

> A sheet from the bottom edge, whatever the window.
Pencere ne olursa olsun, alt kenardan gelen bir sheet.
