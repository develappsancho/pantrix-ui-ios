## PantrixCodeEditor

> Code to be written and changed: a text of any length, a line to a line, each run of it in the colour of what it is, its lines numbered, and the line the caret is on marked.
Yazılan ve değiştirilen kod: her uzunlukta bir metin, her satır kendi satırında, her parçası ne olduğunun renginde, satırları numaralı ve imlecin bulunduğu satır işaretli.

> The editor does not know the language it shows. What colours the code is its `highlighter`, and what the editor knows of the language is its `syntax`: the brackets and quotes it closes as they are typed and pairs, and the comments. The text is the state's, with its selection and a history of its own.
Editör gösterdiği dili bilmez. Kodu renklendiren `highlighter`'ı, dil hakkında bildiği `syntax`'ıdır: yazılırken kapattığı ve eşleştirdiği parantezler ile tırnaklar, bir de yorumlar. Metin, seçimi ve kendi geçmişiyle birlikte durumundur.

> On a keyboard Tab indents by one step and Shift and Tab takes it out, Option and an arrow moves the selection's lines and with Shift copies them, Command, Shift and K takes them out, and Command and / comments them. After Escape, Tab leaves the editor. Command and F opens the find bar over the lines, with every match marked in the text and at its side; the state's `find` opens it from an app's own button. On a phone a row of keys stands on the keyboard: what code is written with and the keyboard keeps a page or two away.
Bir klavyede Tab bir adım girinti ekler, Shift ile Tab onu çıkarır; Option ile bir ok seçimin satırlarını taşır, Shift ile birlikte kopyalar; Command, Shift ve K onları çıkarır; Command ile / onları yoruma alır. Escape'ten sonra Tab editörden çıkar. Command ile F satırların üstünde bul çubuğunu açar, her eşleşme metinde ve editörün kenarında işaretlenir; durumun `find`'ı onu uygulamanın kendi düğmesinden açar. Telefonda klavyenin üstünde bir tuş satırı durur: kodun yazıldığı ve klavyenin bir iki sayfa ötede tuttuğu şeyler.

> A line too long for the editor is not broken: the code scrolls sideways, under line numbers that stay where they are. With `softWrap` it goes on under itself. The editor fills the room it is given, and where it is told no height it is as tall as its lines, up to the window's. Code is written from left to right in every language.
Editöre sığmayan satır bölünmez: kod, yerinde duran satır numaralarının altında yana kayar. `softWrap` ile satır kendi altında sürer. Editör kendisine verilen yeri doldurur; yükseklik söylenmeyen yerde satırları kadar, en çok pencere kadar yüksektir. Kod her dilde soldan sağa yazılır.

### accessibilityLabel

> What a screen reader calls the editor: "Code editor" in the theme's language unless given.
Ekran okuyucunun editöre verdiği ad: verilmezse temanın dilinde "Kod düzenleyici".

### closesPairs

> Whether a bracket or a quote that is typed is closed at once.
Yazılan bir parantezin ya da tırnağın hemen kapatılıp kapatılmadığı.

### colors

> The editor's own colours, in place of the theme's.
Editörün kendi renkleri, temanınkilerin yerine.

### highlighter

> What colours the code. Without one it is written in one colour.
Kodu renklendiren. Verilmezse kod tek renkle yazılır.

### indent

> One step of indent: spaces, or a tab.
Bir girinti adımı: boşluklar ya da bir sekme.

### keyRow

> The keys of the row on the keyboard. None shows no row, and neither does an editor whose text cannot be changed.
Klavyenin üstündeki satırın tuşları. Hiç tuş verilmezse satır gösterilmez; metni değiştirilemeyen bir editör de göstermez.

### lineMarks

> What is said about whole lines, by the line counted from nought: a band behind the line, a bar down its left edge, the mark's sign before its number. The mark's message shows while the caret is on the line.
Bütün satırlar hakkında söylenen, satırın sıfırdan sayılan yeriyle: satırın arkasında bir bant, sol kenarından inen bir çubuk, numarasının önünde işaretin taşıdığı karakter. İşaretin mesajı, imleç o satırdayken görünür.

