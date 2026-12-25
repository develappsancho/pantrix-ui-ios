## View.pantrixModal

> Shows a modal of the app's own over the window: a scrim, and over it content the app draws.
Pencerenin üstünde uygulamanın kendi modalını gösterir: bir scrim ve onun üstünde uygulamanın çizdiği içerik.

> It is what a dialog and the command palette stand on, for a layer neither of them draws: a search with filters of its own, a picture shown large, an editor that fills a phone.
Dialog'un ve komut paletinin üstünde durduğu katmandır; ikisinin de çizmediği bir katman için: kendi süzgeçleri olan bir arama, büyük gösterilen bir resim, telefonu dolduran bir düzenleyici.

### content

> What the modal shows, drawn by the app.
Modalın gösterdiği, uygulamanın çizdiği içerik.

### dismissOnBack

> Whether Escape and a screen reader's own way out close it.
Escape'in ve ekran okuyucunun kendi kapatma hareketinin onu kapatıp kapatmadığı.

### dismissOnScrimClick

> Whether a press on the scrim closes it.
Scrim'e basmanın onu kapatıp kapatmadığı.

### margin

> The room kept between the content and the window's safe area, the theme's `xl` on every side unless given. It is part of the scrim: a press in it closes the modal. None, with content that fills what it is given, makes the content the whole safe area.
İçerikle pencerenin güvenli alanı arasında bırakılan boşluk; verilmezse her yanda temanın `xl`'i. Scrim'in parçasıdır: ona basmak modalı kapatır. Boşluk sıfırsa ve içerik kendisine verileni dolduruyorsa içerik bütün güvenli alan olur.

### paneTitle

> What a screen reader says as the modal appears: what it is, in a word or two.
Modal açılınca ekran okuyucunun söylediği: ne olduğu, bir iki sözle.

### position

> Where the content stands: in the middle of the window, or near its top.
İçeriğin nerede durduğu: pencerenin ortasında ya da üstüne yakın.

### scrimColor

> What is drawn over the app while the modal is shown: the theme's `scrim` unless given. The theme's background makes the modal a page of its own.
Modal gösterilirken uygulamanın üstüne çizilen: verilmezse temanın `scrim`'i. Temanın zemini, modalı kendi başına bir sayfa yapar.

### tagKey

> The modal's automation key: its content is `Modal_<tagKey>`. Without one it has no tag.
Modalın otomasyon anahtarı: içeriği `Modal_<tagKey>` olur. Anahtar verilmezse etiketi yoktur.

### visible

> Whether the modal is shown. It is set to false as the person closes it.
Modalın gösterilip gösterilmediği. Kullanıcı kapatınca false yapılır.

## PantrixModalPosition

> Where a modal's content stands in the window, which also says how it comes and goes.
Bir modalın içeriğinin pencerede nerede durduğu; nasıl girip çıktığını da bu söyler.

### center

> In the middle of the window's safe area, fading and growing in, as a dialog does.
Pencerenin güvenli alanının ortasında; bir dialog gibi belirerek ve büyüyerek girer.

### top

> Near the top of the window's safe area: a search or a palette, whose field stays where it is while what is under it grows and shrinks.
Pencerenin güvenli alanının üstüne yakın: altındakiler büyüyüp küçülürken alanı yerinde kalan bir arama ya da bir palet.
