## PantrixPopover

> A layer beside something, holding more about it than the thing itself can show: what a status means, what a field expects, a few controls for one row.
Bir öğenin yanında duran ve o öğe hakkında, öğenin kendisinin gösterebileceğinden fazlasını tutan katman: bir durumun ne anlama geldiği, bir alanın ne beklediği, bir satır için birkaç kontrol.

> It is anchored and dims nothing. It stands on `side` of its anchor while the window has room for it there and on the opposite side otherwise, follows the anchor as the page scrolls, and never comes closer to the window's edges, its bars or the keyboard than the style's margin. What it holds wraps, and scrolls under the title.
Bir çapaya bağlıdır ve hiçbir şeyi karartmaz. Pencerede yer oldukça çapasının `side` ile verilen yanında, yer yoksa karşı yanda durur; sayfa kaydıkça çapasını izler ve pencerenin kenarlarına, çubuklarına ve klavyeye stilin kenar boşluğundan fazla yaklaşmaz. İçindekiler alt satıra geçer ve başlığın altında kayar.

> A press outside it and Escape close it unless `dismissible` is false. The first press outside does only that: what is under it is not pressed, so a press on the anchor closes the popover and does not open it again. With `passesPresses` it is what it lands on's as well.
`dismissible` false olmadıkça dışına basmak ve Escape onu kapatır. Dışarıdaki ilk basış yalnızca bunu yapar: altındakine basılmış olmaz, bu yüzden çapaya basmak popover'ı kapatır ve yeniden açmaz. `passesPresses` ile o basış, denk geldiği şeyin de olur.

### alignment

> How the popover lines up with the anchor along that side.
Popover'ın o yan boyunca çapayla nasıl hizalandığı.

### anchor

> What the popover stands beside: the control that opens it.
Popover'ın yanında durduğu şey: onu açan kontrol.

### colors

> The popover's own colours, in place of the theme's.
Popover'ın kendi renkleri, temanınkilerin yerine.

### content

> What the popover holds, one under the other.
Popover'ın içindekiler, alt alta.

### dismissible

> Whether a press outside, Escape and an anchor scrolled out of view close it. Turn it off only for a popover that something in `content` closes.
Dışına basmanın, Escape'in ve kaydırılıp görünmez olan bir çapanın onu kapatıp kapatmadığı. Yalnızca `content`'teki bir şeyin kapattığı bir popover için false ver.

### passesPresses

> Whether a press outside the popover goes on to what it lands on as well as closing it: with several popovers side by side, a filter bar's, one press goes from one to the next. A sheet passes none.
Popover'ın dışına bir basışın, onu kapatmakla birlikte denk geldiği şeye de ulaşıp ulaşmadığı: yan yana birkaç popover varken, bir süzgeç satırındakiler gibi, tek basış birinden ötekine geçer. Bir sheet hiçbir basışı geçirmez.

### presentation

> How the popover is shown: beside its anchor, as a sheet from the bottom of the window, or the one in a narrow window and the other in a wider one.
Popover'ın nasıl gösterildiği: çapasının yanında, pencerenin altından bir sheet olarak ya da dar bir pencerede biri, daha genişinde öteki.

### side

> The side of the anchor the popover prefers.
Popover'ın çapanın hangi yanını tercih ettiği.

### style

> This popover's own changes to the theme's `PantrixPopoverStyle`.
Bu popover'ın, temanın `PantrixPopoverStyle`'ında yaptığı değişiklikler.

### tagKey

> The popover's automation key: it is `Popover_<tagKey>`. Without one it has no tag.
Popover'ın otomasyon anahtarı: popover `Popover_<tagKey>` olur. Anahtar verilmezse etiketi yoktur.

### title

> A heading at the top of the popover, which stays in view while what is under it scrolls, and what a screen reader says as the popover appears.
Popover'ın en üstünde bir başlık: altındakiler kayarken görünür kalır, popover açılınca da ekran okuyucu onu söyler.

### visible

> Whether the popover is shown. It is set to false as the person closes it, and as its anchor is scrolled out of view.
Popover'ın gösterilip gösterilmediği. Kullanıcı kapatınca ve çapası kaydırılıp görünmez olunca false yapılır.

