## PantrixSelect

> One choice out of a list the control opens: a country, a currency, a plan.
Kontrolün açtığı bir listeden tek bir seçim: bir ülke, bir para birimi, bir plan.

> It is a text field's box with a chevron at its end, with a field's label, placeholder, error and supporting text, and a list that opens under the box, as wide as the box. Choosing an option closes it, and so do a press outside it and Escape. Where the list is long, `searchable` puts a field over it.
Sonunda bir ok olan bir metin alanı kutusudur; bir alanın etiketi, yer tutucusu, hatası ve yardım metni vardır, listesi kutunun altında ve kutu kadar geniş açılır. Bir seçeneği seçmek listeyi kapatır; dışına basmak ve Escape de kapatır. Liste uzunsa `searchable` üstüne bir alan koyar.

> Makes a select nothing is chosen in at first.
Başlangıçta hiçbir şeyin seçili olmadığı bir select oluşturur.

### accessibilityLabel

> What a screen reader calls the control where it has no `label`.
`label`'ı olmayan kontrole ekran okuyucunun verdiği ad.

### colors

> The list's own colours, in place of the theme's.
Listenin kendi renkleri, temanınkilerin yerine.

### empty

> What the list shows where it has no rows, given what is searched: the theme's own words unless given.
Satırı olmayan listenin, arananla birlikte ne gösterdiği: verilmezse temanın kendi sözleri.

### error

> Whether the choice is wrong: the edge, the label and the supporting text turn to the danger role.
Seçimin yanlış olup olmadığı: kenar, etiket ve yardım metni danger rolüne döner.

### fieldColors

> The box's own colours, as a text field takes them.
Kutunun kendi renkleri, bir metin alanının aldığı gibi.

### fieldStyle

> Its own changes to the theme's `PantrixTextFieldStyle`, which its box is drawn with.
Kutusunun çizildiği, temanın `PantrixTextFieldStyle`'ındaki kendi değişiklikleri.

### footer

> What stands under the list's options, whatever is searched.
Ne aranırsa aransın, listenin seçeneklerinin altında duran.

### label

> What the choice is, written over the box: the control's name for a screen reader.
Seçimin ne olduğu, kutunun üstünde yazılı: kontrolün ekran okuyucudaki adı.

### loading

> Whether the options are still being read: rows of placeholders stand after those there are.
Seçeneklerin hâlâ okunup okunmadığı: var olanların ardında yer tutucu satırlar durur.

### options

> The choices, in the order they are shown. With none, the list says so.
Seçenekler, gösterildikleri sırayla. Hiç yoksa liste bunu söyler.

### placeholder

> What the box shows while nothing is chosen.
Hiçbir şey seçili değilken kutunun gösterdiği.

### presentation

> How the list is shown: under the box, as a sheet from the bottom of the window, or the one in a narrow window and the other in a wider one.
Listenin nasıl gösterildiği: kutunun altında, pencerenin altından gelen bir sheet olarak ya da dar bir pencerede biri, daha genişinde öteki.

### searchPlaceholder

> What the search field shows while it is empty: the theme's word for a search unless given.
Arama alanının boşken gösterdiği: verilmezse temanın arama sözü.

### searchable

> Whether the list has a field to search its options by.
Listenin, seçeneklerinin arandığı bir alanı olup olmadığı.

### selected

> What is chosen: the first option whose value it equals. Nil, or a value no option has, is nothing chosen.
Seçili olan: değeri buna eşit olan ilk seçenek. Nil ya da hiçbir seçeneğin olmayan bir değer, hiçbir şeyin seçili olmamasıdır.

### sheetTitle

> The title of a list that is a sheet, where it is to be other than `label`.
Bir sheet olan listenin başlığı, `label`'dan başka olacaksa.

### style

> This select's own changes to the theme's `PantrixSelectStyle`, which its list is drawn with.
Bu select'in, listesinin çizildiği temanın `PantrixSelectStyle`'ında yaptığı değişiklikler.

### tagKey

> The select's automation key: it is `Select_<tagKey>`, its list `SelectList_<tagKey>`, the list's search field `SelectSearch_<tagKey>`, and its options are named inside it. Without one they have no tag.
Select'in otomasyon anahtarı: select `Select_<tagKey>`, listesi `SelectList_<tagKey>`, listenin arama alanı `SelectSearch_<tagKey>` adını alır, seçenekleri de onun içinde adlandırılır. Anahtar verilmezse etiketleri yoktur.

### trailing

> A note at the box's end, after the choice, while something is chosen.
Bir şey seçiliyken, kutunun sonunda, seçimin ardında duran bir not.

> Makes a select one of whose options is always chosen.
Seçeneklerinden biri her zaman seçili olan bir select oluşturur.

### empty

> What the list shows where it has no rows, given what is searched.
Satırı olmayan listenin, arananla birlikte ne gösterdiği.

### loading

