## PantrixDiffView

> Two texts compared a line at a time: what the second took out of the first, what it put in, and what it wrote otherwise, side by side in a wide view and in one column in a narrow one.
İki metnin satır satır karşılaştırması: ikincinin birinciden çıkardığı, eklediği ve başka yazdığı; geniş görünümde yan yana, dar görünümde tek sütunda.

> A line the text after took out is drawn on the danger role's soft fill with a − before it, one it put in on the success role's with a +, and of a line it wrote otherwise the words that differ are laid on a stronger share of each. Unchanged lines further than `context` lines from every change fold into one row, which says how many it holds and opens at a press.
Sonraki metnin çıkardığı satır danger rolünün yumuşak dolgusunda, önünde bir − ile, eklediği satır success rolününkinde, önünde bir + ile çizilir; başka yazdığı satırın farklı sözcükleri her birinin daha güçlü bir payının üstüne konur. Her değişiklikten `context` satırdan uzaktaki değişmeyen satırlar tek bir satıra katlanır; o satır kaç satır tuttuğunu söyler ve basınca açılır.

> The state holds the changes and the one shown to the reader. With a keyboard's focus in the view, Option and the down arrow go to the next change, Option and the up arrow to the one before, and the arrows, Page Up, Page Down, Home and End alone scroll the rows. The view is as tall as its rows, and scrolls in the height it is given; more than three hundred rows are no taller than the window in a page that scrolls.
Durum, değişiklikleri ve okuyucuya gösterileni tutar. Klavyenin odağı görünümdeyken Option ve aşağı ok sonraki değişikliğe, Option ve yukarı ok öncekine gider. Görünüm satırları kadar yüksektir ve verilen yüksekliğin içinde kayar; üç yüzden çok satır, kayan bir sayfada pencereden uzun olmaz. Oklar, Page Up, Page Down, Home ve End tek başlarına satırları kaydırır.

> Two long texts are compared away from the main actor, with a spinner the first time. A screen that has its own comparison, or marks lines of one, gives it as `PantrixDiffLine`s. Code is laid out from the left in every language.
Uzun iki metin ana aktörün dışında, ilk seferde bir spinner'la karşılaştırılır. Kendi karşılaştırmasını yapan ya da bir karşılaştırmanın satırlarını işaretleyen bir ekran onu `PantrixDiffLine`'lar olarak verir. Kod her dilde soldan dizilir.

> Compares two texts.
İki metni karşılaştırır.

### after

> The text after.
Sonraki metin.

### afterTitle

> The name of the text after, over its column.
Sonraki metnin adı, sütununun üstünde.

### before

> The text before, a line to each line feed.
Önceki metin, her satır sonu bir satır.

### beforeTitle

> The name of the text before, over its column. With `afterTitle` it makes a row of titles, with how many lines were put in and taken out at its end.
Önceki metnin adı, sütununun üstünde. `afterTitle` ile birlikte bir başlık satırı kurar; sonunda kaç satırın eklendiği ve çıkarıldığı durur.

### colors

> The view's own colours, in place of the theme's.
Görünümün kendi renkleri, temanınkilerin yerine.

### context

> How many unchanged lines stand before and after each change before the rest fold. None folds where it is nil.
Gerisi katlanmadan önce her değişikliğin önünde ve ardında kaç değişmeyen satır durduğu. Nil olduğu yerde hiçbiri katlanmaz.

### highlighter

> What colours the tokens of the unchanged lines, as a code editor's does.
Değişmeyen satırların token'larını neyin boyadığı, bir kod düzenleyicisininki gibi.

### ignoreWhitespace

> Whether two lines that differ only in their spaces are the same.
Yalnızca boşluklarında ayrılan iki satırın aynı sayılıp sayılmadığı.

### layout

> How the two texts are set out: by the view's width, or always one way.
İki metnin nasıl dizildiği: görünümün genişliğine göre, ya da hep bir türlü.

### lineNumbers

> Whether each line carries its number in its text.
Her satırın kendi metnindeki numarasını taşıyıp taşımadığı.

### softWrap

> Whether a line too long for its column goes on under itself. Otherwise the columns scroll sideways together.
Sütununa fazla uzun gelen satırın kendi altında sürüp sürmediği. Sürmezse sütunlar yana birlikte kayar.

### state

> The changes, the one shown, and what brings one into view.
Değişiklikler ve gösterilen değişiklik; birini görünür yere getiren de budur.

### style

