## PantrixSankeyChart

> A sankey chart: what flows from where to where, and how much. Nodes stand in columns, and between them lie the flows as bands, each as wide as what flows: where the visitors of a site come from and what they go on to, what a budget is made of and what it is spent on, where the energy of a plant ends up.
Bir sankey grafiği: neyin nereden nereye, ne kadar aktığı. Düğümler kolonlarda durur; aralarında, akan miktar kadar geniş bantlar olarak akışlar uzanır: bir sitenin ziyaretçilerinin nereden gelip neye devam ettiği, bir bütçenin neyden oluşup neye harcandığı, bir santralin enerjisinin nereye vardığı.

> The chart is given its `nodes` and the `links` between them, each link by the keys of its two nodes. The columns come from the links: a node nothing flows into stands in the first, every other a column past the last of the nodes that flow into it, and a node nothing flows out of in the last, as `align` has it unless told. In a column the nodes are put in the order that keeps their flows from crossing where that can be helped, or the order they are given in where `order` says so. A flow that goes past a column has room of its own among the nodes there, and passes beside them, and each node stands as level with what it is tied to as its column lets it be. A node is as tall as the greater of what flows into it and what flows out of it; one that no link names has no place in the chart.
Grafik `nodes`'u ve aralarındaki `links`'i alır; her bağlantı iki düğümünü anahtarlarıyla söyler. Kolonlar bağlantılardan çıkar: içine hiçbir şey akmayan düğüm ilk kolonda, ötekiler kendisine akan düğümlerin sonuncusundan bir kolon ileride, dışına hiçbir şey akmayan düğüm son kolonda durur; `align` başka bir şey söylenmedikçe böyle yerleştirir. Bir kolonda düğümler, akışlarının kesişmesini olabildiğince önleyen sıraya dizilir; `order` söylüyorsa verildikleri sırada kalır. Bir kolonu geçip giden akışın oradaki düğümlerin arasında kendi yeri vardır ve yanlarından geçer; her düğüm de bağlı olduklarıyla, kolonunun elverdiği kadar aynı hizada durur. Bir düğüm, içine akanla dışına akanın büyüğü kadar yüksektir; hiçbir bağlantının söylemediği düğümün grafikte yeri yoktur.

> Two links between the same two nodes are one flow, of what they come to together. The links have to lead one way: a link from a node to itself, links that lead back to where they started, and a link that names a node the chart does not have are the caller's mistakes, and the chart stops at them.
Aynı iki düğüm arasındaki iki bağlantı, ikisinin toplamı kadar tek bir akıştır. Bağlantılar tek yöne gitmelidir: bir düğümden kendisine giden bağlantı, başladığı yere geri dönen bağlantılar ve grafikte olmayan bir düğümü söyleyen bağlantı çağıranın hatasıdır ve grafik bunlarda durur.

> A pointer over a node points at it; a finger does by a tap, and a tap on the node it points at lets go of it. With the keyboard the chart is one stop: an arrow goes to the nearest node the way it points, Home and End to the first node and the last, and Escape lets go. The node is ringed, its flows are drawn stronger and the others fainter. A press, Return or the space bar on it calls `onSelect`. A pointer or a finger on a flow, off the nodes, points at the flow, and the tooltip names its two nodes, the way it flows, with how much flows. The keys leave the flows to the nodes' tooltips.
Bir düğümün üstündeki imleç onu gösterir; parmak dokunarak gösterir, gösterdiği düğüme yeniden dokununca onu bırakır. Klavyede grafik tek bir duraktır: bir ok, gösterdiği yöndeki en yakın düğüme gider; Home ve End ilk düğüme ve sonuncusuna gider, Escape bırakır. Düğüm halkalanır, akışları daha belirgin, ötekiler daha soluk çizilir. Üstünde bir basış, Return ya da boşluk tuşu `onSelect`'i çağırır. Düğümlerin dışında, bir akışın üstündeki imleç ya da parmak akışı gösterir ve tooltip iki düğümünü akış yönünde, akan miktarla yazar. Tuşlar akışları düğümlerin tooltip'lerine bırakır.

> To a screen reader the chart is its `accessibilityLabel`, then each node with what it counts for and, after it, each of its flows: where it comes from or goes to, and how much.
Ekran okuyucu için grafik önce `accessibilityLabel`'ıdır, sonra saydığı miktarla her düğüm ve onun ardından akışlarının her biri: nereden geldiği ya da nereye gittiği ve ne kadar olduğu.

> The chart fills the room it is given, and in a page that scrolls is as tall as the chart's style says. In a language read from the right the first column stands at the right.
Grafik kendisine verilen yeri doldurur; kayan bir sayfada grafiğin stilinin söylediği kadar yüksektir. Sağdan sola okunan bir dilde ilk kolon sağda durur.

### accessibilityLabel