### rangeMarks

> What is said about stretches of the text: a wavy line under each and a dot before its line, or a fill behind it, and its message while the caret is in it or a pointer is over it.
Metnin parçaları hakkında söylenen: her birinin altında dalgalı bir çizgi ve satırının önünde bir nokta ya da arkasında bir dolgu; imleç içindeyken ya da bir işaretçi üstündeyken de mesajı.

### readOnly

> Whether the text can be selected and copied but not changed.
Metnin yalnızca seçilip kopyalanabilir, değiştirilemez olup olmadığı.

### softWrap

> Whether a line too long for the editor goes on under itself.
Editöre sığmayan bir satırın kendi altında sürüp sürmediği.

### state

> The text, the selection and the history.
Metin, seçim ve geçmiş.

### style

> This editor's own changes to the theme's `PantrixCodeEditorStyle`.
Bu editörün, temanın `PantrixCodeEditorStyle`'ında yaptığı değişiklikler.

### syntax

> The language's brackets, quotes and comments.
Dilin parantezleri, tırnakları ve yorumları.

### tagKey

> The editor's automation key: its text is `CodeEditor_<tagKey>`, a mark's message `CodeEditor_<tagKey>.Note_<number>` with its actions `NoteAction_<place>`, the search's field `TextField_find`, and the row's keys `CodeEditor_<tagKey>.IconButton_<name>` and `CodeEditor_<tagKey>.Button_text<place>`.
Editörün otomasyon anahtarı: metni `CodeEditor_<tagKey>`, bir işaretin mesajı `CodeEditor_<tagKey>.Note_<number>`, onun eylemleri `NoteAction_<place>`, aramanın alanı `TextField_find`, satırın tuşları `CodeEditor_<tagKey>.IconButton_<name>` ve `CodeEditor_<tagKey>.Button_text<place>` olur.

## PantrixCodeEditorState

> What a code editor holds: its text, its selection, and the steps the text went through, to be undone and made again.
Bir kod editörünün tuttukları: metni, seçimi ve metnin geçtiği, geri alınacak ve yinelenecek adımlar.

> A place in the text counts UTF-16 units from nought, as `NSRange` does. A line ends at a line feed, and every line feed starts a line. A carriage return, alone or before a line feed, is kept as a line feed. `text` is the whole of the text, made when it is asked for: a screen that does something after each change of a long one listens to `revision` and reads it once the typing has paused.
Metindeki bir yer, `NSRange`'in yaptığı gibi, UTF-16 birimlerini sıfırdan sayar. Bir satır bir satır beslemede biter ve her satır besleme bir satır başlatır. Tek başına ya da bir satır beslemenin önünde duran satır başı, satır besleme olarak tutulur. `text` metnin tamamıdır ve istendiğinde kurulur: uzun bir metnin her değişikliğinden sonra bir şey yapan bir ekran `revision`'ı dinler ve onu yazma durunca okur.

### selection

> What is selected at first: the caret at the text's start unless given.
Başta neyin seçili olduğu: verilmezse imleç metnin başındadır.

### text

> The text the editor starts with.
Editörün başladığı metin.

### revision

> How many times the text has changed since the state was made. A selection that moves does not count.
Durum oluşturulduğundan bu yana metnin kaç kez değiştiği. Yer değiştiren bir seçim sayılmaz.

### find

> The editor's find bar: whether it is open, what it looks for, and what it puts in place of a match.
Editörün bul çubuğu: açık olup olmadığı, neyi aradığı ve bir eşleşmenin yerine ne koyduğu.

### text

> The whole text, its lines joined by line feeds.
Metnin tamamı, satırları satır beslemelerle birleştirilmiş.

### lineCount

> How many lines the text has: one at least.
Metnin kaç satırı olduğu: en az bir.

### length

> How many UTF-16 units the text has, its line feeds among them.
Metnin, satır beslemeleri de içinde, kaç UTF-16 birimi olduğu.

### selection

> What is selected, or where the caret is: an empty range. A place outside the text is set as its nearest end.
Seçili olan ya da imlecin bulunduğu yer: boş bir aralık. Metnin dışındaki bir yer, metnin en yakın ucu olarak ayarlanır.

