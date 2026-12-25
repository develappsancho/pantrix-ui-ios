## PantrixTextArea

> A box for a text of several lines: a comment, a note. It is three lines tall, grows with its text up to eight, and scrolls from there.
Birkaç satırlık bir metin için kutu: bir yorum, bir not. Üç satır boyundadır, metniyle birlikte sekiz satıra kadar uzar, oradan sonra kayar.

> A text may pass its limit, and the field then says how far and is wrong, so that a paste is cut where a person chooses.
Metin sınırını aşabilir; alan o zaman ne kadar aştığını söyler ve hatalı olur: bir yapıştırma kişinin seçtiği yerden kısaltılır.

### maxLength

> The most characters the text is to have. What an edit that passes it does is said by `overLimit`.
Metnin en çok kaç karakter olması gerektiği. Bunu aşan bir değişikliğin ne yaptığını `overLimit` söyler.

### maxLines

> The most lines the box is tall. A longer text scrolls inside.
Kutunun en çok kaç satır boyunda olduğu. Daha uzun bir metin içeride kayar.

### minLines

> The least lines the box is tall.
Kutunun en az kaç satır boyunda olduğu.

### onSubmit

> What `⌘↩` does while the field has the focus, or nil. The return key alone makes a new line. It is written with its name: a closure after the call is the `leadingIcon`.
Alan odaktayken `⌘↩` tuşlarının ne yaptığı ya da nil. Return tuşu tek başına yeni satır açar. Adıyla yazılır: çağrının ardına konan closure `leadingIcon`'dur.

### overLimit

> Whether the text may pass `maxLength`, and then says that it is too long, or stops there.
Metnin `maxLength`'i aşıp çok uzun olduğunu mu söylediği, yoksa orada mı durduğu.

### tagKey

> The field's automation key: the field is `TextArea_<tagKey>`, and its button that empties it `TextAreaClear_<tagKey>`. Without one it has no tag.
Alanın otomasyon anahtarı: alan `TextArea_<tagKey>`, onu boşaltan düğme `TextAreaClear_<tagKey>` adını alır. Anahtar verilmezse etiketi yoktur.

### form

> The form `⌘↩` submits, where there is no `onSubmit`, or nil.
`onSubmit` yokken `⌘↩` tuşlarının gönderdiği form ya da nil.

## PantrixTextLimit

> What an edit that passes a text area's limit does.
Birkaç satırlık bir metin alanının sınırını aşan değişikliğin ne yaptığı.

### allow

> The edit is taken, and the field shows that the text is too long: the count says in words how far past the limit it is. A paste is kept whole, for a person to cut where they choose. A form the field is bound to is not submitted while its text is past the limit.
Değişiklik alınır ve alan metnin çok uzun olduğunu gösterir: sayaç, sınırın ne kadar aşıldığını sözle söyler. Bir yapıştırma, kişi dilediği yerden kısaltsın diye bütün hâlde tutulur. Alanın bağlı olduğu form, metin sınırı aştığı sürece gönderilmez.

### block

> The edit is turned down whole: typing stops at the limit, and a paste that does not fit is not put in.
Değişiklik bütünüyle geri çevrilir: yazma sınırda durur, sığmayan bir yapıştırma alınmaz.

## View.clearFocusOnTap

> Puts the keyboard away when the view is tapped beside its controls: for a screen's background. It works inside a theme, and what opens over the screen, a dialog or a sheet, needs its own.
Görünüme kontrollerinin yanında dokunulunca klavyeyi kapatır: bir ekranın arka planı için. Bir temanın içinde çalışır; ekranın üstünde açılanın, bir dialog'un ya da bir sheet'in, kendininki gerekir.
