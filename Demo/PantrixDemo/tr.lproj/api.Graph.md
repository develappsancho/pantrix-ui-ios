## PantrixGraph

> Nodes and the links between them, laid out by the graph itself, on a ground that is moved and looked at closer by hand: a document's structure, an organisation, what depends on what.
Düğümler ve aralarındaki bağlar; onları grafik kendisi yerleştirir, elle taşınan ve yakınlaştırılan bir zeminde: bir belgenin yapısı, bir örgüt, neyin neye bağlı olduğu.

> Each node is a card, and what is in the card is the caller's. A node that has a `size` is made only while it is in view, which a graph of thousands of cards needs; one without is as large as its content asks to be. Where no node has two links coming to it the graph is a tree, each parent across from the middle of its children; where one has, the nodes are laid out in layers, in the order that crosses the fewest links. A link that closes a circle is drawn backwards, in dashes, and lays nothing out.
Her düğüm bir karttır, kartın içi çağıranındır. `size`'ı olan bir düğüm yalnızca görünürken kurulur; binlerce kartlık bir grafik bunu ister. Olmayan, içeriğinin istediği kadar büyüktür. Hiçbir düğüme iki bağ gelmiyorsa grafik bir ağaçtır: her ebeveyn çocuklarının ortasının karşısında durur. Gelen varsa düğümler katmanlara, bağların en az kesiştiği sırayla dizilir. Bir döngüyü kapatan bağ geriye, kesik çizgiyle çizilir ve hiçbir şeyi yerleştirmez.

> Which card is chosen and which are open are the caller's. While the open cards change, the others glide to their new places, and the card the change came from stays where it is on the screen. A drag moves the ground, two fingers look closer, and its `state` does the same for a screen's own buttons.
Hangi kartın seçili, hangilerinin açık olduğu çağıranındır. Açık kartlar değişirken ötekiler yeni yerlerine kayar, değişikliğin geldiği kart ekranda yerinde kalır. Sürüklemek zemini taşır, iki parmak yakınlaştırır; `state`'i aynısını ekranın kendi düğmeleri için yapar.

> With a keyboard the graph is one stop: the arrow that points the way the graph goes goes on to a card's first child, opening a closed one first, the one that points back closes an open one that can be closed and otherwise goes to its parent, and the two across go to the cards beside it. Plus and minus look closer and further off, and nought fits the graph to its view. To a screen reader each card is its node's label, whether it is chosen, open or closed, its place among its siblings and its level.
Klavyeyle grafik tek bir duraktır: grafiğin yönünü gösteren ok bir kartın ilk çocuğuna gider, kapalı bir kartı önce açar; geriyi gösteren ok kapanabilen açık bir kartı kapatır, değilse ebeveynine gider; yana bakan iki ok yanındaki kartlara gider. Artı ve eksi yakınlaştırır ve uzaklaştırır, sıfır grafiği görünümüne sığdırır. Ekran okuyucu için her kart düğümünün etiketi, seçili olup olmadığı, açık ya da kapalı olduğu, kardeşleri arasındaki yeri ve düzeyidir.

### colors

> The graph's own colours, in place of the theme's.
Grafiğin kendi renkleri, temanınkilerin yerine.

### content

> What a card shows for its node, inside the frame the graph gives it.
Bir kartın düğümü için, grafiğin verdiği çerçevenin içinde ne gösterdiği.

### direction

> Which way the graph goes from a node to its children.
Grafiğin bir düğümden çocuklarına hangi yöne gittiği.

### expanded

> The keys of the open cards, or nil for a graph that does not close: every card open.
Açık kartların anahtarları, ya da kapanmayan bir grafik için nil: her kart açık.

### ground

> What the ground shows behind the cards.
Zeminin kartların arkasında ne gösterdiği.

### links

> The links between them, by the nodes' keys.
Aralarındaki bağlar, düğümlerin anahtarlarıyla.

### nodes

> The graph's nodes. No two have one key.
Grafiğin düğümleri. İkisinin anahtarı aynı olamaz.