> This view's own changes to the theme's `PantrixDiffViewStyle`.
Bu görünümün, temanın `PantrixDiffViewStyle`'ında yaptığı değişiklikler.

### tagKey

> The view's automation key: it is `DiffView_<tagKey>`, a row of lines `DiffView_<tagKey>.Row_<line>` by its place among the comparison's lines, in one column `Row_<line>_before` and `Row_<line>_after` for a change's two sides, a row of folded lines `Fold_<line>`, the titles `Header_titles`, a mark's message `Note_<line>_before` or `Note_<line>_after`, and its actions `NoteAction_<line>_<side>_<n>` from one. Nothing of the texts is reported.
Görünümün otomasyon anahtarı: görünüm `DiffView_<tagKey>`, karşılaştırmanın satırları arasındaki sırasıyla bir satır `DiffView_<tagKey>.Row_<line>`, tek sütunda bir değişikliğin iki tarafı `Row_<line>_before` ve `Row_<line>_after`, katlanan satırların satırı `Fold_<line>`, başlıklar `Header_titles`, bir işaretin mesajı `Note_<line>_before` ya da `Note_<line>_after`, eylemleri de birden başlayarak `NoteAction_<line>_<side>_<n>` olur. Metinlerden hiçbir şey bildirilmez.

> Shows a comparison the caller made: what a document means compared rather than its lines, or the lines `PantrixDiffLine.lines(from:to:ignoreWhitespace:)` gives, marked by the screen.
Çağıranın yaptığı bir karşılaştırmayı gösterir: bir belgenin satırlarının değil anlamının karşılaştırması, ya da `PantrixDiffLine.lines(from:to:ignoreWhitespace:)`'in verdiği, ekranın işaretlediği satırlar.

### beforeTitle

> The name of the text before, over its column.
Önceki metnin adı, sütununun üstünde.

### context

> How many unchanged lines stand before and after each change before the rest fold, or nil for all.
Gerisi katlanmadan önce her değişikliğin önünde ve ardında kaç değişmeyen satır durduğu, ya da hepsi için nil.

### highlighter

> What colours the tokens of the unchanged lines.
Değişmeyen satırların token'larını neyin boyadığı.

### layout

> How the two texts are set out.
İki metnin nasıl dizildiği.

### lines

> The comparison's lines, in the order the texts have them.
Karşılaştırmanın satırları, metinlerdeki sırasıyla.

### softWrap

> Whether a line too long for its column goes on under itself.
Sütununa fazla uzun gelen satırın kendi altında sürüp sürmediği.

### tagKey

> The view's automation key, as the other initializer has it.
Görünümün otomasyon anahtarı, öteki başlatıcıdaki gibi.

## PantrixDiffLine

> One line of a comparison of two texts, as a `PantrixDiffView` shows it: the line of the text before and the line of the text after that stands for it, or only one of them.
İki metnin karşılaştırmasının bir satırı, bir `PantrixDiffView`'ün gösterdiği gibi: önceki metnin satırı ve sonraki metinde onun yerini tutan satır, ya da yalnızca biri.

> Each side can carry what is said about it, as a line of a code block does. A marked line is never folded away.
Her taraf, bir kod bloğunun satırı gibi, kendisi hakkında söyleneni taşıyabilir. İşaretli bir satır hiç katlanmaz.

### after

> The line as the text after writes it, or nil for a line that was taken out.
Satırın sonraki metinde yazıldığı hâli, ya da çıkarılan bir satır için nil.

### afterMark

> What is said about `after`.
`after` hakkında söylenen.

### afterMarks

> The stretches of `after` that the text before does not have.
`after`'ın, önceki metinde olmayan parçaları.

### afterNumber

> The line's number in the text after, from one.
Satırın sonraki metindeki numarası, birden başlayarak.

### before

> The line as the text before writes it, or nil for a line that was put in.
Satırın önceki metinde yazıldığı hâli, ya da eklenen bir satır için nil.

### beforeMark

> What is said about `before`.
`before` hakkında söylenen.

### beforeMarks

> The stretches of `before` that the text after does not have.
`before`'un, sonraki metinde olmayan parçaları.

### beforeNumber

> The line's number in the text before, from one.
Satırın önceki metindeki numarası, birden başlayarak.

### kind

> What the line is.
Satırın ne olduğu.

> What the line is: in both texts, taken out, put in, or written otherwise.
Satırın ne olduğu: iki metinde de var, çıkarılmış, eklenmiş ya da başka yazılmış.

