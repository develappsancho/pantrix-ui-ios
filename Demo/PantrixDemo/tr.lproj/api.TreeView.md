## PantrixTreeView

> A hierarchy whose branches open and close: folders and files, categories, a document's headings.
Dalları açılıp kapanan bir hiyerarşi: klasörler ve dosyalar, kategoriler, bir belgenin başlıkları.

> Which branches are open and which rows are chosen are the caller's state, by the nodes' keys. With `.none` a press on a row opens its branch or closes it. With `.single` a press chooses the row, and with `.checkbox` it checks the row's checkbox, and a branch's checks everything under it; the twisty at the row's start is then a press of its own.
Hangi dalların açık, hangi satırların seçili olduğu çağıranın durumudur ve düğümlerin anahtarlarıyla tutulur. `.none` ile bir satıra basmak dalını açar ya da kapatır. `.single` ile basmak satırı seçer; `.checkbox` ile satırın onay kutusunu işaretler, bir dalınki altındaki her şeyi işaretler. O zaman satırın başındaki okun kendi basışı vardır.

> A node whose `hasChildren` is true and whose `children` are still empty is loaded once it is opened: while its key is in `loading`, a spinner stands in its twisty's place. While `filter` holds more than spaces the tree shows the nodes whose labels hold it, with the letters marked, and the branches they stand in.
`hasChildren`'ı true olan ve `children`'ı henüz boş olan düğüm açılınca yüklenir: anahtarı `loading`'deyken okunun yerinde dönen bir gösterge durur. `filter` boşluktan fazlasını tutarken ağaç, etiketi onu taşıyan düğümleri harfleri işaretlenmiş olarak ve durdukları dallarla birlikte gösterir.

> An attached keyboard walks the tree as one stop: the arrows go from row to row and open and close branches, a letter goes to the next row that starts with it, `*` opens every branch beside the row, Home and End go to the first row and the last, Return or the space bar presses the row and `⇧↩` runs its action.
Bağlı bir klavye için ağaç tek duraktır: oklar satırdan satıra gider, dalları açar ve kapatır; bir harf onunla başlayan sonraki satıra gider; `*` satırın yanındaki bütün dalları açar; Home ve End ilk ve son satıra gider; Return ya da boşluk tuşu satıra basar, `⇧↩` satırın eylemini çalıştırır.

> The tree is as tall as its open rows and stands in a page that scrolls. One of many thousands of open rows is a `PantrixLazyTreeView`.
Ağaç açık satırları kadar uzundur ve kaydıran bir sayfada durur. Binlerce açık satırı olan bir ağaç `PantrixLazyTreeView`'dür.

### colors

> The tree's own colours, in place of the theme's.
Ağacın kendi renkleri, temanınkilerin yerine.

### expanded

> The keys of the branches that are open.
Açık dalların anahtarları.

### filter

> What the rows' labels are to hold for the rows to be shown, or nothing for all of them.
Satırların gösterilmesi için etiketlerinin taşıması gereken yazı; hepsi için boş bırakılır.

### guides

> Whether a faint line runs down from each open branch's twisty along what it holds.
Açık her dalın okundan altındakilerin boyunca soluk bir çizginin inip inmediği.

### loading

> The keys of the branches whose children are being loaded.
Çocukları yüklenmekte olan dalların anahtarları.

### nodes

> The nodes at the top of the tree. No two nodes of the tree have one key.
Ağacın en üstündeki düğümler. Ağacın iki düğümü aynı anahtarı taşımaz.

### rowAction

> What the row of a node does besides being chosen, or nil for a row that does nothing more.
Bir düğümün satırının seçilmekten başka yaptığı iş; başka bir şey yapmayan satır için nil.

### selected

> The keys of the chosen rows, or of every node that is checked. With nil no row is chosen, and a press on a row opens its branch or closes it.
Seçili satırların ya da işaretli bütün düğümlerin anahtarları. Nil ise hiçbir satır seçilmez ve bir satıra basmak dalını açar ya da kapatır.

### selection

> How rows are chosen: not at all, one at a time, or by checkboxes.
Satırların nasıl seçildiği: hiç, birer birer ya da onay kutularıyla.

### style

> This tree's own changes to the theme's `PantrixTreeViewStyle`.
Bu ağacın, temanın `PantrixTreeViewStyle`'ında yaptığı değişiklikler.

### tagKey

> The tree's automation key: it is `TreeView_<tagKey>`, and a row in it `Node_<key>`, with its action `Action_<key>`.
Ağacın otomasyon anahtarı: ağaç `TreeView_<tagKey>`, içindeki bir satır `Node_<key>`, satırın eylemi `Action_<key>` olur.

### trailing

> What stands at a row's end for its node, after the node's own trailing text: a badge, a mark of a value's kind. It is read with the row, and takes no press of its own.
Bir satırın sonunda, düğümün kendi sondaki yazısından sonra düğümü için duran şey: bir rozet, bir değerin türünün işareti. Satırla birlikte okunur ve kendi basışı yoktur.

## PantrixTreeNode