### canUndo

> Whether there is a step of the text to undo.
Metnin geri alınacak bir adımı olup olmadığı.

### canRedo

> Whether there is an undone step to make again.
Geri alınmış, yinelenecek bir adım olup olmadığı.

### revealLines

> Scrolls the editor so that some lines are on its screen, as little as that takes, and the first of them at the top where they are more than it holds. An empty range shows the line at its start. The caret stays where it is.
Editörü, bazı satırlar ekranında olacak biçimde kaydırır: bunun gerektirdiği kadar az; satırlar ekranın aldığından fazlaysa ilki en üstte durur. Boş bir aralık, başındaki satırı gösterir. İmleç olduğu yerde kalır.

### revealLines lines

> The lines, counted from nought. Those past the text's end are its last.
Satırlar, sıfırdan sayılır. Metnin sonundan öteki satırlar metnin son satırıdır.

### line

> A line without the line feed that ends it.
Bir satır, onu bitiren satır besleme olmadan.

### line index

> The line, counted from nought.
Satır, sıfırdan sayılır.

### lineStart

> The place of the first character of a line.
Bir satırın ilk karakterinin yeri.

### lineOf

> The line, counted from nought, that a place is on. The place before a line feed is on the line it ends.
Bir yerin bulunduğu satır, sıfırdan sayılır. Bir satır beslemeden önceki yer, onun bitirdiği satırdadır.

### lineOf offset

> The place.
Yer.

### replace

> Puts a text in place of a part of this one, as one step of the history. The selection moves with the text around it.
Bu metnin bir parçasının yerine, geçmişin tek bir adımı olarak, bir metin koyar. Seçim çevresindeki metinle birlikte kayar.

### replace range

> The part that is taken out.
Çıkarılan parça.

### replace text

> What is put in.
Yerine konan.

### setText

> Puts a text in place of the whole of this one, as one step of the history. The caret stays at the place it was at, or at the new text's end where that is shorter.
Bu metnin tamamının yerine, geçmişin tek bir adımı olarak, bir metin koyar. İmleç bulunduğu yerde kalır; yeni metin daha kısaysa onun sonuna gider.

### setText text

> The new text.
Yeni metin.

### edit

> Makes some changes as one step of the history: a fix of several places is undone at once.
Birkaç değişikliği geçmişin tek bir adımı olarak yapar: birkaç yeri düzelten bir düzeltme tek seferde geri alınır.

### edit changes

> Makes them. Each place it gives counts the text as the changes before it left it.
Değişiklikleri yapar. Verdiği her yer, metni ondan önceki değişikliklerin bıraktığı hâliyle sayar.

### undo

> Takes back the last step of the text, and puts the selection back where it was before it.
Metnin son adımını geri alır ve seçimi ondan önce olduğu yere koyar.

### redo

> Makes the last step that was undone again.
Geri alınan son adımı yineler.

### findNext

> Selects the first match after the selection, or the last one before it, going on from the other end of the text where there is none, and gives it. Nothing is selected where there is no match or the search cannot be read.
Seçimden sonraki ilk eşleşmeyi ya da seçimden önceki son eşleşmeyi seçer, orada yoksa metnin öbür ucundan sürdürür ve seçtiğini döndürür. Eşleşme yoksa ya da arama okunamıyorsa hiçbir şey seçilmez.

### findNext backwards

> Whether the search goes back through the text.
Aramanın metinde geriye doğru gidip gitmediği.

### findAll

> The matches of a search in the text, in their order.
Bir aramanın metindeki eşleşmeleri, sırasıyla.

### findAll limit

> How many are looked for at the most.
En çok kaç tanesinin aranacağı.

### replaceNext

> Puts a text in place of the selection where it is a match, and selects the next one; selects the next alone where the selection is none.
Seçim bir eşleşmeyse yerine bir metin koyar ve sonrakini seçer; seçim bir eşleşme değilse yalnızca sonrakini seçer.

### replaceNext replacement

