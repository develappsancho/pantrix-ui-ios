## PantrixPagination

> Moves between the pages of a long list or a table.
Uzun bir listenin ya da bir tablonun sayfaları arasında gezdirir.

> A row of numbers has previous, the first and the last `boundaryCount` pages, `siblingCount` pages on each side of the page on screen with the pages between folded into gaps, and next. It has as many items whichever page is on screen, so the row stands still as the page moves.
Numaralı bir satırda önceki, ilk ve son `boundaryCount` sayfa, ekrandaki sayfanın iki yanında `siblingCount` sayfa ve sonraki vardır; aradaki sayfalar boşluklara katlanır. Hangi sayfa ekranda olursa olsun satırda aynı sayıda öğe vardır: böylece sayfa değiştikçe satır yerinde durur.

> The row fits itself to the room it is given: where the numbers do not fit as they are asked for it shows fewer pages beside the page on screen, and then fewer at its ends. Where no row of numbers fits it is previous, "Page 3 of 10" and next. In a place narrower than its buttons that short row is drawn smaller, and nothing of it is cut.
Satır kendini verilen yere uydurur: numaralar istendiği gibi sığmıyorsa önce ekrandaki sayfanın yanında, sonra uçlarda daha az sayfa gösterir. Numaralı hiçbir satırın sığmadığı yerde önceki, "Sayfa 3 / 10" ve sonraki olarak dizilir. Düğmelerinden de dar bir yerde bu kısa satır küçültülerek çizilir, hiçbir yeri kesilmez.

> A page's number is a button a screen reader calls by what it opens, "Page 4". The page on screen offers no press and is said to be the current one. A button that has taken the row to its end can no longer be pressed, and gives the keyboard's focus to the page on screen, or in the short row to the button on the other side.
Bir sayfanın numarası, ekran okuyucunun açtığı sayfayla adlandırdığı bir düğmedir: "Sayfa 4". Ekrandaki sayfa basılmak üzere sunulmaz, geçerli sayfa olduğu söylenir. Satırı ucuna getiren bir düğmeye artık basılamaz; klavyenin odağını ekrandaki sayfaya verir, kısa satırda öteki yandaki düğmeye.

### boundaryCount

> How many pages are always shown at each end where there is room for them.
Yeri olduğunda iki uçta her zaman kaç sayfanın gösterildiği.

### firstAndLast

> Whether the row has, outside previous and next, the two buttons that go to the first page and to the last.
Satırda, önceki ile sonrakinin dışında, ilk sayfaya ve son sayfaya giden iki düğmenin olup olmadığı.

### page

> The page on screen, counted from one, as it is written on the row. A number outside the pages is taken as the nearest page.
Ekrandaki sayfa, satırda yazıldığı gibi birden sayılır. Sayfaların dışında kalan bir sayı en yakın sayfa sayılır.

### pageCount

> How many pages there are. A list with nothing in it has one page, an empty one.
Kaç sayfa olduğu. İçinde hiçbir şey olmayan listenin tek, boş bir sayfası vardır.

### siblingCount

> How many pages are shown on each side of the page on screen where there is room for them.
Yeri olduğunda ekrandaki sayfanın her iki yanında kaç sayfanın gösterildiği.

### style

> This row's own changes to the theme's `PantrixPaginationStyle`.
Bu satırın, temanın `PantrixPaginationStyle`'ında yaptığı değişiklikler.

### tagKey

> The row's automation key: it is `Pagination_<tagKey>`, and its parts are named inside it: `Page_4`, `Step_first`, `Step_previous`, `Step_next`, `Step_last`, and `Text_position` for the words of a row without numbers.
Satırın otomasyon anahtarı: satır `Pagination_<tagKey>` olur ve parçaları onun içinde adlandırılır: `Page_4`, `Step_first`, `Step_previous`, `Step_next`, `Step_last` ve numarasız bir satırın sözleri için `Text_position`.

### textStyle

> What the numbers and the words are set in: the theme's `label` unless given.
Numaraların ve sözlerin yazıldığı yazı stili: verilmezse temanın `label`'ı.

