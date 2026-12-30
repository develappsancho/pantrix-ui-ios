## PantrixListItem

> A row of a list: a title, with what leads it, what ends it and a line or two under it, as a list of messages, of settings or of results has.
Bir listenin satırı: bir başlık, onu başlatan ve bitiren şeyle ve altında bir iki satırla; mesajların, ayarların ya da sonuçların bir listesindeki gibi.

> What `leading` and `trailing` hold stands beside the text, in the middle of a row of one or two lines and at the top of a row of three. A `chevron` says the row leads on.
`leading` ile `trailing`'in tuttuğu yazının yanında durur: bir ya da iki satırlık bir satırın ortasında, üç satırlık bir satırın üstünde. Bir `chevron` satırın başka bir yere götürdüğünü söyler.

> A row with an `action` is pressed as one target. A `selected` row is filled in the primary role's container and written in what is paired with it, and says so to a screen reader, which hears the row as one: the overline, the title, the trailing text and the supporting text, in that order. What stands in `trailing` and `supportingLeading`, a switch, a button or a tag, stays one of its own. A row that is the switch or the checkbox itself, pressed anywhere on it, is made with `checked`.
`action`'ı olan satıra tek bir hedef olarak basılır. `selected` bir satır ana rolün container rengiyle dolar, onunla eşlenen renkle yazılır ve bunu ekran okuyucuya söyler. Ekran okuyucu satırı tek bir şey olarak duyar: üst satır, başlık, sondaki yazı ve açıklama, bu sırayla. `trailing`'de ve `supportingLeading`'de duran, bir anahtar, bir düğme ya da bir etiket, kendi başına bir öğe olarak kalır. Her yerine basılan, anahtarın ya da onay kutusunun kendisi olan bir satır `checked` ile yapılır.

### action

> Runs when the row is pressed. Nil is a row that is read and not pressed.
Satıra basılınca çalışır. Nil, okunan ama basılmayan bir satırdır.

### chevron

> Whether a chevron ends the row, after `trailing`, for a row that leads on to another screen.
Başka bir ekrana götüren bir satır için, `trailing`'den sonra, satırın bir ok başıyla bitip bitmediği.

### divider

> The line the row draws under itself.
Satırın kendi altına çizdiği çizgi.

### headline

> What the row is, in a few words: its name for a screen reader.
Satırın ne olduğu, birkaç sözle: ekran okuyucu için adı.

> What the row is, in a few words: the control's name for a screen reader.
Satırın ne olduğu, birkaç sözle: ekran okuyucu için denetimin adı.

### headlineMaxLines

> How many lines the title runs to before it is cut, or nil for as many as it needs.
Başlığın kesilmeden önce kaç satıra uzandığı, ya da gerektiği kadarı için nil.

### headlineStyle

> What the title is set in: the style's `headlineRole` unless given.
Başlığın yazıldığı yazı stili: verilmezse stilin `headlineRole`'ü.

### leading

> What leads the row: an icon, an avatar, a picture. It is given the row's quiet colour.
Satırı başlatan: bir ikon, bir avatar, bir resim. Satırın sessiz rengini alır.

### overline

> A short line over the title, in the theme's caption: a category, a date.
Başlığın üstünde, temanın caption yazısıyla kısa bir satır: bir kategori, bir tarih.

> A short line over the title, in the theme's caption.
Başlığın üstünde, temanın caption yazısıyla kısa bir satır.

### selected

> Whether the row is the one chosen, as the message shown beside a list is.
Satırın seçili olan olup olmadığı, bir listenin yanında gösterilen mesaj gibi.

### size

> How tall the row is at the least.
Satırın en az ne kadar yüksek olduğu.

### style

> This row's own changes to the theme's `PantrixListItemStyle`.
Bu satırın, temanın `PantrixListItemStyle`'ında yaptığı değişiklikler.

### supportingMaxLines

> How many lines `supportingText` runs to before it is cut.
`supportingText`'in kesilmeden önce kaç satıra uzandığı.

### supportingText

> A line or two under the title, in a smaller and quieter type: what the row says more.
Başlığın altında, daha küçük ve sessiz bir yazıyla bir iki satır: satırın fazladan söylediği.

> A line or two under the title, in a smaller and quieter type: what the setting does.
Başlığın altında, daha küçük ve sessiz bir yazıyla bir iki satır: ayarın ne yaptığı.

### supportingTextStyle