> Whether the options are still being read.
Seçeneklerin hâlâ okunup okunmadığı.

### options

> The choices, in the order they are shown.
Seçenekler, gösterildikleri sırayla.

### placeholder

> What the box shows where no option has the value.
Hiçbir seçeneğin değeri tutmadığında kutunun gösterdiği.

### presentation

> How the list is shown.
Listenin nasıl gösterildiği.

### searchPlaceholder

> What the search field shows while it is empty.
Arama alanının boşken gösterdiği.

### selected

> What is chosen: the first option whose value it equals.
Seçili olan: değeri buna eşit olan ilk seçenek.

### tagKey

> The select's automation key: it is `Select_<tagKey>`, and its options are named inside it.
Select'in otomasyon anahtarı: select `Select_<tagKey>` adını alır, seçenekleri de onun içinde adlandırılır.

### trailing

> A note at the box's end, after the choice.
Kutunun sonunda, seçimin ardında duran bir not.

> Makes a select that is a form's field, nothing chosen at first: its choice, its error and its key are the field's. The rules run as something is chosen.
Bir formun alanı olan, başlangıçta hiçbir şeyin seçili olmadığı bir select oluşturur: seçimi, hatası ve anahtarı alanınkidir. Kurallar bir şey seçilince çalışır.

### supportingText

> Help under the box, while the field has no error to show there.
Alanın orada gösterecek bir hatası yokken, kutunun altındaki yardım metni.

## PantrixSelectOption

> One option of a `PantrixSelect` or a `PantrixMultiSelect`: the value it stands for, what it says, and the group it is listed in.
Bir `PantrixSelect`'in ya da `PantrixMultiSelect`'in bir seçeneği: temsil ettiği değer, ne söylediği ve listelendiği grup.

### group

> The name of the group the option is listed in, or nil. Options are given in their groups' order.
Seçeneğin listelendiği grubun adı ya da nil. Seçenekler gruplarının sırasıyla verilir.

### label

> The option's text.
Seçeneğin metni.

### leading

> What stands before the label in place of an icon: a role's dot in its colour, a person's face. It stands in the box too while the option is chosen.
Etiketin önünde, bir ikonun yerinde duran: bir rolün kendi renginde noktası, bir kişinin yüzü. Seçenek seçiliyken kutuda da durur.

### supportingText

> A line under the label, or nil.
Etiketin altında bir satır ya da nil.

### tagKey

> The option's automation key.
Seçeneğin otomasyon anahtarı.

### value

> What the option stands for.
Seçeneğin neyi temsil ettiği.

> What the select gives when the option is chosen, and compares with what is chosen.
Seçenek seçilince select'in verdiği ve seçili olanla karşılaştırdığı değer.

### label

> The option's text: its name for a screen reader, and what a search looks in.
Seçeneğin metni: ekran okuyucudaki adı ve bir aramanın baktığı yer.

### icon

> What stands before the label, in the label's colour, or nil for nothing.
Etiketin önünde, onun renginde duran ya da hiçbir şey için nil.

### enabled

> Whether the option can be chosen. One that cannot stays in the list to be read.
Seçeneğin seçilip seçilemeyeceği. Seçilemeyen, okunmak üzere listede kalır.

### group

> The name of the group the option is listed in, or nil. The options of one group stand one after another under its name, with how many of them the list shows.
Seçeneğin listelendiği grubun adı ya da nil. Bir grubun seçenekleri grubun adı altında, listenin onlardan kaç tane gösterdiğiyle birlikte art arda durur.

### supportingText

> A line under the label, smaller and quieter: what the option gives.
Etiketin altında daha küçük ve daha sessiz bir satır: seçeneğin ne verdiği.

### tagKey

> The option's automation key, the same in every language: inside a select with a key the option is `Select_<key>.SelectOption_<tagKey>`, or its place in the list without one. In a multi-select it is a `MultiSelectOption`.
Seçeneğin her dilde aynı olan otomasyon anahtarı: anahtarı olan bir select'in içinde seçenek `Select_<key>.SelectOption_<tagKey>` adını alır, kendi anahtarı yoksa listedeki yeriyle adlandırılır. Çoklu seçimde adı `MultiSelectOption`'dır.

## PantrixSelectStyle

> The list a `PantrixSelect` opens: the panel it is drawn in, how far that stands from its box and from the edges of the window, and its rows.
Bir `PantrixSelect`'in açtığı liste: çizildiği panel, panelin kutusundan ve pencerenin kenarlarından ne kadar uzak durduğu ve satırları.

> The box is no part of it: a select's box is a text field's, which `PantrixTextFieldStyle` draws.
Kutu bunun parçası değildir: bir select'in kutusu, `PantrixTextFieldStyle`'ın çizdiği bir metin alanı kutusudur.