> One node of a `PantrixTreeView` or a `PantrixLazyTreeView`, and the nodes under it.
Bir `PantrixTreeView`'ün ya da bir `PantrixLazyTreeView`'ün bir düğümü ve altındaki düğümler.

### childCount

> How many children a branch whose children are still to come will have: what a screen reader is told of the closed row.
Çocukları henüz gelmemiş bir dalın kaç çocuğu olacağı: kapalı satır için ekran okuyucuya söylenen sayı.

### children

> The nodes under this one, in the order they are shown.
Bu düğümün altındaki düğümler, gösterildikleri sırayla.

### enabled

> Whether the node can be chosen or checked.
Düğümün seçilebilir ya da işaretlenebilir olup olmadığı.

### hasChildren

> Whether the node is a branch: it is one that has children unless told. One that is told so while `children` is empty is loaded once it is opened.
Düğümün bir dal olup olmadığı: başka söylenmedikçe çocukları olan düğüm bir daldır. `children` boşken dal olduğu söylenen düğüm açılınca yüklenir.

### icon

> What stands before the label: a folder, a file's kind. A screen reader passes over it.
Etiketin önünde duran şey: bir klasör, bir dosyanın türü. Ekran okuyucu onu okumaz.

### key

> What tells this node from every other one in the tree. No two nodes of a tree have one key.
Bu düğümü ağaçtaki bütün öteki düğümlerden ayıran şey. Bir ağaçta iki düğüm aynı anahtarı taşımaz.

### label

> What the row says, and the node's name for a screen reader.
Satırın yazdığı ve düğümün ekran okuyucuya söylenen adı.

### styledLabel

> `label` in styles of its own: its text and nothing else, so that what a filter finds is marked over them. The chosen row and one that cannot be chosen keep its styles but its colours.
`label`'ın kendi biçimleriyle yazılmış hâli: metni onunkidir, başka bir şey değildir; süzmenin bulduğu bu yüzden biçimlerin üstüne işaretlenir. Seçili satır ve seçilemeyen satır biçimlerini korur, renklerini korumaz.

### tagKey

> The row's automation key, where it is to be another than `key`: the row is `Node_<tagKey>`, inside the tag of a tree that has a key.
Satırın otomasyon anahtarı, `key`'den başka olacaksa: satır, anahtarı olan bir ağacın etiketinin içinde `Node_<tagKey>` olur.

### trailing

> A short text at the row's end. It is read with the label.
Satırın sonundaki kısa yazı. Etiketle birlikte okunur.

### key

> What tells this node from every other one in the tree: what the tree's `expanded` and `selected` hold for it. It is the same in every language, and no two nodes of a tree have one key.
Bu düğümü ağaçtaki bütün öteki düğümlerden ayıran şey: ağacın `expanded`'ının ve `selected`'ının onun için tuttuğu. Her dilde aynıdır ve bir ağaçta iki düğüm aynı anahtarı taşımaz.

### icon

> What stands before the label, or nil for nothing: a folder, a file's kind.
Etiketin önünde duran şey, yoksa nil: bir klasör, bir dosyanın türü.

### trailing

> A short text at the row's end, or nil for none: how many things the node holds, how large a file is.
Satırın sonundaki kısa yazı, yoksa nil: düğümün kaç şey tuttuğu, bir dosyanın ne kadar büyük olduğu.

### enabled

> Whether the node can be chosen or checked. The branch of one that cannot still opens and closes.
Düğümün seçilebilir ya da işaretlenebilir olup olmadığı. Olmayanın dalı yine açılıp kapanır.

### hasChildren

> Whether the node is a branch, even while `children` is still empty, for a tree that loads a level when it is opened.
`children` henüz boşken bile düğümün bir dal olup olmadığı; bir düzeyi açılınca yükleyen ağaç için.

### styledLabel

> `label` in styles of its own, or nil to draw it as it is: the colours of a document's syntax, a part in bold.
`label`'ın kendi biçimleriyle yazılmış hâli, olduğu gibi çizmek için nil: bir belgenin sözdizimi renkleri, kalın bir parça.

### childCount

> How many children a branch whose children are still to come will have, where the node knows it.
Çocukları henüz gelmemiş bir dalın, düğüm biliyorsa, kaç çocuğu olacağı.

### tagKey

> The row's automation key, where it is to be another than `key`.
Satırın otomasyon anahtarı, `key`'den başka olacaksa.

## PantrixTreeSelection

> How the rows of a `PantrixTreeView` and a `PantrixLazyTreeView` are chosen.
Bir `PantrixTreeView`'ün ve bir `PantrixLazyTreeView`'ün satırlarının nasıl seçildiği.

### none

> None is chosen: a press on a row opens its branch or closes it.
Hiçbiri seçilmez: bir satıra basmak dalını açar ya da kapatır.

### single

> One row at a time: a press chooses it and lets go of the one chosen before.
Bir seferde bir satır: basmak onu seçer, önceden seçili olanı bırakır.

### checkbox

> Any number of rows, each by a checkbox: a branch checks everything under it, and shows a dash where only some of what is under it is checked.
İstenen sayıda satır, her biri bir onay kutusuyla: bir dal altındaki her şeyi işaretler, altındakilerin yalnızca bir kısmı işaretliyken bir çizgi gösterir.

