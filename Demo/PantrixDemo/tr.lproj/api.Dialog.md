## View.pantrixDialog

> Shows a dialog over the window: a decision or a message that stops the app until the person deals with it.
Pencerenin üstünde bir dialog gösterir: kullanıcı onunla ilgilenene kadar uygulamayı durduran bir karar ya da mesaj.

> The dialog stands in the middle of the window over a scrim, and is modal: nothing behind it takes a press, and a screen reader stays inside it. It closes on a press on the scrim, on Escape and by a screen reader's own way out, unless `dismissible` is false. What stands in `actions` does only what its own action does: one that ends the dialog sets `visible` to false there. Put the safe choice first: "Cancel" before "Delete".
Dialog pencerenin ortasında, bir scrim'in üstünde durur ve modaldır: arkasındaki hiçbir şeye basılamaz, ekran okuyucu içinden çıkmaz. `dismissible` false olmadıkça scrim'e basmak, Escape ve ekran okuyucunun kendi kapatma hareketi onu kapatır. `actions`'ta duran yalnızca kendi eylemini yapar: dialog'u bitiren biri `visible`'ı orada false yapar. Güvenli seçeneği başa koy: "Vazgeç", "Sil"den önce.

### actions

> The buttons at the dialog's end, which go on to another line where they do not fit.
Dialog'un sonundaki düğmeler; sığmadıklarında alt satıra geçerler.

### colors

> The dialog's own colours, in place of the theme's.
Dialog'un kendi renkleri, temanınkilerin yerine.

### content

> What else the dialog holds, under the message: a field of a form, a list of choices.
Dialog'un mesajın altında başka ne tuttuğu: bir form alanı, bir seçenek listesi.

### dismissible

> Whether a press on the scrim and Escape close it. Turn it off only where the person must choose one of `actions`.
Scrim'e basmanın ve Escape'in onu kapatıp kapatmadığı. Yalnızca kullanıcının `actions`'tan birini seçmek zorunda olduğu yerde false ver.

### icon

> An icon above the title, which stands in the middle then.
Başlığın üstünde bir ikon; o zaman başlık ortada durur.

### message

> What stands under the title. It scrolls with `content` where the window is short.
Başlığın altında duran. Pencere kısaysa `content` ile birlikte kayar.

### style

> This dialog's own changes to the theme's `PantrixDialogStyle`.
Bu dialog'un, temanın `PantrixDialogStyle`'ında yaptığı değişiklikler.

### tagKey

> The dialog's automation key: it is `Dialog_<tagKey>`. Without one it has no tag.
Dialog'un otomasyon anahtarı: dialog `Dialog_<tagKey>` olur. Anahtar verilmezse etiketi yoktur.

### title

> What the dialog is about, as a short question or statement. Nil or blank for none: no line is kept for it, and a screen reader says no name as the dialog appears.
Dialog'un ne hakkında olduğu, kısa bir soru ya da cümle olarak. Olmayacaksa nil ya da boş: ona satır ayrılmaz ve dialog açılınca ekran okuyucu bir ad söylemez.

### visible

> Whether the dialog is shown. It is set to false as the person closes it; a binding of the app's own can keep it open.
Dialog'un gösterilip gösterilmediği. Kullanıcı kapatınca false yapılır; uygulamanın kendi yazdığı bir bağ onu açık tutabilir.

## PantrixDialogStyle

> The geometry of a dialog, which `pantrixDialog` shows.
`pantrixDialog`'un gösterdiği dialog'un geometrisi.

> The padding and the gaps between the title, the message and the actions are the theme's spacing.
İç boşluk ile başlığın, mesajın ve eylemlerin arasındaki boşluklar temanın boşluk ölçeğindendir.

> A style that sets what it is given of `shape`, `minWidth`, `maxWidth`, `margin`, `elevation`, `iconSize`, `shadow`, `iconContainerSize`, `iconShape` and `headerAlignment`.
Şunlardan verilenleri belirleyen bir stil: `shape`, `minWidth`, `maxWidth`, `margin`, `elevation`, `iconSize`, `shadow`, `iconContainerSize`, `iconShape` ve `headerAlignment`.