> What the supporting text is set in: the style's `supportingRole` unless given.
Açıklamanın yazıldığı yazı stili: verilmezse stilin `supportingRole`'ü.

### tagKey

> The row's automation key: it is `ListItem_<tagKey>`.
Satırın otomasyon anahtarı: satır `ListItem_<tagKey>` olur.

### trailing

> What ends the row: a badge, a button, a switch. It is given the row's quiet colour.
Satırı bitiren: bir rozet, bir düğme, bir anahtar. Satırın sessiz rengini alır.

### trailingText

> A short text at the end of the title's line, on its baseline: a time, a count, a setting's value.
Başlığın satırının sonunda, onun taban çizgisinde kısa bir yazı: bir saat, bir sayı, bir ayarın değeri.

> A short text at the end of the title's line, on its baseline: what the setting comes to now.
Başlığın satırının sonunda, onun taban çizgisinde kısa bir yazı: ayarın şu an ne olduğu.

### trailingTextStyle

> What `trailingText` is set in: as the supporting text is unless given.
`trailingText`'in yazıldığı yazı stili: verilmezse açıklamanınki.

> Makes a row whose title has more in it than words: a word marked where a search found it, a part in bold.
Başlığında sözlerden fazlası olan bir satır kurar: bir aramanın bulduğu yerde işaretlenmiş bir söz, kalın yazılmış bir parça.

### chevron

> Whether a chevron ends the row, for a row that leads on to another screen.
Başka bir ekrana götüren bir satır için, satırın bir ok başıyla bitip bitmediği.

### headline

> What the row is, with its attributes: its name for a screen reader.
Satırın ne olduğu, öznitelikleriyle: ekran okuyucu için adı.

### leading

> What leads the row: an icon, an avatar, a picture.
Satırı başlatan: bir ikon, bir avatar, bir resim.

### overline

> A short line over the title: a category, a date.
Başlığın üstünde kısa bir satır: bir kategori, bir tarih.

### selected

> Whether the row is the one chosen.
Satırın seçili olan olup olmadığı.

### supportingText

> A line or two under the title: what the row says more.
Başlığın altında bir iki satır: satırın fazladan söylediği.

### trailing

> What ends the row: a badge, a button, a switch.
Satırı bitiren: bir rozet, bir düğme, bir anahtar.

### trailingText

> A short text at the end of the title's line, on its baseline.
Başlığın satırının sonunda, onun taban çizgisinde kısa bir yazı.

### supportingLeading

> What stands before `supportingText` on its line: a tag, a small icon, a dot. It is given the row's quiet colour and stands in the middle of the text's first line, and where the two have no room it is the text that is cut.
`supportingText`'ten önce, onun satırında duran: bir etiket, küçük bir ikon, bir nokta. Satırın sessiz rengini alır, yazının ilk satırının ortasında durur; ikisine yer yoksa kesilen yazıdır.

> What stands before `supportingText` on its line: a tag, a small icon, a dot.
`supportingText`'ten önce, onun satırında duran: bir etiket, küçük bir ikon, bir nokta.

### checked

> Makes a row that is a switch or a checkbox as a whole: a setting among settings that lead on, or one of several rows to be chosen.
Bütünüyle bir anahtar ya da onay kutusu olan bir satır yapar: başka bir yere götüren ayarların arasındaki bir ayar, ya da seçilecek birkaç satırdan biri.

> It is laid out as every other row is, so that a page of settings lines up whatever each row does. A press anywhere on it turns it, and a screen reader hears one control, named by the row's words, that says whether it is on. A row with a switch in `trailing` is two things instead: a row, and a switch at its end that is pressed by itself.
Öteki her satır gibi yerleşir; böylece her satır ne yaparsa yapsın bir ayarlar sayfası hizalı durur. Her yerine basmak onu çevirir; ekran okuyucu adı satırın sözleri olan, açık olup olmadığını söyleyen tek bir denetim duyar. `trailing`'inde bir anahtar olan satır ise iki şeydir: bir satır ve sonunda, kendi başına basılan bir anahtar.

> Whether the control is on.
Denetimin açık olup olmadığı.

### control

> Which control the row is: a switch, as a setting is, or a checkbox, as one of several rows is.
Satırın hangi denetim olduğu: bir ayar gibi bir anahtar, ya da birkaç satırdan biri gibi bir onay kutusu.

### controlPosition

