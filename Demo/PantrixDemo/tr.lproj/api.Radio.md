## PantrixRadioButton

> A radio button: a ring that is selected or not, and the label it is the ring of. One of several, of which one is chosen.
Bir radyo düğmesi: seçili olan ya da olmayan bir halka ve ait olduğu etiket. Biri seçilen birkaç seçenekten biridir.

> It is almost always used through `PantrixRadioGroup`, which lays the options out, moves the selection with the arrow keys and binds it to a form's field. By itself it is for options in a layout a group cannot make.
Neredeyse her zaman `PantrixRadioGroup` ile kullanılır: grup seçenekleri dizer, seçimi ok tuşlarıyla taşır ve bir formun alanına bağlar. Tek başına, bir grubun kuramayacağı bir düzendeki seçenekler içindir.

### accessibilityLabel

> What a screen reader calls the radio button in place of its label, for one that has none.
Etiketi olmayan bir radyo düğmesi için, ekran okuyucunun ona etiketinin yerine verdiği ad.

### action

> Chooses the option.
Seçeneği seçer.

### colors

> The radio button's own colours, in place of the theme's. A disabled ring and one in error keep the theme's.
Radyo düğmesinin kendi renkleri, temanınkilerin yerine. Devre dışı ve hatalı halka temanınkileri korur.

### controlPosition

> Where the ring stands beside its label.
Halkanın etiketinin hangi yanında durduğu.

### error

> Whether the choice is wrong or missing: the ring and the supporting text turn to the danger role.
Seçimin yanlış ya da eksik olup olmadığı: halka ve yardım metni danger rolüne döner.

### label

> The text beside the ring: part of the target, and the radio button's name for a screen reader.
Halkanın yanındaki metin: hedefin bir parçası ve radyo düğmesinin ekran okuyucudaki adı.

### labelStyle

> The type the label is set in: the theme's `label` unless given.
Etiketin yazıldığı yazı stili: verilmezse temanın `label`'ı.

### selected

> Whether this is the option that is chosen.
Bunun seçilen seçenek olup olmadığı.

### style

> This radio button's own changes to the theme's `PantrixRadioStyle`.
Bu radyo düğmesinin, temanın `PantrixRadioStyle`'ında yaptığı değişiklikler.

### supportingTextStyle

> The type the supporting text is set in: the theme's `footnote` unless given. A colour in it is the help's while the radio button can be used and is not in error.
Yardım metninin yazıldığı yazı stili: verilmezse temanın `footnote`'u. İçindeki bir renk, radyo düğmesi kullanılabilirken ve hatalı değilken yardım metnininkidir.

### tagKey

> The radio button's automation key: it is `RadioButton_<tagKey>`. Without one it has no tag.
Radyo düğmesinin otomasyon anahtarı: radyo düğmesi `RadioButton_<tagKey>` adını alır. Anahtar verilmezse etiketi yoktur.

## PantrixRadioGroup

> A choice of one among some options, under a label, with help or an error's message below.
Birkaç seçenekten birinin seçimi; bir etiketin altında durur, altında da yardım metni ya da bir hatanın mesajı.

> The options stand one under another, or side by side: as many on a line as the width takes, and the rest on the next. The arrow keys of a keyboard move the choice.
Seçenekler alt alta ya da yan yana durur: bir satırda genişliğin aldığı kadarı, kalanı sonrakinde. Bir klavyenin ok tuşları seçimi taşır.

### colors

> The colours every option is drawn in, in place of the theme's.
Her seçeneğin çizildiği renkler, temanınkilerin yerine.

### controlPosition

> Where each option's ring stands beside its label. After it, one under another, the rings line up at the group's end.
Her seçeneğin halkasının, etiketinin hangi yanında durduğu. Etiketten sonra durduklarında, alt alta seçeneklerin halkaları grubun sonunda hizalanır.

### error

> Whether the choice is wrong or missing: the rings and the supporting text turn to the danger role.
Seçimin yanlış ya da eksik olup olmadığı: halkalar ve yardım metni danger rolüne döner.

### label

> What the choice is, written over the options: the group's name for a screen reader.
Seçimin ne olduğu, seçeneklerin üstünde yazılı: grubun ekran okuyucudaki adı.

### options

> The options, in order.
Seçenekler, sırasıyla.

### orientation

> Whether the options stand one under another or side by side.
Seçeneklerin alt alta mı yan yana mı durduğu.

### selected

> The value of the option that is chosen. Nil, or a value no option has, chooses none.
Seçilen seçeneğin değeri. Nil ya da hiçbir seçeneğin olmayan bir değer hiçbirini seçmez.

### style

> This group's own changes to the theme's `PantrixRadioStyle`.
Bu grubun, temanın `PantrixRadioStyle`'ında yaptığı değişiklikler.

### supportingText