## PantrixTreeViewStyle

> `PantrixTreeView`'s geometry, and a `PantrixLazyTreeView`'s: how tall a row is, how far each level steps in, how large the twisty is, and the type the labels are set in.
`PantrixTreeView`'ün ve `PantrixLazyTreeView`'ün geometrisi: bir satırın ne kadar yüksek olduğu, her düzeyin ne kadar içeri girdiği, okun ne kadar büyük olduğu ve etiketlerin hangi yazıyla yazıldığı.

> A row is a row of iOS's own list, which is what a tree is made of, and is never lower than the platform's touch target.
Bir satır, ağacın yapıldığı şey olan iOS'un kendi listesinin satırıdır ve hiçbir zaman platformun dokunma hedefinden alçak olmaz.

> A style that sets what it is given of `shape`, `rowHeight`, `indent`, `iconSize`, `gap`, `horizontalPadding`, `guideWidth` and `labelRole`.
Şunlardan verilenleri belirleyen bir stil: `shape`, `rowHeight`, `indent`, `iconSize`, `gap`, `horizontalPadding`, `guideWidth` ve `labelRole`.

### shape

> The corners of a chosen row's fill.
Seçili satırın dolgusunun köşeleri.

### rowHeight

> The least height of a row. A larger type makes it taller.
Bir satırın en az yüksekliği. Daha büyük bir yazı onu uzatır.

### indent

> How far a level steps in from the one it stands under.
Bir düzeyin, altında durduğu düzeyden ne kadar içeri girdiği.

### iconSize

> How large the twisty, a node's own icon and the spinner of a branch that loads are.
Okun, bir düğümün kendi ikonunun ve yüklenen bir dalın dönen göstergesinin ne kadar büyük olduğu.

### gap

> The room between the twisty, the checkbox, the icon, the label and what stands at the row's end.
Ok, onay kutusu, ikon, etiket ve satırın sonunda duran şey arasındaki boşluk.

### horizontalPadding

> The room between a row's sides and what it holds.
Bir satırın yanlarıyla içindekiler arasındaki boşluk.

### guideWidth

> How thick the lines are that run down from an open branch where the tree draws them.
Ağaç onları çiziyorsa, açık bir daldan aşağı inen çizgilerin kalınlığı.

### labelRole

> The type the rows' labels are set in: the body, or the code's for the keys of a document.
Satırların etiketlerinin yazıldığı yazı: gövde yazısı ya da bir belgenin anahtarları için kod yazısı.

### scaled

> The row's height, the gap and the padding follow the density. The indent, the icons, the guides, the corners and the type do not.
Satırın yüksekliği, ara ve iç boşluk yoğunluğu izler. Girinti, ikonlar, kılavuz çizgileri, köşeler ve yazı izlemez.

## PantrixTreeViewColors

> What a `PantrixTreeView` or a `PantrixLazyTreeView` is painted with, for a tree that does not take the theme's colours: a colour that is set is used, and one that is left out stays the theme's.
Temanın renklerini almayan bir ağaç için bir `PantrixTreeView`'ün ya da bir `PantrixLazyTreeView`'ün neyle boyandığı: verilen renk kullanılır, verilmeyen temanınki kalır.

> A `container` that is one of the theme's role colours brings the colour the theme pairs with it for the rows, and a `selectedContainer` its pair for the chosen row, unless those are given too.
Temanın rol renklerinden biri olan bir `container`, satırlar için temanın onunla eşlediği rengi getirir; bir `selectedContainer` da seçili satır için kendi eşini. Onlar da verilmişse verilenler kullanılır.

> Colours that set what they are given of `container`, `content`, `selectedContainer`, `selectedContent`, `guide` and `match`.
`container`, `content`, `selectedContainer`, `selectedContent`, `guide` ve `match`'ten verilenleri belirleyen renkler.

### container

> The fill behind the rows: none, unless given.
Satırların arkasındaki dolgu: verilmezse yoktur.

### content

> A row's label and its icon: the theme's `textPrimary`, or what is written on the fill the tree stands on.
Bir satırın etiketi ve ikonu: temanın `textPrimary`'si ya da ağacın üstünde durduğu dolguya yazılan renk.

### selectedContainer

> The fill behind the chosen row: the primary role's `container`.
Seçili satırın arkasındaki dolgu: birincil rolün `container`'ı.

### selectedContent

> The chosen row's label, icon and twisty: the colour that reads on `selectedContainer`.
Seçili satırın etiketi, ikonu ve oku: `selectedContainer`'ın üstünde okunan renk.

### guide

> The lines that run down from an open branch: the theme's `divider`, and on a fill a share of `content`.
Açık bir daldan aşağı inen çizgiler: temanın `divider`'ı, bir dolgunun üstünde ise `content`'in bir payı.

### match

> What is laid behind the letters a filter found: the theme's warning role softened, and on a fill a share of what is written there.
Süzmenin bulduğu harflerin arkasına konan renk: temanın yumuşatılmış uyarı rolü, bir dolgunun üstünde ise orada yazılan rengin bir payı.
