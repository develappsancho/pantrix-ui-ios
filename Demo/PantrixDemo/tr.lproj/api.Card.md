## PantrixCard

> A container for one subject: a header, a body and actions on a surface of their own, with media from edge to edge above them.
Tek bir konu için bir kapsayıcı: kendi yüzeyinde bir başlık, bir gövde ve eylemler, üstlerinde kenardan kenara duran bir görsel.

> Given an `action` the whole card is one button, which a screen reader reads as one, by the card's words or its `accessibilityLabel`. A card is as large as what it holds; a `Spacer` in it takes the rest of a height it is given.
`action` verilen kartın tamamı tek bir düğmedir; ekran okuyucu onu kartın sözleriyle ya da `accessibilityLabel`'ıyla tek bir şey olarak okur. Kart içindekiler kadar yer kaplar; içindeki bir `Spacer` kendisine verilen yüksekliğin kalanını alır.

### accessibilityLabel

> What a screen reader says for the card. For one with an `action`, name what it opens.
Ekran okuyucunun kart için söylediği. `action`'ı olan bir kartta, kartın neyi açtığını yaz.

### action

> What a press on the card does, or nil for one that is no button.
Karta basmanın yaptığı; düğme olmayan bir kart için nil.

### colors

> The card's own colours, in place of its variant's.
Kartın kendi renkleri, varyantınınkilerin yerine.

### content

> The card's body, one thing under another. The card is as wide as what it holds: something in it that fills the width has the card fill it too. A text in it is set in the theme's `body`.
Kartın gövdesi, alt alta. Kart içindekiler kadar geniştir: içinde genişliği dolduran bir şey kartın da doldurmasını sağlar. İçindeki bir yazı temanın `body`'siyle yazılır.

### contentPadding

> The room round the header, the body and the footer: the theme's `lg` unless given. The media has none.
Başlığın, gövdenin ve altlığın çevresindeki boşluk: verilmezse temanın `lg`'si. Görsel bu boşluğu almaz.

### footer

> The card's actions, side by side at its trailing edge, the main one last.
Kartın eylemleri, bitiş kenarında yan yana, ana eylem sonda.

### header

> What stands above the body: usually the card's title.
Gövdenin üstünde duran: çoğunlukla kartın başlığı.

### media

> What stands from edge to edge above all of it: a picture.
Hepsinin üstünde kenardan kenara duran: bir resim.

### shape

> The card's corners: its style's unless given.
Kartın köşeleri: verilmezse stilininki.

### style

> This card's own changes to the theme's `PantrixCardStyle`.
Bu kartın, temanın `PantrixCardStyle`'ında yaptığı değişiklikler.

### tagKey

> The card's automation key: it is `Card_<tagKey>`. Without one it has no tag.
Kartın otomasyon anahtarı: kart `Card_<tagKey>` olur. Anahtar verilmezse etiketi yoktur.

### variant

> How the card stands off what it sits on: its fill, its shadow and its edge.
Kartın durduğu yerden nasıl ayrıldığı: dolgusu, gölgesi ve kenarı.

## PantrixCardSkeleton

> A `PantrixCard` whose content has not arrived: the card's own surface, with bars where its header, its body and its actions will be, as tall as what they stand for.
İçeriği henüz gelmemiş bir `PantrixCard`: kartın kendi yüzeyi, başlığının, gövdesinin ve eylemlerinin geleceği yerde, yerini tuttukları şey kadar yüksek çubuklarla.

### accessibilityLabel

> What a screen reader says for the whole of it: the theme's word for loading unless given. Blank inside something that says so already.
Ekran okuyucunun iskeletin tamamı için söylediği: verilmezse temanın yüklenme sözü. Yüklendiğini zaten söyleyen bir şeyin içinde boş verilir.

### colors

> The colours of the card it stands for, where that has its own.
Yerini tuttuğu kartın renkleri, o kartın kendi renkleri varsa.

### contentPadding

> The room round the bars, as round a card's content.
Çubukların çevresindeki boşluk, bir kartın içeriğinin çevresindeki gibi.

### footerButtons

> How many buttons the footer's bars stand for.
Altlığın çubuklarının kaç düğmenin yerini tuttuğu.

### lines

