## PantrixLazyTreeView

> A hierarchy of many rows that scrolls in a room of its own: a document's values, a project's files, an outline of thousands of headings. Only the rows in view are made.
Kendi alanında kayan, çok satırlı bir hiyerarşi: bir belgenin değerleri, bir projenin dosyaları, binlerce başlıklı bir taslak. Yalnızca görünen satırlar kurulur.

> It is the `PantrixTreeView`'s sibling, of the same rows: what is open and what is chosen are the caller's, a press chooses, checks, or opens and closes as the `selection` has it, a `filter` shows what holds it, and the keys walk it. A tree of a few dozen rows that stands in a page that scrolls is a `PantrixTreeView`.
`PantrixTreeView`'ün kardeşidir, satırları aynıdır: neyin açık, neyin seçili olduğu çağıranındır; bir basış `selection` nasıl diyorsa seçer, işaretler ya da açıp kapatır; `filter` onu taşıyanı gösterir, tuşlar satırlarda gezer. Kaydıran bir sayfada duran birkaç düzine satırlık ağaç `PantrixTreeView`'dür.

> The tree is as tall as its open rows, up to the room it is given: it is given a height of its own in a column that scrolls. Its `state` brings a row into view.
Ağaç verilen alana kadar açık satırları kadar uzundur: kaydıran bir kolonda ona kendi yüksekliği verilir. `state`'i bir satırı görünüme getirir.

### state

> Brings a row into view, for a screen that does.
Bir satırı görünüme getirir, bunu yapan bir ekran için.

### tagKey

> The tree's automation key: it is `LazyTreeView_<tagKey>`, and a row in it `Node_<key>`, with its action `Action_<key>`.
Ağacın otomasyon anahtarı: ağaç `LazyTreeView_<tagKey>`, içindeki bir satır `Node_<key>`, satırın eylemi `Action_<key>` olur.

### trailing

> What stands at a row's end for its node, after the node's own trailing text. It is read with the row, and takes no press of its own.
Bir satırın sonunda, düğümün kendi sondaki yazısından sonra düğümü için duran şey. Satırla birlikte okunur ve kendi basışı yoktur.

> Makes a tree that takes its nodes from a source as it shows them, for one too large to be given as a list.
Düğümlerini gösterdikçe bir kaynaktan alan bir ağaç kurar; bir liste olarak verilemeyecek kadar büyük bir ağaç için.

> It has no filter, and it chooses its rows one at a time or not at all: both would read every node.
Süzmesi yoktur ve satırlarını birer birer seçer ya da hiç seçmez: ikisi de bütün düğümleri okurdu.

### rowAction

> What the row of a node does besides being chosen.
Bir düğümün satırının seçilmekten başka yaptığı iş.

### selected

> The keys of the chosen rows.
Seçili satırların anahtarları.

### selection

> How rows are chosen: not at all, or one at a time. Checkboxes would read every node, and are refused.
Satırların nasıl seçildiği: hiç ya da birer birer. Onay kutuları bütün düğümleri okumak zorunda kalırdı, kabul edilmez.

### source

> What the tree takes its nodes from. One that is not equal to the last is a tree laid out afresh.
Ağacın düğümlerini aldığı yer. Bir öncekine eşit olmayan kaynak, baştan dizilen bir ağaçtır.

### tagKey

> The tree's automation key, as in a tree of nodes.
Ağacın otomasyon anahtarı, düğümlerden kurulan ağaçtaki gibi.

### trailing

> What stands at a row's end for its node.
Bir satırın sonunda düğümü için duran şey.

## PantrixTreeViewState

> Moves a `PantrixLazyTreeView`, for a screen that brings a row into view: the row a reader chose in a document's text, or one a search found.
Bir satırı görünüme getiren bir ekran için bir `PantrixLazyTreeView`'ü kaydırır: okuyucunun bir belgenin metninde seçtiği ya da bir aramanın bulduğu satırı.

> One state is one tree's.
Bir durum tek bir ağacındır.