> What is put in. In a regular expression's, `$1` stands for what its first group matched, `$0` for the whole match, and `$$` for a dollar sign.
Yerine konan. Bir düzenli ifadeninkinde `$1` ilk grubunun eşleştiğinin, `$0` eşleşmenin tamamının, `$$` bir dolar işaretinin yerini tutar.

### replaceAll

> Puts a text in place of every match, as one step of the history, and gives how many there were.
Her eşleşmenin yerine, geçmişin tek bir adımı olarak, bir metin koyar ve kaç eşleşme olduğunu döndürür.

### replaceAll replacement

> What is put in, as `replaceNext(_:with:)` takes it.
Yerine konan, `replaceNext(_:with:)`'in aldığı gibi.

## PantrixCodeEditorBuffer

> The text of a `PantrixCodeEditorState` while `edit` changes it: what it holds now, and the calls that change it.
Bir `PantrixCodeEditorState`'in metni, `edit` onu değiştirirken: şu an tuttuğu ve onu değiştiren çağrılar.

### selection

> The selection the state will have after the changes: as it was, moved along by each.
Durumun değişikliklerden sonra sahip olacağı seçim: olduğu gibi, her değişiklikle birlikte kaydırılmış.

### lineCount

> How many lines the text has now.
Metnin şu an kaç satırı olduğu.

### length

> How many UTF-16 units the text has now.
Metnin şu an kaç UTF-16 birimi olduğu.

### line

> A line as the text is now, without its line feed.
Metnin şu anki hâliyle bir satır, satır beslemesi olmadan.

### lineStart

> The place of the first character of a line, as the text is now.
Metnin şu anki hâliyle bir satırın ilk karakterinin yeri.

### lineOf

> The line a place is on, as the text is now.
Metnin şu anki hâliyle bir yerin bulunduğu satır.

### replace

> Puts a text in place of a part of this one. The selection moves with the text around it: an end inside what is taken out goes to the end of what is put in.
Bu metnin bir parçasının yerine bir metin koyar. Seçim çevresindeki metinle birlikte kayar: çıkarılanın içindeki bir ucu, yerine konanın sonuna gider.

## PantrixCodeHighlighter

> Reads the code of a language a line at a time and says what each run of a line is, for a code editor or a comparison to colour it by.
Bir dilin kodunu satır satır okur ve bir satırın her parçasının ne olduğunu söyler; bir kod editörü ya da bir karşılaştırma kodu buna göre renklendirir.

> A line is read from the state the line before it ended in: inside a comment of several lines, inside a string, whatever the language carries from one line to the next. The first is read from `initialState`. An editor keeps the state each line ended in and reads a line again only when the line changed or the state before it did, so two states that read the next line alike have to be equal.
Bir satır, ondan önceki satırın bittiği durumdan okunur: birkaç satırlık bir yorumun içinde, bir metnin içinde, dilin bir satırdan ötekine taşıdığı her neyse. İlk satır `initialState`'ten okunur. Bir editör her satırın bittiği durumu tutar ve bir satırı yalnızca satır ya da ondan önceki durum değiştiyse yeniden okur; bu yüzden sonraki satırı aynı okuyan iki durum eşit olmalıdır.

> `highlight` is called away from the main actor as well, and keeps nothing from one call to the next: what one line hands the next is in the state.
`highlight` ana aktörün dışında da çağrılır ve bir çağrıdan ötekine hiçbir şey tutmaz: bir satırın sonrakine verdiği, durumdadır.

### State

> What one line hands the next.
Bir satırın sonrakine verdiği.

### initialState

> The state the first line is read from.
İlk satırın okunduğu durum.

### highlight

> The runs of a line that have a colour, and the state the line ends in.
Bir satırın rengi olan parçaları ve satırın bittiği durum.

### highlight line

> The line, without what ends it, and whole however long it is.
Satır, onu bitiren olmadan ve ne kadar uzun olursa olsun bütün olarak.

### highlight state

> The state the line before ended in, or `initialState` for the first.
Önceki satırın bittiği durum; ilk satır için `initialState`.

## PantrixCodeHighlight

