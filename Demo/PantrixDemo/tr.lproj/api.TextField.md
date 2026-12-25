## PantrixTextField

> A field a person types a line of text in, or several: a box with its label over it and its help under it.
Kişinin bir ya da birkaç satır metin yazdığı alan: etiketi üstünde, yardım metni altında duran bir kutu.

> It is the system's own field: the keyboard, the caret, the selection and the corrections are iOS's, and SwiftUI's modifiers say what the keyboard is and what its return key does.
Sistemin kendi alanıdır: klavye, yazı imleci, seçim ve düzeltmeler iOS'undur; klavyenin ne olduğunu ve return tuşunun ne yaptığını SwiftUI'ın değiştiricileri söyler.

### accessibilityLabel

> What a screen reader calls the field in place of its label, as a search field without one needs.
Ekran okuyucunun alana etiketinin yerine verdiği ad; etiketi olmayan bir arama alanına gerektiği gibi.

### colors

> The field's own colours, in place of the theme's.
Alanın kendi renkleri, temanınkilerin yerine.

### error

> Whether the text is wrong: the edge, the message and the caret turn to the danger role, and a screen reader is told.
Metnin yanlış olup olmadığı: kenarlık, mesaj ve yazı imleci danger rolüne döner, ekran okuyucuya da söylenir.

### inputTransformation

> What is done to a text as it is typed. A limit counts what is left of it.
Metne yazılırken ne yapıldığı. Sınır, ondan geriye kalanı sayar.

### label

> What the field is for, over the box. A screen reader hears it as the field's name.
Alanın ne için olduğu, kutunun üstünde. Ekran okuyucu onu alanın adı olarak duyar.

### leadingIcon

> What stands in the slot before the text: a `PantrixIcon`, which is drawn in the field's own colour.
Metnin önündeki yuvada duran: alanın kendi renginde çizilen bir `PantrixIcon`.

### maxLength

> The most characters the text may have. An edit that passes it is turned down whole.
Metnin en çok kaç karakter olabileceği. Bunu aşan değişiklik bütünüyle geri çevrilir.

### maxLines

> The most lines a field of several is tall. A longer text scrolls inside.
Birkaç satırlık bir alanın en çok kaç satır boyunda olduğu. Daha uzun bir metin içeride kayar.

### minLines

> The least lines a field of several is tall.
Birkaç satırlık bir alanın en az kaç satır boyunda olduğu.

### optional

> Whether the label says that the field may stay empty.
Etiketin, alanın boş kalabileceğini söyleyip söylemediği.

### outputTransformation

> How the text is shown while it stays as it is: its characters in their order, with others between them, as a card's number is in groups of four.
Metin olduğu gibi kalırken nasıl gösterildiği: karakterleri kendi sırasında, aralarında başkalarıyla; bir kart numarasının dörtlü gruplar hâlinde yazılması gibi.

### placeholder

> What stands in the field while it is empty.
Alan boşken içinde duran.

### prefix

> What stands before the text on the same line: `https://`.
Metnin önünde, aynı satırda duran: `https://`.

### readOnly

> Whether the text can be read and copied, and not typed into.
Metnin yalnızca okunup kopyalanabilir olup olmadığı: içine yazılamaz.

### required

> Whether the label says that the field has to be filled in.
Etiketin, alanın doldurulması gerektiğini söyleyip söylemediği.

### selection

> What is selected, or where the caret stands, for a screen that moves it.
Neyin seçili olduğu ya da yazı imlecinin nerede durduğu, onu oynatan bir ekran için.

### showCharacterCount

> Whether a field with a limit shows how many characters there are.
Sınırı olan bir alanın kaç karakter olduğunu gösterip göstermediği.

### showClearButton

> Whether a field with a text has a button that empties it.
İçinde metin olan bir alanın onu boşaltan bir düğmesi olup olmadığı.

### singleLine

> Whether the text is one line, or wraps and takes the return key as a new line.
Metnin tek satır mı olduğu, yoksa satırlara bölünüp return tuşunu yeni satır olarak mı aldığı.

### style

> This field's own changes to the theme's `PantrixTextFieldStyle`.
Bu alanın, temanın `PantrixTextFieldStyle`'ında yaptığı değişiklikler.

