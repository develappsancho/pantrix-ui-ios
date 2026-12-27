## View.pantrixSheet

> Shows a sheet over the window: a panel for a short task that belongs to the screen it is opened on, such as choosing how to sort, a field or two, or the details of what was pressed.
Pencerenin üstünde bir sheet gösterir: açıldığı ekrana ait kısa bir iş için bir panel; nasıl sıralanacağını seçmek, bir iki alan ya da basılanın ayrıntıları gibi.

> It lies along the `edge` it is given. Along the bottom edge it is as wide as the window up to the style's `maxWidth` and as tall as what it holds, and a drag moves it. Along a side it is as tall as the window, with a button that closes it, and a drag towards the edge does too. It is modal either way. A press on the scrim, Escape, a screen reader's own way out and a drag close it, unless `dismissible` is false.
Kendisine verilen `edge` boyunca durur. Alt kenarda pencere kadar, en çok stilin `maxWidth`'i kadar geniştir, içeriği kadar yüksektir ve sürüklenerek hareket eder. Bir yan kenarda pencere kadar yüksektir ve onu kapatan bir düğmesi vardır; kenara doğru sürüklemek de kapatır. İkisinde de modaldır. `dismissible` false olmadıkça scrim'e basmak, Escape, ekran okuyucunun kendi kapatma hareketi ve sürüklemek onu kapatır.

### colors

> The sheet's own colours, in place of the theme's.
Sheet'in kendi renkleri, temanınkilerin yerine.

### content

> What the sheet holds, one under the other, from edge to edge.
Sheet'in içindekiler: alt alta, kenardan kenara.

### coverStatusBar

> Whether a `fullScreen` sheet reaches under the status bar too. Its handle and its title stay below the bar.
`fullScreen` bir sheet'in durum çubuğunun altına da uzanıp uzanmadığı. Tutamağı ve başlığı çubuğun altında kalır.

### dismissible

> Whether the person can close it other than by something in `content`.
Kullanıcının onu `content`'teki bir şeyden başka bir yolla kapatıp kapatamadığı.

### edge

> The edge of the window the sheet lies along.
Sheet'in pencerenin hangi kenarı boyunca durduğu.

### fullScreen

> Whether the sheet is as tall as the window under the status bar however short its content. Along the bottom edge only.
Sheet'in, içeriği ne kadar kısa olursa olsun, pencerenin durum çubuğunun altında kalan yeri kadar yüksek olup olmadığı. Yalnızca alt kenarda.

### halfOpen

> Whether the sheet first opens half, its top at the middle of the window, where what it holds is taller than that. A drag up opens it fully, and so does typing in it. Along the bottom edge only.
İçindekiler pencerenin yarısından uzunsa sheet'in önce yarım, üstü pencerenin ortasında açılıp açılmadığı. Yukarı sürüklemek onu tam açar, içine yazmak da. Yalnızca alt kenarda.

### overscrollMovesSheet

> Whether a drag down on content that is already at its top goes on to move the sheet. Turn it off for a list that should only scroll; the handle and the title still drag the sheet.
Zaten başında olan içeriği aşağı sürüklemenin, sheet'i de hareket ettirip ettirmediği. Yalnızca kayması gereken bir liste için false ver; tutamak ve başlık sheet'i yine sürükler.

### scrollContent

> Whether the sheet scrolls `content` under the title. Turn it off for content that scrolls itself, such as a `List`: it gets the height that is left then, and still moves the sheet past its top.
Sheet'in `content`'i başlığın altında kaydırıp kaydırmadığı. Kendi kayan içerik için, örneğin bir `List` için, false ver: o zaman kalan yüksekliği alır ve başına geldikten sonra sheet'i yine hareket ettirir.

### style

> This sheet's own changes to the theme's `PantrixSheetStyle`.
Bu sheet'in, temanın `PantrixSheetStyle`'ında yaptığı değişiklikler.

### tagKey

> The sheet's automation key: it is `Sheet_<tagKey>`, and a side sheet's close button `SheetClose_<tagKey>`. Without one they have no tag.
Sheet'in otomasyon anahtarı: sheet `Sheet_<tagKey>`, yan sheet'in kapatma düğmesi `SheetClose_<tagKey>` olur. Anahtar verilmezse etiketleri yoktur.