> Makes the state of a tree that nothing has moved yet.
Henüz hiçbir şeyin kaydırmadığı bir ağacın durumunu kurar.

### scrollToKey

> Brings a row into view, no further than it has to go: a row above comes to the top, one below to the foot.
Bir satırı, gerekenden fazla kaydırmadan görünüme getirir: yukarıdaki satır üste, aşağıdaki alta gelir.

> Nothing happens for a row in view already. One in a closed branch is brought into view once the tree shows it.
Zaten görünen bir satır için hiçbir şey olmaz. Kapalı bir daldaki satır, ağaç onu gösterince görünüme getirilir.

### scrollToKey key

> The key of the row's node.
Satırın düğümünün anahtarı.

## PantrixTreeRowAction

> What a row of a tree does besides being chosen, for the node it is given: open the link a value holds, show a file in its folder.
Bir ağacın satırının, verildiği düğüm için seçilmekten başka yaptığı iş: bir değerin taşıdığı bağlantıyı açmak, bir dosyayı klasöründe göstermek.

> The tree draws it as an icon button at the row's end. A press on it does not choose the row, `⇧↩` on the row runs it from a keyboard, and a screen reader is offered it among the row's actions.
Ağaç onu satırın sonuna bir ikon düğmesi olarak çizer. Ona basmak satırı seçmez, klavyede satırdayken `⇧↩` onu çalıştırır, ekran okuyucuya da satırın eylemleri arasında sunulur.

### label

> What the action is called: what a screen reader offers on the row.
Eylemin adı: ekran okuyucunun satırda sunduğu ad.

## PantrixTreeSource

> Where a `PantrixLazyTreeView` takes its nodes from as it shows them, for a tree too large to be given as a list: a document of a hundred thousand values, a disk's folders.
Bir `PantrixLazyTreeView`'ün düğümlerini gösterdikçe aldığı yer, bir liste olarak verilemeyecek kadar büyük bir ağaç için: yüz bin değerli bir belge, bir diskin klasörleri.

> The tree asks how many nodes stand under each open branch, and for a node only as its row is about to be shown.
Ağaç her açık dalın altında kaç düğüm durduğunu sorar, bir düğümü ise yalnızca satırı görünmek üzereyken ister.

> A source says the same of a node every time it is asked. What changes is given to the tree as another source, one that is not equal to this one. A node's own `children` are not read: its `hasChildren` says that it is a branch.
Bir kaynak her sorulduğunda bir düğüm için aynı şeyi söyler. Değişen, ağaca başka bir kaynak olarak, buna eşit olmayan biri olarak verilir. Bir düğümün kendi `children`'ı okunmaz: dal olduğunu `hasChildren`'ı söyler.

### childCount

> How many nodes stand under a node, or at the top.
Bir düğümün altında ya da en üstte kaç düğüm durduğu.

### childCount parent

> The node, or nil for the top.
Düğüm; en üst için nil.

### child

> One of the nodes under a node, or at the top.
Bir düğümün altındaki ya da en üstteki düğümlerden biri.

### child index

> Its place among them, from nought and under `childCount(of:)`.
Aralarındaki sırası, sıfırdan başlar ve `childCount(of:)`'tan küçüktür.

### index

> Where a node stands among those under another, or at the top, or nil where it is none of them.
Bir düğümün, başka bir düğümün altındakiler ya da en üsttekiler arasında kaçıncı durduğu; onlardan biri değilse nil.

> The tree asks it of a key it has not shown yet: a branch opened in `expanded`, or a row that is to be brought into view. Unless a source answers it from the key, as `$[2048]` says its index, the nodes are walked one by one.
Ağaç bunu henüz göstermediği bir anahtar için sorar: `expanded`'da açılan bir dal ya da görünüme getirilecek bir satır. Kaynak bunu, `$[2048]`'in sırasını söylediği gibi, anahtardan yanıtlamadıkça düğümler birer birer dolaşılır.

### index parent

> The node it is looked for under, or nil for the top.
Altında arandığı düğüm; en üst için nil.