> What a `PantrixCodeHighlighter` read in a line.
Bir `PantrixCodeHighlighter`'ın bir satırda okuduğu.

### state

> What the line hands the next.
Satırın sonrakine verdiği.

### tokens

> The runs of the line that have a colour, placed by the line's own letters.
Satırın rengi olan parçaları; yerleri satırın kendi harfleriyle sayılır.

> The runs of the line that have a colour, placed by the line's own letters. Where two lie over the same letters the later one colours them.
Satırın rengi olan parçaları; yerleri satırın kendi harfleriyle sayılır. İki parça aynı harflerin üstündeyse sonra gelen onları boyar.

## PantrixCodeSyntax

> What a `PantrixCodeEditor` knows of the language it shows, for the help it gives while the code is written: the brackets that open and close, the quotes a string stands between, and how a comment is written.
Bir `PantrixCodeEditor`'ın, kod yazılırken verdiği yardım için gösterdiği dil hakkında bildikleri: açılan ve kapanan parantezler, bir metnin arasında durduğu tırnaklar ve bir yorumun nasıl yazıldığı.

> A bracket or a quote that is typed is closed at once where what follows the caret is a space, the line's end or a closing bracket, and a closing one the editor put in is typed over. A line feed after an opening bracket indents the new line one step more. Command and / comments the selection's lines out, or in again. A bracket or a quote in a string or a comment, as the editor's highlighter reads them, is not closed and not paired.
Yazılan bir parantez ya da tırnak, imleçten sonra bir boşluk, satırın sonu ya da kapanan bir parantez geliyorsa hemen kapatılır; editörün koyduğu bir kapanışın da yazılınca üstünden geçilir. Açılan bir parantezden sonraki satır besleme yeni satırı bir adım fazla girintiler. Command ile / seçimin satırlarını yoruma alır ya da yorumdan çıkarır. Editörün boyayıcısının okuduğu biçimiyle bir metnin ya da bir yorumun içindeki parantez ya da tırnak kapatılmaz ve eşleştirilmez.

### blockCommentEnd

> What closes it.
Onu kapatan.

### blockCommentStart

> What a comment that is closed starts with, given together with what closes it.
Kapatılan bir yorumu başlatan; onu kapatanla birlikte verilir.

### brackets

> The language's brackets, each opening one followed by the one that closes it.
Dilin parantezleri; her açılanın ardından onu kapatan gelir.

### lineComment

> What a comment that runs to its line's end starts with.
Satırının sonuna kadar süren bir yorumu başlatan.

### quotes

> The characters a string stands between, each closing what it opens.
Bir metnin arasında durduğu karakterler; her biri açtığını kapatır.

### lineComment

> What a comment that runs to its line's end starts with, or nil where the language has none.
Satırının sonuna kadar süren bir yorumu başlatan; dilde böyle bir yorum yoksa nil.

### blockCommentStart

> What a comment that is closed starts with, or nil where the language has none.
Kapatılan bir yorumu başlatan; dilde böyle bir yorum yoksa nil.

## PantrixCodeRangeMark

> What is said about a stretch of an editor's text. The mark's message shows while the caret is in the stretch or a pointer is over it.
Bir editörün metninin bir parçası hakkında söylenen. İşaretin mesajı, imleç parçanın içindeyken ya da bir işaretçi üstündeyken görünür.

> The places are those of the text the editor shows, and an edit does not move the mark: an app that checks the text after each change gives the marks of the new text.
Yerler, editörün gösterdiği metnin yerleridir ve bir değişiklik işareti kaydırmaz: metni her değişiklikten sonra denetleyen bir uygulama yeni metnin işaretlerini verir.

### mark

> What the stretch is said to be.
Parçanın ne olduğunun söylendiği.

### range

> The stretch, in UTF-16 units of the text.
Parça, metnin UTF-16 birimleriyle.

### style

> How the stretch is marked.
Parçanın nasıl işaretlendiği.

### range

> The stretch, in UTF-16 units of the text. One of nothing is marked as wide as a character, where something is missing.
Parça, metnin UTF-16 birimleriyle. Boş bir parça, bir şeyin eksik olduğu yerde, bir karakter genişliğinde işaretlenir.