## PantrixPageSize

> Chooses how many rows a page of a list shows: the words "Per page" and, beside them, a select of sizes.
Bir listenin bir sayfasında kaç satır gösterileceğini seçtirir: "Sayfa başına" sözleri ve yanında boyların select'i.

> It stands beside a `PantrixPagination` in a table's foot. A `pageSize` that is none of `pageSizes`, as one kept from an earlier visit may be, is shown as the choice all the same, and is listed before the first that is larger. The select is as wide as the longest of its sizes needs, so that the row stands still as the choice changes.
Bir tablonun ayağında bir `PantrixPagination`'ın yanında durur. `pageSizes`'dan biri olmayan bir `pageSize`, önceki bir ziyaretten kalmış olabileceği gibi, yine de seçili gösterilir ve listede kendisinden büyük ilk boyun önünde durur. Select en uzun boyun gerektirdiği kadar geniştir: seçim değiştikçe satır yerinde durur.

### label

> The words before the select, and its name for a screen reader: the theme's "Per page" unless given.
Select'in önündeki sözler ve onun ekran okuyucu için adı: verilmezse temanın "Sayfa başına" sözü.

### pageSize

> How many rows a page shows.
Bir sayfanın kaç satır gösterdiği.

### pageSizes

> The sizes to choose from, in the order they are listed: `defaultPageSizes` unless given. There is one at the least, and each is a row or more.
Seçilecek boylar, listelendikleri sırayla: verilmezse `defaultPageSizes`. En az bir tane vardır ve her biri en az bir satırdır.

### tagKey

> The row's automation key: it is `PageSize_<tagKey>`, its words `Text_label` inside it, and the select `Select_<tagKey>_page_size`.
Satırın otomasyon anahtarı: satır `PageSize_<tagKey>`, içindeki sözleri `Text_label`, select de `Select_<tagKey>_page_size` olur.

### defaultPageSizes

> The sizes that are offered where none are given.
Verilmediğinde sunulan boylar.

## PantrixPageJump

> Goes to a page of a long list by its number: the words "Go to page" and, beside them, a short field the number is typed in.
Uzun bir listenin bir sayfasına numarasıyla gider: "Sayfaya git" sözleri ve yanında numaranın yazıldığı kısa bir alan.

> It stands beside a `PantrixPagination` in a table's foot, for a list of more pages than a reader steps through. The return key asks for the page that was typed and empties the field for the next number, which is typed without another press: the field keeps the focus. A number that is no page's is taken as the nearest page. The field takes digits alone, of any script, and no more of them than the last page's number has.
Bir tablonun ayağında bir `PantrixPagination`'ın yanında durur; sayfaları, okuyucunun tek tek geçeceğinden çok olan bir liste içindir. Return tuşu yazılan sayfayı ister ve alanı bir sonraki numara için boşaltır; odak alanda kalır, o numara yeniden basmadan yazılır. Hiçbir sayfanın olmayan bir numara en yakın sayfa sayılır. Alan, hangi yazının olursa olsun, yalnızca rakam alır ve son sayfanın numarasındakinden çok hane tutmaz.

### label

> The words before the field, and its name for a screen reader: the theme's "Go to page" unless given.
Alanın önündeki sözler ve onun ekran okuyucu için adı: verilmezse temanın "Sayfaya git" sözü.

### onPageChange

> Told the page that was asked for, by its number, counted from one.
İstenen sayfanın birden sayılan numarasıyla çalışır.

### pageCount

> How many pages there are: the last page a number is taken as, and how many digits the field holds.
Kaç sayfa olduğu: bir numaranın sayılacağı son sayfa ve alanın kaç hane tuttuğu.

### tagKey

> The row's automation key: it is `PageJump_<tagKey>`, its words `Text_label` inside it, and the field `TextField_<tagKey>_page_jump`.
Satırın otomasyon anahtarı: satır `PageJump_<tagKey>`, içindeki sözleri `Text_label`, alan da `TextField_<tagKey>_page_jump` olur.

