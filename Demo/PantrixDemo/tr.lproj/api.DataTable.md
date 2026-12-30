## PantrixDataTable

> Rows of records in columns: a header that orders them, boxes that choose them, rows that open, columns that stay in place while the others scroll, and a list of records where there is no room for a table.
Kayıtları satır satır, değerlerini kolon kolon gösterir: satırları sıralayan bir başlık, onları seçtiren kutular, açılan satırlar, ötekiler kayarken yerinde duran kolonlar ve tabloya yer olmayan yerde kayıtların listesi.

> The rows are the caller's: the table shows them in the order they are given and changes nothing by itself. A press on a header asks its `sort` binding for an order, a box its `selected` for a choice, a chevron its `expanded` for a row to be opened. The rows given are the page: the box in the header chooses those, and keeps what was chosen on others.
Satırlar çağıranındır: tablo onları verildikleri sırayla gösterir ve kendiliğinden hiçbir şeyi değiştirmez. Bir başlığa basılınca istenen sırayı `sort` bağına, bir kutuya basılınca seçilecek satırları `selected`'a, bir oka basılınca açılacak satırları `expanded`'a yazar. Verilen satırlar sayfadır: başlıktaki kutu onları seçer ve başka sayfalarda seçilmiş olanları tutar.

> Where the columns do not fit at their least widths the table scrolls sideways, and one pinned to an edge stays there. The table is as tall as its rows, and scrolls them in the height it is given, under a header that stays; one of more than a hundred rows is no taller than the window and builds the rows on the screen alone. A style with `fillsHeight` has a table of a few rows take all of the height it is given, its footer at the foot. A table of `PantrixDataTableLayout.auto` narrower than the style's `compactWidth` is a list of records: each row a block, a column's name before each of its values, and the names of the columns that sort in a strip over them.
Kolonlar en dar hâlleriyle sığmıyorsa tablo yana kayar, bir kenara sabitlenen kolon orada kalır. Tablo satırları kadar yüksektir; yükseklik verilirse satırlarını o yüksekliğin içinde, yerinde duran bir başlığın altında kaydırır. Yüzden çok satırı olan bir tablo pencereden uzun olmaz ve yalnızca ekrandaki satırları kurar. Stilinde `fillsHeight` olan birkaç satırlık bir tablo verilen yüksekliğin tamamını kaplar, ayağı dipte durur. Stilin `compactWidth`'inden dar olan bir `PantrixDataTableLayout.auto` tablosu kayıtların listesidir: her satır bir blok, her değerin önünde kolonunun adı, sıralayan kolonların adları da kayıtların üstünde bir şeritte.

> With a keyboard attached the rows are a stop of their own while there is something to scroll: the arrows scroll them by a row and the columns by a step, Page Up and Page Down by what is in view, and Home and End go to the first row and to the last. A cell the focus comes to out of sight is scrolled to.
Bağlı bir klavyede, kaydırılacak bir şey varken satırların kendisi bir duraktır: oklar satırları birer satır, kolonları birer adım kaydırır, Page Up ile Page Down görünen kadar, Home ile End ilk ve son satıra gider. Odağın geldiği görünmeyen bir hücreye tablo kayar.

> Rows that fall into groups, by a state, a day or a level, have a heading over each: `rowGroup` says which `PantrixDataTableGroup` a row is in, and the heading stands over the first of the rows that follow one another in it, across the columns. The rows are the caller's to put in order, their groups together first. A heading is no row: it is not chosen, pressed or counted.
Bir duruma, bir güne ya da bir düzeye göre gruplara ayrılan satırların her grubunun üstünde bir başlık vardır: bir satırın hangi `PantrixDataTableGroup`'ta olduğunu `rowGroup` söyler; başlık o grupta art arda gelen satırların ilkinin üstünde, sütunlar boyunca durur. Satırları sıralamak çağırana düşer: önce grupları bir araya gelecek biçimde. Başlık bir satır değildir: seçilmez, basılmaz, sayılmaz.

### colors

> The table's own colours, in place of the theme's.
Tablonun kendi renkleri, temanınkilerin yerine.

### columns

> The columns, in the order they are shown. No two of them have one key.
Kolonlar, gösterildikleri sırayla. İkisinin anahtarı aynı olamaz.

### empty

> What a table without rows shows in their place: the theme's words for it unless given.
Satırı olmayan tablonun onların yerinde gösterdiği şey: verilmezse temanın bunun için söylediği söz.

### expanded

> The keys of the rows that are open. Nil leaves the rows without chevrons.
Açık satırların anahtarları. Nil satırları oksuz bırakır.

### expansion

> Whether many rows are open at a time or one.
Aynı anda çok satırın mı, tek satırın mı açık durduğu.