> How many lines of text the bars stand for, in the theme's `body`.
Çubukların, temanın `body`'siyle kaç satır yazının yerini tuttuğu.

### mediaHeight

> How tall the card's media will be, or nil for a card without any.
Kartın görselinin ne kadar yüksek olacağı; görseli olmayan bir kart için nil.

### showHeader

> Whether a bar stands for the header, a line of the theme's title.
Bir çubuğun başlığın, temanın title yazısında bir satırın, yerini tutup tutmadığı.

### skeletonColors

> The bars' own colours, in place of the theme's.
Çubukların kendi renkleri, temanınkilerin yerine.

### style

> This skeleton's own changes to the theme's `PantrixCardStyle`.
Bu iskeletin, temanın `PantrixCardStyle`'ında yaptığı değişiklikler.

### tagKey

> The skeleton's automation key: it is `CardSkeleton_<tagKey>`. Without one it has no tag.
İskeletin otomasyon anahtarı: iskelet `CardSkeleton_<tagKey>` olur. Anahtar verilmezse etiketi yoktur.

### variant

> The variant of the card it stands for.
Yerini tuttuğu kartın varyantı.

## PantrixCardVariant

> How a `PantrixCard` stands off what it sits on.
Bir `PantrixCard`'ın durduğu yerden nasıl ayrıldığı.

### elevated

> On the surface colour, which sets the card apart by itself, with the shadow its style has.
Yüzey renginde: kartı tek başına bu renk ayırır; stilinin gölgesi varsa o da çizilir.

### filled

> Tinted, in the neutral role's `container`: for a card on a surface that is already raised.
Nötr rolün `container`'ıyla renklendirilmiş: zaten yükselmiş bir yüzeyin üstündeki kart için.

### outlined

> Edged by a hairline: for dense lists of cards.
İnce bir kenarla çevrili: sık kart listeleri için.

## PantrixCardStyle

> `PantrixCard`'s geometry: its corners, and the shadow of its elevated variant. None of it follows the density: a corner and a shadow are not air.
`PantrixCard`'ın geometrisi: köşeleri ve yükseltilmiş varyantının gölgesi. Hiçbiri yoğunluğa uymaz: köşe ve gölge hava değildir.

> A style that sets what it is given of `shape`, `elevation`, `shadow` and `hairline`.
Şunlardan verilenleri belirleyen bir stil: `shape`, `elevation`, `shadow` ve `hairline`.

### shape

> The card's corners.
Kartın köşeleri.

### elevation

> The shadow under an elevated card: none, as iOS sets a card apart by its fill.
Yükseltilmiş bir kartın altındaki gölge: yoktur, çünkü iOS bir kartı dolgusuyla ayırır.

### shadow

> A shadow drawn as a web page draws one, under an elevated card and under an outlined one, in place of `elevation`.
`elevation`'ın yerine, yükseltilmiş ve kenarlı bir kartın altına bir web sayfasının çizdiği gibi çizilen gölge.

### hairline

> Whether an elevated card has the hairline an outlined one has.
Yükseltilmiş bir kartta kenarlı kartın ince kenarının olup olmadığı.

## PantrixCardColors

> What a `PantrixCard` is painted with, for one that does not take its variant's colours: a colour that is set is used, and one that is left out stays the variant's.
Varyantının renklerini almayan bir `PantrixCard`'ın boyandığı renkler: verilen renk kullanılır, verilmeyen varyantınki kalır.

### container

> The card's fill: the theme's `surface`, or the neutral role's `container` in a filled card.
Kartın dolgusu: temanın `surface`'ı ya da dolu bir kartta nötr rolün `container`'ı.

### content

> What the card holds is drawn in, where it sets no colour of its own: what reads on `container` unless given.
Kartın içindekilerin, kendi rengini vermedikleri yerde çizildiği renk: verilmezse `container` üstünde okunan.

### border

> The hairline round the card: the theme's `divider` on an outlined card, or on a fill that is no ground of the theme's a share of what is written there. The other variants have none unless one is given.
Kartın çevresindeki ince kenar: kenarlı bir kartta temanın `divider`'ı; temanın zeminlerinden olmayan bir dolguda ise orada yazılan rengin bir payı. Öteki varyantların, verilmedikçe, ince kenarı yoktur.