### onSelect

> Runs with the key of the card a press or a key chose. Without it no card is chosen.
Bir basışın ya da bir tuşun seçtiği kartın anahtarıyla çalışır. Verilmezse hiçbir kart seçilmez.

### panning

> What moves the graph by touch: one finger, or, in a page that scrolls, two.
Grafiği dokunmayla neyin taşıdığı: tek parmak, ya da kayan bir sayfada iki parmak.

### selectedKey

> The key of the chosen card, or nil for none.
Seçili kartın anahtarı, ya da hiçbiri için nil.

### state

> Where the graph is moved to and how close it is looked at.
Grafiğin nereye taşındığı ve ona ne kadar yakından bakıldığı.

### style

> This graph's own changes to the theme's `PantrixGraphStyle`.
Bu grafiğin, temanın `PantrixGraphStyle`'ında yaptığı değişiklikler.

### tagKey

> The graph's automation key: it is `Graph_<tagKey>` and a card in it `Graph_<tagKey>.Node_<key>`, by its node's own tag key where it has one.
Grafiğin otomasyon anahtarı: grafik `Graph_<tagKey>`, içindeki bir kart `Graph_<tagKey>.Node_<key>` olur; düğümün kendi otomasyon anahtarı varsa onunla.

### zoomButtons

> Whether the graph's own zoom buttons stand in its lower corner.
Grafiğin kendi yakınlaştırma düğmelerinin alt köşesinde durup durmadığı.

### expandedToLevel

> The keys of the nodes to open for a graph to show its nodes down to so many links from its roots: nought shows the roots alone, one opens them, and a level past the deepest node opens them all.
Bir grafiğin düğümlerini köklerinden bu kadar bağ aşağıya kadar göstermesi için açılacak düğümlerin anahtarları: sıfır yalnızca kökleri gösterir, bir kökleri açar, en derin düğümü aşan bir düzey hepsini açar.

### expandedToLevel level

> How many layers after the roots are to be shown.
Köklerden sonra kaç katmanın gösterileceği.

### expandedToLevel links

> Its links, as it is given them.
Bağları, ona verildiği gibi.

### expandedToLevel nodes

> The graph's nodes, as it is given them.
Grafiğin düğümleri, ona verildiği gibi.

## PantrixGraphNode

> A card of a `PantrixGraph`: what the graph lays out, links and lets the reader choose. What the card shows is the graph's own content closure, drawn for this node inside the frame the graph gives it.
Bir `PantrixGraph` kartı: grafiğin yerleştirdiği, bağladığı ve okuyucuya seçtirdiği. Kartın gösterdiği, grafiğin kendi içerik closure'ıdır; bu düğüm için, grafiğin verdiği çerçevenin içinde çizilir.

### key

> What the node is told by. No two nodes of a graph have one key.
Düğümün neyle tanındığı. Bir grafiğin iki düğümünün anahtarı aynı olamaz.

### label

> What a screen reader says for the card.
Ekran okuyucunun kart için söylediği.

### size

> How large the card is, or nil to be as large as its content asks to be.
Kartın ne kadar büyük olduğu, ya da içeriğinin istediği kadar büyük olması için nil.

### tagKey

> The card's own automation key, in place of its `key`.
Kartın kendi otomasyon anahtarı, `key`'inin yerine.

### key

> What the node is told by: its links, the chosen key and the open ones name it. No two nodes have one key.
Düğümün neyle tanındığı: bağları, seçili anahtar ve açık olanlar onu bununla anar. İki düğümün anahtarı aynı olamaz.

### label

> What a screen reader says for the card, which it hears as one thing.
Ekran okuyucunun kart için söylediği; kartı tek bir şey olarak duyar.

### size

> Given, the graph makes the card only while it is in view, which a graph of thousands of cards needs. A card without one is made while it is shown, in view or not.
Verilirse grafik kartı yalnızca görünürken kurar; binlerce kartlık bir grafik bunu ister. Boyutu olmayan bir kart, görünürde olsun olmasın, gösterildiği sürece kurulur.