### footer

> What stands under the rows inside the table's edge: a `PantrixPagination`, a count.
Tablonun kenarının içinde, satırların altında duran şey: bir `PantrixPagination`, bir sayı.

### headerTextStyle

> What the columns' names are written in: the theme's `label`, a little heavier, unless given.
Kolon adlarının yazıldığı yazı stili: verilmezse temanın `label`'ı, biraz daha kalın.

### layout

> Whether this is a table, a list, or whichever its width has room for.
Bunun bir tablo mu, bir liste mi, yoksa genişliğinin el verdiği mi olduğu.

### listContent

> What a record of the list shows, in place of its columns' names and values.
Listenin bir kaydının, kolonlarının adları ve değerleri yerine gösterdiği şey.

### loading

> Whether the rows are still on their way: blocks stand in their place.
Satırların hâlâ yolda olup olmadığı: yerlerinde bloklar durur.

### loadingRows

> How many rows of blocks stand there.
Orada kaç satır blok durduğu.

### multiSort

> Whether a press adds its column to the order, in place of ordering by that column alone.
Bir basışın, yalnızca o kolona göre sıralamak yerine kolonunu sıraya ekleyip eklemediği.

### onRowClick

> Runs with a row that was pressed. It makes every row a button.
Basılan satırla çalışır. Her satırı bir düğme yapar.

### rowAccent

> What the mark at a row's start edge means, or nil for a row without one. A screen reader is told nothing of it: what it means stands in the row as words too.
Satırın baş kenarındaki işaretin ne anlama geldiği, ya da işaretsiz bir satır için nil. Ekran okuyucuya ondan söz edilmez: ne anlama geldiği satırda sözle de durur.

### rowDetail

> What an open row shows under itself, as wide as the table.
Açık bir satırın altında, tablonun genişliğinde gösterdiği şey.

### rowEnabled

> Whether a row can be chosen and pressed. One that cannot is drawn fainter.
Bir satırın seçilip basılabildiği. Seçilemeyen satır daha soluk çizilir.

### rowFill

> The fill a row lies on, or nil for the table's own.
Bir satırın yattığı dolgu, ya da tablonunki için nil.

### rowKey

> What tells a row from the others: what `selected` and `expanded` hold, and the row's automation key. Rows that are chosen or opened need one. Without it a row is known by its place.
Bir satırı ötekilerden ayıran şey: `selected` ve `expanded` bunu tutar, satırın otomasyon anahtarı da budur. Seçilen ya da açılan satırlara gerekir. Verilmezse satır yeriyle bilinir.

### rowLabel

> What a screen reader calls a row by: `Select Ada Lovelace`.
Ekran okuyucunun bir satırı ne diye çağırdığı: `Select Ada Lovelace`.

### rowQuiet

> Whether a row is drawn fainter and still chosen and pressed as the others are.
Bir satırın daha soluk çizilip çizilmediği; yine de ötekiler gibi seçilir ve basılır.

### rowTone

> What a row means: it lies on the soft fill of the tone's role.
Bir satırın ne anlama geldiği: satır, tonun rolünün yumuşak dolgusuna yatar.

### rows

> The rows, in the order they are shown.
Satırlar, gösterildikleri sırayla.

### selected

> The keys of the rows that are chosen. Nil leaves the table without boxes.
Seçili satırların anahtarları. Nil tabloyu kutusuz bırakır.

### selectedCell

> The one cell that is chosen: it has a frame round it, and a screen reader is told so.
Seçili tek hücre: çevresinde bir çerçeve olur ve ekran okuyucuya seçili olduğu söylenir.

### selection

> Whether many rows are chosen or one.
Çok satırın mı, tek satırın mı seçildiği.

### sort

> The order the rows are in, which a press on a header changes: smallest first, then largest first, then none. Nil leaves the headers as names.
Satırların sırası; bir başlığa basmak onu değiştirir: önce küçükten büyüğe, sonra büyükten küçüğe, sonra sırasız. Nil başlıkları yalnızca ad olarak bırakır.

### sortedHeaderTextStyle

> What the name of a column the rows are in the order of is written in, over `headerTextStyle`.
Satırların dizildiği kolonun adının yazıldığı yazı stili, `headerTextStyle`'ın üstüne konur.

### state

> How far the columns are scrolled and the widths they were dragged to, and what brings a row into view.
Kolonların ne kadar kaydırıldığı ve sürüklendikleri genişlikler; bir satırı görünür yere getiren de budur.

### striped

> Whether every other row is laid on a faint fill.
Her iki satırdan birinin soluk bir dolguya yatırılıp yatırılmadığı.

### style

