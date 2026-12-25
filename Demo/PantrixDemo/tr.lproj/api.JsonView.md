## PantrixJsonView

> A JSON text set out to be read: one value to a line, each level set in from the one that holds it, each kind of value in a colour of its own, and every object and array folding away behind its first line.
Okunmak için dizilmiş bir JSON metni: her satırda bir değer, her düzey kendisini tutandan içeride, her tür değer kendi renginde; her nesne ve her dizi ilk satırının arkasına katlanır.

> What an open document shows is the document, as a pretty-printer writes it, a number as the text wrote it to its last digit. An object or an array that is folded is one line, its brackets around an ellipsis and how many things it holds. The view keeps what is open by itself: everything down to `expandedDepth` at first, and from then on what its reader folds and unfolds. A screen that holds that state gives it `expanded`.
Açık bir belgenin gösterdiği, bir biçimlendiricinin yazdığı gibi, belgenin kendisidir; bir sayı metinde yazıldığı gibi, son basamağına kadar gösterilir. Katlanmış bir nesne ya da dizi tek satırdır: parantezlerinin arasında bir üç nokta ve içinde kaç şey olduğu. Neyin açık olduğunu görünüm kendisi tutar: başta `expandedDepth`'e kadar olan her şey, sonra okuyucunun katladığı ve açtığı. Bu durumu kendisi tutan bir ekran onu `expanded` ile verir.

> The document is one stop for a keyboard, whose arrows walk the lines a value starts on. A line that folds is a button, and a screen reader hears its name, whether it is open, how many things a folded one holds and how deep it is. Given `onSelect` a press on a line selects it, and one on its chevron folds it.
Belge klavye için tek bir duraktır; oklar bir değerin başladığı satırları gezer. Katlanan satır bir düğmedir; ekran okuyucu adını, açık olup olmadığını, katlanmışsa içinde kaç şey olduğunu ve ne kadar derinde olduğunu duyar. `onSelect` verildiğinde bir satıra basmak onu seçer, okuna basmak katlar.

> A line too long for the view goes on under itself; with `softWrap` off the document scrolls sideways. The view is as tall as its lines, and scrolls in the height it is given. A document of more than three hundred lines is no taller than the window in a page that scrolls, and builds the lines on the screen alone. It is written from left to right in every language, as code is. A text that is not JSON is shown as it is, under a line that says where the reading stopped.
Görünüme sığmayan satır kendi altında sürer; `softWrap` kapalıyken belge yana kayar. Görünüm satırları kadar yüksektir ve verilen yüksekliğin içinde kayar. Üç yüzden çok satırı olan bir belge, kayan bir sayfada pencereden uzun olmaz ve yalnızca ekrandaki satırları kurar. Belge her dilde soldan sağa yazılır, kod gibi. JSON olmayan bir metin olduğu gibi gösterilir; üstündeki satır okumanın nerede durduğunu söyler.

> Shows a JSON text whose open values the view keeps by itself.
Açık değerlerini görünümün kendisinin tuttuğu bir JSON metnini gösterir.

### copyable

> Whether the view has the button that copies the whole document.
Görünümde belgenin tamamını kopyalayan düğmenin olup olmadığı.

### expandedDepth

> How many levels are open at first: `1` shows the text's own value with everything in it folded. Giving another depth starts again from it.
Başta kaç düzeyin açık olduğu: `1` metnin kendi değerini, içindeki her şey katlanmış olarak gösterir. Başka bir derinlik vermek görünümü oradan yeniden başlatır.

### json

> The text, as RFC 8259 writes it. It is read again only when it changes.
Metin, RFC 8259'un yazdığı gibi. Yalnızca değiştiğinde yeniden okunur.

### lineNumbers

> Whether each line carries its number in the open document.
Her satırın, açık belgedeki numarasını taşıyıp taşımadığı.

### onCopy

> Runs after the button was pressed, with whether the document got to the clipboard.
Düğmeye basıldıktan sonra, belgenin panoya ulaşıp ulaşmadığıyla çalışır.

### onSelect