### beforeMarks

> The stretches of `before` that the text after does not have, the changed words of a line that was written otherwise, placed as a `PantrixCodeToken` is.
`before`'un, sonraki metinde olmayan parçaları: başka yazılan bir satırın değişen sözcükleri, bir `PantrixCodeToken` gibi yerleştirilir.

### beforeMark

> What is said about `before`: a bar down the side's start, and the mark's message and its actions under the line.
`before` hakkında söylenen: tarafın başından inen bir çubuk, satırın altında da işaretin mesajı ve eylemleri.

### afterMark

> What is said about `after`. In one column an unchanged line is shown once, with this mark or with `beforeMark` where it has no other.
`after` hakkında söylenen. Tek sütunda değişmeyen bir satır bir kez gösterilir: bu işaretle, bu yoksa `beforeMark` ile.

### lines

> Two texts compared a line at a time: the shortest edit that makes the one the other.
İki metnin satır satır karşılaştırması: birini ötekine çeviren en kısa düzenleme.

> Of the lines a change takes out and puts in, the ones most alike stand side by side as `changed` lines, the words that differ marked in each. The time it takes grows with the length of the texts times how much they differ. A view that is given two long texts compares them away from the main actor.
Bir değişikliğin çıkardığı ve eklediği satırlardan birbirine en çok benzeyenler `changed` satırlar olarak yan yana durur, her birinde farklı sözcükler işaretlidir. Aldığı süre, metinlerin uzunluğu ile ne kadar ayrıldıklarının çarpımıyla büyür. Uzun iki metin verilen bir görünüm onları ana aktörün dışında karşılaştırır.

### lines ignoreWhitespace

> Whether two lines that differ only in their spaces are the same. Each is shown as it is written all the same.
Yalnızca boşluklarında ayrılan iki satırın aynı sayılıp sayılmadığı. Her biri yine yazıldığı gibi gösterilir.

## PantrixDiffKind

> What a `PantrixDiffLine` is in the comparison of two texts.
İki metnin karşılaştırmasında bir `PantrixDiffLine`'ın ne olduğu.

### unchanged

> The line is in both texts, as it is.
Satır iki metinde de olduğu gibi vardır.

### removed

> The line is in the text before alone: the text after took it out.
Satır yalnızca önceki metindedir: sonraki metin onu çıkarmıştır.

### added

> The line is in the text after alone: it was put in.
Satır yalnızca sonraki metindedir: eklenmiştir.

### changed

> A line of the text before that the text after wrote otherwise: the two stand side by side.
Önceki metnin, sonraki metinde başka yazılan bir satırı: ikisi yan yana durur.

## PantrixDiffChange

> One change of a comparison: the lines that stand together between two runs of unchanged ones.
Bir karşılaştırmanın bir değişikliği: iki değişmeyen satır dizisinin arasında birlikte duran satırlar.

### afterLines

> The numbers of the lines of the text after that the change puts in, from one.
Sonraki metnin, değişikliğin eklediği satırlarının numaraları, birden başlayarak.

### beforeLines

> The numbers of the lines of the text before that the change takes, from one.
Önceki metnin, değişikliğin aldığı satırlarının numaraları, birden başlayarak.

### firstLine

> The place of the change's first line among the comparison's lines.
Değişikliğin ilk satırının, karşılaştırmanın satırları arasındaki sırası.

### lineCount

> How many of those lines the change takes.
Değişikliğin o satırlardan kaçını aldığı.

### beforeLines

> The numbers of the lines of the text before that the change takes out or writes otherwise, from one. Where it takes none it is empty at the line it comes before: `5..<5` for a change that puts lines in after the fourth.
Önceki metnin, değişikliğin çıkardığı ya da başka yazdığı satırlarının numaraları, birden başlayarak. Hiç satır almadığı yerde, önüne geldiği satırda boştur: dördüncünün ardına satır ekleyen bir değişiklik için `5..<5`.

### afterLines

> The numbers of the lines of the text after that the change puts in or writes otherwise.
Sonraki metnin, değişikliğin eklediği ya da başka yazdığı satırlarının numaraları.

### removed

> How many lines of the text before the change takes out, those it writes otherwise among them.
Değişikliğin önceki metinden kaç satır çıkardığı, başka yazdıkları da içinde.

### added

> How many lines of the text after the change puts in, those it writes otherwise among them.
Değişikliğin sonraki metne kaç satır eklediği, başka yazdıkları da içinde.