### suffix

> What follows the text at the box's end: `kg`.
Kutunun sonunda metnin ardından gelen: `kg`.

### supportingText

> Help under the box, or the message while there is an error.
Kutunun altındaki yardım metni ya da bir hata varken mesaj.

### tagKey

> The field's automation key: the field is `TextField_<tagKey>`, and its button that empties it `TextFieldClear_<tagKey>`. Without one it has no tag.
Alanın otomasyon anahtarı: alan `TextField_<tagKey>`, onu boşaltan düğme `TextFieldClear_<tagKey>` adını alır. Anahtar verilmezse etiketi yoktur.

### text

> The text, which is written as a person types.
Metin; kişi yazdıkça ona yazılır.

### trailingIcon

> What stands in the slot after it.
Metnin ardındaki yuvada duran.

> Makes the field of a form, which shows the form's message and is in it by its name.
Bir formun alanını oluşturur; alan formun mesajını gösterir ve formda kendi adıyla yer alır.

### field

> The form's field: its value is the text, its error the message under the box, and its name the automation key.
Formun alanı: değeri metin, hatası kutunun altındaki mesaj, adı otomasyon anahtarıdır.

### form

> The form the return key submits, for its last field, or nil where the key only puts the keyboard away.
Return tuşunun gönderdiği form, formun son alanı için; tuşun yalnızca klavyeyi kapattığı yerde nil.

### supportingText

> Help under the box. The form's message takes its place while there is one.
Kutunun altındaki yardım metni. Formun mesajı varken onun yerini alır.

## PantrixTextFieldStyle

> The geometry and the type of `PantrixTextField` and of every field that is drawn as it is.
`PantrixTextField`'ın ve onun gibi çizilen her alanın geometrisi ve yazısı.

> The height is the box's alone. It is a minimum: a field of several lines, or a larger type, makes it taller and never cuts the text.
Yükseklik yalnızca kutununkidir. En az yüksekliktir: birkaç satırlık bir alan ya da daha büyük bir yazı kutuyu uzatır ve metni asla kesmez.

> A style that sets what it is given of `shape`, `height`, `minWidth`, `horizontalPadding`, `verticalPadding`, `iconPadding`, `iconSize`, `borderWidth`, `focusedBorderWidth`, `textRole`, `labelRole`, `labelWeight`, `labelGap`, `supportingRole`, `errorWeight`, `textWeight`, `countPlacement`, `labelPlacement` and `labelWidth`.
Şunlardan verilenleri belirleyen bir stil: `shape`, `height`, `minWidth`, `horizontalPadding`, `verticalPadding`, `iconPadding`, `iconSize`, `borderWidth`, `focusedBorderWidth`, `textRole`, `labelRole`, `labelWeight`, `labelGap`, `supportingRole`, `errorWeight`, `textWeight`, `countPlacement`, `labelPlacement` ve `labelWidth`.

### shape

> The box's shape. A fully round one is a pill while the field holds one line: a field of several takes `.large`, since a pill's curve runs into the first line of its text.
Kutunun şekli. Tam yuvarlak bir kutu, alan tek satır tutarken bir haptır: birkaç satırlık bir alan `.large` alır, çünkü bir hapın eğrisi metnin ilk satırına girer.

### height

> The least the box is tall.
Kutunun en az yüksekliği.

### minWidth

> The box's width where its place asks for none.
Bulunduğu yer bir genişlik istemediğinde kutunun genişliği.

### horizontalPadding

> The room between the box's edge and its text, where no icon is.
İkon olmayan yerde, kutunun kenarı ile metni arasındaki boşluk.

### verticalPadding

> The room over the first line of the text and under the last.
Metnin ilk satırının üstündeki ve son satırının altındaki boşluk.

### iconPadding

> The room round an icon in its slot.
Yuvasındaki bir ikonun çevresindeki boşluk.

### iconSize

> The size an icon in a slot should take. A slot does not size what is put in it.
Yuvadaki bir ikonun alması gereken boyut. Yuva, içine konanı boyutlandırmaz.

### borderWidth

> How thick the box's edge is.
Kutunun kenarlığının kalınlığı.

### focusedBorderWidth