> What the chart shows, in a few words, for a screen reader. Left out, the chart is announced by the names of its nodes.
Grafiğin ne gösterdiği, birkaç sözcükle, ekran okuyucu için. Verilmezse grafik, düğümlerinin adlarıyla duyurulur.

### align

> Which column each node stands in, of those it could stand in.
Her düğümün, durabileceği kolonlardan hangisinde durduğu.

### links

> What flows between the nodes: each from one node to another, by their keys.
Düğümler arasında akanlar: her biri bir düğümden ötekine, anahtarlarıyla.

### names

> Whether each node's name is written beside it, where it has room.
Her düğümün adının, yeri varsa yanına yazılıp yazılmadığı.

### nodes

> The nodes. Their keys tell them apart.
Düğümler. Anahtarları onları birbirinden ayırır.

### onSelect

> Called with the node that is pressed: its key is its `series` and its `x`, its name its `name` and its `label`, and its `value` what it counts for; and with the flow that is pressed: the key of the node it leaves is its `series` and of the node it reaches its `x`, its `name` the two nodes' names, and its `value` how much flows.
Basılan düğümle çağrılır: anahtarı `series`'inde ve `x`'inde, adı `name`'inde ve `label`'ında, saydığı miktar `value`'sundadır. Basılan akışla da çağrılır: çıktığı düğümün anahtarı `series`'inde, vardığı düğümünkü `x`'inde, iki düğümün adları `name`'inde, akan miktar `value`'sundadır.

### order

> The order the nodes of a column stand in: the one that keeps the flows from crossing, or as given.
Bir kolonun düğümlerinin hangi sırada durduğu: akışların kesişmesini önleyen sıra ya da verildikleri sıra.

### state

> What the reader points at: the chart's own where none is given. A node is pointed at by a selection whose `x` is its key, and a flow by one whose `x` is the key of the node it reaches and whose `series` is that of the node it leaves.
Okuyucunun gösterdiği yer; verilmezse grafiğin kendisininki. Bir düğüm, `x`'i onun anahtarı olan bir seçimle gösterilir; bir akış ise `x`'i vardığı düğümün, `series`'i çıktığı düğümün anahtarı olan bir seçimle.

### style

> This chart's own changes to the theme's `PantrixChartStyle`. A node is `nodeWidth` wide, two nodes of a column are a `nodeGap` apart, and a node's corners are as round as `barRadius` says.
Bu grafiğin, temanın `PantrixChartStyle`'ında yaptığı değişiklikler. Bir düğüm `nodeWidth` kadar geniştir, bir kolonun iki düğümünün arası `nodeGap` kadardır, bir düğümün köşeleri de `barRadius`'un söylediği kadar yuvarlaktır.

### tagKey

> The chart's automation key: the chart is `Sankey_<tagKey>`, and inside it are its nodes and flows together `Plot`, a node `Node_<number>`, counted from one, column by column and in each from the top down, and the tooltip `Tooltip`.
Grafiğin otomasyon anahtarı: grafik `Sankey_<tagKey>` olur; içinde düğümlerin ve akışların tamamı `Plot`, bir düğüm, kolon kolon ve her kolonda yukarıdan aşağı birden sayılarak `Node_<number>`, tooltip `Tooltip` olur.

### tooltip

> What is shown for the node that is pointed at: its name and what it counts for, and under them each flow into it and out of it, with the node at its other end. Its `format` writes the values; `shared` and `crosshair` are not read. Nil shows none.
Gösterilen düğüm için ne yazıldığı: adı ve saydığı miktar, altlarında da içine ve dışına akan her akış, öbür ucundaki düğümle. Değerleri `format`'ı yazar; `shared` ve `crosshair` okunmaz. Nil verilirse tooltip gösterilmez.

### labels

> What each node counts for, written after its name, as its `format` says or short in the theme's language: a `format` that divides by the whole writes each node's share of it. Where the two have no room together the name is cut short and the value kept; without `names` the value stands alone. Nil writes no value beside the nodes, and the tooltip and a screen reader have it either way.
Her düğümün ne kadar ettiği; adından sonra, `format`'ının söylediği gibi ya da temanın dilinde kısaca yazılır. Bütüne bölen bir `format` her düğümün bütündeki payını yazar. İkisine birlikte yer yoksa ad kısaltılır, değer kalır; `names` olmadan değer tek başına durur. Nil düğümlerin yanına değer yazmaz; ipucunda ve ekran okuyucuda değer her durumda vardır.

## PantrixSankeyNode

> One node of a sankey: something that what the chart follows flows out of, into, or through.
Bir sankey'in bir düğümü: grafiğin izlediği şeyin içinden çıktığı, içine aktığı ya da içinden geçtiği bir şey.

### color

> The colour the node is drawn in, or nil for the theme's chart colour of its place.
Düğümün çizildiği renk; temanın grafik renklerinden sırasına düşen için nil.

### key