## PantrixDiffLayout

> How a `PantrixDiffView` sets the two texts out.
Bir `PantrixDiffView`'ün iki metni nasıl dizdiği.

### adaptive

> Side by side where the view is as wide as the window's medium breakpoint or wider, in one column below it.
Görünüm en az pencerenin medium eşiği kadar genişse yan yana, altında tek sütunda.

### sideBySide

> The text before in one column and the text after beside it, each line across from the one standing for it.
Önceki metin bir sütunda, sonraki metin yanında; her satır, onun yerini tutan satırın karşısında.

### unified

> One column: each change's lines of the text before, and under them its lines of the text after.
Tek sütun: her değişikliğin önceki metindeki satırları, altlarında sonraki metindeki satırları.

## PantrixDiffViewState

> What a `PantrixDiffView` tells a screen, and how the screen moves it: the changes it shows, and the one that is shown to its reader.
Bir `PantrixDiffView`'ün ekrana söylediği ve ekranın onu oynatma yolu: gösterdiği değişiklikler ve okuyucusuna gösterilen değişiklik.

> One state is one view's.
Bir durum bir görünümündür.

> Makes the state of a comparison that shows no change yet.
Henüz hiçbir değişiklik göstermeyen bir karşılaştırmanın durumunu kurar.

### changes

> The changes of what the view shows now, in their order: none before it has compared its texts.
Görünümün şimdi gösterdiğinin değişiklikleri, sırayla: metinlerini karşılaştırmadan önce hiçbiri.

### shownChange

> The place among `changes` of the change shown to the reader, drawn with a bar down its start, or nil for none. A screen sets it itself to mark a change without moving the view.
Okuyucuya gösterilen, başından inen bir çubukla çizilen değişikliğin `changes` arasındaki sırası, ya da hiçbiri için nil. Ekran, görünümü kaydırmadan bir değişikliği işaretlemek için onu kendisi verir.

### scrollToChange

> Shows a change and brings it into view, no further than it has to go: a change taller than the view comes with its first row at the top.
Bir değişikliği gösterir ve gerektiğinden öteye gitmeden görünür yere getirir: görünümden uzun bir değişiklik ilk satırı üstte gelir.

> One asked for before the view has compared its texts waits for that. Nothing happens for a place `changes` has not.
Görünüm metinlerini karşılaştırmadan önce istenen değişiklik bunu bekler. `changes`'te olmayan bir sıra için hiçbir şey olmaz.

### scrollToChange index

> The change's place among `changes`.
Değişikliğin `changes` arasındaki sırası.

## PantrixDiffViewStyle

> `PantrixDiffView`'s geometry: the room around its rows and in them, the edge, and the bar of the change shown.
`PantrixDiffView`'ün geometrisi: satırlarının çevresindeki ve içindeki boşluk, kenar ve gösterilen değişikliğin çubuğu.

> A style that sets what it is given of `shape`, `horizontalPadding`, `verticalPadding`, `linePadding`, `gutterGap`, `borderWidth`, `barWidth` and `iconSize`.
Şunlardan verilenleri belirleyen bir stil: `shape`, `horizontalPadding`, `verticalPadding`, `linePadding`, `gutterGap`, `borderWidth`, `barWidth` ve `iconSize`.

### shape

> The corners of the view.
Görünümün köşeleri.

### horizontalPadding

> The room between a column's sides and what it holds. The fills of the changes are drawn across it, to the sides.
Bir sütunun yanları ile tuttuğu arasındaki boşluk. Değişikliklerin dolguları onun üstünden, yanlara kadar çizilir.

### verticalPadding

> The room over the first row and under the last, and over and under the titles.
İlk satırın üstündeki ve son satırın altındaki, başlıkların da üstündeki ve altındaki boşluk.

### gutterGap

> The room between a line's number, its sign and its words.
Bir satırın numarası, işareti ve sözcükleri arasındaki boşluk.

### borderWidth

> How wide the edge around the view is, the line between its two columns and the one under its titles. Zero draws none.
Görünümün çevresindeki kenarın, iki sütunu arasındaki çizginin ve başlıklarının altındaki çizginin kalınlığı. Sıfır hiçbirini çizmez.

### barWidth

> How wide the bar down the start of the change shown is. Zero draws none.
Gösterilen değişikliğin başından inen çubuğun kalınlığı. Sıfır çizmez.

### iconSize

> How large the icon of a row of folded lines is.
Katlanan satırların satırındaki simgenin ne kadar büyük olduğu.