> How thick the edge is while the field has the focus.
Alan odaktayken kenarlığın kalınlığı.

### textRole

> The role the text is typed in, and the placeholder set in: the body's unless given.
Metnin ve yer tutucunun yazıldığı rol: verilmezse body rolü.

### labelRole

> The role the label is set in: the label's unless given.
Etiketin yazıldığı rol: verilmezse label rolü.

### labelGap

> The room between the label and the box.
Etiketle kutu arasındaki boşluk.

### supportingRole

> The role the help under the box and an error's message are set in: the footnote's unless given.
Kutunun altındaki yardım metninin ve bir hatanın mesajının yazıldığı rol: verilmezse footnote rolü.

### errorWeight

> The weight of an error's message: its role's own unless given.
Bir hatanın mesajının ağırlığı: verilmezse rolünün kendi ağırlığı.

### textWeight

> The weight of the typed text: its role's own unless given. The placeholder keeps its role's.
Yazılan metnin ağırlığı: verilmezse rolünün kendi ağırlığı. Yer tutucu rolününkini korur.

### countPlacement

> Where the count of a field with a limit stands: under the box unless given.
Sınırı olan bir alanın sayacının durduğu yer: verilmezse kutunun altı.

### labelPlacement

> Where the label stands: over the box unless given.
Etiketin durduğu yer: verilmezse kutunun üstü.

### labelWidth

> How wide the label's column is where it stands at the box's start: 160 points unless given.
Etiket kutunun başında durduğunda sütununun genişliği: verilmezse 160 punto.

## PantrixFieldCountPlacement

> Where the count of a field with a limit stands.
Sınırı olan bir alanın sayacının durduğu yer.

### below

> Under the box, at its end.
Kutunun altında, sonunda.

### label

> At the label's end, over the box. A field with no label keeps it under the box.
Etiketin sonunda, kutunun üstünde. Etiketi olmayan bir alan sayacı kutunun altında tutar.

## PantrixFieldLabelPlacement

> Where a field's label stands.
Bir alanın etiketinin durduğu yer.

### above

> Over the box.
Kutunun üstünde.

### start

> In a column at the box's start, as a wide form lines its names up.
Kutunun başında bir sütunda; geniş bir formun adlarını hizalaması gibi.

## PantrixTextFieldColors

> What a `PantrixTextField` is painted with, for one that does not take the theme's: a colour that is set is used, and one that is left out is the one of `pantrixTextFieldColors(_:)` around, or the theme's role.
Temanın renklerini almayan bir `PantrixTextField`'ın boyandığı renkler: verilen renk kullanılır, verilmeyen çevredeki `pantrixTextFieldColors(_:)`'ınki ya da temanın rolüdür.

> They are the colours of a field that can be used. A disabled one is drawn in the theme's disabled roles whatever is given.
Kullanılabilen bir alanın renkleridir. Devre dışı bir alan, ne verilirse verilsin, temanın devre dışı rolleriyle çizilir.

> Colours that set what they are given of `container`, `border`, `hoveredBorder`, `focusedBorder`, `error`, `text`, `label`, `placeholder`, `supportingText`, `icon`, `cursor` and `errorLabel`.
`container`, `border`, `hoveredBorder`, `focusedBorder`, `error`, `text`, `label`, `placeholder`, `supportingText`, `icon`, `cursor` ve `errorLabel`'dan verilenleri belirleyen renkler.

### container

> The box's fill: the theme's `surface`.
Kutunun dolgusu: temanın `surface` rengi.

### border

> The box's edge at rest: the theme's `border`.
Dinlenirken kutunun kenarlığı: temanın `border` rengi.

### hoveredBorder

> The edge under a pointer: the theme's `borderHover`.
İmleç üstündeyken kenarlık: temanın `borderHover` rengi.

### focusedBorder

> The edge while the field has the focus: the theme's `primary`.
Alan odaktayken kenarlık: temanın `primary` rengi.

### error

> What says that the text is wrong, the edge, the label, the message and the caret: the theme's `danger`.
Metnin yanlış olduğunu söyleyenler, kenarlık, etiket, mesaj ve yazı imleci: temanın `danger` rengi.

### text

> The typed text: the theme's `textPrimary`.
Yazılan metin: temanın `textPrimary` rengi.

