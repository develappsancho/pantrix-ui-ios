## PantrixAccordion

> Sections whose content folds away under their headers, so that a long page can be read a part at a time.
İçeriği başlığının altında açılıp kapanan bölümler: uzun bir sayfa böylece parça parça okunur.

> Which sections are open is the caller's: that is what lets a screen open the section a link points at, or close everything by a button of its own. A header is a button and a heading, and says whether its section is open.
Hangi bölümlerin açık olduğu çağıranındır: böylece bir ekran bir bağlantının gösterdiği bölümü açabilir ya da kendi düğmesiyle hepsini kapatabilir. Bir başlık hem düğmedir hem başlıktır ve bölümünün açık olup olmadığını söyler.

### colors

> The accordion's own colours, in place of the theme's.
Accordion'ın kendi renkleri, temanınkilerin yerine.

### expanded

> The keys of the sections that are open.
Açık olan bölümlerin anahtarları.

### sections

> The sections, in the order they are shown.
Bölümler, gösterildikleri sırayla.

### singleExpanded

> Whether opening a section closes whichever was open.
Bir bölümü açmanın açık olanı kapatıp kapatmadığı.

### style

> This accordion's own changes to the theme's `PantrixAccordionStyle`.
Bu accordion'ın, temanın `PantrixAccordionStyle`'ında yaptığı değişiklikler.

### tagKey

> The accordion's automation key: it is `Accordion_<tagKey>`, a header in it `Accordion_<tagKey>.Header_<key>` and what it opens `Accordion_<tagKey>.Content_<key>`.
Accordion'ın otomasyon anahtarı: accordion `Accordion_<tagKey>`, içindeki bir başlık `Accordion_<tagKey>.Header_<key>`, başlığın açtığı `Accordion_<tagKey>.Content_<key>` olur.

### variant

> How the sections are told apart.
Bölümlerin nasıl ayrıldığı.

## PantrixAccordionSection

> One section of a `PantrixAccordion`: its header, and what the header opens.
Bir `PantrixAccordion`'ın bir bölümü: başlığı ve başlığın açtığı.

### content

> What the section shows while it is open, one thing under another.
Bölümün açıkken gösterdiği, alt alta.

### enabled

> Whether the header can be pressed.
Başlığa basılıp basılamayacağı.

### icon

> What stands before the title, or nil for nothing.
Başlık metninin önünde duran; bir şey yoksa nil.

### key

> What the accordion's `expanded` holds for this section.
Accordion'ın `expanded`'ının bu bölüm için tuttuğu.

### subtitle

> A second line under the title, or nil.
Başlık metninin altında ikinci bir satır ya da nil.

### tagKey

> The section's automation key, where it is not `key`: the header is `Header_<tagKey>` and what it opens `Content_<tagKey>`, inside the tag of an accordion that has a key.
Bölümün otomasyon anahtarı, `key`'den başkaysa: başlık `Header_<tagKey>`, açtığı `Content_<tagKey>` olur; ikisi de anahtarı olan bir accordion'ın etiketinin içindedir.

### title

> The header's text.
Başlığın metni.

### trailing

> What stands between the title and the chevron: a count, a badge. It is a part of the header's button.
Başlık metni ile ok arasında duran: bir sayı, bir rozet. Başlığın düğmesinin parçasıdır.

### key

> What the accordion's `expanded` holds for this section, the same in every language. No two sections have one key.
Accordion'ın `expanded`'ının bu bölüm için tuttuğu; her dilde aynıdır. İki bölümün anahtarı aynı olmaz.

### title

> The header's text, and the section's name for a screen reader.
Başlığın metni ve bölümün ekran okuyucu için adı.

### subtitle

> A second line under the title, or nil for none.
Başlık metninin altında ikinci bir satır; yoksa nil.

### enabled

> Whether the header can be pressed. One that cannot holds its section as it is.
Başlığa basılıp basılamayacağı. Basılamayan başlık bölümünü olduğu gibi tutar.

### tagKey

> The section's automation key, where it is not `key`.
Bölümün otomasyon anahtarı, `key`'den başkaysa.

## PantrixAccordionVariant

> How the sections of a `PantrixAccordion` are told apart.
Bir `PantrixAccordion`'ın bölümlerinin nasıl ayrıldığı.