### scaled

> The rooms follow the density. The icon, the widths of the edge and of the bar, and the corners do not.
Boşluklar yoğunluğa uyar. Simge, kenarın ve çubuğun kalınlıkları ve köşeler uymaz.

## PantrixDiffViewColors

> What a `PantrixDiffView` is painted with, for a view that does not take the theme's colours: a colour that is set is used, and one that is left out stays the theme's.
Temanın renklerini almayan bir `PantrixDiffView`'ün neyle boyandığı: verilen renk kullanılır, verilmeyen temanınki kalır.

> The unchanged lines are drawn as a code block draws its lines. A line that is taken out or put in is drawn on the soft fill of its role, and all of it written in the one colour that reads there. A `removed` or an `added` that is one of the theme's role colours brings what the theme writes on it.
Değişmeyen satırlar, bir kod bloğunun satırlarını çizdiği gibi çizilir. Çıkarılan ya da eklenen bir satır kendi rolünün yumuşak dolgusunda çizilir ve tamamı orada okunan tek renkle yazılır. Temanın rol renklerinden biri olan bir `removed` ya da `added`, temanın onun üstüne yazdığını getirir.

> Colours that set what they are given of `container`, `text`, `comment`, `keyword`, `type`, `string`, `number`, `punctuation`, `annotation`, `property`, `tag`, `lineNumber`, `border`, `removed`, `removedContent`, `removedWord`, `added`, `addedContent`, `addedWord`, `gap`, `fold`, `foldContent` and `shown`.
`container`, `text`, `comment`, `keyword`, `type`, `string`, `number`, `punctuation`, `annotation`, `property`, `tag`, `lineNumber`, `border`, `removed`, `removedContent`, `removedWord`, `added`, `addedContent`, `addedWord`, `gap`, `fold`, `foldContent` ve `shown`'dan verilenleri belirleyen renkler.

### container

> The fill behind the rows: the theme's `surface`.
Satırların arkasındaki dolgu: temanın `surface`'ı.

### lineNumber

> The line numbers and the signs of the unchanged lines, and the titles' summary: the theme's `textSecondary`.
Satır numaraları, değişmeyen satırların işaretleri ve başlıkların özeti: temanın `textSecondary`'si.

### border

> The edge around the view, the line between its two columns and the one under its titles: the theme's `divider`.
Görünümün çevresindeki kenar, iki sütunu arasındaki çizgi ve başlıklarının altındaki çizgi: temanın `divider`'ı.

### removed

> The fill of a line the text after took out: the danger role's `container`.
Sonraki metnin çıkardığı bir satırın dolgusu: danger rolünün `container`'ı.

### removedContent

> What is written on `removed`: the danger role's `onContainer`.
`removed`'ın üstüne yazılan: danger rolünün `onContainer`'ı.

### removedWord

> What is laid behind the words a changed line took out: a stronger share of the danger role, or on a `removed` of the caller's own a share of what is written there.
Değişen bir satırın çıkardığı sözcüklerin arkasına konan: danger rolünün daha güçlü bir payı; çağıranın kendi `removed`'ının üstünde ise orada yazılanın bir payı.

### added

> The fill of a line the text after put in: the success role's `container`.
Sonraki metnin eklediği bir satırın dolgusu: success rolünün `container`'ı.

### addedContent

> What is written on `added`: the success role's `onContainer`.
`added`'ın üstüne yazılan: success rolünün `onContainer`'ı.

### addedWord

> What is laid behind the words a changed line put in: a stronger share of the success role, or on an `added` of the caller's own a share of what is written there.
Değişen bir satırın eklediği sözcüklerin arkasına konan: success rolünün daha güçlü bir payı; çağıranın kendi `added`'ının üstünde ise orada yazılanın bir payı.

### gap

> The lines across the side of a row that one text alone has a line on: the theme's `divider`.
Bir satırın, yalnızca öteki metnin satırı olan yerdeki boş tarafını tarayan çizgiler: temanın `divider`'ı.

### fold

> The fill of a row of folded lines: the theme's `background`.
Katlanan satırların satırının dolgusu: temanın `background`'u.

### foldContent

> What a row of folded lines says, and its icon: the theme's `textSecondary`.
Katlanan satırların satırının söylediği ve simgesi: temanın `textSecondary`'si.

### shown

> The bar down the start of the change shown: the primary role's colour.
Gösterilen değişikliğin başından inen çubuk: birincil rolün rengi.