> This table's own changes to the theme's `PantrixDataTableStyle`.
Bu tablonun, temanın `PantrixDataTableStyle`'ında yaptığı değişiklikler.

### tagKey

> The table's automation key: it is `DataTable_<tagKey>`, and in it a header is `Header_<column>`, a row `Row_<row>`, a cell `Cell_<row>/<column>`, a row's box `Select_<row>`, its chevron `Toggle_<row>`, what it opens `Detail_<row>` and a group's heading `Group_<group>`.
Tablonun otomasyon anahtarı: tablo `DataTable_<tagKey>` olur; içinde bir başlık `Header_<column>`, bir satır `Row_<row>`, bir hücre `Cell_<row>/<column>`, bir satırın kutusu `Select_<row>`, oku `Toggle_<row>`, açtığı şey `Detail_<row>` ve bir grubun başlığı `Group_<group>` olur.

### toolbar

> What stands over the header inside the table's edge: a title, a search field.
Tablonun kenarının içinde, başlığın üstünde duran şey: bir başlık, bir arama alanı.

### variant

> How much is drawn around the rows.
Satırların çevresine ne kadar çizildiği.

### rowGroup

> The group a row is in, or nil for a row in none: each run of rows in one group has the group's heading over it. Rows in no group stand under no heading of their own, and go first, or they are read as the last group's.
Bir satırın içinde olduğu grup, hiçbirinde değilse nil: aynı grupta art arda gelen satırların üstünde grubun başlığı durur. Grupsuz satırların kendi başlığı yoktur; en başa konur, yoksa son grubun satırları gibi okunurlar.

### groupHeader

> What a group's heading shows, in place of its name and count: it is given the group and the rows under the heading, and is read as a heading as they are.
Bir grubun başlığının, adı ve sayısı yerine gösterdiği: ona grup ve başlığın altındaki satırlar verilir, onlar gibi bir başlık olarak okunur.

## PantrixDataTableColumn

> One column of a `PantrixDataTable`: its header, how wide it is, and what a row shows in it.
Bir `PantrixDataTable`'ın bir kolonu: başlığı, ne kadar geniş olduğu ve bir satırın onda ne gösterdiği.

> A column of plain text is written shorter with `text(key:header:…)`. A column given a `width` is that wide. One given none shares what the fixed columns leave, by its `weight`, and is no narrower than `minWidth`. One that `fitsContent` is as wide as what it holds. Where the columns do not fit at their least widths the table scrolls sideways.
Düz yazı gösteren bir kolon `text(key:header:…)` ile daha kısa yazılır. `width` verilen kolon o genişliktedir. Verilmeyen, sabit kolonların bıraktığını `weight` payına göre paylaşır ve `minWidth`'ten dar olmaz. `fitsContent` olan kolon tuttuğu kadar geniştir. Kolonlar en dar hâlleriyle sığmıyorsa tablo yana kayar.

### alignment

> Where the header and what a row shows stand in the column. Numbers end at its end.
Başlığın ve bir satırın gösterdiğinin kolonda nerede durduğu. Sayılar kolonun sonunda biter.

### cell

> What a row shows in this column. A screen reader reads it as one thing.
Bir satırın bu kolonda gösterdiği. Ekran okuyucu onu tek bir şey olarak okur.

### comparator

> Whether one row comes before another by this column, smallest first, for a screen that orders its rows itself.
Bu kolona göre, küçük olan önce, bir satırın ötekinden önce gelip gelmediği: satırlarını kendisi sıralayan bir ekran için.

### fitsContent

> Whether the column is as wide as its header and the widest of its rows' cells. Each cell is made once more to be measured: for a page of rows, not for thousands.
Kolonun, başlığı ve satırlarının hücrelerinin en genişi kadar geniş olup olmadığı. Her hücre ölçülmek için bir kez daha kurulur: bir sayfa satır içindir, binlercesi için değil.

### header

> The column's name. It is written as given.
Kolonun adı. Verildiği gibi yazılır.

### key

> What tells this column from the others, the same in every language. No two of a table have one key.
Bu kolonu ötekilerden ayıran ve her dilde aynı olan şey. Bir tablonun iki kolonunun anahtarı aynı olamaz.

### minWidth

> The least width of a column that shares: the style's `columnMinWidth` unless given.
Paylaşan bir kolonun en az genişliği: verilmezse stilin `columnMinWidth`'i.

### pin

> Whether the column stays at an edge while the others scroll sideways.
Ötekiler yana kayarken kolonun bir kenarda durup durmadığı.

### resizable

> Whether the column's width can be dragged at the end of its header with a pointer, and set by a keyboard and a screen reader.
Kolonun genişliğinin, başlığının sonundan imleçle sürüklenip sürüklenemediği, klavyeyle ve ekran okuyucuyla da ayarlanıp ayarlanamadığı.