> Help under the options in a smaller type, or the message while there is an error.
Seçeneklerin altında, daha küçük bir yazıyla yardım metni ya da bir hata varken mesaj.

### tagKey

> The group's automation key: the group is `RadioGroup_<tagKey>`, and its options are named inside it.
Grubun otomasyon anahtarı: grup `RadioGroup_<tagKey>` adını alır, seçenekleri de onun içinde adlandırılır.

> Makes a group one of whose options is always chosen.
Seçeneklerinden biri her zaman seçili olan bir grup oluşturur.

### controlPosition

> Where each option's ring stands beside its label.
Her seçeneğin halkasının, etiketinin hangi yanında durduğu.

### error

> Whether the choice is wrong: the rings and the supporting text turn to the danger role.
Seçimin yanlış olup olmadığı: halkalar ve yardım metni danger rolüne döner.

### selected

> The value of the option that is chosen.
Seçilen seçeneğin değeri.

> Makes a group that is a form's field, nothing chosen at first: its value, its error and its key are the field's.
Bir formun alanı olan, başlangıçta hiçbir şeyin seçili olmadığı bir grup oluşturur: değeri, hatası ve anahtarı alanınkidir.

### supportingText

> Help under the options, while the field has no error to show there.
Alanın orada gösterecek bir hatası yokken, seçeneklerin altındaki yardım metni.

> Makes a group that is a form's field, one of whose options is always chosen.
Bir formun alanı olan, seçeneklerinden biri her zaman seçili bir grup oluşturur.

## PantrixRadioOption

> One option of a `PantrixRadioGroup`.
Bir `PantrixRadioGroup`'un bir seçeneği.

### enabled

> Whether the option can be chosen.
Seçeneğin seçilip seçilemeyeceği.

### label

> The visible text, and the option's name for a screen reader.
Görünen metin ve seçeneğin ekran okuyucudaki adı.

### supportingText

> What is written under the label in a smaller type, or nil for nothing.
Etiketin altında daha küçük bir yazıyla yazılan ya da hiçbir şey için nil.

### tagKey

> The option's automation key, or nil for its place in the group.
Seçeneğin otomasyon anahtarı ya da gruptaki yeri için nil.

### value

> What the group's selection is once the option is chosen.
Seçenek seçilince grubun seçiminin aldığı değer.

### supportingText

> What is written under the label in a smaller type, to say what the option is: a price, how long a delivery takes.
Seçeneğin ne olduğunu söylemek için etiketin altında daha küçük bir yazıyla yazılan: bir fiyat, bir teslimatın ne kadar sürdüğü.

### enabled

> Whether the option can be chosen. The arrow keys pass by one that cannot.
Seçeneğin seçilip seçilemeyeceği. Ok tuşları seçilemeyeni atlar.

### tagKey

> The option's automation key: the option is `RadioButton_<tagKey>` inside the tag of its group.
Seçeneğin otomasyon anahtarı: seçenek, grubunun etiketinin içinde `RadioButton_<tagKey>` adını alır.

## PantrixRadioStyle

> `PantrixRadioButton`'s ring and the dot in it.
`PantrixRadioButton`'ın halkası ve içindeki nokta.

> A style that sets what it is given of `size`, `dotSize` and `strokeWidth`.
Şunlardan verilenleri belirleyen bir stil: `size`, `dotSize` ve `strokeWidth`.

### size

> The ring's width and height, its line included.
Çizgisi içinde, halkanın genişliği ve yüksekliği.

### dotSize

> The width and height of the dot in a selected ring.
Seçili bir halkanın içindeki noktanın genişliği ve yüksekliği.

### strokeWidth

> How thick the ring's line is.
Halkanın çizgisinin kalınlığı.

### scaled

> Nothing here is air: the ring, its dot and its line stay as they are.
Buradaki hiçbir şey boşluk değildir: halka, noktası ve çizgisi olduğu gibi kalır.

## PantrixRadioColors

> What a `PantrixRadioButton` and the options of a `PantrixRadioGroup` are painted with, for ones that do not take the theme's: a colour that is set is used, and one that is left out stays the theme's role.
Temanın renklerini almayan bir `PantrixRadioButton`'ın ve bir `PantrixRadioGroup`'un seçeneklerinin boyandığı renkler: verilen renk kullanılır, verilmeyen temanın rolünde kalır.

> Colours that set what they are given of `selected` and `unselected`.
`selected` ve `unselected`'dan verilenleri belirleyen renkler.

### selected

> The ring and the dot of the option that is chosen: the theme's `primary`.
Seçilen seçeneğin halkası ve noktası: temanın `primary` rengi.

### unselected

> The ring of an option that is not: the theme's `borderStrong`, since an empty ring is nothing but its line.
Seçilmeyen bir seçeneğin halkası: temanın `borderStrong` rengi, çünkü boş bir halka çizgisinden ibarettir.