## PantrixPopoverStyle

> `PantrixPopover`'s geometry: how wide and tall it gets, how far it stands from its anchor and how close it comes to the edges of the window.
`PantrixPopover`'ın geometrisi: ne kadar genişleyip yükseldiği, çapasından ne kadar uzakta durduğu ve pencerenin kenarlarına ne kadar yaklaştığı.

> A style that sets what it is given of `shape`, `minWidth`, `maxWidth`, `maxHeight`, `elevation`, `gap`, `margin`, `padding` and `shadow`.
Şunlardan verilenleri belirleyen bir stil: `shape`, `minWidth`, `maxWidth`, `maxHeight`, `elevation`, `gap`, `margin`, `padding` ve `shadow`.

### shape

> The popover's corners.
Popover'ın köşeleri.

### minWidth

> The narrowest the popover gets, however little it holds.
Popover'ın en az genişliği, içinde ne kadar az şey olursa olsun.

### maxWidth

> The widest the popover gets: longer text wraps.
Popover'ın en çok genişliği: daha uzun yazı alt satıra geçer.

### maxHeight

> The tallest the popover gets: what it holds scrolls beyond this, under the title.
Popover'ın en çok yüksekliği: içindekiler bunun ötesinde, başlığın altında kayar.

### elevation

> How high the popover floats over the app, which is how large its shadow is.
Popover'ın uygulamanın ne kadar üstünde durduğu, yani gölgesinin ne kadar büyük olduğu.

### gap

> The room between the anchor and the popover.
Çapayla popover'ın arasındaki boşluk.

### margin

> What is kept clear between the popover and the edges of the window, its bars and the keyboard.
Popover'la pencerenin kenarları, çubukları ve klavye arasında boş bırakılan yer.

### padding

> The room inside the popover's edge: the theme's `lg` unless given. A popover that holds a list of its own takes less.
Popover'ın kenarının içindeki boşluk: verilmezse temanın `lg`'si. Kendi listesini tutan bir popover daha azını alır.

### shadow

> The popover's shadow, drawn as a web page draws one, in place of `elevation`.
Popover'ın gölgesi, bir web sayfasının çizdiği gibi çizilir; `elevation`'ın yerine geçer.

## PantrixPopoverColors

> What a `PantrixPopover` is painted with, for one that does not take the theme's colours: a colour that is set is used, and one that is left out stays the theme's.
Temanın renklerini almayan bir `PantrixPopover`'ın boyandığı renkler: verilen renk kullanılır, verilmeyen temanınki kalır.

> A `container` that is one of the theme's role colours brings the colour the theme pairs with it for what the popover holds, and for the title unless that is given too.
Temanın rol renklerinden biri olan bir `container`, popover'ın içindekiler için ve ayrıca verilmedikçe başlık için temanın onunla eşlediği rengi getirir.

> Colours that set what they are given of `container`, `title`, `border` and `content`.
Şunlardan verilenleri belirleyen renkler: `container`, `title`, `border` ve `content`.

### container

> The popover's fill: the theme's `surface`.
Popover'ın dolgusu: temanın `surface`'ı.

### border

> The hairline round the popover, which tells it from a surface of its own colour under it: the theme's `divider` on the theme's own grounds, and a share of `title` on a fill, where that line would not read. A clear colour draws none.
Popover'ın çevresindeki ince çizgi, onu altındaki kendi rengindeki bir yüzeyden ayırır: temanın kendi zeminlerinde temanın `divider`'ı, o çizginin okunmayacağı bir dolguda `title`'ın bir payı. Saydam bir renk verilirse çizgi çizilmez.

### content

> What the popover holds is written in, where it gives no colour of its own. On the theme's own grounds each thing in it keeps the theme's default; on a fill, the colour the theme pairs with it, and the `title`'s where no role has that fill.
Popover'ın içindekilerin, kendi rengini vermediği yerde yazıldığı renk. Temanın kendi zeminlerinde içindeki her şey temanın varsayılanında kalır; bir dolguda temanın onunla eşlediği renktir, o dolgu hiçbir rolde yoksa `title`'ınki.