### showInList

> Whether the column is in the list a narrow table becomes.
Kolonun, dar bir tablonun dönüştüğü listede olup olmadığı.

### sortable

> Whether a press on the header asks for the rows in this column's order. One with a `comparator` is sortable without it.
Başlığa basmanın satırları bu kolonun sırasıyla isteyip istemediği. `comparator` verilen kolon bu olmadan da sıralanabilir.

### span

> How many columns a row's cell here stands across: itself and the ones drawn after it. The cells it covers are not drawn in that row. A span stays within the columns pinned to the same edge, or within the ones that scroll.
Bir satırın buradaki hücresinin kaç kolona yayıldığı: kendisi ve arkasından çizilenler. Kapladığı hücreler o satırda çizilmez. Bir yayılma aynı kenara sabitlenmiş kolonların ya da kayanların içinde kalır.

### subtitle

> A second, smaller line under the header in the table: what kind of values the column holds.
Tabloda başlığın altında ikinci, daha küçük bir satır: kolonun ne tür değerler tuttuğu.

### tone

> What the column's header is tinted with.
Kolonun başlığının neyle boyandığı.

### weight

> This column's share of what the fixed columns leave.
Sabit kolonların bıraktığından bu kolona düşen pay.

### width

> A fixed width, or nil for a share of what is left.
Sabit bir genişlik, ya da kalandan bir pay için nil.

### key

> What tells this column from the others, the same in every language.
Bu kolonu ötekilerden ayıran ve her dilde aynı olan şey.

### header

> The column's name, written over the rows and before each value in the list a narrow table becomes.
Kolonun adı: satırların üstünde ve dar bir tablonun dönüştüğü listede her değerin önünde yazar.

### minWidth

> The least width of a column that shares, or nil for the style's `columnMinWidth`.
Paylaşan bir kolonun en az genişliği, ya da stilin `columnMinWidth`'i için nil.

### alignment

> Where the header and what a row shows stand in the column.
Başlığın ve bir satırın gösterdiğinin kolonda nerede durduğu.

### sortable

> Whether a press on the header asks for the rows in this column's order.
Başlığa basmanın satırları bu kolonun sırasıyla isteyip istemediği.

### comparator

> Whether one row comes before another by this column, smallest first.
Bu kolona göre, küçük olan önce, bir satırın ötekinden önce gelip gelmediği.

### resizable

> Whether the column's width can be dragged at the end of its header.
Kolonun genişliğinin, başlığının sonundan sürüklenip sürüklenemediği.

### subtitle

> A second, smaller line under the header in the table.
Tabloda başlığın altında ikinci, daha küçük bir satır.

### span

> How many columns a row's cell here stands across.
Bir satırın buradaki hücresinin kaç kolona yayıldığı.

### fitsContent

> Whether the column is as wide as what it holds.
Kolonun tuttuğu kadar geniş olup olmadığı.

### cell

> What a row shows in this column.
Bir satırın bu kolonda gösterdiği.

### text

> A column of plain text, cut where it is too long, that orders the rows by it.
Düz yazı gösteren bir kolon: çok uzun yazıyı keser ve satırları ona göre sıralar.

> Given `sortable` and no `comparator`, it orders the rows by the text without regard to case. A column of numbers written as text names its own: as texts, `10` comes before `9`.
`sortable` verilir ve `comparator` verilmezse satırları yazıya göre, büyük küçük harf ayırmadan sıralar. Yazı olarak yazılan sayıların kolonu kendi karşılaştırıcısını verir: yazı olarak `10`, `9`'dan önce gelir.

### text fitsContent

> Whether the column is as wide as its header and its widest text.
Kolonun, başlığı ve en geniş yazısı kadar geniş olup olmadığı.

### text header

> The column's name.
Kolonun adı.

### text maxLines

> How many lines a row's text has at the most.
Bir satırın yazısının en çok kaç satır olduğu.

### text minWidth

> The least width of a column that shares.
Paylaşan bir kolonun en az genişliği.

### text textOrder

> How two texts compare: a language's own order, as `PantrixLocale.textOrder` gives it.
İki yazının nasıl karşılaştırıldığı: `PantrixLocale.textOrder`'ın verdiği gibi, bir dilin kendi sırası.

## PantrixDataTableSort

> Which column the rows of a `PantrixDataTable` are in the order of, and which way round.
Bir `PantrixDataTable`'ın satırlarının hangi kolona göre ve hangi yönde sıralandığı.

### columnKey

> The key of the column.
Kolonun anahtarı.

### descending

