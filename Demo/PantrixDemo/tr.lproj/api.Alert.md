## PantrixAlert

> A message about what the person is doing, shown beside the thing it is about: the form that was just sent, the row that is about to be deleted.
Kullanıcının yaptığı işle ilgili bir mesaj, ilgili olduğu şeyin yanında: az önce gönderilen form, silinmek üzere olan satır.

> It stands in the content and stays until the caller stops showing it. A message that comes and goes over the app is a snackbar, and one the person has to answer a dialog.
İçeriğin içinde durur ve çağıran onu göstermeyi bırakana kadar kalır. Uygulamanın üstünde gelip giden bir mesaj snackbar'dır, kullanıcının yanıtlaması gereken bir mesaj ise dialog.

### action

> What the person can do about it: one or two small buttons.
Kullanıcının bunun için yapabileceği: bir ya da iki küçük düğme.

### actionPlacement

> Where `action` stands: under the message, or beside it.
`action`'ın nerede durduğu: mesajın altında ya da yanında.

### announce

> Whether a screen reader is told as the alert appears or changes. Turn it off for one that was there before the person came.
Alert belirdiğinde ya da değiştiğinde ekran okuyucuya söylenip söylenmediği. Kullanıcı gelmeden önce orada duran bir alert için kapat.

### colors

> The alert's own colours, in place of its tone's.
Alert'in kendi renkleri, tonununkilerin yerine.

### icon

> The mark before the text: the tone's own unless given.
Metnin önündeki işaret: verilmezse tonun kendininki.

### message

> What happened, or what to know: a sentence or two.
Ne olduğu ya da neyin bilinmesi gerektiği: bir iki cümle.

### onDismiss

> What the close button does, or nil for an alert without one.
Kapatma düğmesinin yaptığı; düğmesi olmayan bir alert için nil.

### showIcon

> Whether there is a mark at all. A primary and a neutral alert have none of their own.
Bir işaretin olup olmadığı. Birincil ve nötr bir alert'in kendi işareti yoktur.

### style

> This alert's own changes to the theme's `PantrixAlertStyle`.
Bu alert'in, temanın `PantrixAlertStyle`'ında yaptığı değişiklikler.

### tagKey

> The alert's automation key: it is `Alert_<tagKey>` and its close button `AlertClose_<tagKey>`. Without one they have no tag.
Alert'in otomasyon anahtarı: alert `Alert_<tagKey>`, kapatma düğmesi `AlertClose_<tagKey>` olur. Anahtar verilmezse etiketleri yoktur.

### textStyle

> What the message is set in, and the title in its bold: the theme's `body` unless given.
Mesajın yazısı, başlık da onun kalınıyla: verilmezse temanın `body`'si.

### title

> A line above the message, in a heavier type.
Mesajın üstünde, daha kalın yazılan bir satır.

### tone

> What the alert tells: its colours, its icon and the way it is announced.
Alert'in ne söylediği: renkleri, ikonu ve duyurulma biçimi.

### variant

> How it is drawn: a pale fill, an edge alone, or the fill with a bar.
Nasıl çizildiği: soluk bir dolgu, yalnızca bir kenar ya da dolguyla birlikte bir çubuk.

> Makes an alert whose message has more in it than words: a value set as code, a word in bold, a link.
Mesajında sözcüklerden fazlası olan bir alert kurar: kod olarak yazılmış bir değer, kalın bir sözcük, bir bağlantı.

### announce

> Whether a screen reader is told as the alert appears or changes.
Alert belirdiğinde ya da değiştiğinde ekran okuyucuya söylenip söylenmediği.

### message

> What happened, or what to know.
Ne olduğu ya da neyin bilinmesi gerektiği.

### showIcon

> Whether there is a mark at all.
Bir işaretin olup olmadığı.

### tagKey

> The alert's automation key: it is `Alert_<tagKey>` and its close button `AlertClose_<tagKey>`.
Alert'in otomasyon anahtarı: alert `Alert_<tagKey>`, kapatma düğmesi `AlertClose_<tagKey>` olur.

## PantrixAlertTone

> What an alert tells the person: one of the theme's colour roles, which also decides its icon and how it is announced.
Bir alert'in kullanıcıya ne söylediği: temanın renk rollerinden biri; ikonunu ve nasıl duyurulduğunu da o belirler.

### info

> Something worth knowing that is neither good nor bad.
Bilinmeye değer, ne iyi ne kötü olan bir şey.

### success

> Something that worked.
İşe yarayan bir şey.

### warning

> Something to look at before it becomes a problem.
Sorun olmadan önce bakılması gereken bir şey.

### danger

> Something that failed. The one tone that interrupts what a screen reader is saying.
Başarısız olan bir şey. Ekran okuyucunun söylediğini kesen tek ton.

### primary