### mark

> What the stretch is said to be: its tone, its message and what said so.
Parçanın ne olduğunun söylendiği: tonu, mesajı ve bunu söyleyen.

## PantrixCodeRangeStyle

> How a `PantrixCodeRangeMark` marks its stretch of the text.
Bir `PantrixCodeRangeMark`'ın metindeki parçasını nasıl işaretlediği.

### underline

> A wavy line under the stretch in the colour of its mark's tone, and a dot before its line: what a check found.
Parçanın altında, işaretinin tonunun renginde dalgalı bir çizgi ve satırının önünde bir nokta: bir denetimin bulduğu.

### highlight

> A fill behind the stretch, a share of the colour of its mark's tone, and no dot: the part of a line that is meant.
Parçanın arkasında, işaretinin tonunun renginin bir payında bir dolgu; nokta yoktur: bir satırın kastedilen parçası.

### current

> The fill of `highlight` with a frame around it: the one stretch among several marked alike that the app is at.
`highlight`'ın dolgusu, çevresinde bir çerçeveyle: aynı biçimde işaretlenmiş birkaç parçadan uygulamanın üzerinde olduğu tek parça.

## PantrixCodeMarkAction

> What can be done about what a mark says: a button under its message, in a code editor.
Bir işaretin söylediği için yapılabilecek olan: bir kod editöründe, mesajının altında bir düğme.

### action

> What the action does.
Eylemin yaptığı.

### label

> What the action does, in a few words.
Eylemin ne yaptığı, birkaç sözcükle.

> What the action does, in a few words: `Add the comma`.
Eylemin ne yaptığı, birkaç sözcükle: `Add the comma`.

### action

> What the action does. The editor gives the focus back to its text after it.
Eylemin yaptığı. Editör ondan sonra odağı metnine geri verir.

## PantrixCodeSearch

> What is looked for in a code editor's text: a text as it is written or a regular expression, within a line. A match of no characters is passed over.
Bir kod editörünün metninde aranan: yazıldığı gibi bir metin ya da bir düzenli ifade, bir satırın içinde. Hiç karakteri olmayan bir eşleşme atlanır.

### matchCase

> Whether capitals and small letters are told apart.
Büyük ve küçük harflerin ayrı tutulup tutulmadığı.

### regex

> Whether the text is a regular expression.
Metnin bir düzenli ifade olup olmadığı.

### wholeWord

> Whether a match stands only where no letter, digit or underscore is beside it.
Bir eşleşmenin yalnızca yanında harf, rakam ya da alt çizgi olmayan yerde sayılıp sayılmadığı.

### text

> What is looked for. Nothing is found for an empty one.
Aranan. Boşsa hiçbir şey bulunmaz.

### matchCase

> Whether a capital matches only a capital, and a small letter only a small one.
Büyük harfin yalnızca büyük harfle, küçük harfin yalnızca küçük harfle eşleşip eşleşmediği.

### regex

> Whether `text` is a regular expression, as `NSRegularExpression` reads it.
`text`'in, `NSRegularExpression`'ın okuduğu gibi bir düzenli ifade olup olmadığı.

### isValid

> Whether the text can be looked for: it is not a regular expression, or it is one that can be read.
Metnin aranıp aranamadığı: bir düzenli ifade değildir ya da okunabilen bir düzenli ifadedir.

## PantrixCodeFind

> The find bar of a code editor: whether it is open, what it looks for, and what it puts in place of a match.
Bir kod editörünün bul çubuğu: açık olup olmadığı, neyi aradığı ve bir eşleşmenin yerine ne koyduğu.

> Command and F opens it, Command, Option and F with its replace row, and Escape closes it. An app opens it from a button of its own, as it must on a phone. While it is open the editor marks every match, and selects the first from the selection on as the search is typed.
Command ile F onu açar, Command, Option ve F değiştirme satırıyla açar, Escape kapatır. Uygulama onu kendi düğmesinden de açar; telefonda böyle açması gerekir. Açıkken editör her eşleşmeyi işaretler ve arama yazıldıkça seçimden itibaren ilkini seçer.