> Whether the largest comes first.
En büyüğün önce gelip gelmediği.

## PantrixDataTablePin

> Where a column of a `PantrixDataTable` stands while the others scroll sideways.
Bir `PantrixDataTable`'ın bir kolonunun, ötekiler yana kayarken nerede durduğu.

### none

> With the others.
Ötekilerle birlikte.

### start

> At the table's start, before every column that scrolls: the column that names a row.
Tablonun başında, kayan her kolondan önce: bir satırı adlandıran kolon.

### end

> At the table's end, after every column that scrolls: a row's actions.
Tablonun sonunda, kayan her kolondan sonra: bir satırın eylemleri.

## PantrixDataTableVariant

> How much is drawn around the rows of a `PantrixDataTable`.
Bir `PantrixDataTable`'ın satırlarının çevresine ne kadar çizildiği.

### plain

> A line between one row and the next, and nothing around the table: for one inside a card or on a page.
Bir satırla sonraki arasında bir çizgi, tablonun çevresinde hiçbir şey: bir kartın içindeki ya da bir sayfadaki tablo için.

### bordered

> One edge around the whole table, with a line between the rows inside it.
Bütün tablonun çevresinde tek bir kenar, içinde satırların arasında birer çizgi.

### grid

> That edge, and a line between the columns as well: for a dense report.
O kenar, kolonların arasında da birer çizgi: sık bir rapor için.

## PantrixDataTableLayout

> Whether a `PantrixDataTable` is drawn as a table or as a list of records.
Bir `PantrixDataTable`'ın tablo olarak mı, kayıtların listesi olarak mı çizildiği.

### auto

> A table where there is room for one, and a list where the table is narrower than the style's `compactWidth`.
Yeri olan yerde tablo, tablo stilin `compactWidth`'inden dar olduğunda liste.

### table

> Always a table: its columns keep their least widths and scroll sideways.
Her zaman tablo: kolonları en dar hâllerini korur ve yana kayar.

### list

> Always a list: each record a block of its own, a column's header before each of its values.
Her zaman liste: her kayıt kendi bloğu, her değerin önünde kolonunun başlığı.

## PantrixDataTableSelection

> How many rows of a `PantrixDataTable` can be chosen at a time.
Bir `PantrixDataTable`'ın aynı anda kaç satırının seçilebildiği.

### multiple

> Any number, each by a checkbox of its own, and all of them at once by the one in the header.
İstenildiği kadar: her biri kendi onay kutusuyla, hepsi birden başlıktaki onay kutusuyla.

### single

> One, by a radio button: choosing another lets the first go.
Tek satır, bir radyo düğmesiyle: bir başkasını seçmek ilkini bırakır.

## PantrixDataTableExpansion

> How many rows of a `PantrixDataTable` can be open at a time.
Bir `PantrixDataTable`'ın aynı anda kaç satırının açık olabildiği.

### multiple

> Any number: a row stays open until its own chevron closes it.
İstenildiği kadar: bir satır, kendi oku onu kapatana dek açık kalır.

### single

> One: opening another closes the one that was open.
Tek satır: bir başkasını açmak, açık olanı kapatır.

## PantrixDataTableTone

> What a row of a `PantrixDataTable` means, or the header of a column: drawn as the soft fill of one of the theme's roles, written in the colour the theme pairs with it. What it means stands in the row as words too.
Bir `PantrixDataTable` satırının ya da bir kolonun başlığının ne anlama geldiği: temanın rollerinden birinin yumuşak dolgusuyla çizilir, temanın onunla eşlediği renkte yazılır. Ne anlama geldiği satırda sözle de durur.

### success

> Something that worked or is well.
İşleyen ya da yolunda olan bir şey.

### danger

> Something that failed, or is overdue.
Başarısız olan ya da gecikmiş bir şey.

### neutral

> Set apart without a judgement in it: a row of totals.
İçinde bir yargı olmadan ayrı tutulan: bir toplam satırı.

## PantrixDataTableExpander

> Where the button that opens a row of a `PantrixDataTable` stands.
Bir `PantrixDataTable` satırını açan düğmenin nerede durduğu.

### start

> Before the first column, after the box that chooses the row.
İlk kolondan önce, satırı seçen kutudan sonra.

### end

> After the last column, where it stays while the columns scroll.
Son kolondan sonra; kolonlar kayarken orada kalır.

## PantrixDataTableSortMark

> What the header of a column that sorts shows while the rows are not in its order.
Sıralayan bir kolonun başlığının, satırlar onun sırasında değilken gösterdiği.

### onHover

> Nothing until a pointer or the focus is on it, when the arrow shows faintly which way a press would order.
Bir imleç ya da odak üstüne gelene dek hiçbir şey; o zaman ok, bir basışın hangi yöne sıralayacağını soluk gösterir.