> Runs with the path of the line the reader selected. Without it a press on a line that folds folds it, and no other is pressed.
Okuyucunun seçtiği satırın yoluyla çalışır. Verilmezse katlanan bir satıra basmak onu katlar, başka bir satıra basılmaz.

### search

> What is looked for in the names and the values. It is marked wherever it is, the values that hold some of it are opened, and the first of it is brought into a view that scrolls.
Adlarda ve değerlerde aranan. Geçtiği her yerde işaretlenir, içinde ondan bir şey olan değerler açılır ve ilki, kayan bir görünümde görünür yere getirilir.

### selectable

> Whether a finger held on a line that is not pressed copies it, by the system's own menu.
Basılmayan bir satırın üstünde tutulan parmağın onu, sistemin kendi menüsüyle, kopyalayıp kopyalamadığı.

### selectedPath

> The path of the line that is selected, as `paths(of:depth:)` writes one, or nil for none.
Seçili satırın yolu, `paths(of:depth:)`'in yazdığı gibi, ya da hiçbiri için nil.

### softWrap

> Whether a line too long for the view goes on under itself.
Görünüme sığmayan satırın kendi altında sürüp sürmediği.

### state

> What brings the line of a value into view.
Bir değerin satırını görünür yere getiren şey.

### style

> This view's own changes to the theme's `PantrixJsonViewStyle`.
Bu görünümün, temanın `PantrixJsonViewStyle`'ında yaptığı değişiklikler.

### tagKey

> The view's automation key: it is `JsonView_<tagKey>`, a line in it `JsonView_<tagKey>.Row_<path>` with `Row_root` for the text's own value, the line that closes an open one `JsonView_<tagKey>.End_<path>`, the line over a text that is not JSON `JsonView_<tagKey>.Note_fault`, and the button `JsonView_<tagKey>.Button_copy`. Nothing of the document is reported.
Görünümün otomasyon anahtarı: görünüm `JsonView_<tagKey>`, içindeki bir satır `JsonView_<tagKey>.Row_<path>`, metnin kendi değeri `Row_root`, açık bir değeri kapatan satır `JsonView_<tagKey>.End_<path>`, JSON olmayan bir metnin üstündeki satır `JsonView_<tagKey>.Note_fault`, düğme de `JsonView_<tagKey>.Button_copy` olur. Belgeden hiçbir şey bildirilmez.

> Shows a JSON text whose open values the caller holds: what lets a screen open everything from a button of its own, or keep what was open.
Açık değerlerini çağıranın tuttuğu bir JSON metnini gösterir: böylece bir ekran kendi düğmesiyle her şeyi açabilir ya da açık olanı saklayabilir.

### expanded

> The paths of the objects and arrays that are open, as `paths(of:depth:)` writes them.
Açık nesnelerin ve dizilerin yolları, `paths(of:depth:)`'in yazdığı gibi.

### json

> The text, as RFC 8259 writes it.
Metin, RFC 8259'un yazdığı gibi.

### onSelect

> Runs with the path of the line the reader selected.
Okuyucunun seçtiği satırın yoluyla çalışır.

### search

> What is looked for in the names and the values. A folded value that holds some of it is marked whole; opening it is the caller's to do, with `paths(of:holding:language:)`.
Adlarda ve değerlerde aranan. İçinde ondan bir şey olan katlanmış bir değer bütünüyle işaretlenir; onu `paths(of:holding:language:)` ile açmak çağıranın işidir.

### selectedPath

> The path of the line that is selected, or nil for none.
Seçili satırın yolu, ya da hiçbiri için nil.

### paths

> The paths of the objects and arrays of a JSON text that a view can fold: what its `expanded` is given to open the document so far.
Bir JSON metninin, bir görünümün katlayabildiği nesnelerinin ve dizilerinin yolları: belgeyi o kadar açmak için `expanded`'a verilen.

> A path is a JSON Pointer (RFC 6901): the names and the places that lead to a value from the text's own, each after a slash. The text's own value is the empty string, its member `user` is `/user`, and the first of that one's `tags` is `/user/tags/0`. A slash in a name is written `~1` and a tilde `~0`. The text is read at each call.
Bir yol bir JSON Pointer'dır (RFC 6901): metnin kendi değerinden bir değere götüren adlar ve sıralar, her biri bir eğik çizgiden sonra. Metnin kendi değeri boş metindir, `user` üyesi `/user`, onun `tags`'inin ilki `/user/tags/0`. Bir addaki eğik çizgi `~1`, tilde `~0` olarak yazılır. Metin her çağrıda okunur.