### isOpen

> Whether the bar is open.
Çubuğun açık olup olmadığı.

### replacing

> Whether the bar shows its replace row: never in an editor whose text cannot be changed.
Çubuğun değiştirme satırını gösterip göstermediği: metni değiştirilemeyen bir editörde hiçbir zaman göstermez.

### search

> What the bar looks for: the text of its search field and its three switches.
Çubuğun aradığı: arama alanının metni ve üç anahtarı.

### replacement

> What the bar puts in place of a match: the text of its replace field.
Çubuğun bir eşleşmenin yerine koyduğu: değiştirme alanının metni.

### open

> Opens the bar and gives its search field the focus.
Çubuğu açar ve odağı arama alanına verir.

### open replacing

> Whether it opens with its replace row.
Değiştirme satırıyla açılıp açılmadığı.

### close

> Closes the bar. The editor stops marking the matches.
Çubuğu kapatır. Editör eşleşmeleri işaretlemeyi bırakır.

## PantrixCodeKey

> A key of the row a code editor shows on the keyboard while it has the focus: what code is written with and a phone's keyboard keeps a page or two away.
Bir kod editörünün, odaktayken klavyenin üstünde gösterdiği satırın bir tuşu: kodun yazıldığı ve bir telefon klavyesinin bir iki sayfa ötede tuttuğu şeyler.

### text

> A key that types a text in place of the selection, as the keyboard would, with the editor's help.
Seçimin yerine, klavyenin yapacağı gibi, editörün yardımıyla bir metin yazan bir tuş.

### tab

> Indents by one step, the lines of a selection all at once.
Bir adım girinti ekler; bir seçim varsa bütün satırlarına birden.

### undo

> Takes the last change back.
Son değişikliği geri alır.

### redo

> Makes a change taken back again.
Geri alınan bir değişikliği yineler.

### left

> Moves the caret a character to the left, or to the start of the selection.
İmleci bir karakter sola ya da seçimin başına taşır.

### right

> Moves the caret a character to the right, or to the end of the selection.
İmleci bir karakter sağa ya da seçimin sonuna taşır.

### up

> Moves the caret a line up, in the column it was in.
İmleci bir satır yukarı, bulunduğu sütunda taşır.

### down

> Moves the caret a line down, in the column it was in.
İmleci bir satır aşağı, bulunduğu sütunda taşır.

### standardRow

> The row of an editor whose call gives none of its own: Tab; the brackets, the quote and the signs JSON, XML and most code are written with; undo and redo; and the arrows.
Çağrısı kendi satırını vermeyen bir editörün satırı: Tab; JSON'un, XML'in ve çoğu kodun yazıldığı parantezler, tırnak ve işaretler; geri al ve yinele; bir de oklar.

## PantrixCodeEditorStyle

> `PantrixCodeEditor`'s geometry: the room around its lines, the room before the code where the lines are numbered, and the edge.
`PantrixCodeEditor`'ın geometrisi: satırlarının çevresindeki boşluk, satırlar numaralıyken kodun önündeki yer ve kenarı.

> A style that sets what it is given of `shape`, `horizontalPadding`, `verticalPadding`, `linePadding`, `gutterGap`, `borderWidth`, `focusedBorderWidth`, `barWidth` and `iconSize`.
Şunlardan verilenleri belirleyen bir stil: `shape`, `horizontalPadding`, `verticalPadding`, `linePadding`, `gutterGap`, `borderWidth`, `focusedBorderWidth`, `barWidth` ve `iconSize`.

### shape

> The corners of the editor.
Editörün köşeleri.

### horizontalPadding

> The room between the editor's sides and what it holds: the line numbers at the start, the end of the longest line at the end.
Editörün yanlarıyla içindekiler arasındaki boşluk: başta satır numaraları, sonda en uzun satırın sonu.

### verticalPadding

> The room over the first line and under the last.
İlk satırın üstündeki ve son satırın altındaki boşluk.

### borderWidth