### always

> A mark of both ways, on every header that sorts.
Sıralayan her başlıkta iki yönlü bir işaret.

## PantrixDataTableSortArrowPlace

> Where the arrow of a column's order stands by its name.
Bir kolonun sırasını gösteren okun, kolonun adının neresinde durduğu.

### inner

> On the side of the name away from the column's edge, so that the name stands over the column's values.
Adın kolonun kenarından uzak yanında; böylece ad kolonun değerlerinin üstünde durur.

### afterName

> After the name in every column.
Her kolonda adın ardında.

## PantrixDataTableChevron

> Which way the chevron that opens a row points.
Satırı açan okun hangi yöne baktığı.

### down

> Down while the row is closed, and up once it is open.
Satır kapalıyken aşağı, açılınca yukarı.

### along

> Along the row, towards its end, while it is closed, and down once it is open, as a tree's branch points.
Satır kapalıyken satır boyunca, sonuna doğru, açılınca aşağı; bir ağacın dalının baktığı gibi.

## PantrixDataTableState

> What a `PantrixDataTable` tells a screen, and how the screen moves it: how far the columns are scrolled sideways, the widths they were given by a drag, and the row or the column that is to be brought into view.
Bir `PantrixDataTable`'ın ekrana söylediği ve ekranın onu oynatma yolu: kolonların yana ne kadar kaydırıldığı, kolonlara sürüklenerek verilen genişlikler ve görünür yere getirilecek satır ya da kolon.

> One state is one table's.
Bir durum bir tablonundur.

> Makes the state of a table whose columns are as wide as it makes them.
Kolonları kendi verdiği genişlikte olan bir tablonun durumunu kurar.

### columnWidths

> The widths columns were given after the table laid them out, by their keys: by a drag at the end of a resizable column's header, by a keyboard or a screen reader there, or by the screen, which may write them. Set to no widths, every column goes back to the width the table makes it.
Tablo kolonları yerleştirdikten sonra onlara verilen genişlikler, anahtarlarına göre: genişliği değiştirilebilen bir kolonun başlığının sonundaki sürüklemeyle, orada klavyeyle ya da ekran okuyucuyla, ya da ekranın kendisince; ekran bunları yazabilir. Boşaltılırsa her kolon tablonun verdiği genişliğe döner.

### columnScroll

> How far the columns are scrolled from their start: nought at rest. Their start is at the right where the table is read from there.
Kolonların başlarından ne kadar kaydırıldığı: dururken sıfır. Tablo sağdan okunuyorsa başları sağdadır.

### columnScrollRange

> How far the columns can be scrolled: nought while every column fits the table.
Kolonların ne kadar kaydırılabildiği: her kolon tabloya sığarken sıfır.

### scrollColumns

> Scrolls the columns further from their start, or back towards it by a negative distance, no further than their two ends.
Kolonları başlarından öteye, eksi bir uzaklıkla da başlarına doğru kaydırır; iki uçlarından öteye değil.

### scrollColumns animated

> Whether they glide there.
Oraya süzülerek gidip gitmedikleri.

### scrollColumns points

> How far.
Ne kadar.

### scrollToColumn

> Brings a column into view by the shorter way, and no further than it has to go. Nothing happens for one that is in view, one that is pinned, or one the table does not have.
Bir kolonu kısa yoldan ve gerektiğinden öteye gitmeden görünür yere getirir. Zaten görünen, sabitlenmiş ya da tabloda olmayan bir kolon için hiçbir şey olmaz.

### scrollToColumn animated

> Whether the columns glide there.
Kolonların oraya süzülerek gidip gitmediği.

### scrollToColumn columnKey

> The column's key.
Kolonun anahtarı.

### scrollToRow

> Brings a row into view, no further than it has to go.
Bir satırı, gerektiğinden öteye gitmeden görünür yere getirir.

### scrollToRow rowKey

> The row's key, as the table's `rowKey` gives it.
Satırın, tablonun `rowKey`'inin verdiği biçimde anahtarı.

## PantrixDataTableStyle

> `PantrixDataTable`'s geometry: the height of its header and rows, the room in its cells, the lines and the edge.
`PantrixDataTable`'ın geometrisi: başlığının ve satırlarının yüksekliği, hücrelerindeki boşluk, çizgiler ve kenar.