## PantrixPaginationStyle

> `PantrixPagination`'s layout and geometry.
`PantrixPagination`'ın dizilişi ve geometrisi.

> Each item, a page's number, previous and next, is a square at the least, and the platform's touch target is kept free round it.
Her öğe, yani bir sayfanın numarası, önceki ve sonraki, en az bir karedir ve çevresinde platformun dokunma hedefi kadar yer boş tutulur.

> A style that sets what it is given of `layout`, `itemSize`, `itemShape` and `itemGap`.
Şunlardan verilenleri belirleyen bir stil: `layout`, `itemSize`, `itemShape` ve `itemGap`.

### layout

> How the pages are laid out, in a row that has the room.
Yeri olan bir satırda sayfaların nasıl dizildiği.

### itemSize

> How large a page's number, previous and next are. A number too long for it makes its item wider, and the icons are half of it and 4 points.
Bir sayfanın numarasının, öncekinin ve sonrakinin ne kadar büyük olduğu. Ona sığmayan uzun bir numara öğesini genişletir; ikonlar bunun yarısından 4 punto büyüktür.

### itemShape

> The corners of an item, of its fill where it is the page on screen and of its ring.
Bir öğenin, ekrandaki sayfa olduğunda dolgusunun ve halkasının köşeleri.

### itemGap

> The room between two neighbours of the row.
Satırdaki iki komşu arasındaki boşluk.

### scaled

> The gap follows the density. The items do not.
Aradaki boşluk yoğunluğa uyar. Öğeler uymaz.

## PantrixPaginationLayout

> How a `PantrixPagination` lays out its pages.
Bir `PantrixPagination`'ın sayfalarını nasıl dizdiği.

### numbered

> Previous, the pages by their numbers with the far ones folded into gaps, and next: where people jump between pages. A row too narrow for it is laid out as the compact one.
Önceki, uzaktakileri boşluklara katlanmış olarak numaralarıyla sayfalar ve sonraki: sayfalar arasında atlanan yerler için. Buna dar gelen bir satır kısa satır olarak dizilir.

### compact

> Previous, "Page 3 of 10", and next: where people step from one page to the one after it.
Önceki, "Sayfa 3 / 10" ve sonraki: bir sayfadan ardındakine ilerlenen yerler için.

## PantrixPaginationColors

> What a `PantrixPagination` is painted with, for a row that does not take the theme's colours: a colour that is set is used, and one that is left out stays the theme's.
Temanın renklerini almayan bir `PantrixPagination`'ın neyle boyandığı: verilen renk kullanılır, verilmeyen temanınki kalır.

> A row has no fill of its own and stands on what is behind it. On a fill all of the row is written in what is written there, and the page on screen is told by a share of the same colour.
Satırın kendi dolgusu yoktur, arkasında ne varsa onun üstünde durur. Bir dolgunun üstünde satırın tamamı oraya yazılan renkle yazılır ve ekrandaki sayfa aynı rengin bir payıyla ayrılır.

> Colours that set what they are given of `content`, `control`, `selectedContainer` and `selectedContent`.
`content`, `control`, `selectedContainer` ve `selectedContent`'ten verilenleri belirleyen renkler.

### content

> The numbers of the pages that are not on screen, and the words of a row that has no room for numbers: the theme's `textPrimary`.
Ekranda olmayan sayfaların numaraları ve numaralara yeri olmayan bir satırın sözleri: temanın `textPrimary`'si.

### control

> Previous and next, and the marks that stand for the pages folded away: the theme's `textSecondary`.
Önceki ve sonraki, bir de katlanan sayfaların yerinde duran işaretler: temanın `textSecondary`'si.

### selectedContainer

> The fill of the page on screen: the primary role's `container`.
Ekrandaki sayfanın dolgusu: birincil rolün `container`'ı.

### selectedContent

> The number of the page on screen: what the theme pairs with `selectedContainer`.
Ekrandaki sayfanın numarası: temanın `selectedContainer` ile eşlediği renk.
