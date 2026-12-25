## PantrixCodeBlock

> Code set out to be read: in the theme's code type, a line to a line, each run of it in the colour of what it is, and ready to be copied.
Okunmak için dizilmiş kod: temanın kod yazısıyla, her satır kendi satırında, her parçası ne olduğunun renginde ve kopyalanmaya hazır.

> The block does not know the language it shows. What colours the code are the tokens its caller gives, as whatever read the code found them. A header stands over the code while there is something to say in it, and the button that copies at its end: it copies all of the code, whatever part of it is on the screen.
Blok gösterdiği dili bilmez. Kodu renklendiren, çağıranın verdiği parçalardır, kodu okuyan her neyse onun bulduğu gibi. Kodun üstünde, içinde söyleyecek bir şey oldukça bir başlık, sonunda da kopyalayan düğme durur: ekranda hangi parçası olursa olsun kodun tamamını kopyalar.

> A line too long for the block is not broken: the code scrolls sideways, under line numbers that stay where they are. With `softWrap` a line goes on under itself. The block is as tall as its lines, and scrolls in the height it is given under a header that stays. Code of more than three hundred lines is no taller than the window in a page that scrolls, and builds the lines on the screen alone. With a keyboard's focus on the lines the arrows, Page Up, Page Down, Home and End scroll them.
Bloğa sığmayan satır bölünmez: kod, yerinde duran satır numaralarının altında yana kayar. `softWrap` ile satır kendi altında sürer. Blok satırları kadar yüksektir; yükseklik verilirse onun içinde, yerinde duran başlığın altında kayar. Üç yüz satırdan uzun kod, kayan bir sayfada pencereden yüksek olmaz ve yalnızca ekrandaki satırları kurar. Klavyenin odağı satırlardayken oklar, Page Up, Page Down, Home ve End onları kaydırır.

> Code is written from left to right in every language, and so are its lines here. A screen reader reads it a line at a time and passes the numbers.
Kod her dilde soldan sağa yazılır, burada satırları da öyledir. Ekran okuyucu onu satır satır okur ve numaraları geçer.

> Shows a text of code.
Bir kod metnini gösterir.

### code

> The code. Its lines end at a line feed, at a carriage return, or at the two together, and the break that ends the text starts no line.
Kod. Satırları bir satır beslemede, bir satır başında ya da ikisi birlikteyken biter; metni bitiren satır sonu yeni bir satır başlatmaz.

### colors

> The block's own colours, in place of the theme's.
Bloğun kendi renkleri, temanınkilerin yerine.

### copyable

> Whether the block has the button that copies the code.
Blokta kodu kopyalayan düğmenin olup olmadığı.

### firstLineNumber

> The number of the first line. A part of a file starts where it started there.
İlk satırın numarası. Bir dosyanın bir parçası, orada başladığı yerden başlar.

### icon

> An icon before the title.
Adın önünde bir ikon.

### language

> The language's name, written after the title, as it is to be read: `Swift`, `TS`.
Dilin adı; addan sonra, okunacağı gibi yazılır: `Swift`, `TS`.

### leading

> What stands at the header's start, before the icon and the title: the tabs of a file in two forms.
Başlığın başında, ikondan ve addan önce duran: iki biçimi olan bir dosyanın sekmeleri.

### lineNumbers

> Whether each line carries its number before the code.
Her satırın, numarasını kodun önünde taşıyıp taşımadığı.

### onCopy

> Runs after the button was pressed, with whether the code got to the clipboard.
Düğmeye basıldıktan sonra, kodun panoya ulaşıp ulaşmadığıyla çalışır.

### selectable

> Whether a finger held on a line copies it, by the system's own menu. iOS selects a text whole. The button copies all of the code.
Bir satıra uzun basmanın onu sistemin kendi menüsüyle kopyalayıp kopyalamadığı. iOS bir metni bütün olarak seçer. Düğme kodun tamamını kopyalar.