> A style that sets what it is given of `shape`, `headerMinHeight`, `rowMinHeight`, `cellPadding`, `cellVerticalPadding`, `columnMinWidth`, `sortIconSize`, `borderWidth`, `compactWidth`, `expander`, `edgePadding`, `rowDash`, `sortMark`, `sortArrowPlace`, `expanderChevron`, `accentWidth`, `accentInset`, `accentCorner`, `groupMinHeight` and `fillsHeight`.
Şunlardan verilenleri belirleyen bir stil: `shape`, `headerMinHeight`, `rowMinHeight`, `cellPadding`, `cellVerticalPadding`, `columnMinWidth`, `sortIconSize`, `borderWidth`, `compactWidth`, `expander`, `edgePadding`, `rowDash`, `sortMark`, `sortArrowPlace`, `expanderChevron`, `accentWidth`, `accentInset`, `accentCorner`, `groupMinHeight` ve `fillsHeight`.

### shape

> The corners of the edge around the table in `bordered` and `grid`.
`bordered` ve `grid` tablosunun çevresindeki kenarın köşeleri.

### headerMinHeight

> The least height of the header.
Başlığın en az yüksekliği.

### rowMinHeight

> The least height of a row. One that holds a control is no lower than the least a finger presses.
Bir satırın en az yüksekliği. Bir kontrol taşıyan satır, bir parmağın basabildiği en az yükseklikten alçak olmaz.

### cellPadding

> The room between a cell's sides and what it shows.
Bir hücrenin yanları ile gösterdiği arasındaki boşluk.

### cellVerticalPadding

> The room over and under what a cell shows, where that needs more than the least height.
Bir hücrenin gösterdiğinin üstündeki ve altındaki boşluk: gösterdiği, en az yükseklikten çoğuna gerek duyduğunda.

### columnMinWidth

> The least width of a column that shares the table's width and names no least of its own.
Tablonun genişliğini paylaşan ve kendi en az genişliğini söylemeyen bir kolonun en az genişliği.

### sortIconSize

> How large the arrow beside the header of the column the rows are in the order of is.
Satırların sıralandığı kolonun başlığının yanındaki okun ne kadar büyük olduğu.

### borderWidth

> How wide the lines between the rows and the columns are, and the edge. Zero draws none.
Satırların ve kolonların arasındaki çizgilerin ve kenarın kalınlığı. Sıfır hiçbirini çizmez.

### compactWidth

> Narrower than this, a table of `PantrixDataTableLayout.auto` is drawn as a list of records.
Bundan dar olan bir `PantrixDataTableLayout.auto` tablosu kayıtların listesi olarak çizilir.

### expander

> Where the button that opens a row stands.
Satırı açan düğmenin nerede durduğu.

### edgePadding

> How far what a row shows stands from the table's sides: the `cellPadding` unless set. The header's fill and the lines still run to the sides.
Bir satırın gösterdiğinin tablonun yanlarından ne kadar uzakta durduğu: verilmezse `cellPadding`. Başlığın dolgusu ve çizgiler yine yanlara kadar uzanır.

### rowDash

> How the lines between the rows are broken into dashes, or nil for solid lines.
Satırların arasındaki çizgilerin kesiklere nasıl bölündüğü, ya da düz çizgiler için nil.

### accentWidth

> How wide the mark at a row's start edge is, where the table's `rowAccent` gives the row one.
Tablonun `rowAccent`'i satıra bir işaret verdiğinde, satırın baş kenarındaki o işaretin genişliği.

### accentInset

> How far that mark stands from the row's top and from its foot.
O işaretin satırın üstünden ve altından ne kadar uzakta durduğu.

### accentCorner

> How round the mark's two corners away from the edge are.
İşaretin kenardan uzak iki köşesinin ne kadar yuvarlak olduğu.

### fillsHeight

> Whether the table takes all of the height it is given where its rows need less of it: the room is left under the last row, and the footer stands at the table's foot. Unless set, the table is as tall as its rows.
Satırlarına daha azı yetse de tablonun verilen yüksekliğin tamamını kaplayıp kaplamadığı: boş yer son satırın altında kalır, ayak tablonun dibinde durur. Verilmezse tablo satırları kadar yüksektir.

### scaled

> The rooms, the heights of the rows and the least width of a column follow the density. The arrow, the lines, the mark and the width a list begins at do not.
Boşluklar, satırların yükseklikleri ve bir kolonun en az genişliği yoğunluğa uyar. Ok, çizgiler, işaret ve listenin başladığı genişlik uymaz.

### groupMinHeight

> The least height of a group's heading, where the table's `rowGroup` gives its rows one: the `rowMinHeight` unless set. A table whose rows are tall gives a lower one, so that a heading does not weigh as much as a row.
Tablonun `rowGroup`'u satırlarına bir grup veriyorsa, bir grubun başlığının en az yüksekliği: verilmezse `rowMinHeight`. Satırları yüksek bir tablo daha alçağını verir; böylece bir başlık bir satır kadar ağır durmaz.