### tagKey

> The card's own automation key, where its `key` is not one a test should name.
Kartın kendi otomasyon anahtarı, `key`'i bir testin anması gereken bir anahtar değilse.

## PantrixGraphLink

> A link of a `PantrixGraph` from one node to another: what lays the nodes out, the one it comes from before the one it goes to, and what is drawn between them. One that closes a circle is drawn backwards and lays nothing out.
Bir `PantrixGraph`'ın bir düğümden ötekine bağı: geldiği düğümü gittiğinden önce koyarak düğümleri yerleştiren ve aralarına çizilen. Bir döngüyü kapatan bağ geriye çizilir ve hiçbir şeyi yerleştirmez.

### from

> The key of the node the link comes from.
Bağın geldiği düğümün anahtarı.

### label

> What is written beside the card the link goes to, over the link.
Bağın gittiği kartın yanına, bağın üstüne yazılan.

### to

> The key of the node the link goes to.
Bağın gittiği düğümün anahtarı.

### from

> The key of the node the link comes from: the parent, in a tree.
Bağın geldiği düğümün anahtarı: bir ağaçta ebeveyn.

### to

> The key of the node the link goes to: the child, in a tree.
Bağın gittiği düğümün anahtarı: bir ağaçta çocuk.

### label

> What is written beside the card the link goes to, over the link: a key, an index, the name of a relation.
Bağın gittiği kartın yanına, bağın üstüne yazılan: bir anahtar, bir sıra, bir ilişkinin adı.

## PantrixGraphDirection

> Which way a `PantrixGraph` goes from a node to the nodes it links to.
Bir `PantrixGraph`'ın bir düğümden bağlandığı düğümlere hangi yöne gittiği.

### startToEnd

> From the side lines start at to the side they end at: right to left in Arabic. For a wide view.
Satırların başladığı yandan bittiği yana: Arapçada sağdan sola. Geniş bir görünüm için.

### topToBottom

> From the top down. For a narrow view, a phone's.
Yukarıdan aşağı. Dar bir görünüm için, bir telefonunki gibi.

## PantrixGraphGround

> What a `PantrixGraph`'s ground shows behind its cards.
Bir `PantrixGraph`'ın zemininin, kartlarının arkasında ne gösterdiği.

### dots

> A grid of fine dots, which moves and grows with the cards.
Kartlarla birlikte kayan ve büyüyen ince noktalardan bir ızgara.

### plain

> The ground's colour alone.
Yalnızca zeminin rengi.

## PantrixGraphLinkShape

> How a `PantrixGraph` draws a link between two cards.
Bir `PantrixGraph`'ın iki kart arasındaki bağı nasıl çizdiği.

### curve

> A soft curve that leaves one card and comes to the other along the way the graph goes.
Bir karttan çıkıp ötekine grafiğin yönünde gelen yumuşak bir eğri.

### elbow

> Straight lines at right angles, their corners rounded: an organisation chart's.
Dik açılı, köşeleri yuvarlatılmış düz çizgiler: bir organizasyon şemasınınki gibi.

### straight

> A straight line from one card to the other.
Bir karttan ötekine düz bir çizgi.

## PantrixGraphStyle

> `PantrixGraph`'s geometry: its cards' frames, the room between its layers and its cards, its links and its ground.
`PantrixGraph`'ın geometrisi: kartlarının çerçeveleri, katmanları ve kartları arasındaki boşluk, bağları ve zemini.

> A style that sets what it is given of `shape`, `elevation`, `borderWidth`, `selectedBorderWidth`, `layerGap`, `siblingGap`, `contentPadding`, `linkWidth`, `linkShape`, `arrowSize`, `dotSpacing`, `dotSize`, `zoomPadding` and `labelRole`.
Şunlardan verilenleri belirleyen bir stil: `shape`, `elevation`, `borderWidth`, `selectedBorderWidth`, `layerGap`, `siblingGap`, `contentPadding`, `linkWidth`, `linkShape`, `arrowSize`, `dotSpacing`, `dotSize`, `zoomPadding` ve `labelRole`.