### softWrap

> Whether a line too long for the block goes on under itself.
Bloğa sığmayan bir satırın kendi altında sürüp sürmediği.

### style

> This block's own changes to the theme's `PantrixCodeBlockStyle`.
Bu bloğun, temanın `PantrixCodeBlockStyle`'ında yaptığı değişiklikler.

### tagKey

> The block's automation key: it is `CodeBlock_<tagKey>`, a line of it `CodeBlock_<tagKey>.Line_<number>`, the message under a line `CodeBlock_<tagKey>.Note_<number>`, and the button `CodeBlock_<tagKey>.Button_copy`. Nothing of the code is reported.
Bloğun otomasyon anahtarı: blok `CodeBlock_<tagKey>`, bir satırı `CodeBlock_<tagKey>.Line_<number>`, bir satırın altındaki mesaj `CodeBlock_<tagKey>.Note_<number>`, düğme `CodeBlock_<tagKey>.Button_copy` olur. Koddan hiçbir şey bildirilmez.

### textStyle

> What the code is set in: the theme's `code` unless given.
Kodun yazı stili: verilmezse temanın `code`'u.

### title

> What the header says first: a file's name, or what the code is. One too long for the header is cut.
Başlığın ilk söylediği: bir dosyanın adı ya da kodun ne olduğu. Başlığa sığmayan kesilir.

### tokens

> The runs of the code that have a colour, placed by the letters of the whole text.
Kodun rengi olan parçaları; yerleri metnin tamamının harfleriyle sayılır.

### trailing

> What stands at the header's end, before the button that copies: a count, a button.
Başlığın sonunda, kopyalayan düğmeden önce duran: bir sayı, bir düğme.

> Shows lines given one by one, each with what is said about it: a band behind a line that is to be looked at, the lines that were added and taken out, a finding with its message under the line it is about.
Tek tek verilen satırları gösterir; her biri kendisi hakkında söyleneni taşır: bakılacak bir satırın arkasındaki bant, eklenen ve çıkarılan satırlar, hakkında olduğu satırın altında mesajıyla bir bulgu.

### firstLineNumber

> The number of the first line.
İlk satırın numarası.

### language

> The language's name, written after the title, as it is to be read.
Dilin adı; addan sonra, okunacağı gibi yazılır.

### leading

> What stands at the header's start, before the icon and the title.
Başlığın başında, ikondan ve addan önce duran.

### lines

> The lines, in their order. The button copies their texts.
Satırlar, sırasıyla. Düğme onların metinlerini kopyalar.

### selectable

> Whether a finger held on a line copies it, by the system's own menu.
Bir satıra uzun basmanın onu sistemin kendi menüsüyle kopyalayıp kopyalamadığı.

### tagKey

> The block's automation key, as the other initializer has it.
Bloğun otomasyon anahtarı, öteki başlatıcıdaki gibi.

### title

> What the header says first: a file's name, or what the code is.
Başlığın ilk söylediği: bir dosyanın adı ya da kodun ne olduğu.

### trailing

> What stands at the header's end, before the button that copies.
Başlığın sonunda, kopyalayan düğmeden önce duran.

## PantrixCodeLine.lines

> The lines of a text, each with the runs that lie on it: where a screen starts that marks some of them itself.
Bir metnin satırları; her biri, üstüne düşen parçalarla: satırların bir kısmını kendisi işaretleyen bir ekran buradan başlar.

> A line ends at a line feed, at a carriage return, or at the two together. The break that ends the text ends its last line and starts no other, and a text of nothing is one empty line.
Bir satır bir satır beslemede, bir satır başında ya da ikisi birlikteyken biter. Metni bitiren satır sonu son satırı bitirir ve yenisini başlatmaz; içinde hiçbir şey olmayan bir metin tek bir boş satırdır.

### tokens