## PantrixDataTableColors

> What a `PantrixDataTable` is painted with, for a table that does not take the theme's colours: a colour that is set is used, and one that is left out stays the theme's.
Temanın renklerini almayan bir `PantrixDataTable`'ın neyle boyandığı: verilen renk kullanılır, verilmeyen temanınki kalır.

> Colours that set what they are given of `container`, `content`, `headerContainer`, `headerContent`, `stripe`, `selected`, `divider` and `sortedHeaderContent`.
`container`, `content`, `headerContainer`, `headerContent`, `stripe`, `selected`, `divider` ve `sortedHeaderContent`'ten verilenleri belirleyen renkler.

### container

> The fill behind the whole table: none unless set, so that it stands on what is behind it.
Bütün tablonun arkasındaki dolgu: verilmezse yoktur, tablo arkasındakinin üstünde durur.

### content

> What a cell is given for what it shows, and what a row's own marks are drawn in: the theme's `textPrimary`, or what is written on the fill the table stands on.
Bir hücreye gösterdiği için verilen renk ve bir satırın kendi işaretlerinin çizildiği renk: temanın `textPrimary`'si, ya da tablonun üstünde durduğu dolguya yazılan renk.

### headerContainer

> The fill behind the header: none unless set.
Başlığın arkasındaki dolgu: verilmezse yoktur.

### headerContent

> The headers' names and the sort arrow: the theme's `textSecondary`, or the colour paired with `headerContainer`.
Başlıkların adları ve sıralama oku: temanın `textSecondary`'si, ya da `headerContainer` ile eşleşen renk.

### stripe

> The fill behind every other row of a striped table: a faint share of `content`.
Şeritli bir tablonun her iki satırından birinin arkasındaki dolgu: `content`'in soluk bir payı.

### selected

> The fill behind a chosen row: a faint share of the theme's primary role, and of `content` on a fill.
Seçili bir satırın arkasındaki dolgu: temanın birincil rolünün, bir dolgunun üstünde ise `content`'in soluk bir payı.

### divider

> The lines between the rows and the columns, and the edge: the theme's `divider`, and on a fill a share of what is written there.
Satırların ve kolonların arasındaki çizgiler ve kenar: temanın `divider`'ı, bir dolgunun üstünde ise orada yazılanın bir payı.

### sortedHeaderContent

> The name and the arrow of the column the rows are in the order of: `headerContent` unless set.
Satırların dizildiği kolonun adı ve oku: verilmezse `headerContent`.

## PantrixDataTableCell

> One cell of a `PantrixDataTable`: the value of one row in one column.
Bir `PantrixDataTable`'ın bir hücresi: bir satırın bir kolondaki değeri.

### row

> The key of the row, as the table's `rowKey` gives it.
Satırın, tablonun `rowKey`'inin verdiği biçimde anahtarı.

## Array.comparator

> Whether one row comes before another in this order, for `sorted(by:)`: by the first column named, and where that says they are equal by the next. A column that names no `comparator` says nothing.
`sorted(by:)` için, bu sırada bir satırın ötekinden önce gelip gelmediği: adı geçen ilk kolona göre, o eşit dediğinde sonrakine göre. `comparator` vermeyen kolon bir şey söylemez.

### columns

> The table's columns.
Tablonun kolonları.

## PantrixDataTableGroup

> A group of rows of a `PantrixDataTable`, as its `rowGroup` names it for each of them: what the heading over them says.
Bir `PantrixDataTable`'ın satırlarının bir grubu, `rowGroup`'un her satır için söylediği gibi: üstlerindeki başlığın ne dediği.

### key

> What tells the group from the others, the same in every language: rows that follow one another with one key stand under one heading, and the heading's automation key is `Group_<key>`.
Grubu ötekilerden ayıran, her dilde aynı olan: anahtarı aynı, art arda gelen satırlar tek bir başlığın altında durur ve başlığın otomasyon anahtarı `Group_<key>` olur.

> What tells the group from the others, the same in every language.
Grubu ötekilerden ayıran, her dilde aynı olan.

### header

> The group's name, as the heading writes it.
Grubun, başlığın yazdığı adı.

### count

> How many there are in the group, written after its name in the theme's digits, or nil for none. It is the caller's to say: the rows a table is given may be one page of them.
Grupta kaç tane olduğu; adından sonra temanın rakamlarıyla yazılır, hiç yazılmaması için nil. Bunu çağıran söyler: tabloya verilen satırlar onların tek bir sayfası olabilir.

> How many there are in the group, or nil to write none.
Grupta kaç tane olduğu, ya da yazılmaması için nil.