### label

> The label: what a text is drawn in where the field stands.
Etiket: alanın durduğu yerde bir metin hangi renkte çiziliyorsa o.

### placeholder

> The placeholder, the prefix and the suffix: the theme's `textSecondary`.
Yer tutucu, önek ve sonek: temanın `textSecondary` rengi.

### supportingText

> The help under the box, and the count: the theme's `textSecondary`.
Kutunun altındaki yardım metni ve sayaç: temanın `textSecondary` rengi.

### icon

> An icon in a slot, unless it sets a tint of its own, and the clear button's cross: the theme's `textSecondary`.
Yuvadaki bir ikon, kendi rengini belirlemedikçe, ve temizleme düğmesinin çarpısı: temanın `textSecondary` rengi.

### cursor

> The caret, and with it the handles and the highlight of a selection: the theme's `primary`.
Yazı imleci ve onunla birlikte bir seçimin tutamaçları ile zemini: temanın `primary` rengi.

### errorLabel

> The label of a field whose text is wrong: `error` unless given.
Metni yanlış olan bir alanın etiketi: verilmezse `error`.

## PantrixInputTransformation

> What a field does to a text as a person types it: leaves out what does not belong in it, or writes it another way.
Kişi yazarken bir alanın metne ne yaptığı: içine ait olmayanı dışarıda bırakır ya da onu başka türlü yazar.

### transform

> Gives the text the field holds for the one that was typed.
Yazılan metne karşılık alanın tutacağı metni verir.

## PantrixOutputTransformation

> How a field shows a text that stays as it is: a card's number in groups of four, a phone's with its brackets.
Olduğu gibi kalan bir metni alanın nasıl gösterdiği: bir kart numarasını dörtlü gruplar hâlinde, bir telefon numarasını parantezleriyle.

> What is shown has the text's own characters in their order, and others between them. The caret passes those by.
Gösterilende metnin kendi karakterleri kendi sırasındadır, aralarında başkaları vardır. Yazı imleci onların üstünden atlar.

### transform

> Gives what is shown for the text.
Metin için gösterileni verir.

## View.numberKeyboard

> Has a field's keyboard write numbers.
Bir alanın klavyesine sayı yazdırır.

> iOS's number pads have no return key: a field that does something with one, such as a search or a form's next field, gets the keyboard that has both.
iOS'un sayı tuş takımlarında return tuşu yoktur: o tuşla bir şey yapan bir alan, örneğin bir arama ya da bir formda sonraki alana geçen bir alan, ikisi de olan klavyeyi alır.

### decimal

> Whether the number may have a fraction.
Sayının kesirli olup olamayacağı.

### withReturnKey

> Whether the field needs its return key.
Alanın return tuşuna ihtiyacı olup olmadığı.

## PantrixFormState

> A form's fields and its submission: which field to go to when something is wrong, whether a submit is under way, and what the return key does.
Bir formun alanları ve gönderilişi: bir şey yanlışken hangi alana gidileceği, bir gönderimin sürüp sürmediği ve return tuşunun ne yaptığı.

> A form with no field yet: `field(_:_:_:)` makes each as the form is drawn.
Henüz alanı olmayan bir form: her birini, form çizilirken `field(_:_:_:)` oluşturur.

### isSubmitting

> Whether a submit is under way. A button that is given the form shows it and takes no second press meanwhile.
Bir gönderimin sürüp sürmediği. Form verilen bir düğme bunu gösterir ve bu sırada ikinci basışı almaz.

### fieldIDs

> The names of the form's fields, in the order they were made: the first one in error takes the focus on a submit.
Formun alanlarının adları, oluşturuldukları sırayla: gönderirken hatalı olan ilki odağı alır.

### isValid

> Whether every field's value is right, without showing what is wrong.
Neyin yanlış olduğunu göstermeden, her alanın değerinin doğru olup olmadığı.

### field

> The form's field of a name, made the first time it is asked for. Ask for it where the form is drawn, so that its messages are in the language of the screen.
Formun bu addaki alanı; ilk istendiğinde oluşturulur. Alanı formun çizildiği yerde iste: mesajları ekranın dilinde olur.

### field id