### paths depth

> How many levels are counted: `1` is the text's own value alone.
Kaç düzeyin sayıldığı: `1` yalnızca metnin kendi değeridir.

### paths json

> The text. One that is not JSON has no paths.
Metin. JSON olmayan bir metnin yolu yoktur.

### paths

> The paths of the objects and arrays of a JSON text that hold something a search looks for, however deep inside them: what a view's `expanded` is given to show everything that was found. The text is read at each call.
Bir JSON metninin, ne kadar derinde olursa olsun içinde aranandan bir şey olan nesnelerinin ve dizilerinin yolları: bulunan her şeyi göstermek için bir görünümün `expanded`'ına verilen. Metin her çağrıda okunur.

### paths language

> The language whose small letters the search compares: in Turkish "i" finds "İstanbul" and not "Irmak".
Aramanın küçük harflerini karşılaştırdığı dil: Türkçede "i", "İstanbul"u bulur, "Irmak"ı bulmaz.

### paths search

> What is looked for, in capitals or in small letters.
Aranan, büyük ya da küçük harfle.

## PantrixJsonViewState

> Moves a `PantrixJsonView`, for a screen that brings the line of a value into view: the value the caret stands in, say, in a text beside the view.
Bir değerin satırını görünür yere getiren bir ekran için bir `PantrixJsonView`'ü kaydırır: görünümün yanındaki bir metinde imlecin durduğu değer gibi.

> Makes the state of a view that nothing has moved yet.
Henüz hiçbir şeyin kaydırmadığı bir görünümün durumunu kurar.

### scrollToPath

> Brings the line of a value into view, no further than it has to go: a line above comes to the top, one below to the foot, and one in view stays where it is. A view as tall as its lines asks the page it stands in.
Bir değerin satırını, gerektiğinden öteye gitmeden görünür yere getirir: yukarıdaki satır üste, aşağıdaki alta gelir, görünürdeki satır yerinde kalır. Satırları kadar yüksek olan bir görünüm bunu içinde durduğu sayfadan ister.

> A line that is folded away is shown first: the view opens the way to it, as its reader would, or asks its `expanded` binding to. Nothing happens for a path that leads to nothing.
Katlanmış bir satır önce gösterilir: görünüm, okuyucunun yapacağı gibi, ona giden yolu açar ya da `expanded` bağından ister. Hiçbir şeye götürmeyen bir yol için hiçbir şey olmaz.

### scrollToPath path

> The value's path, as `PantrixJsonView.paths(of:depth:)` writes one: the empty string for the text's own value, `/user/tags/0` for the first of `user`'s `tags`.
Değerin yolu, `PantrixJsonView.paths(of:depth:)`'in yazdığı gibi: metnin kendi değeri için boş metin, `user`'ın `tags`'inin ilki için `/user/tags/0`.

## PantrixJsonViewStyle

> `PantrixJsonView`'s geometry: the room around its lines, how far a level is set in, and the edge.
`PantrixJsonView`'ün geometrisi: satırlarının çevresindeki boşluk, bir düzeyin ne kadar içeride durduğu ve kenar.

> A style that sets what it is given of `shape`, `horizontalPadding`, `verticalPadding`, `linePadding`, `indent`, `chevronSize`, `chevronGap`, `borderWidth` and `guideWidth`.
Şunlardan verilenleri belirleyen bir stil: `shape`, `horizontalPadding`, `verticalPadding`, `linePadding`, `indent`, `chevronSize`, `chevronGap`, `borderWidth` ve `guideWidth`.

### horizontalPadding

> The room between the view's sides and its lines. A press is drawn across it, to the sides.
Görünümün yanları ile satırları arasındaki boşluk. Bir basış onun üstünden, yanlara kadar çizilir.

### indent

