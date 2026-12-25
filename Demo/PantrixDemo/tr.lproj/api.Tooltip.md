## PantrixTooltip

> A short label that names the control it is anchored to: an icon button's name, or a label that is cut short in full.
Bağlı olduğu kontrolü adlandıran kısa bir etiket: yalnızca ikon gösteren bir düğmenin adı ya da kesilen bir etiketin tamamı.

> It shows what the control already says. A screen reader reads the control itself: a tooltip is a way of showing a name, not a place for anything new. Holding a finger on the control brings it up, and so does resting a pointer on it. The next press puts it away, and what is pressed keeps working.
Kontrolün zaten söylediğini gösterir. Ekran okuyucu kontrolün kendisini okur: tooltip bir adı göstermenin yoludur, yeni bir şey söylenecek yer değildir. Kontrole uzun basmak onu çıkarır, imleçle üzerinde durmak da. Bir sonraki basış onu kaldırır ve basılan şey çalışmaya devam eder.

### anchor

> The control the tooltip names. One with a long press of its own would have it taken from it.
Tooltip'in adını gösterdiği kontrol. Kendi uzun basışı olan bir kontrol o basışı tooltip'e kaptırır.

### colors

> The tooltip's own colours, in place of the theme's.
Tooltip'in kendi renkleri, temanınkilerin yerine.

### enabled

> Whether the tooltip comes up at all: not for a control whose name is already in view.
Tooltip'in hiç çıkıp çıkmadığı: adı zaten görünen bir kontrolde kapatılır.

### side

> The side of the control the tooltip prefers.
Tooltip'in kontrolün hangi yanını tercih ettiği.

### state

> Whether the tooltip is up, and what shows and hides it: the tooltip's own unless given.
Tooltip'in açık olup olmadığı ve onu gösterip gizleyen: verilmezse tooltip'in kendisininki.

### style

> This tooltip's own changes to the theme's `PantrixTooltipStyle`.
Bu tooltip'in, temanın `PantrixTooltipStyle`'ında yaptığı değişiklikler.

### tagKey

> The tooltip's automation key: its label is `Tooltip_<tagKey>`. Without one it has no tag.
Tooltip'in otomasyon anahtarı: etiketi `Tooltip_<tagKey>` olur. Anahtar verilmezse otomasyon etiketi yoktur.

### text

> What the control is called: a few words, and the ones the control itself says.
Kontrolün adı: birkaç sözcük, kontrolün kendisinin söylediği sözcükler.

## PantrixTooltipState

> Whether a `PantrixTooltip` is up, and the way to bring it up and put it away.
Bir `PantrixTooltip`'in açık olup olmadığı ve onu çıkarıp kaldırmanın yolu.

> A tooltip brings itself up when a pointer rests on what it names and when a press is held on it, and it goes as the pointer leaves, on a press and on Escape. Every one of those throws this one switch. A screen that shows one of its own accord, a hint on the first run, holds the state itself:
Bir tooltip, imleç adını gösterdiği şeyin üzerinde durunca ve ona uzun basılınca kendiliğinden çıkar; imleç ayrılınca, bir basışla ve Escape'le kalkar. Bunların her biri bu tek anahtarı çevirir. Tooltip'i kendiliğinden gösteren bir ekran, ilk açılıştaki bir ipucu gibi, durumu kendisi tutar:

### initiallyVisible

> Whether the tooltip is up the first time it is drawn.
Tooltip'in ilk çizildiğinde açık olup olmadığı.

### visible

> Whether the tooltip is up. One that is turned off, or whose control stands under a dialog or another modal, is put away.
Tooltip'in açık olup olmadığı. Kapatılan ya da kontrolü bir dialog'un veya başka bir modalın altında kalan tooltip kaldırılır.

### show

> Brings the tooltip up.
Tooltip'i çıkarır.

### dismiss

> Puts the tooltip away.
Tooltip'i kaldırır.

### toggle

> Puts the tooltip away where it is up, and brings it up where it is not.
Tooltip açıksa kaldırır, değilse çıkarır.

## PantrixTooltipStyle

> `PantrixTooltip`'s geometry: how large the label is, how far it stands from what it names, how close it comes to the edges of the window, and how long a pointer rests on a control before its tooltip appears.
`PantrixTooltip`'in geometrisi: etiketin ne kadar büyük olduğu, adını gösterdiği şeyden ne kadar uzakta durduğu, pencerenin kenarlarına ne kadar yaklaştığı ve tooltip'i çıkmadan önce imlecin bir kontrolün üzerinde ne kadar durduğu.

> A style that sets what it is given of `shape`, `horizontalPadding`, `verticalPadding`, `maxWidth`, `gap`, `margin`, `elevation` and `pointerRestMillis`.
Şunlardan verilenleri belirleyen bir stil: `shape`, `horizontalPadding`, `verticalPadding`, `maxWidth`, `gap`, `margin`, `elevation` ve `pointerRestMillis`.

### shape

> The label's corners.
Etiketin köşeleri.

### horizontalPadding

> The room between the text and the label's leading and trailing edges.
Yazıyla etiketin baş ve son kenarları arasındaki boşluk.

### verticalPadding

> The room between the text and the label's top and bottom edges.
Yazıyla etiketin üst ve alt kenarları arasındaki boşluk.

### maxWidth

> The widest the label gets: longer text wraps.
Etiketin en çok genişliği: daha uzun yazı alt satıra geçer.

### gap

> The room between what the tooltip names and the tooltip.
Tooltip'in adını gösterdiği şeyle tooltip'in arasındaki boşluk.

### margin

> What is kept clear between the tooltip and the edges of the window, its bars and the keyboard.
Tooltip'le pencerenin kenarları, çubukları ve klavye arasında boş bırakılan yer.

### elevation

> How high the label floats over the app, which is how large its shadow is.
Etiketin uygulamanın ne kadar üstünde durduğu, yani gölgesinin ne kadar büyük olduğu.

### pointerRestMillis

> How long a pointer rests on a control before its tooltip appears, in milliseconds.
Tooltip'i çıkmadan önce imlecin bir kontrolün üzerinde ne kadar durduğu, milisaniye olarak.

## PantrixTooltipColors

> What a `PantrixTooltip` is painted with, for one that does not take the theme's colours: a colour that is set is used, and one that is left out stays the theme's.
Temanın renklerini almayan bir `PantrixTooltip`'in boyandığı renkler: verilen renk kullanılır, verilmeyen temanınki kalır.

> A `container` that is one of the theme's role colours brings the colour the theme pairs with it for the text, unless `content` is given too.
Temanın rol renklerinden biri olan bir `container`, `content` ayrıca verilmedikçe yazı için temanın onunla eşlediği rengi getirir.

### container

> The label's fill: the theme's `onSurface`, the tone opposite the theme's grounds.
Etiketin dolgusu: temanın `onSurface`'ı, temanın zeminlerinin tersi ton.

### content

> The label's text: the theme's `textInverse`, which reads on that tone.
Etiketin yazısı: temanın `textInverse`'i, o tonun üstünde okunur.