> Where the control stands: at the row's end, or before everything else in it.
Denetimin nerede durduğu: satırın sonunda, ya da içindeki her şeyden önce.

### colors

> The row's own colours, in place of the theme's. The control is in the theme's.
Temanınkiler yerine satırın kendi renkleri. Denetim temanın renklerindedir.

## PantrixListItemDivider

> The line a `PantrixListItem` draws under itself, which parts it from the row under it.
Bir `PantrixListItem`'ın kendi altına çizdiği, onu altındaki satırdan ayıran çizgi.

### none

> No line: the rows are parted by their room, or by what the list draws between them.
Çizgi yok: satırları aralarındaki boşluk ya da listenin aralarına çizdiği ayırır.

### full

> A line under the whole row, from one side to the other.
Bütün satırın altında, bir yanından öteki yanına bir çizgi.

### inset

> A line under the row from where its text starts, past what leads it, as iOS's lists draw theirs.
Satırın altında, onu başlatanı geçip yazısının başladığı yerden başlayan bir çizgi, iOS'un listelerinin çizdiği gibi.

## PantrixListItemSize

> How tall a `PantrixListItem` is at the least: four steps of one family, which a screen chooses by what the row is for. A row of two or three lines is a step's own taller one.
Bir `PantrixListItem`'ın en az ne kadar yüksek olduğu: bir ekranın satırın ne için olduğuna göre seçtiği, tek bir ailenin dört adımı. İki ya da üç satırlık bir satır, adımın kendi daha uzun satırıdır.

### extraSmall

> The densest row: an item of a menu, among others like it.
En sık satır: bir menünün, benzerleri arasındaki bir öğesi.

### small

> A dense row: a pane's actions, a list read at a glance.
Sık bir satır: bir panelin eylemleri, bir bakışta okunan bir liste.

### medium

> The platform's own row: what a list item is unless told.
Platformun kendi satırı: başka söylenmedikçe bir liste öğesinin olduğu.

### large

> A tall row: one that leads with a larger mark, or reads a figure.
Uzun bir satır: daha büyük bir işaretle başlayan ya da bir sayıyı okuyan.

## PantrixListItemStyle

> `PantrixListItem`'s geometry and type: how tall a row of one, two and three lines is at the least at each `PantrixListItemSize`, the room round and between what it holds, the corners of its fill and the types it writes in.
`PantrixListItem`'ın geometrisi ve yazısı: her `PantrixListItemSize`'da bir, iki ve üç satırlık bir satırın en az ne kadar yüksek olduğu, tuttuklarının çevresindeki ve aralarındaki boşluk, dolgusunun köşeleri ve yazıldığı yazı stilleri.

> The rows are iOS's own: 44, 60 and 76 at the medium size, the title in the body type, and a fill that runs to the row's edges.
Satırlar iOS'unkilerdir: medium boyutta 44, 60 ve 76, başlık body yazısıyla, dolgu da satırın kenarlarına kadar uzanır.

> A style that sets what it is given of `horizontalPadding`, `verticalPadding`, `gap`, `shape`, `chevronSize`, `headlineRole`, `supportingRole`, `extraSmall`, `small`, `medium` and `large`.
Şunlardan verilenleri belirleyen bir stil: `horizontalPadding`, `verticalPadding`, `gap`, `shape`, `chevronSize`, `headlineRole`, `supportingRole`, `extraSmall`, `small`, `medium` ve `large`.

### horizontalPadding

> The room between the row's sides and what it holds.
Satırın yanları ile tuttuğu arasındaki boşluk.

### verticalPadding

> The room over and under what the row holds, where it is taller than the least height.
Satır en az yüksekliğinden uzun olduğunda, tuttuğunun üstündeki ve altındaki boşluk.

### gap

> The room between what leads the row, its text and what ends it.
Satırı başlatan, yazısı ve onu bitiren arasındaki boşluk.

### shape

> The corners of the row's fill.
Satırın dolgusunun köşeleri.

### chevronSize

> How large the chevron at the end of a row that leads on is.
Başka bir yere götüren bir satırın sonundaki ok başının ne kadar büyük olduğu.

### headlineRole

> The type the title is set in.
Başlığın yazıldığı yazı stili.

### supportingRole

> The type the supporting text and the trailing text are set in.
Açıklamanın ve sondaki yazının yazıldığı yazı stili.

### extraSmall

> The densest row's heights.
En sık satırın yükseklikleri.

### small