> How wide the edge around the editor is. Zero draws none.
Editörün çevresindeki kenarın kalınlığı. Sıfır verilirse çizilmez.

### focusedBorderWidth

> How wide the edge is while the editor has the focus: the edge is what shows it.
Editör odaktayken kenarın kalınlığı: odağı gösteren kenardır.

### barWidth

> How wide the bar down the left edge of a marked line is. Zero draws none.
İşaretli bir satırın sol kenarından inen çubuğun kalınlığı. Sıfır verilirse çizilmez.

### iconSize

> How large the icon before a mark's message is.
Bir işaretin mesajının önündeki ikonun boyutu.

### scaled

> The rooms follow the density. The widths of the edge and of a mark's bar, the icon and the corners do not.
Boşluklar yoğunluğu izler. Kenarın ve bir işaretin çubuğunun kalınlığı, ikon ve köşeler izlemez.

## PantrixCodeEditorColors

> What a `PantrixCodeEditor` is painted with, for an editor that does not take the theme's colours: a colour that is set is used, and one that is left out stays the theme's. The code is coloured as a `PantrixCodeBlockColors` colours it, and by the same rules.
Temanın renklerini almayan bir editör için, bir `PantrixCodeEditor`'ın boyandığı renkler: verilen renk kullanılır, verilmeyen temanınki kalır. Kod, bir `PantrixCodeBlockColors`'ın renklendirdiği gibi ve aynı kurallarla renklendirilir.

> Colours that set what they are given of `container`, `text`, `comment`, `keyword`, `type`, `string`, `number`, `punctuation`, `annotation`, `property`, `tag`, `lineNumber`, `border`, `focusedBorder`, `currentLine`, `cursor`, `selection`, `matchingBracket` and `match`.
Şunlardan verilenleri belirleyen renkler: `container`, `text`, `comment`, `keyword`, `type`, `string`, `number`, `punctuation`, `annotation`, `property`, `tag`, `lineNumber`, `border`, `focusedBorder`, `currentLine`, `cursor`, `selection`, `matchingBracket` ve `match`.

### container

> The fill behind the lines: the theme's `surface`.
Satırların arkasındaki dolgu: temanın `surface`'ı.

### text

> What no token colours: the theme's `textPrimary`.
Hiçbir parçanın renklendirmediği: temanın `textPrimary`'si.

### annotation

> A name that says something about what follows it: the theme's `textSecondary`.
Ardından gelen hakkında bir şey söyleyen bir ad: temanın `textSecondary`'si.

### lineNumber

> The line numbers: the theme's `textSecondary`.
Satır numaraları: temanın `textSecondary`'si.

### border

> The edge around the editor: the theme's `border`, as a field's, and on a fill a share of what is written there.
Editörün çevresindeki kenar: bir alanınki gibi temanın `border`'ı, bir dolguda orada yazılanın bir payı.

### focusedBorder

> The edge while the editor has the focus: the theme's primary role.
Editör odaktayken kenar: temanın birincil rolü.

### currentLine

> The band behind the line the caret is on, while the editor has the focus: a share of the text's colour.
Editör odaktayken imlecin bulunduğu satırın arkasındaki bant: yazının renginin bir payı.

### cursor

> The caret, with the handles and the fill of a selection, which iOS draws in one colour: the theme's primary role.
İmleç, iOS'un tek renkle çizdiği seçim tutamaçları ve seçimin dolgusuyla birlikte: temanın birincil rolü.

### selection

> The fill behind what is selected while the find bar has the focus: the caret's colour, thinned.
Bul çubuğu odaktayken seçili olanın arkasındaki dolgu: imlecin rengi, saydamlaştırılmış.

### matchingBracket

> The edge round the bracket by the caret and round the one it pairs with: a share of the text's colour.
İmlecin yanındaki parantezin ve onun eşinin çevresindeki kenar: yazının renginin bir payı.

### match

> The fill behind each match of the find bar's search, and at its full strength its tick at the side: a share of the theme's warning role.
Bul çubuğunun aramasının her eşleşmesinin arkasındaki dolgu ve, tam gücüyle, kenardaki çentiği: temanın warning rolünün bir payı.
