## PantrixTreemap

> A treemap: a box cut into tiles, each as large as its value is of the whole. It suits a whole of many parts, where a pie would have too many slices to read: the folders of a disk, a budget by its lines, a market by its companies. What is large is seen at once, and the small parts still have their place.
Bir treemap: karolara bölünmüş bir kutu, her karo değerinin bütüne oranı kadar büyük. Çok parçalı bir bütüne yakışır; bir pastanın okunamayacak kadar çok dilimi olacağı yerde: bir diskin klasörleri, kalemleriyle bir bütçe, şirketleriyle bir pazar. Büyük olan hemen görülür, küçük parçaların da yeri vardır.

> The chart is given its `items`. Each of them is a tile, or a group whose own items are its tiles: a group's tiles lie together in a block, in the group's colour, with the group's name over them where the block has room for it. The blocks are set out the largest first from where lines start, and in each block its tiles the largest first, every tile as near a square as the cutting lets it be. An item that counts for nothing has no tile.
Grafiğe `items` verilir. Her biri bir karodur ya da kendi öğeleri karoları olan bir gruptur: bir grubun karoları bir blokta, grubun renginde, blokta yer varsa grubun adı üstlerinde olarak birlikte durur. Bloklar satırların başladığı yandan, en büyüğü başta olmak üzere dizilir; her blokta karolar da öyle. Her karo, bölmenin elverdiği kadar kareye yakındır. Hiçbir şey saymayan öğenin karosu yoktur.

> A tile has its name and its value written in it where it has room for them, in the one of black and white that reads better on its colour; a tile too small for its name has neither, and the `tooltip` and a screen reader still have both.
Karoya, yeri varsa, adı ve değeri yazılır; renginin üstünde daha iyi okunan siyah ya da beyazla. Adına dar gelen karoya ikisi de yazılmaz; `tooltip` ve ekran okuyucu yine ikisini de söyler.

> Given a `scale`, every tile is drawn in the shade of its value along it, as a heatmap's cells are, whatever colour its item or its group names. The blocks still lie together under their groups' names, a tile keeps its group's texture, and the `legend` shows the scale with its least and its most.
`scale` verilirse her karo, bir heatmap'in hücreleri gibi, değerinin ölçekteki tonunda çizilir; öğesinin ya da grubunun söylediği renk ne olursa olsun. Bloklar yine gruplarının adlarının altında birlikte durur, karo grubunun desenini korur ve `legend` ölçeği en küçüğü ve en büyüğüyle gösterir.

> A pointer over a tile points at it; a finger does by a tap, and a tap on the tile it points at lets go of it. With the keyboard the chart is one stop: an arrow goes to the nearest tile the way it points, Home and End to the largest tile and the last, and Escape lets go. The tile is ringed. A press, Return or the space bar on it calls `onSelect`.
Bir karonun üstündeki imleç onu gösterir; parmak dokunarak gösterir, gösterdiği karoya yeniden dokununca onu bırakır. Klavyede grafik tek bir duraktır: bir ok, gösterdiği yöndeki en yakın karoya gider; Home ve End en büyük karoya ve sonuncusuna gider, Escape bırakır. Karo çerçevelenir. Üstünde bir basış, Return ya da boşluk tuşu `onSelect`'i çağırır.

> To a screen reader the chart is its `accessibilityLabel`, then each tile with its group, its name, its value and its share of the whole, the largest block first. A chart of more than two hundred tiles is told by its label alone.
Ekran okuyucu için grafik önce `accessibilityLabel`'ıdır, sonra en büyük bloktan başlayarak her karo: grubu, adı, değeri ve bütündeki payıyla. İki yüzden çok karosu olan grafik yalnızca etiketiyle anlatılır.

> The chart fills the room it is given, and in a page that scrolls is as tall as the chart's style says. In a language read from the right the largest tile lies at the right.
Grafik kendisine verilen yeri doldurur; kayan bir sayfada grafiğin stilinin söylediği kadar yüksektir. Sağdan sola okunan bir dilde en büyük karo sağda durur.

### accessibilityLabel

> What the chart shows, in a few words, for a screen reader. Left out, the chart is announced by the names of the items it was given.
Grafiğin ne gösterdiği, birkaç sözcükle, ekran okuyucu için. Verilmezse grafik, kendisine verilen öğelerin adlarıyla duyurulur.

### export

> What lets the reader take the chart out of the app as a file, or nil for no such button. The scale of shades stands under the tiles in the file.
Okuyucunun grafiği uygulamadan bir dosya olarak çıkarmasını sağlayan dışa aktarma; böyle bir düğme olmaması için nil. Ton ölçeği dosyada karoların altında durur.

### items

> The tiles and the groups of tiles. Their keys tell the tiles apart.
Karolar ve karo grupları. Anahtarları karoları birbirinden ayırır.

### labels

> What is written in the tiles: each tile's name, and under it its value, written as `format` says or short where it says nothing. Nil writes nothing in them.
Karolara ne yazıldığı: her karonun adı, altında da değeri; `format`'ın söylediği gibi ya da o bir şey söylemiyorsa kısa yazılır. Nil verilirse karolara hiçbir şey yazılmaz.

### legend

> Where the scale of shades stands, where the treemap has a `scale`: without one there is nothing for it to show. Nil shows none.
Treemap'in bir `scale`'i varsa ton ölçeğinin nerede durduğu: ölçek yoksa gösterecek bir şey de yoktur. Nil verilirse gösterilmez.

### onSelect