### shape

> A card's shape.
Bir kartın şekli.

### elevation

> How high a card stands off the ground, by its shadow. Zero has none.
Bir kartın gölgesiyle zeminden ne kadar yüksekte durduğu. Sıfırda gölge yoktur.

### borderWidth

> How wide the edge around a card is.
Bir kartın çevresindeki kenarın kalınlığı.

### selectedBorderWidth

> How wide the edge around the chosen card is.
Seçili kartın çevresindeki kenarın kalınlığı.

### layerGap

> The room between two layers, which the links cross and their labels are written in.
İki katman arasındaki boşluk; bağlar onu geçer, etiketleri ona yazılır.

### siblingGap

> The room between two cards of one layer, and between two subtrees.
Bir katmanın iki kartı arasındaki ve iki alt ağaç arasındaki boşluk.

### contentPadding

> The room around the cards, between them and the ground's edge.
Kartların çevresindeki, onlarla zeminin kenarı arasındaki boşluk.

### linkWidth

> How wide a link is drawn.
Bir bağın ne kadar kalın çizildiği.

### linkShape

> How a link is drawn.
Bir bağın nasıl çizildiği.

### arrowSize

> How long the head at the end of a link is, which points at the node it goes to. Zero has none.
Bir bağın ucundaki, gittiği düğümü gösteren okun uzunluğu. Sıfırda ok yoktur.

### dotSpacing

> How far apart the dots of the ground stand, at the graph's own size.
Zeminin noktalarının, grafiğin kendi boyutunda, ne kadar aralıklı durduğu.

### dotSize

> How wide a dot of the ground is.
Zeminin bir noktasının genişliği.

### zoomPadding

> How far the graph's own zoom buttons stand from the corner of its view.
Grafiğin kendi yakınlaştırma düğmelerinin, görünümünün köşesinden ne kadar uzakta durduğu.

### labelRole

> The type a link's label is written in.
Bir bağın etiketinin yazıldığı yazı stili.

### scaled

> The rooms follow the density. The edges, the links, the dots and the corners do not.
Boşluklar yoğunluğa uyar. Kenarlar, bağlar, noktalar ve köşeler uymaz.

## PantrixGraphColors

> What a `PantrixGraph` is painted with, where it does not take the theme's colours: a colour that is set is used, and one that is left out stays the theme's.
Bir `PantrixGraph`'ın, temanın renklerini almadığı yerde neyle boyandığı: verilen renk kullanılır, verilmeyen temanınki kalır.

> Colours that set what they are given of `ground`, `dots`, `node`, `content`, `border`, `selectedBorder`, `link`, `linkLabel` and `focusRing`.
`ground`, `dots`, `node`, `content`, `border`, `selectedBorder`, `link`, `linkLabel` ve `focusRing`'den verilenleri belirleyen renkler.

### ground

> The fill behind the cards: the theme's `background`.
Kartların arkasındaki dolgu: temanın `background`'u.

### dots

> The dots of the ground: the theme's `divider`.
Zeminin noktaları: temanın `divider`'ı.

### node

> A card's fill: the theme's `surface`.
Bir kartın dolgusu: temanın `surface`'ı.

### content

> What a card's content is written in where it sets no colour of its own: what reads on `node`.
Bir kartın içeriğinin, kendi rengini belirlemediği yerde yazıldığı renk: `node`'un üstünde okunan.

### border

> The edge around a card: the theme's `border`.
Bir kartın çevresindeki kenar: temanın `border`'ı.

### selectedBorder

> The edge around the chosen card: the primary role's colour.
Seçili kartın çevresindeki kenar: birincil rolün rengi.

### link

> A link: the theme's `textDisabled`, quieter than the cards it joins.
Bir bağ: temanın `textDisabled`'ı, birleştirdiği kartlardan daha sessiz.