> A style that sets what it is given of `shape`, `maxHeight`, `elevation`, `gap`, `margin`, `verticalPadding`, `itemHeight`, `horizontalPadding`, `iconSize`, `iconGap`, `minListWidth`, `groupRole` and `groupWeight`.
Şunlardan verilenleri belirleyen bir stil: `shape`, `maxHeight`, `elevation`, `gap`, `margin`, `verticalPadding`, `itemHeight`, `horizontalPadding`, `iconSize`, `iconGap`, `minListWidth`, `groupRole` ve `groupWeight`.

### shape

> The panel's corners.
Panelin köşeleri.

### maxHeight

> The tallest the panel gets: more options than fit scroll.
Panelin en çok yüksekliği: sığandan fazla seçenek kayar.

### elevation

> How high the panel floats over the app, which is how large its shadow is.
Panelin uygulamanın ne kadar üstünde durduğu; gölgesinin büyüklüğü de budur.

### gap

> The room between the box and its list.
Kutu ile listesi arasındaki boşluk.

### margin

> What is kept clear between the panel and the edges of the window, its bars and the keyboard.
Panel ile pencerenin kenarları, çubukları ve klavye arasında boş bırakılan yer.

### verticalPadding

> The room above the first row and below the last.
İlk satırın üstündeki ve son satırın altındaki boşluk.

### itemHeight

> The least a row is tall, where a finger does not need more.
Bir parmağın daha fazlasına ihtiyacı olmadığı yerde bir satırın en az yüksekliği.

### horizontalPadding

> The room from the panel's edge to what a row starts with: a text field's own, so that an option's label starts where the box's text does.
Panelin kenarından bir satırın başladığı yere kadar olan boşluk: bir metin alanınınki kadardır; böylece bir seçeneğin etiketi kutunun metninin başladığı yerde başlar.

### iconSize

> The size of an option's icon, and of the check beside the chosen one.
Bir seçeneğin ikonunun ve seçili olanın yanındaki onay işaretinin boyutu.

### iconGap

> The room between a row's parts: its check box, its icon, its label and its check.
Bir satırın parçaları arasındaki boşluk: onay kutusu, ikonu, etiketi ve onay işareti.

### minListWidth

> The least the list is wide, where its box is narrower: as wide as the box unless given.
Kutusu daha darken listenin en az genişliği: verilmezse kutu kadar.

### groupRole

> The role of the type scale a group's head is set in: `footnote` unless given.
Bir grubun başlığının yazıldığı yazı ölçeği rolü: verilmezse `footnote`.

### groupWeight

> The weight of a group's head: its role's own unless given.
Bir grubun başlığının ağırlığı: verilmezse rolünün kendi ağırlığı.

## PantrixSelectColors

> What the list of a `PantrixSelect` is painted with, for one that does not take the theme's colours: a colour that is set is used, and one that is left out stays the theme's. The box's colours are `PantrixTextFieldColors`.
Temanın renklerini almayan bir `PantrixSelect`'in listesinin boyandığı renkler: verilen renk kullanılır, verilmeyen temanınki kalır. Kutunun renkleri `PantrixTextFieldColors`'tır.

> A `container` or a `selectedContainer` that is one of the theme's role colours brings the colour the theme pairs with it for what is written on it, unless that is given too.
Temanın rol renklerinden biri olan bir `container` ya da `selectedContainer`, üstünde yazılan için temanın onunla eşlediği rengi de getirir; o da verilmişse verilen kullanılır.

> Colours that set what they are given of `container`, `content`, `selectedContainer`, `selectedContent` and `border`.
`container`, `content`, `selectedContainer`, `selectedContent` ve `border`'dan verilenleri belirleyen renkler.

### container

> The panel's fill: the theme's `surface`.
Panelin dolgusu: temanın `surface` rengi.

### content

> An option's label and icon: the theme's `textPrimary`.
Bir seçeneğin etiketi ve ikonu: temanın `textPrimary` rengi.

### selectedContainer

> The fill of the chosen option's row, in a select of one choice: the primary role's `container`. A select of several marks its choices with check boxes, and fills no row.
Tek seçimlik bir select'te, seçili seçeneğin satırının dolgusu: primary rolünün `container` rengi. Çok seçimlik bir select seçimlerini onay kutularıyla işaretler ve hiçbir satırı doldurmaz.

### selectedContent

> The chosen option's label, its icon and the check beside it: the primary role's `onContainer`.
Seçili seçeneğin etiketi, ikonu ve yanındaki onay işareti: primary rolünün `onContainer` rengi.

### border

> The hairline round the panel, and the line between the rows and the field they are searched by: the theme's `divider` on the theme's own grounds, and a share of `content` on a fill. A clear colour draws none.
Panelin çevresindeki ince çizgi ve satırlarla arandıkları alan arasındaki çizgi: temanın kendi zeminlerinde temanın `divider` rengi, bir dolgunun üstünde `content`'in bir payı. Saydam bir renk çizgi çizmez.