> What tells the node from the others of its chart.
Düğümü grafiğinin ötekilerinden ayıran şey.

### name

> What the node is called.
Düğümün adı.

### pattern

> The texture the node is drawn with besides its colour, or nil for the chart's way.
Düğümün renginin yanında çizildiği desen; grafiğin seçtiği için nil.

### key

> What tells the node from the others of its chart: what a link names it by, what a selection names, and what an event reports. Written as a test tag's key is, in small letters and digits.
Düğümü grafiğinin ötekilerinden ayıran şey: bir bağlantının, bir seçimin söylediği ve bir olayın bildirdiği anahtar. Bir test etiketinin anahtarı gibi, küçük harflerle ve rakamlarla yazılır.

### color

> The colour the node is drawn in, and the flows that leave it. Left out, it is the theme's chart colour for its place among the nodes.
Düğümün ve ondan çıkan akışların çizildiği renk. Verilmezse temanın grafik renklerinden düğümler arasındaki sırasına düşendir.

### pattern

> The texture the node is drawn with besides its colour. Left out, none, and where the chart's patterns are on (`PantrixChartStyle.patterns`), its turn by its place among the nodes: none for the first.
Düğümün renginin yanında çizildiği desen. Verilmezse deseni yoktur; grafiğin desenleri açıksa (`PantrixChartStyle.patterns`) düğümler arasındaki sırasına düşeni alır: ilkinin deseni yoktur.

### name

> What the node is called: beside it, in the tooltip and to a screen reader.
Düğümün adı: yanında, tooltip'te ve ekran okuyucuya.

## PantrixSankeyLink

> One link of a sankey: how much flows from one node to another.
Bir sankey'in bir bağlantısı: bir düğümden ötekine ne kadar aktığı.

### from

> The key of the node it leaves.
Çıktığı düğümün anahtarı.

### to

> The key of the node it reaches.
Vardığı düğümün anahtarı.

### value

> How much flows.
Ne kadar aktığı.

### to

> The key of the node it reaches: another node than the one it leaves.
Vardığı düğümün anahtarı: çıktığı düğümden başka bir düğüm.

### value

> How much flows. One that is no number, has no end or is not over nought is no flow.
Ne kadar aktığı. Sayı olmayan, sonsuz olan ya da sıfırdan büyük olmayan bir değer akış değildir.

### color

> The colour the flow is drawn in, fainter than a node is, and its row in a tooltip has: what sets a flow apart from the others of its node, as those who left from those who went on. Left out, it is the colour of the node the flow leaves. Of several links between the same two nodes, which are one flow, the first that has a colour gives it.
Akışın, bir düğümden daha soluk çizildiği ve ipucundaki satırının taşıdığı renk: bir akışı düğümünün öteki akışlarından ayırır; ayrılanları devam edenlerden ayırmak gibi. Verilmezse akışın çıktığı düğümün rengidir. Aynı iki düğüm arasındaki birkaç bağlantı tek bir akıştır ve rengini, rengi olan ilk bağlantı verir.

> The colour the flow is drawn in, or nil for that of the node it leaves.
Akışın çizildiği renk, ya da çıktığı düğümün rengi için nil.

## PantrixSankeyAlign

> Which column each node of a sankey stands in. Every node stands a column past the nodes that flow into it; the four differ in where a node stands that could stand in more than one.
Bir sankey'in her düğümünün hangi kolonda durduğu. Her düğüm kendisine akan düğümlerden bir kolon ileride durur; dördü, birden çok kolonda durabilecek düğümün yerinde ayrılır.

### justify

> A column past the last of the nodes that flow into it, and a node nothing flows out of in the last column.
Kendisine akan düğümlerin sonuncusundan bir kolon ileride; dışına hiçbir şey akmayan düğüm son kolonda.

### start

> A column past the last of the nodes that flow into it: a node nothing flows out of too.
Kendisine akan düğümlerin sonuncusundan bir kolon ileride: dışına hiçbir şey akmayan düğüm de.

### end

> A column before the first of the nodes it flows into, and a node nothing flows into as late as it can be.
Aktığı düğümlerin ilkinden bir kolon önce; içine hiçbir şey akmayan düğüm olabildiğince geride.

### center

> A column past the last of the nodes that flow into it, and a node nothing flows into a column before the first of those it flows into.
Kendisine akan düğümlerin sonuncusundan bir kolon ileride; içine hiçbir şey akmayan düğüm, aktığı düğümlerin ilkinden bir kolon önce.

## PantrixSankeyOrder

> The order the nodes of a column of a sankey stand in, from the top down.
Bir sankey'in bir kolonundaki düğümlerin yukarıdan aşağı hangi sırada durduğu.

### untangled

> The order that keeps their flows from crossing where that can be helped.
Akışlarının kesişmesini olabildiğince önleyen sıra.

### given

> The order the nodes are given in.
Düğümlerin verildiği sıra.