> How far each level is set in from the one that holds it. Where lines go on under themselves, a line is set in by no more than half the room it has.
Her düzeyin, kendisini tutandan ne kadar içeride durduğu. Satırların kendi altında sürdüğü yerde bir satır, kendisine kalan yerin yarısından fazla içeri girmez.

### chevronSize

> How large the chevron before a line that folds is.
Katlanan bir satırın başındaki okun ne kadar büyük olduğu.

### chevronGap

> The room between that chevron and the line's words. Every line leaves the chevron's room, so that the names of one level start under one another.
O ok ile satırın yazısı arasındaki boşluk. Her satır okun yerini boş bırakır; böylece bir düzeyin adları alt alta başlar.

### borderWidth

> How wide the edge around the view is. Zero draws none.
Görünümün çevresindeki kenarın kalınlığı. Sıfır çizmez.

### guideWidth

> How wide the lines are that run down from an open object or array, under its chevron. Zero draws none.
Açık bir nesneden ya da diziden, okunun altından inen çizgilerin kalınlığı. Sıfır hiçbirini çizmez.

### scaled

> The rooms and the indent follow the density. The chevron, the widths of the edge and of the guides, and the corners do not.
Boşluklar ve girinti yoğunluğa uyar. Ok, kenarın ve kılavuz çizgilerinin kalınlıkları ve köşeler uymaz.

## PantrixJsonViewColors

> What a `PantrixJsonView` is painted with, for a view that does not take the theme's colours: a colour that is set is used, and one that is left out stays the theme's.
Temanın renklerini almayan bir `PantrixJsonView`'ün neyle boyandığı: verilen renk kullanılır, verilmeyen temanınki kalır.

> On the theme's own grounds each kind of value has a colour of its own, from the theme's roles. On another fill those colours are not known to read: everything is written in the one colour that does.
Temanın kendi zeminlerinde her tür değerin, temanın rollerinden, kendi rengi vardır. Başka bir dolgunun üstünde o renklerin okunup okunmayacağı bilinmez: her şey orada okunan tek renkle yazılır.

> Colours that set what they are given of `container`, `key`, `string`, `number`, `literal`, `punctuation`, `border`, `guide`, `match`, `selectedContainer` and `selectedContent`.
`container`, `key`, `string`, `number`, `literal`, `punctuation`, `border`, `guide`, `match`, `selectedContainer` ve `selectedContent`'ten verilenleri belirleyen renkler.

### container

> The fill behind the lines: the theme's `surface`. `.clear` leaves what is behind the view to show.
Satırların arkasındaki dolgu: temanın `surface`'ı. `.clear` verilirse görünümün arkasındaki görünür.

### key

> A member's name, and the press on a line: the theme's `textPrimary`.
Bir üyenin adı ve bir satırdaki basış: temanın `textPrimary`'si.

### literal

> `true`, `false` and `null`: the theme's primary role.
`true`, `false` ve `null`: temanın birincil rolü.

### punctuation

> The brackets, the colons and the commas, the chevrons, the line numbers and how many things a folded value holds: the theme's `textSecondary`.
Parantezler, iki noktalar ve virgüller, oklar, satır numaraları ve katlanmış bir değerin içinde kaç şey olduğu: temanın `textSecondary`'si.

### border

> The edge around the view: the theme's `divider`, and on a fill a share of what is written there.
Görünümün çevresindeki kenar: temanın `divider`'ı, bir dolgunun üstünde ise orada yazılanın bir payı.

### guide

> The lines that run down from an open object or array: as the `border` is.
Açık bir nesneden ya da diziden inen çizgiler: `border` gibi.

### match

> What is laid behind the letters a search found: the theme's warning role softened, written in what the theme pairs with it.
Bir aramanın bulduğu harflerin arkasına konan: temanın warning rolünün yumuşatılmış hâli; harfler temanın onunla eşlediği renkte yazılır.

### selectedContainer

> The fill of the line that is selected: the theme's primary role softened.
Seçili satırın dolgusu: temanın birincil rolünün yumuşatılmış hâli.

### selectedContent

> Everything written on the selected line: what the theme pairs with its fill.
Seçili satırda yazan her şey: temanın onun dolgusuyla eşlediği renk.