### title

> What the sheet is for, as a short label. Nil or blank for none: no line is kept for it.
Sheet'in ne için olduğu, kısa bir etiket olarak. Olmayacaksa nil ya da boş: ona satır ayrılmaz.

### visible

> Whether the sheet is shown. It is set to false as the person closes it; a binding of the app's own can keep it open.
Sheet'in gösterilip gösterilmediği. Kullanıcı kapatınca false yapılır; uygulamanın kendi yazdığı bir bağ onu açık tutabilir.

## PantrixSheetEdge

> The edge of the window a sheet lies along.
Bir sheet'in pencerenin hangi kenarı boyunca durduğu.

### bottom

> The bottom edge. The sheet is as wide as the window up to the style's `maxWidth` and as tall as what it holds, and a drag down closes it.
Alt kenar. Sheet pencere kadar, en çok stilin `maxWidth`'i kadar geniştir, içeriği kadar yüksektir ve aşağı sürüklemek onu kapatır.

### end

> The edge a line of text ends at. The sheet is as tall as the window and the style's `sideWidth` wide, and a drag towards the edge closes it.
Bir yazı satırının bittiği kenar. Sheet pencere kadar yüksek, stilin `sideWidth`'i kadar geniştir ve kenara doğru sürüklemek onu kapatır.

### start

> The edge a line of text starts at: an app's menu, which a narrow window keeps in a sheet rather than beside its content.
Bir yazı satırının başladığı kenar: dar bir pencerenin, içeriğinin yanında değil bir sheet'te tuttuğu uygulama menüsü.

### adaptive

> The bottom edge in a window as narrow as a phone, as a sheet that fills it, and the end edge in every wider one: a form, or the details of what was pressed. The window is asked as the sheet opens, and the sheet stays as it is while it is open.
Telefon kadar dar bir pencerede, pencereyi dolduran bir sheet olarak alt kenar; daha geniş her pencerede son kenar: bir form ya da basılanın ayrıntıları. Pencereye sheet açılırken bakılır ve sheet açık olduğu sürece olduğu gibi kalır.

## PantrixSheetStyle

> The geometry of a sheet, which `pantrixSheet` shows.
`pantrixSheet`'in gösterdiği sheet'in geometrisi.

> The space between the handle, the title and the content is the theme's spacing, and so is the title's from the sheet's sides unless `horizontalPadding` is given.
Tutamağın, başlığın ve içeriğin arasındaki boşluk temanın boşluk ölçeğindendir; `horizontalPadding` verilmedikçe başlığın sheet'in yanlarına uzaklığı da öyledir.

> A style that sets what it is given of `shape`, `maxWidth`, `sideWidth`, `margin`, `elevation`, `handleWidth`, `handleHeight`, `handlePadding`, `shadow`, `horizontalPadding` and `closeButtonShape`.
Şunlardan verilenleri belirleyen bir stil: `shape`, `maxWidth`, `sideWidth`, `margin`, `elevation`, `handleWidth`, `handleHeight`, `handlePadding`, `shadow`, `horizontalPadding` ve `closeButtonShape`.

### shape

> The corners that face the app: the top two of a sheet along the bottom edge. The ones at the window's edge are square.
Uygulamaya bakan köşeler: alt kenardaki bir sheet'in üstteki iki köşesi. Pencerenin kenarındakiler düzdür.

### maxWidth

> The widest a sheet along the bottom edge gets. In a wider window it stays in the middle of the edge.
Alt kenardaki bir sheet'in en çok genişliği. Daha geniş bir pencerede sheet kenarın ortasında durur.

### sideWidth

> How wide a sheet along a side is, where the window leaves it that room.
Yan kenardaki bir sheet'in genişliği, pencere ona o kadar yer bırakıyorsa.

### margin

> What is kept clear between the sheet and the far side of the window, so that the scrim shows there and a tap on it closes the sheet.
Sheet'le pencerenin karşı kenarı arasında boş bırakılan yer; böylece scrim orada görünür ve ona dokunmak sheet'i kapatır.

### elevation