> A dense row's heights.
Sık bir satırın yükseklikleri.

### medium

> The usual row's heights.
Olağan satırın yükseklikleri.

### large

> A tall row's heights.
Uzun bir satırın yükseklikleri.

### scaled

> The heights and the room are air, and follow the density. The corners, the chevron and the types do not.
Yükseklikler ve iç boşluklar havadır ve yoğunluğa uyar. Köşeler, ok başı ve yazılar uymaz.

## PantrixListItemSizeStyle

> One `PantrixListItemSize`'s heights: how tall a row of one, two and three lines is at the least. A row is taller where what it holds needs more, and one that is pressed is never lower than the platform's touch target.
Bir `PantrixListItemSize`'ın yükseklikleri: bir, iki ve üç satırlık bir satırın en az ne kadar yüksek olduğu. Tuttuğu daha fazlasını istediğinde satır daha uzundur; basılan bir satır da hiçbir zaman platformun dokunma hedefinden alçak olmaz.

> A style that sets what it is given of `oneLineHeight`, `twoLineHeight` and `threeLineHeight`.
Şunlardan verilenleri belirleyen bir stil: `oneLineHeight`, `twoLineHeight` ve `threeLineHeight`.

### oneLineHeight

> The least height of a row of its title alone.
Yalnızca başlığından oluşan bir satırın en az yüksekliği.

### twoLineHeight

> The least height of a row of a title and one other line: an overline or a supporting text.
Bir başlık ve bir satırdan daha oluşan bir satırın en az yüksekliği: bir üst satır ya da bir açıklama.

### threeLineHeight

> The least height of a row of a title, an overline and a supporting text.
Bir başlık, bir üst satır ve bir açıklamadan oluşan bir satırın en az yüksekliği.

### scaled

> The heights are air, and follow the density.
Yükseklikler havadır ve yoğunluğa uyar.

## PantrixListItemColors

> What a `PantrixListItem` is painted with, where it is not the theme's: a colour that is set is used, and one that is left out stays the theme's.
Bir `PantrixListItem`'ın, temanınkini almadığı yerde neyle boyandığı: verilen renk kullanılır, verilmeyen temanınki kalır.

> A row has no fill of its own unless `container` is given: it stands on what holds it, and is written in what is written there.
`container` verilmedikçe satırın kendi dolgusu yoktur: onu tutanın üstünde durur ve orada yazılan renkle yazılır.

> Colours that set what they are given of `container`, `content`, `supportingContent`, `selectedContainer`, `selectedContent` and `divider`.
`container`, `content`, `supportingContent`, `selectedContainer`, `selectedContent` ve `divider`'dan verilenleri belirleyen renkler.

### container

> The row's own fill: none, unless given.
Satırın kendi dolgusu: verilmezse yoktur.

### content

> The title and the trailing text: the theme's primary text on its grounds, and what reads on a fill.
Başlık ve sondaki yazı: temanın zeminlerinde temanın birincil yazısı, bir dolgunun üstünde orada okunan renk.

### supportingContent

> The overline, the supporting text and the chevron: the theme's secondary text on its grounds, and `content` on a fill.
Üst satır, açıklama ve ok başı: temanın zeminlerinde temanın ikincil yazısı, bir dolgunun üstünde `content`.

### selectedContainer

> The fill of a selected row: the primary role's `container`.
Seçili bir satırın dolgusu: ana rolün `container`'ı.

### selectedContent

> What a selected row is written in: what the theme pairs with `selectedContainer`.
Seçili bir satırın yazıldığı renk: temanın `selectedContainer` ile eşlediği.

### divider

> The line under a row that draws one: the theme's divider on its grounds, and a share of `content` on a fill.
Çizgi çizen bir satırın altındaki çizgi: temanın zeminlerinde temanın ayırıcısı, bir dolgunun üstünde `content`'in bir payı.

## PantrixListItemControl

> Which control a `PantrixListItem` that takes `checked` is as a whole.
`checked` alan bir `PantrixListItem`'ın bütünüyle hangi denetim olduğu.

### switch

> A switch: a setting that is on or off and takes effect at once.
Bir anahtar: açık ya da kapalı olan ve hemen etki eden bir ayar.

### checkbox

> A checkbox: one of several rows of which any may be chosen, or a choice a form is sent with.
Bir onay kutusu: istendiği kadarı seçilebilen birkaç satırdan biri, ya da bir formla birlikte gönderilen bir seçim.