> The runs of the text that have a colour, placed by the letters of the whole text. A run that goes over a line's end is cut into one for each line.
Metnin rengi olan parçaları; yerleri metnin tamamının harfleriyle sayılır. Bir satırın sonunu aşan parça, her satır için bir parçaya bölünür.

## PantrixCodeLine

> One line of a `PantrixCodeBlock`: what it says, how it is coloured, and what is said about it.
Bir `PantrixCodeBlock`'un tek bir satırı: ne yazdığı, nasıl renklendirildiği ve hakkında ne söylendiği.

### mark

> What is said about the line, or nil.
Satır hakkında söylenen ya da nil.

### text

> The line, without what ends it.
Satır, onu bitiren olmadan.

### tokens

> The runs of the line that have a colour, each placed by the letters of this line.
Satırın rengi olan parçaları; her birinin yeri bu satırın harfleriyle sayılır.

### text

> The line, without what ends it. A tab in it is as wide as four spaces, wherever it stands.
Satır, onu bitiren olmadan. İçindeki bir sekme, nerede durursa dursun, dört boşluk genişliğindedir.

## PantrixCodeToken

> One coloured run of a text of code: the letters from `start` up to `end`, and what they are.
Bir kod metninin renkli bir parçası: `start`'tan `end`'e kadarki harfler ve ne oldukları.

> Places are counted as `NSRange` and `NSRegularExpression` count them, in UTF-16 units: of the whole text for `PantrixCodeLine.lines(of:tokens:)`, and of the line itself in a `PantrixCodeLine`. Where two runs lie over the same letters the later one colours them, and what reaches past the text's end is cut there.
Yerler `NSRange`'in ve `NSRegularExpression`'ın saydığı gibi, UTF-16 birimleriyle sayılır: `PantrixCodeLine.lines(of:tokens:)` için metnin tamamının, bir `PantrixCodeLine`'da satırın kendisinin. İki parça aynı harflerin üstündeyse sonra gelen onları boyar; metnin sonunu aşan orada kesilir.

### end

> The place after its last letter.
Son harfinden sonraki yer.

### kind

> What the run is.
Parçanın ne olduğu.

### start

> The place of the run's first letter, counted from nought.
Parçanın ilk harfinin yeri, sıfırdan sayılır.

## PantrixCodeTokenKind

> What a run of code is, which is what it is coloured by.
Bir kod parçasının ne olduğu; rengini veren de budur.

> Two kinds that seldom meet in one language share a colour: a `property` is drawn as a `type` is and a `tag` as a `keyword` is, unless a screen gives them colours of their own. A reader of a language that knows more kinds folds the rest in: an operator is `punctuation`, an escape inside a string a part of the `stringLiteral`.
Bir dilde seyrek bir araya gelen iki tür bir rengi paylaşır: bir ekran onlara kendi renklerini vermedikçe `property`, `type` gibi, `tag` de `keyword` gibi çizilir. Daha çok tür bilen bir dilin okuyucusu gerisini bunlara katar: bir işleç `punctuation`'dır, bir metnin içindeki kaçış dizisi `stringLiteral`'in bir parçasıdır.

### plain

> What no other kind claims. A token of it takes a colour off what is under it.
Başka hiçbir türün sahiplenmediği. Bu türden bir parça, altındakinin rengini kaldırır.

### comment

> A comment. It is slanted as well as coloured.
Bir yorum. Renkli olduğu gibi eğik de yazılır.

### keyword

> A word of the language: `func`, `let`, `return`.
Dilin bir sözcüğü: `func`, `let`, `return`.

### type

> The name of a type.
Bir türün adı.

### stringLiteral

> A string or a character, with its quotes.
Tırnaklarıyla birlikte bir metin ya da bir karakter.

### number

> A number.
Bir sayı.

### punctuation

> Brackets, commas, semicolons.
Parantezler, virgüller, noktalı virgüller.

### annotation

