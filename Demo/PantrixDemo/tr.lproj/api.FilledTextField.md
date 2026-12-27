## PantrixFilledTextField

> A text field drawn as a filled box with its label inside: in the box's middle while the field is empty, and small over the text from the moment it is typed into.
Etiketi içinde duran dolgulu bir kutu olarak çizilen metin alanı: etiket alan boşken kutunun ortasında, içine yazılmaya başlandığı andan sonra metnin üstünde ve küçüktür.

### label

> What the field is for, in the box: over the text once there is one. A screen reader hears it as the field's name.
Alanın ne için olduğu, kutunun içinde: bir metin olunca onun üstünde. Ekran okuyucu onu alanın adı olarak duyar.

### placeholder

> What stands in the field while it is empty, once the label has risen.
Etiket yukarı çıktıktan sonra, alan boşken içinde duran.

### style

> This field's own changes to the theme's `PantrixFilledTextFieldStyle`.
Bu alanın, temanın `PantrixFilledTextFieldStyle`'ında yaptığı değişiklikler.

### tagKey

> The field's automation key: the field is `FilledTextField_<tagKey>`, and its button that empties it `FilledTextFieldClear_<tagKey>`. Without one it has no tag.
Alanın otomasyon anahtarı: alan `FilledTextField_<tagKey>`, onu boşaltan düğme `FilledTextFieldClear_<tagKey>` adını alır. Anahtar verilmezse etiketi yoktur.

## PantrixFilledTextFieldStyle

> The geometry of `PantrixFilledTextField` and of every field that is drawn as it is: a filled box with the label inside.
`PantrixFilledTextField`'ın ve onun gibi çizilen her alanın geometrisi: etiketi içinde duran dolgulu bir kutu.

> A style that sets what it is given of `shape`, `height`, `minWidth`, `horizontalPadding`, `verticalPadding`, `iconPadding`, `iconSize`, `borderWidth`, `textRole`, `textWeight`, `placeholderWeight` and `keepsLabelRaised`.
Şunlardan verilenleri belirleyen bir stil: `shape`, `height`, `minWidth`, `horizontalPadding`, `verticalPadding`, `iconPadding`, `iconSize`, `borderWidth`, `textRole`, `textWeight`, `placeholderWeight` ve `keepsLabelRaised`.

### shape

> The box's shape. A fully round one is a pill while the field holds one line, and `.large` with several.
Kutunun şekli. Tam yuvarlak bir kutu, alan tek satır tutarken bir haptır, birkaç satırla `.large`'dır.

### height

> The least the box is tall, with the label's line and the text's in it.
İçindeki etiketin ve metnin satırlarıyla birlikte kutunun en az yüksekliği.

### verticalPadding

> The room over the label's line and under the text's last.
Etiketin satırının üstündeki ve metnin son satırının altındaki boşluk.

### borderWidth

> How thick the outline is: under a pointer, with the focus, with an error, and at rest where the colours have an `outline`.
Çerçevenin kalınlığı: imleç üstündeyken, odakta, hatada, renklerin bir `outline`'ı varsa dinlenirken de.

### textRole

> The role the text is typed in, and the placeholder and the label at rest set in: the body's unless given.
Metnin, yer tutucunun ve dinlenen etiketin yazıldığı rol: verilmezse body rolü.

### textWeight

> The weight of the typed text: medium unless given. The placeholder and the label keep their role's.
Yazılan metnin kalınlığı: verilmezse orta. Yer tutucu ve etiket kendi rollerininkinde kalır.

### placeholderWeight

> The weight of the placeholder: its role's unless given.
Yer tutucunun kalınlığı: verilmezse rolününki.

### keepsLabelRaised

> Whether the label stays small at the box's top while the field is empty, with the placeholder under it, and does not fill the box at rest.
Alan boşken etiketin kutunun üstünde, altında yer tutucuyla küçük kalıp kalmadığı; dinlenirken kutuyu doldurmaz.

## PantrixFilledTextFieldColors

> What a `PantrixFilledTextField` is painted with, for one that does not take the theme's: a colour that is set is used, and one that is left out stays the theme's role.
Temanın renklerini almayan bir `PantrixFilledTextField`'ın boyandığı renkler: verilen renk kullanılır, verilmeyen temanın rolünde kalır.

> They are the colours of a field that can be used. A disabled one has no fill and is written in the theme's disabled text.
Kullanılabilen bir alanın renkleridir. Devre dışı bir alanın dolgusu yoktur ve temanın devre dışı yazı rengiyle yazılır.

> Colours that set what they are given of `container`, `focusedContainer`, `hoveredOutline`, `focusedOutline`, `error`, `text`, `label`, `placeholder`, `supportingText`, `icon`, `cursor` and `outline`.
`container`, `focusedContainer`, `hoveredOutline`, `focusedOutline`, `error`, `text`, `label`, `placeholder`, `supportingText`, `icon`, `cursor` ve `outline`'dan verilenleri belirleyen renkler.

### container

> The box's fill at rest: the neutral role's `container`.
Dinlenirken kutunun dolgusu: neutral rolünün `container` rengi.

### focusedContainer

> The fill with the focus and with an error: the theme's `surface`.
Odakta ve hatada dolgu: temanın `surface` rengi.

### hoveredOutline

> The outline under a pointer: the theme's `borderHover`.
İmleç üstündeyken çerçeve: temanın `borderHover` rengi.

### focusedOutline

> The outline with the focus: the theme's `primary`.
Odakta çerçeve: temanın `primary` rengi.

### error

> What says that the text is wrong, the outline, the message and the caret: the theme's `danger`.
Metnin yanlış olduğunu söyleyenler, çerçeve, mesaj ve yazı imleci: temanın `danger` rengi.

### label

> The label: the theme's `textSecondary`.
Etiket: temanın `textSecondary` rengi.

### placeholder

> The placeholder: the theme's `textSecondary`.
Yer tutucu: temanın `textSecondary` rengi.

### outline

> The outline at rest: none unless given.
Dinlenirken çerçeve: verilmezse yoktur.