> The field's name, and its component's automation key.
Alanın adı ve bileşeninin otomasyon anahtarı.

### field initial

> What it holds at first, and after a reset.
Başlangıçta ve bir sıfırlamadan sonra ne tuttuğu.

### field rules

> What its value is held to. The first that finds something wrong says it.
Değerinin uyması gereken kurallar. Bir yanlış bulan ilk kural onu söyler.

### validateAll

> Checks every field and shows what is wrong with each, all at once and not one a press.
Her alanı denetler ve her birinde neyin yanlış olduğunu gösterir; her basışta birini değil, hepsini birden.

### validateAll returns

> Whether nothing is wrong.
Her şeyin doğru olup olmadığı.

### focusFirstError

> Puts the focus on the first field in error and brings it into view. One that takes no focus, a check box or a select, is brought into view all the same, and one that is not on the screen is passed over.
Odağı hatalı ilk alana verir ve onu görüş alanına getirir. Odak almayan bir alan, bir onay kutusu ya da bir select, yine de görüş alanına getirilir; ekranda olmayan atlanır.

### focusFirstError returns

> Whether there was one.
Öyle bir alan olup olmadığı.

### submit

> Checks the form and, if nothing is wrong, runs the submission, while `isSubmitting` holds. A second one that is asked for meanwhile does nothing.
Formu denetler ve yanlış bir şey yoksa gönderimi çalıştırır; bu sürede `isSubmitting` doğrudur. Bu sırada istenen ikinci bir gönderim hiçbir şey yapmaz.

### submit submission

> What is done with the form's values.
Formun değerleriyle ne yapılacağı.

### reset

> Puts every field back to what it held at first, as if nobody had been at it. A field that is no longer on the screen is forgotten.
Her alanı, kimse dokunmamış gibi, başlangıçta tuttuğuna döndürür. Artık ekranda olmayan bir alan unutulur.

### requestSubmit

> Does what the form's button does: what the last field's return key asks for.
Formun düğmesinin yaptığını yapar: son alanın return tuşunun istediği budur.

## PantrixRule

> A check on a field's value, which says what is wrong in the reader's language: `.notBlank(String(localized: "Required"))`.
Bir alanın değerine yapılan denetim; neyin yanlış olduğunu okuyucunun dilinde söyler: `.notBlank(String(localized: "Required"))`.

### check

> Gives what is wrong with a value, or nil where nothing is.
Bir değerde neyin yanlış olduğunu verir, yanlış bir şey yoksa nil.

### satisfies

> The value fits a condition of the app's own.
Değer uygulamanın kendi koşuluna uyar.

### satisfies message

> What is said where it does not.
Uymadığında ne söylendiği.

### satisfies predicate

> The condition.
Koşul.

### notBlank

> Something is written, more than spaces.
Boşluktan fazlası yazılmıştır.

### notBlank message

> What is said where nothing is.
Hiçbir şey yazılmadığında ne söylendiği.

### minLength

> The text has at least a number of characters, the spaces at its ends aside.
Metin, iki ucundaki boşluklar sayılmadan, en az belli bir sayıda karakterdir.

### minLength length

> The fewest characters.
En az karakter sayısı.

### minLength message

> What is said where it has fewer.
Daha azı olduğunda ne söylendiği.

### maxLength

> The text has at most a number of characters.
Metin en çok belli bir sayıda karakterdir.

### maxLength length

> The most characters.
En çok karakter sayısı.

### maxLength message

> What is said where it has more.
Daha fazlası olduğunda ne söylendiği.

### matches

> The whole text fits a regular expression.
Metnin tamamı bir düzenli ifadeye uyar.

### matches message

> What is said where the text does not fit.
Metin uymadığında ne söylendiği.

### matches pattern

> The expression, as `NSRegularExpression` writes one. One that cannot be read fits nothing.
İfade, `NSRegularExpression`'ın yazdığı biçimde. Okunamayan bir ifadeye hiçbir şey uymaz.

### mustBeTrue

> The box is checked: the terms are accepted.
Kutu işaretlidir: koşullar kabul edilmiştir.

### mustBeTrue message

> What is said where it is not.
İşaretli olmadığında ne söylendiği.

### required

> Something is chosen.
Bir şey seçilmiştir.