### shape

> The dialog's corners.
Dialog'un köşeleri.

### minWidth

> The narrowest the dialog gets, however short what it says is.
Dialog'un en az genişliği, söylediği ne kadar kısa olursa olsun.

### maxWidth

> The widest the dialog gets: longer text wraps. A dialog that holds content of the caller's is this wide.
Dialog'un en çok genişliği: daha uzun yazı alt satıra geçer. Çağıranın içeriğini taşıyan dialog bu genişliktedir.

### margin

> What is kept clear between the dialog and the window's edges, so that the scrim still shows around it in a small window.
Dialog'la pencerenin kenarları arasında boş bırakılan yer; böylece küçük bir pencerede de çevresinde scrim görünür.

### elevation

> How high the dialog floats over the scrim, which is how large its shadow is.
Dialog'un scrim'in ne kadar üstünde durduğu, yani gölgesinin ne kadar büyük olduğu.

### iconSize

> The size of the icon above the title.
Başlığın üstündeki ikonun boyutu.

### shadow

> The dialog's shadow, drawn as a web page draws one, in place of `elevation`.
Dialog'un gölgesi, bir web sayfasının çizdiği gibi çizilir; `elevation`'ın yerine geçer.

### iconContainerSize

> How large the tile is that the icon stands in the middle of: none unless given.
İkonun ortasında durduğu karonun boyutu: verilmezse karo yoktur.

### iconShape

> The corners of that tile: the medium step of the shape scale unless given.
O karonun köşeleri: verilmezse şekil ölçeğinin orta adımı.

### headerAlignment

> Where the icon, the title and the message stand across the dialog: in the middle under an icon and at the start without one, unless `leading` sets them at the start.
İkonun, başlığın ve mesajın dialog'un eninde nerede durduğu: ikon varsa ortada, yoksa başta; `leading` verilirse hep başta.

## PantrixDialogColors

> What a dialog is painted with, for one that does not take the theme's colours: a colour that is set is used, and one that is left out stays the theme's.
Temanın renklerini almayan bir dialog'un boyandığı renkler: verilen renk kullanılır, verilmeyen temanınki kalır.

> A `container` that is one of the theme's role colours brings the colour the theme pairs with it for the title, the message and the icon, unless those are given too. A fill no role has does not: what reads on it is the caller's to give.
Temanın rol renklerinden biri olan bir `container`, ayrıca verilmedikçe başlık, mesaj ve ikon için temanın onunla eşlediği rengi getirir. Hiçbir rolde olmayan bir dolgu bunu getirmez: üstünde okunan rengi çağıran verir.

> Colours that set what they are given of `container`, `title`, `message`, `icon`, `scrim`, `iconContainer` and `content`.
Şunlardan verilenleri belirleyen renkler: `container`, `title`, `message`, `icon`, `scrim`, `iconContainer` ve `content`.

### container

> The dialog's fill: the theme's `surface`.
Dialog'un dolgusu: temanın `surface`'ı.

### message

> The message under the title: the theme's `textSecondary`.
Başlığın altındaki mesaj: temanın `textSecondary`'si.

### icon

> The icon above the title: the primary role's `color`.
Başlığın üstündeki ikon: birincil rolün `color`'ı.

### scrim

> The dimming laid over the app behind the dialog, with its own opacity: the theme's `scrim`.
Dialog'un arkasında uygulamanın üstüne serilen karartma, kendi saydamlığıyla: temanın `scrim`'i.

### iconContainer

> The tile under the icon, where the style gives one: the primary role's `container`.
Stil bir karo veriyorsa ikonun altındaki karo: birincil rolün `container`'ı.

### content

> What the dialog holds is written in, where it gives no colour of its own. On the theme's own grounds each thing in it keeps the theme's default; on a fill, the colour the theme pairs with it, and the `title`'s where no role has that fill.
Dialog'un içindekilerin, kendi rengini vermediği yerde yazıldığı renk. Temanın kendi zeminlerinde içindeki her şey temanın varsayılanında kalır; bir dolguda temanın onunla eşlediği renktir, o dolgu hiçbir rolde yoksa `title`'ınki.
