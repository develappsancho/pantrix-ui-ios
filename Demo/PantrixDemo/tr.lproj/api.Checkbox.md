## PantrixCheckbox

> A checkbox: a box that is checked or not, and the label it is the box of.
Bir onay kutusu: işaretli olan ya da olmayan bir kutu ve ait olduğu etiket.

> The box, the label and the supporting text are one target: a press anywhere on them toggles the box, and a screen reader hears one checkbox, named by its label.
Kutu, etiket ve yardım metni tek bir hedeftir: herhangi birine basmak kutuyu değiştirir, ekran okuyucu da adını etiketinden alan tek bir onay kutusu duyar.

### accessibilityLabel

> What a screen reader calls the checkbox in place of its label, for one that has none.
Etiketi olmayan bir onay kutusu için, ekran okuyucunun ona etiketinin yerine verdiği ad.

### checked

> Whether the box is checked.
Kutunun işaretli olup olmadığı.

### colors

> The checkbox's own colours, in place of the theme's. A disabled box and one in error keep the theme's.
Onay kutusunun kendi renkleri, temanınkilerin yerine. Devre dışı ve hatalı kutu temanınkileri korur.

### controlPosition

> Where the box stands beside its label.
Kutunun etiketinin hangi yanında durduğu.

### error

> Whether the value is wrong: the box and the supporting text turn to the danger role.
Değerin yanlış olup olmadığı: kutu ve yardım metni danger rolüne döner.

### label

> The text beside the box: part of the target, and the checkbox's name for a screen reader.
Kutunun yanındaki metin: hedefin bir parçası ve onay kutusunun ekran okuyucudaki adı.

### style

> This checkbox's own changes to the theme's `PantrixCheckboxStyle`.
Bu onay kutusunun, temanın `PantrixCheckboxStyle`'ında yaptığı değişiklikler.

### supportingText

> Help under the label in a smaller type, or the message while there is an error.
Etiketin altında, daha küçük bir yazıyla yardım metni ya da bir hata varken mesaj.

### tagKey

> The checkbox's automation key: it is `Checkbox_<tagKey>`. Without one it has no tag.
Onay kutusunun otomasyon anahtarı: onay kutusu `Checkbox_<tagKey>` adını alır. Anahtar verilmezse etiketi yoktur.

> Makes a checkbox that is a form's field: its value, its error and its key are the field's.
Bir formun alanı olan bir onay kutusu oluşturur: değeri, hatası ve anahtarı alanınkidir.

> A rule's message shows after the first toggle, or once the form is submitted, and not on a form nobody has touched. It takes the place of the supporting text.
Bir kuralın mesajı ilk değişiklikten sonra ya da form gönderilince görünür, kimsenin dokunmadığı bir formda görünmez. Yardım metninin yerini alır.

### colors

> The checkbox's own colours, in place of the theme's.
Onay kutusunun kendi renkleri, temanınkilerin yerine.

### field

> The form's field.
Formun alanı.

### supportingText

> Help under the label, while the field has no error to show there.
Alanın orada gösterecek bir hatası yokken, etiketin altındaki yardım metni.

### readOnly

> Whether it only shows what was chosen: it takes no press, no focus and no finger's room, and is not drawn as disabled.
Yalnızca seçileni gösterip göstermediği: basış ve odak almaz, parmağa yer ayırmaz, devre dışı gibi de çizilmez.

## PantrixTriStateCheckbox

> A checkbox with a third state: what a "select all" shows over a list that is partly selected.
Üçüncü bir durumu olan onay kutusu: bir kısmı seçili bir listenin üstündeki "tümünü seç"in gösterdiği.

> What a press leads to is the caller's to say: `action` only asks. In everything else it is a `PantrixCheckbox`.
Bir basışın neye yol açacağını çağıran söyler: `action` yalnızca ister. Geri kalan her şeyde bir `PantrixCheckbox`'tır.

### state

> Checked, not checked, or some of both.
İşaretli, işaretsiz ya da ikisinden de biraz.

## PantrixCheckboxState

> What a checkbox with a third state shows.
Üçüncü bir durumu olan onay kutusunun ne gösterdiği.

### on

> The box is checked.
Kutu işaretlidir.

### off

> The box is empty.
Kutu boştur.

### indeterminate

> Some of what the box stands for is chosen and some is not: a dash.
Kutunun temsil ettiklerinin bir kısmı seçili, bir kısmı değildir: bir çizgi.

## PantrixCheckboxStyle

> `PantrixCheckbox`'s box, its size, its corners, its edge and its tick, and the type of the words beside it.
`PantrixCheckbox`'ın kutusu, boyutu, köşeleri, kenarı ve işareti ile yanındaki sözcüklerin yazısı.

> A style that sets what it is given of `size`, `shape`, `strokeWidth`, `checkStrokeWidth`, `labelRole`, `labelWeight` and `supportingRole`.
Şunlardan verilenleri belirleyen bir stil: `size`, `shape`, `strokeWidth`, `checkStrokeWidth`, `labelRole`, `labelWeight` ve `supportingRole`.

### size

> The box's width and height, its edge included.
Kenarı içinde, kutunun genişliği ve yüksekliği.

### shape

> The box's corners: a step of the brand's shape scale, so that a brand with square corners has square boxes.
Kutunun köşeleri: markanın şekil ölçeğinin bir adımı; köşeleri dik bir markanın kutuları da diktir.

### strokeWidth

> How thick the box's edge is, and the tick's and the dash's line unless `checkStrokeWidth` is given.
Kutunun kenarının ve `checkStrokeWidth` verilmedikçe işaretin ve çizginin kalınlığı.

### checkStrokeWidth

> How thick the tick's and the dash's line is.
İşaretin ve çizginin kalınlığı.

### supportingRole

> The role the help under the label and an error's message are set in: `footnote` unless given.
Etiketin altındaki yardım metninin ve bir hatanın mesajının yazıldığı rol: verilmezse `footnote`.

### scaled

> Nothing here is air: the box, its corners, its edge and its tick stay, and the type scales by itself.
Buradaki hiçbir şey boşluk değildir: kutu, köşeleri, kenarı ve işareti olduğu gibi kalır, yazı da kendiliğinden ölçeklenir.

## PantrixCheckboxColors

> What a `PantrixCheckbox` is painted with, for one that does not take the theme's: a colour that is set is used, and one that is left out stays the theme's role.
Temanın renklerini almayan bir `PantrixCheckbox`'ın boyandığı renkler: verilen renk kullanılır, verilmeyen temanın rolünde kalır.

> Colours that set what they are given of `checked`, `checkmark` and `border`.
`checked`, `checkmark` ve `border`'dan verilenleri belirleyen renkler.

### checked

> The box's fill when it is checked or indeterminate: the theme's `primary`.
Kutu işaretli ya da belirsizken dolgusu: temanın `primary` rengi.

### checkmark

> The tick and the dash on the fill: the colour that reads on `checked`.
Dolgunun üstündeki işaret ve çizgi: `checked`'in üstünde okunan renk.

### border

> The box's edge when it is not checked: the theme's `borderStrong`, since an empty box is nothing but its edge.
Kutu işaretli değilken kenarı: temanın `borderStrong` rengi, çünkü boş bir kutu kenarından ibarettir.