> Called with the tile that is pressed: its key is its `series` and its `x`, its name its `name` and its `label`, and its `text` its value with its share of the whole after it.
Basılan karoyla çağrılır: anahtarı `series`'inde ve `x`'inde, adı `name`'inde ve `label`'ında, değeri de ardında bütündeki payıyla `text`'indedir.

### scale

> What shades the tiles by their values, as a heatmap's scale does its cells: where it names no ends, they are the least and the most of the tiles' values. Nil, each tile has its own colour or its group's.
Karoları, bir heatmap'in ölçeğinin hücrelerini tonladığı gibi, değerlerine göre tonlayan ölçek: uçlarını söylemezse uçlar karoların değerlerinin en küçüğü ve en büyüğüdür. Nil verilirse her karo kendi rengindedir ya da grubunun renginde.

### state

> What the reader points at: the chart's own where none is given. A tile is pointed at by a selection whose `x` is its item's key.
Okuyucunun gösterdiği yer; verilmezse grafiğin kendisininki. Bir karo, `x`'i öğesinin anahtarı olan bir seçimle gösterilir.

### style

> This chart's own changes to the theme's `PantrixChartStyle`. Two tiles are a `sliceGap` apart, and their corners as round as `barRadius` says.
Bu grafiğin, temanın `PantrixChartStyle`'ında yaptığı değişiklikler. İki karonun arası `sliceGap` kadardır, köşeleri de `barRadius`'un söylediği kadar yuvarlaktır.

### tagKey

> The chart's automation key: the chart is `Treemap_<tagKey>`, and inside it are its tiles together `Plot`, a tile `Tile_<number>`, counted from one as the tiles are laid out, the scale `Legend` and the tooltip `Tooltip`.
Grafiğin otomasyon anahtarı: grafik `Treemap_<tagKey>` olur; içinde karoların tamamı `Plot`, bir karo, karoların dizildiği sırayla birden sayılarak `Tile_<number>`, ölçek `Legend`, tooltip `Tooltip` olur.

### tooltip

> What is shown for the tile that is pointed at: its group as the heading, where it lies in one, and under it its name and its value with its share of the whole. A tile has no place to share and no line through it: `shared` and `crosshair` are not read. Nil shows none.
Gösterilen karo için ne yazıldığı: bir gruptaysa başlık olarak grubu, altında adı ve bütündeki payıyla değeri. Bir karonun paylaşılacak bir yeri ve içinden geçen bir çizgisi yoktur: `shared` ve `crosshair` okunmaz. Nil verilirse tooltip gösterilmez.

## PantrixTreemapItem

> One item of a treemap: a tile with a value, or a group of tiles.
Bir treemap'in bir öğesi: değeri olan bir karo ya da bir karo grubu.

> An item with no `children` is a tile, as large as its `value` is of all the values. An item with children is a group: its tiles are its children, they lie together under its name, and what it counts for is what they count for together; a value given to a group is not read. A child that has children of its own is one tile, which counts for all of them.
`children`'ı olmayan öğe bir karodur; `value`'su bütün değerlerin ne kadarıysa o kadar büyüktür. Çocukları olan öğe bir gruptur: karoları çocuklarıdır, adının altında birlikte dururlar ve grubun saydığı, onların birlikte saydığıdır; bir gruba verilen değer okunmaz. Kendi çocukları olan bir çocuk tek bir karodur ve hepsinin toplamını sayar.

### children

> The tiles of a group.
Bir grubun karoları.

### color

> The colour it is drawn in, or nil for its group's or the theme's.
Çizildiği renk; grubununki ya da temanınki için nil.

### key

> What tells the item from the others.
Öğeyi ötekilerden ayıran şey.

### name

> What it is called.
Adı.

### pattern

> The texture it is drawn with besides its colour, or nil for its group's or the chart's way.
Renginin yanında çizildiği desen; grubununki ya da grafiğin seçtiği için nil.

### value

> How much it counts for, or nil for a group.
Ne kadar saydığı; bir grup için nil.

### key

> What tells the item from the others, and stays the same while its value changes: what a selection names and what an event reports. Written as a test tag's key is, in small letters and digits.
Öğeyi ötekilerden ayıran ve değeri değişirken aynı kalan şey: bir seçimin söylediği, bir olayın bildirdiği anahtar. Bir test etiketinin anahtarı gibi, küçük harflerle ve rakamlarla yazılır.

### value

> How much it counts for. An item whose value is no number, or is not over nought, has no tile.
Ne kadar saydığı. Değeri sayı olmayan ya da sıfırdan büyük olmayan öğenin karosu yoktur.

### color

> The colour it is drawn in. Left out, a tile has its group's colour, and an item the treemap was given the theme's chart colour for its place among them.
Çizildiği renk. Verilmezse bir karo grubunun rengini, treemap'e verilen bir öğe de temanın grafik renklerinden öğeler arasındaki sırasına düşeni alır.

### pattern

> The texture it is drawn with besides its colour. Left out, a tile has its group's, and an item the treemap was given none, or where the chart's patterns are on (`PantrixChartStyle.patterns`), its turn by its place.
Renginin yanında çizildiği desen. Verilmezse bir karo grubununkini alır; treemap'e verilen bir öğenin deseni yoktur, grafiğin desenleri açıksa (`PantrixChartStyle.patterns`) sırasına düşeni alır.

### name

> What it is called: in its tile, over its group, in the tooltip and to a screen reader.
Adı: karosunun içinde, grubunun üstünde, tooltip'te ve ekran okuyucuya.