> A name that says something about what follows it: `@State`, an attribute.
Ardından gelen hakkında bir şey söyleyen bir ad: `@State`, bir öznitelik.

### property

> The name of a member or a setting: a key of a JSON object, an attribute of an XML element.
Bir üyenin ya da bir ayarın adı: bir JSON nesnesinin anahtarı, bir XML öğesinin niteliği.

### tag

> The name of an element of a markup: `div` in `<div>`.
Bir işaretleme dilinde bir öğenin adı: `<div>`'deki `div`.

## PantrixCodeMark

> What is said about a line of code: a band behind the line, a bar down its left edge, a sign before its number, and a message under it.
Bir kod satırı hakkında söylenen: satırın arkasında bir bant, sol kenarından inen bir çubuk, numarasının önünde bir işaret ve altında bir mesaj.

### actions

> What can be done about what the mark says, two at the most.
İşaretin söylediği için ne yapılabileceği, en çok iki tane.

### bar

> The tone of the bar down the line's left edge, where it is not the band's.
Satırın sol kenarından inen çubuğun tonu, bandınki değilse.

### description

> What a screen reader is told of the line where nothing on the screen says it in words.
Ekranda hiçbir şeyin sözle söylemediği yerde ekran okuyucuya satır hakkında söylenen.

### gutter

> A sign of a character or two before the line's number.
Satırın numarasının önünde, bir iki karakterlik bir işaret.

### message

> What is written under the line, in the app's own words.
Satırın altına, uygulamanın kendi sözleriyle yazılan.

### showBar

> Whether the line carries a bar at all.
Satırın bir çubuk taşıyıp taşımadığı.

### source

> What said so, at the message's end.
Bunu söyleyen, mesajın sonunda.

### tone

> What the mark means.
İşaretin ne demek olduğu.

### message

> What is written under the line, in the app's own words. A screen reader comes to it after the line.
Satırın altına, uygulamanın kendi sözleriyle yazılan. Ekran okuyucu ona satırdan sonra gelir.

### source

> What said so, at the message's end: a rule's name, a check's. It is written only with a message.
Bunu söyleyen, mesajın sonunda: bir kuralın, bir denetimin adı. Yalnızca bir mesajla birlikte yazılır.

### bar

> The tone the bar down the line's left edge is drawn in, where it is not the band's: the one line of several marked alike that the screen is at.
Satırın sol kenarından inen çubuğun, bandınki değilse, çizildiği ton: aynı biçimde işaretlenmiş birkaç satırdan ekranın üzerinde olduğu tek satır.

### gutter

> A sign of a character or two before the line's number: `+`, `−` and `~` for a line a comparison added, took out and changed. A screen reader does not read it: what the line is stands in the `message` or the `description`.
Satırın numarasının önünde, bir iki karakterlik bir işaret: bir karşılaştırmanın eklediği, çıkardığı ve değiştirdiği bir satır için `+`, `−` ve `~`. Ekran okuyucu onu okumaz: satırın ne olduğu `message`'da ya da `description`'da yazar.

### description

> What a screen reader is told of the line where nothing on the screen says it in words: `Changed`.
Ekranda hiçbir şeyin sözle söylemediği yerde ekran okuyucuya satır hakkında söylenen: `Changed`.

### actions

> What can be done about what the mark says, two at the most. A code editor draws them as buttons under the message; a code block draws none.
İşaretin söylediği için ne yapılabileceği, en çok iki tane. Bir kod düzenleyici onları mesajın altında düğmeler olarak çizer; bir kod bloğu hiçbirini çizmez.

## PantrixCodeTone

> What a mark on a line of code means: the role of the theme its band is drawn in.
Bir kod satırındaki işaretin ne demek olduğu: bandının çizildiği, temanın rolü.

> A tint says nothing to someone who cannot see it. What a mark means stands in its message, as words.
Bir boya, onu göremeyene bir şey söylemez. Bir işaretin ne demek olduğu mesajında, sözle yazar.