### linkLabel

> A link's label, written on a patch of `ground` over the link: the theme's `textSecondary`.
Bir bağın, bağın üstünde bir parça `ground`'a yazılan etiketi: temanın `textSecondary`'si.

### focusRing

> The ring around the card the keys are on: the theme's `focusRing`.
Tuşların üstünde olduğu kartın çevresindeki halka: temanın `focusRing`'i.

## PantrixGraphState

> How close a `PantrixGraph` is looked at and where it is moved to, and the way to look closer, further off, at all of it or at one card.
Bir `PantrixGraph`'a ne kadar yakından bakıldığı ve nereye taşındığı; yakınlaştırmanın, uzaklaştırmanın, bütününe ya da tek bir karta bakmanın yolu.

> One state is one graph's.
Bir durum bir grafiğindir.

### initialZoom

> How close the graph is looked at when it is first shown: one is its own size.
Grafik ilk gösterildiğinde ona ne kadar yakından bakıldığı: bir, kendi boyutudur.

### zoomRange

> How far off and how close it can be looked at.
Ona ne kadar uzaktan ve ne kadar yakından bakılabildiği.

### zoom

> How close the graph is looked at: one is its own size, a half half of it.
Grafiğe ne kadar yakından bakıldığı: bir kendi boyutu, yarım onun yarısıdır.

### zoomRange

> How far off and how close the graph can be looked at.
Grafiğe ne kadar uzaktan ve ne kadar yakından bakılabildiği.

### canZoomIn

> Whether the graph can be looked at closer than it is.
Grafiğe şimdikinden daha yakından bakılıp bakılamayacağı.

### canZoomOut

> Whether it can be looked at from further off than it is.
Ona şimdikinden daha uzaktan bakılıp bakılamayacağı.

### zoomIn

> Looks a step closer, about the middle of the view.
Görünümün ortası çevresinde bir adım yakınlaştırır.

### zoomOut

> Looks a step further off, about the middle of the view.
Görünümün ortası çevresinde bir adım uzaklaştırır.

### zoomTo

> Looks at the graph so many times its size, about the middle of the view, within `zoomRange`.
Grafiğe, görünümün ortası çevresinde, `zoomRange` içinde, boyutunun verilen katıyla bakar.

### zoomTo zoom

> How close: one is the graph's own size.
Ne kadar yakından: bir, grafiğin kendi boyutudur.

### fit

> Fits the shown cards to the view, with the room around them, and sets them in its middle. A graph smaller than its view is looked at at its own size. Asked before the graph is laid out, it is done once it is.
Gösterilen kartları çevrelerindeki boşlukla görünüme sığdırır ve ortasına koyar. Görünümünden küçük bir grafiğe kendi boyutunda bakılır. Grafik yerleşmeden istenirse yerleşince yapılır.

### bringIntoView

> Brings a card into view, with the room around the cards, by the shorter way and no further than it has to go.
Bir kartı, kartların çevresindeki boşlukla, kısa yoldan ve gerektiğinden öteye gitmeden görünür yere getirir.

> A card larger than the view shows its start. Where the graph does not show the node yet, because it is not laid out or a branch above the node is closed, it is done once it does.
Görünümden büyük bir kartın başı gösterilir. Grafik düğümü henüz göstermiyorsa, yerleşmediği ya da düğümün üstündeki bir dal kapalı olduğu için, gösterdiği anda yapılır.

### bringIntoView key

> The node's key.
Düğümün anahtarı.

## EnvironmentValues.pantrixGraphCard

> The card of a `PantrixGraph` a view is drawn in, or nil outside one.
Bir görünümün içinde çizildiği `PantrixGraph` kartı, ya da bir kartın dışında nil.

## PantrixGraphCard

> What a card of a `PantrixGraph` knows of itself, for what the app draws in it: `@Environment(\.pantrixGraphCard)`.
Bir `PantrixGraph` kartının, uygulamanın içine çizdiği için kendisi hakkında bildikleri: `@Environment(\.pantrixGraphCard)`.