### plain

> A line between one section and the next, and nothing round the set: for a page's own column.
Bir bölüm ile sonraki arasında bir çizgi, hepsinin çevresinde hiçbir şey: sayfanın kendi sütunu için.

### bordered

> One edge round the whole set, with a line between the sections inside it.
Hepsinin çevresinde tek bir kenar, içindeki bölümlerin arasında bir çizgi.

### separated

> Each section a card of its own, with a gap between one and the next.
Her bölüm kendi kartı, bir bölüm ile sonraki arasında bir boşluk.

## PantrixAccordionStyle

> `PantrixAccordion`'s geometry: the room in a section's header and round what the header opens, and the edge.
`PantrixAccordion`'ın geometrisi: bir bölümün başlığındaki ve başlığın açtığının çevresindeki boşluk, bir de kenar.

> A style that sets what it is given of `shape`, `headerMinHeight`, `horizontalPadding`, `verticalPadding`, `contentPadding`, `iconGap`, `iconSize`, `borderWidth` and `sectionGap`.
Şunlardan verilenleri belirleyen bir stil: `shape`, `headerMinHeight`, `horizontalPadding`, `verticalPadding`, `contentPadding`, `iconGap`, `iconSize`, `borderWidth` ve `sectionGap`.

### shape

> The corners of the edge round the set in a bordered accordion, and round each section in a separated one.
Kenarlı bir accordion'da hepsinin çevresindeki, ayrı bölümlü bir accordion'da her bölümün çevresindeki kenarın köşeleri.

### headerMinHeight

> The least height of a header, where a finger does not need more.
Bir başlığın en az yüksekliği, bir parmağa daha fazlası gerekmediği yerde.

### horizontalPadding

> The room between a header's sides and what it holds.
Bir başlığın yanları ile içindekiler arasındaki boşluk.

### verticalPadding

> The room over and under a header's lines, where they need more than the least height.
En az yükseklikten fazlasını gerektiren bir başlığın satırlarının üstündeki ve altındaki boşluk.

### contentPadding

> The room at the sides of what an open section shows, and under it.
Açık bir bölümün gösterdiğinin yanlarındaki ve altındaki boşluk.

### iconGap

> The room between a header's icon, its title, what it has at its end and its chevron.
Bir başlığın ikonu, metni, sonunda duranı ve oku arasındaki boşluk.

### iconSize

> The size of a header's icon and of its chevron.
Bir başlığın ikonunun ve okunun boyutu.

### borderWidth

> How thick the lines between sections and the edges are. Nought draws none.
Bölümlerin arasındaki çizgilerin ve kenarların kalınlığı. Sıfır hiçbirini çizmez.

### sectionGap

> The room between one section and the next in a separated accordion.
Ayrı bölümlü bir accordion'da bir bölüm ile sonraki arasındaki boşluk.

## PantrixAccordionColors

> What a `PantrixAccordion` is painted with, for one that does not take the theme's colours: a colour that is set is used, and one that is left out stays the theme's.
Temanın renklerini almayan bir `PantrixAccordion`'ın boyandığı renkler: verilen renk kullanılır, verilmeyen temanınki kalır.

> Colours that set what they are given of `container`, `content` and `divider`.
`container`, `content` ve `divider` renklerinden verilenleri belirleyen renkler.

### container

> The fill behind the sections: none in a plain and in a bordered accordion, which stand on what is behind them, and the theme's `surface` under each section of a separated one.
Bölümlerin arkasındaki dolgu: arkalarındakinin üstünde duran yalın ve kenarlı accordion'da yoktur; ayrı bölümlü olanda her bölümün altında temanın `surface`'ıdır.

### content

> A header's title and its icon, and what a section shows where that gives no colour of its own: the theme's `textPrimary`, or on a fill the colour that reads there.
Bir başlığın metni ve ikonu, bir de bölümün gösterdiğinin kendi rengini vermediği yer: temanın `textPrimary`'si ya da bir dolgunun üstünde orada okunan renk.

### divider

> The lines between sections, and the edges: the theme's `divider`, or on a fill a share of `content`.
Bölümlerin arasındaki çizgiler ve kenarlar: temanın `divider`'ı ya da bir dolgunun üstünde `content`'in bir payı.