> How high the sheet floats over the scrim, which is how large its shadow is.
Sheet'in scrim'in ne kadar üstünde durduğu, yani gölgesinin ne kadar büyük olduğu.

### handleWidth

> How long the handle is, which a sheet along the bottom edge draws while a drag can move it.
Tutamağın uzunluğu; alt kenardaki bir sheet onu, sürüklenebildiği sürece çizer.

### handleHeight

> How thick the handle is.
Tutamağın kalınlığı.

### handlePadding

> The room above and below the handle.
Tutamağın üstündeki ve altındaki boşluk.

### shadow

> The sheet's shadow, drawn as a web page draws one, in place of `elevation`.
Sheet'in gölgesi, bir web sayfasının çizdiği gibi çizilir; `elevation`'ın yerine geçer.

### horizontalPadding

> How far the title and the cross stand from the sheet's sides: the theme's `lg` spacing unless given. What the sheet holds has its own.
Başlığın ve çarpının sheet'in yanlarından ne kadar içeride durduğu: verilmezse temanın `lg` boşluğu. Sheet'in içindekilerin kendi boşluğu vardır.

### closeButtonShape

> The shape of the button a side sheet's cross stands in, drawn as an outlined `PantrixIconButton` is and as large as the theme's: none unless given, and the cross stands alone.
Yan sheet'in çarpısının içinde durduğu düğmenin şekli; çerçeveli bir `PantrixIconButton` gibi çizilir ve temanınki kadar büyüktür. Verilmezse yoktur, çarpı tek başına durur.

## PantrixSheetColors

> What a sheet is painted with, for one that does not take the theme's colours: a colour that is set is used, and one that is left out stays the theme's.
Temanın renklerini almayan bir sheet'in boyandığı renkler: verilen renk kullanılır, verilmeyen temanınki kalır.

> A `container` that is one of the theme's role colours brings the colour the theme pairs with it for the title, the handle and the close icon, unless those are given too.
Temanın rol renklerinden biri olan bir `container`, ayrıca verilmedikçe başlık, tutamak ve kapatma ikonu için temanın onunla eşlediği rengi getirir.

> Colours that set what they are given of `container`, `title`, `handle`, `closeIcon`, `scrim`, `content`, `closeContainer` and `closeBorder`.
Şunlardan verilenleri belirleyen renkler: `container`, `title`, `handle`, `closeIcon`, `scrim`, `content`, `closeContainer` ve `closeBorder`.

### container

> The sheet's fill: the theme's `surface`.
Sheet'in dolgusu: temanın `surface`'ı.

### handle

> The handle, as it is drawn, with its own opacity: the theme's `textSecondary` at 40 %.
Tutamak, çizildiği hâliyle, kendi saydamlığıyla: temanın `textSecondary`'si, %40.

### closeIcon

> The icon of a side sheet's close button: the theme's `onSurface`.
Yan sheet'in kapatma düğmesinin ikonu: temanın `onSurface`'ı.

### scrim

> The dimming laid over the app behind the sheet, with its own opacity: the theme's `scrim`.
Sheet'in arkasında uygulamanın üstüne serilen karartma, kendi saydamlığıyla: temanın `scrim`'i.

### content

> What the sheet holds is written in, where it gives no colour of its own. On the theme's own grounds each thing in it keeps the theme's default; on a fill, the colour the theme pairs with it, and the `title`'s where no role has that fill.
Sheet'in içindekilerin, kendi rengini vermediği yerde yazıldığı renk. Temanın kendi zeminlerinde içindeki her şey temanın varsayılanında kalır; bir dolguda temanın onunla eşlediği renktir, o dolgu hiçbir rolde yoksa `title`'ınki.

### closeContainer

> The fill of the button the cross stands in, where the style has a `closeButtonShape`: none unless given.
Çarpının içinde durduğu düğmenin dolgusu, stilin bir `closeButtonShape`'i varsa: verilmezse yoktur.

### closeBorder

> The edge of that button: the theme's `border`, or the colour the theme pairs with a `container` that is one of its role colours.
O düğmenin kenarı: temanın `border`'ı ya da `container` temanın rol renklerinden biriyse temanın onunla eşlediği renk.