### selected

> Whether the card is the graph's chosen one, which its edge marks.
Kartın, kenarının işaretlediği, grafiğin seçili kartı olup olmadığı.

### focused

> Whether the keys are on the card.
Tuşların kartın üstünde olup olmadığı.

### expanded

> Whether what the card's links lead to is shown. A card the graph does not let close is always open.
Kartın bağlarının götürdüğünün gösterilip gösterilmediği. Grafiğin kapanmasına izin vermediği bir kart hep açıktır.

### hasChildren

> Whether the card has links that lay nodes out after it, which closing it hides.
Kartın, kendisinden sonra düğüm yerleştiren bağları olup olmadığı; kartı kapatmak onları gizler.

### toggle

> Closes the card where it is open, and opens it where it is closed: changes the graph's `expanded` binding. Nothing happens on a card without children, or in a graph that does not fold.
Açıksa kartı kapatır, kapalıysa açar: grafiğin `expanded` bağına yazar. Çocuğu olmayan bir kartta ya da kapanmayan bir grafikte hiçbir şey olmaz.

## PantrixGraphFoldButton

> The button that closes a card of a `PantrixGraph` and opens it again, for the card's head: a chevron that points on along the way the graph goes while the card is closed, and down while it is open. A card without children, or in a graph that does not fold, has none.
Bir `PantrixGraph` kartını kapatan ve yeniden açan düğme, kartın başı için: kart kapalıyken grafiğin yönünde ileriyi, açıkken aşağıyı gösteren bir ok. Çocuğu olmayan ya da kapanmayan bir grafikteki bir kartın düğmesi olmaz.

> It is drawn for a finger and a pointer: the keys and a screen reader open and close the card itself.
Parmak ve imleç için çizilir: tuşlar ve ekran okuyucu kartın kendisini açar ve kapatır.

> Makes the button of the card it stands in.
İçinde durduğu kartın düğmesini kurar.

## PantrixGraphZoom

> The buttons that look at a `PantrixGraph` from further off, closer, and at all of it, with how close it is looked at between them, for a screen's own toolbar.
Bir `PantrixGraph`'a daha uzaktan, daha yakından ve bütününe baktıran düğmeler, aralarında ona ne kadar yakından bakıldığıyla; ekranın kendi araç çubuğu için.

> A graph draws the same row in a corner of its own unless its call turns that off.
Bir grafik, çağrısı bunu kapatmadıkça aynı satırı kendi köşesine çizer.

### state

> The state of the graph the buttons move.
Düğmelerin oynattığı grafiğin durumu.

### tagKey

> The row's automation key: it is `GraphZoom_<tagKey>`, and its buttons `IconButton_zoom_out`, `IconButton_zoom_in` and `IconButton_fit` in the scope `<tagKey>`.
Satırın otomasyon anahtarı: satır `GraphZoom_<tagKey>` olur, düğmeleri `<tagKey>` bölümünde `IconButton_zoom_out`, `IconButton_zoom_in` ve `IconButton_fit` olur.

## PantrixGraphPanning

> What moves a `PantrixGraph` by touch: one finger, or two. A trackpad, a wheel and the keys move it the same with either, and two fingers look closer and further off.
Bir `PantrixGraph`'ı dokunmayla neyin taşıdığı: tek parmak ya da iki. İzleme dörtgeni, tekerlek ve tuşlar onu ikisinde de aynı taşır; iki parmak yakınlaştırır ve uzaklaştırır.

### oneFinger

> One finger moves the graph: for one that fills its screen or a pane.
Grafiği tek parmak taşır: ekranını ya da bir paneli dolduran bir grafik için.

### twoFingers

> Two fingers move the graph, and one scrolls the page as if the graph were a picture on it.
Grafiği iki parmak taşır; tek parmak, grafik sayfadaki bir resimmiş gibi sayfayı kaydırır.