> Something the app wants noticed, in the brand's colour, without an icon.
Uygulamanın fark edilmesini istediği bir şey, markanın renginde, ikonsuz.

### neutral

> A note with no hue of its own, in the theme's grey, without an icon.
Kendi rengi olmayan bir not, temanın grisinde, ikonsuz.

## PantrixAlertVariant

> How an alert is drawn, so that it can be seen on whatever it stands on.
Bir alert'in, neyin üstünde durursa dursun görülebilsin diye nasıl çizildiği.

### soft

> The tone's pale fill: what a page wants.
Tonun soluk dolgusu: bir sayfanın istediği.

### outline

> An edge in the tone's colour and no fill: for a card or a dialog, whose own fill a pale one would be lost on.
Tonun renginde bir kenar, dolgusuz: soluk bir dolgunun kendi dolgusunda kaybolacağı bir kart ya da dialog için.

### accent

> The pale fill with a bar down its leading edge: for alerts one under another.
Soluk dolgu ve başlangıç kenarı boyunca bir çubuk: alt alta duran alert'ler için.

## PantrixAlertActionPlacement

> Where an alert's action stands.
Bir alert'in eyleminin nerede durduğu.

### under

> Under the message, at the end of the text's room: what a narrow window wants.
Mesajın altında, metnin yerinin sonunda: dar bir pencerenin istediği.

### end

> At the alert's end, beside the text: for an alert of a line or two in a wide window.
Alert'in sonunda, metnin yanında: geniş bir pencerede bir iki satırlık bir alert için.

## PantrixAlertStyle

> `PantrixAlert`'s geometry: its corners, the room round what it holds and between its parts, and the two lines its variants draw.
`PantrixAlert`'in geometrisi: köşeleri, içindekilerin çevresindeki ve parçalarının arasındaki boşluk, bir de çizimlerinin çektiği iki çizgi.

> A style that sets what it is given of `shape`, `padding`, `contentGap`, `borderWidth`, `accentWidth`, `horizontalPadding`, `verticalPadding` and `iconSize`.
Şunlardan verilenleri belirleyen bir stil: `shape`, `padding`, `contentGap`, `borderWidth`, `accentWidth`, `horizontalPadding`, `verticalPadding` ve `iconSize`.

### shape

> The alert's corners.
Alert'in köşeleri.

### padding

> The room between the alert's edge and what it holds.
Alert'in kenarı ile içindekiler arasındaki boşluk.

### contentGap

> The room between the icon and the text, and between the text and the close button.
İkon ile metin arasındaki ve metin ile kapatma düğmesi arasındaki boşluk.

### borderWidth

> How thick the edge of an outlined alert is.
Kenarlı bir alert'in kenarının kalınlığı.

### accentWidth

> How wide the bar of an accent alert is.
Çubuklu bir alert'in çubuğunun genişliği.

### horizontalPadding

> The room between the alert's leading and trailing edges and what it holds, where it is not `padding`.
Alert'in başlangıç ve bitiş kenarları ile içindekiler arasındaki boşluk, `padding` değilse.

### verticalPadding

> The room between the alert's top and bottom edges and what it holds, where it is not `padding`.
Alert'in üst ve alt kenarları ile içindekiler arasındaki boşluk, `padding` değilse.

### iconSize

> How large the icon is: an icon's own size unless given.
İkonun ne kadar büyük olduğu: verilmezse bir ikonun kendi boyutu.

## PantrixAlertColors

> What a `PantrixAlert` is painted with, for one that does not take its tone's colours: a colour that is set is used, and one that is left out stays the tone's.
Tonunun renklerini almayan bir `PantrixAlert`'in boyandığı renkler: verilen renk kullanılır, verilmeyen tonunki kalır.

> Colours that set what they are given of `container`, `content`, `accent`, `border` and `title`.
`container`, `content`, `accent`, `border` ve `title` renklerinden verilenleri belirleyen renkler.

### container

> The alert's fill: the `container` of its tone's role, and none in an outlined alert.
Alert'in dolgusu: tonunun rolünün `container`'ı; kenarlı bir alert'te yoktur.

### content

> The title and the message, what the action is drawn in unless it has a colour of its own, and the cross: the colour that reads on `container`.
Başlık, mesaj, kendi rengi olmadıkça eylemin çizildiği renk ve çarpı: `container` üstünde okunan renk.

### accent

> What marks the tone: the icon, an outlined alert's edge unless `border` is given, and an accent alert's bar: the `color` of its tone's role.
Tonu işaretleyen: ikon, `border` verilmedikçe kenarlı bir alert'in kenarı ve çubuklu bir alert'in çubuğu: tonunun rolünün `color`'ı.

### border

> The edge all the way round the alert, where it is not the icon's colour.
Alert'i çepeçevre saran kenar, ikonun renginde değilse.

### title

> The title, where it is written in a colour of its own.
Kendi renginde yazıldığı yerde başlık.