### primary

> The brand's colour: the line someone was sent to, the one a step of a guide is about.
Markanın rengi: birinin gönderildiği satır, bir kılavuzun bir adımının anlattığı satır.

### success

> Something that is well: a line that was added, a check that passed.
İyi olan bir şey: eklenen bir satır, geçen bir denetim.

### danger

> Something that is wrong: a finding, a failure, a line that was taken out.
Yanlış olan bir şey: bir bulgu, bir başarısızlık, çıkarılan bir satır.

### neutral

> Set apart without a judgement in it.
İçinde bir yargı olmadan ayrı tutulan.

## PantrixCodeBlockStyle

> `PantrixCodeBlock`'s geometry: the room around its lines, its header, the room before the code where the lines are numbered, and the edge.
`PantrixCodeBlock`'un geometrisi: satırlarının çevresindeki boşluk, başlığı, satırlar numaralıyken kodun önündeki yer ve kenarı.

> A style that sets what it is given of `shape`, `horizontalPadding`, `verticalPadding`, `linePadding`, `headerHeight`, `gutterGap`, `iconSize`, `borderWidth`, `barWidth`, `headerLineWidth` and `headerHorizontalPadding`.
Şunlardan verilenleri belirleyen bir stil: `shape`, `horizontalPadding`, `verticalPadding`, `linePadding`, `headerHeight`, `gutterGap`, `iconSize`, `borderWidth`, `barWidth`, `headerLineWidth` ve `headerHorizontalPadding`.

### shape

> The corners of the block.
Bloğun köşeleri.

### horizontalPadding

> The room between the block's sides and what it holds: the header's words, the lines, a message under a line. A mark's band is drawn across it, to the sides.
Bloğun yanlarıyla içindekiler arasındaki boşluk: başlığın yazısı, satırlar, bir satırın altındaki mesaj. Bir işaretin bandı bu boşluğun üstünden, yanlara kadar çizilir.

### verticalPadding

> The room over the first line and under the last, and under a message, which has half of it over its words.
İlk satırın üstündeki, son satırın ve bir mesajın altındaki boşluk; mesajın yazısının üstünde bunun yarısı vardır.

### linePadding

> The room over and under the words of each line.
Her satırın yazısının üstündeki ve altındaki boşluk.

### headerHeight

> The least the header is tall. It grows with what stands in it.
Başlığın en az yüksekliği. İçinde durana göre büyür.

### gutterGap

> The room between the line numbers and the code.
Satır numaralarıyla kod arasındaki boşluk.

### iconSize

> How large the header's icon is, the icon of the button that copies, and the one before a message.
Başlıktaki ikonun, kopyalayan düğmenin ikonunun ve bir mesajın önündeki ikonun boyutu.

### borderWidth

> How wide the edge around the block is, and the line under its header where `headerLineWidth` is not set. Zero draws none.
Bloğun çevresindeki kenarın ve, `headerLineWidth` verilmemişse, başlığının altındaki çizginin kalınlığı. Sıfır verilirse çizilmez.

### barWidth

> How wide the bar down the left edge of a line with a mark is. Zero draws none.
İşareti olan bir satırın sol kenarından inen çubuğun kalınlığı. Sıfır verilirse çizilmez.

### headerLineWidth

> How wide the line under the header is: `borderWidth` unless set, so that a block without an edge can still have its header ruled off.
Başlığın altındaki çizginin kalınlığı: verilmezse `borderWidth`; böylece kenarı olmayan bir bloğun başlığı da bir çizgiyle ayrılabilir.

### headerHorizontalPadding

> The room between the block's sides and what its header holds: `horizontalPadding` unless set. Tabs at the header's start stand nearer the side than the lines do.
Bloğun yanlarıyla başlığın içindekiler arasındaki boşluk: verilmezse `horizontalPadding`. Başlığın başındaki sekmeler kenara satırlardan daha yakın durur.

### scaled

> The rooms and the header's height follow the density. The icons, the widths of the edge and of a mark's bar, and the corners do not.
Boşluklar ve başlığın yüksekliği yoğunluğu izler. İkonlar, kenarın ve bir işaretin çubuğunun kalınlığı ve köşeler izlemez.

## PantrixCodeBlockColors

> What a `PantrixCodeBlock` is painted with, for a block that does not take the theme's colours: a colour that is set is used, and one that is left out stays the theme's.
Temanın renklerini almayan bir blok için, bir `PantrixCodeBlock`'un boyandığı renkler: verilen renk kullanılır, verilmeyen temanınki kalır.

> On the theme's own grounds each kind of token has a colour of its own, from the theme's roles. On another fill those colours are not known to read: the code is written in the one colour that does. A line with a mark is drawn on the soft fill of its tone's role, and written in the colour the theme pairs with that.
Temanın kendi zeminlerinde her tür parçanın, temanın rollerinden gelen kendi rengi vardır. Başka bir dolguda o renklerin okunup okunmadığı bilinmez: kod, orada okunan tek renkle yazılır. İşareti olan bir satır, tonunun rolünün yumuşak dolgusu üstüne çizilir ve temanın onunla eşlediği renkle yazılır.

> Colours that set what they are given of `container`, `text`, `comment`, `keyword`, `type`, `string`, `number`, `punctuation`, `annotation`, `lineNumber`, `border`, `property` and `tag`.
Şunlardan verilenleri belirleyen renkler: `container`, `text`, `comment`, `keyword`, `type`, `string`, `number`, `punctuation`, `annotation`, `lineNumber`, `border`, `property` ve `tag`.

### container

> The fill behind the header and the lines: the theme's `surface`. `.clear` leaves what is behind the block to show.
Başlığın ve satırların arkasındaki dolgu: temanın `surface`'ı. `.clear` bloğun arkasındakini görünür bırakır.

### text

> What no token colours, and the header's title: the theme's `textPrimary`.
Hiçbir parçanın renklendirmediği ve başlıktaki ad: temanın `textPrimary`'si.

### comment

> A comment, which is slanted too: the theme's `textSecondary`.
Bir yorum, eğik de yazılır: temanın `textSecondary`'si.

### keyword

> A word of the language: the theme's primary role.
Dilin bir sözcüğü: temanın birincil rolü.

### type

> The name of a type: the theme's info role.
Bir türün adı: temanın info rolü.

### string

> A string: the theme's success role.
Bir metin: temanın success rolü.

### number

> A number: the theme's warning role.
Bir sayı: temanın warning rolü.

### punctuation

> Brackets, commas and semicolons: the theme's `textSecondary`.
Parantezler, virgüller ve noktalı virgüller: temanın `textSecondary`'si.

### annotation

> A name that says something about what follows it: the theme's `textSecondary`, upright where a comment is slanted.
Ardından gelen hakkında bir şey söyleyen bir ad: temanın `textSecondary`'si; yorum eğik, bu dik yazılır.

### lineNumber

> The line numbers, the header's language and its icon, and the icon of the button that copies: the theme's `textSecondary`.
Satır numaraları, başlıktaki dil ve ikonu, kopyalayan düğmenin ikonu: temanın `textSecondary`'si.

### border

> The edge around the block and the line under its header: the theme's `divider`, and on a fill a share of what is written there.
Bloğun çevresindeki kenar ve başlığının altındaki çizgi: temanın `divider`'ı, bir dolguda orada yazılanın bir payı.

### property

> The name of a member or a setting: the colour of a `type` unless set.
Bir üyenin ya da bir ayarın adı: verilmezse bir `type`'ın rengi.

### tag

> The name of an element of a markup: the colour of a `keyword` unless set.
Bir işaretleme dilinde bir öğenin adı: verilmezse bir `keyword`'ün rengi.
