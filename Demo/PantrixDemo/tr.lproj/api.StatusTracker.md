## PantrixStatusTracker

> A status tracker: a run of steps as a row of blocks, each in the colour of what was the case at it. The days a service was up, the builds that passed: where the bad ones are is seen at a glance, and which they were is read by pointing at them.
Bir durum izleyici: bir dizi adım, bir sıra blok olarak; her blok, o adımda olanın renginde. Bir hizmetin ayakta olduğu günler, geçen derlemeler: kötü olanların nerede olduğu bir bakışta görülür, hangileri olduğu gösterilince okunur.

> The `blocks` stand side by side from where lines start, each as wide as an even share of the row. The name of the block that is pointed at is written under the row, beside a patch of its colour, unless `caption` says otherwise; with a block pointed at, the others are drawn faint.
`blocks` satırın başından yan yana dizilir ve her biri sıranın genişliğinden eşit pay alır. Gösterilen bloğun adı, `caption` başka söylemedikçe, renginin bir örneğinin yanında sıranın altına yazılır; bir blok gösterilirken ötekiler soluk çizilir.

> A pointer over a block points at it; a finger does by a tap, and a tap on the block it points at lets go of it. With the keyboard the row is one stop: the arrows go from block to block, Home and End to the first and the last, and Escape lets go. A press, Return or the space bar on a block calls `onSelect`.
Bir bloğun üstündeki imleç onu gösterir; parmak dokunarak gösterir, gösterdiği bloğa yeniden dokununca bırakır. Klavyede sıra tek duraktır: oklar bloktan bloğa gider, Home ve End ilk ve son bloğa gider, Escape bırakır. Bir bloğun üstünde bir basış, Return ya da boşluk `onSelect`'i çağırır.

> To a screen reader the row is its `accessibilityLabel`, then each block by its name, in the blocks' order, a highlighted one as selected. A row of more than two hundred blocks is told by its label alone. In a language read from the right the first block stands at the right, and the arrows go the way they point.
Ekran okuyucu için sıra `accessibilityLabel`'ıdır, ardından blokların sırasıyla, adıyla her blok; vurgulanmış olan, seçili olarak. İki yüzden çok bloğu olan sıra yalnızca etiketiyle anlatılır. Sağdan sola okunan dilde ilk blok sağda durur ve oklar gösterdikleri yöne gider.

> A block that is only partly what its colour says, a day half full, is filled so far from its foot:
Renginin söylediği şey yalnızca bir ölçüde olan bir blok, yarısı dolu bir gün, altından o kadar dolar:

> A line under the blocks of `highlighted` marks them as the ones that are meant, as the two weeks a page shows of the month the row stands for. It is no selection: pointing at a block leaves it where it is.
`highlighted` bloklarının altındaki bir çizgi, kastedilenlerin onlar olduğunu gösterir; sıranın anlattığı ayın, sayfanın gösterdiği iki haftası gibi. Bu bir seçim değildir: bir bloğu göstermek çizgiyi yerinde bırakır.

### accessibilityLabel

> What the row shows, in a few words, for a screen reader.
Sıranın ne gösterdiği, birkaç sözcükle, ekran okuyucu için.

### blocks

> The blocks, in the order they are read.
Bloklar, okundukları sırayla.

### caption

> Whether the name of the block that is pointed at is written under the row. The line's room is kept whether a block is pointed at or not, so that the row does not move.
Gösterilen bloğun adının sıranın altına yazılıp yazılmadığı. Satırın yeri, bir blok gösterilse de gösterilmese de tutulur; böylece sıra yerinden oynamaz.

### colors

> This tracker's own colours, in place of the theme's.
Bu izleyicinin kendi renkleri, temanınkilerin yerine.

### export

> What lets the reader take the chart out of the app as a file, or nil for no such button. The line under the row is not in it.
Okuyucunun grafiği uygulamanın dışına bir dosya olarak çıkarmasını sağlayan şey; böyle bir düğme olmaması için nil. Sıranın altındaki satır dosyada yoktur.

### onSelect

> Called with the place of the block that is pressed, counted from nought.
Basılan bloğun sıfırdan sayılan yeriyle çağrılır.

### state

> What the reader points at: the tracker's own where none is given. A block is pointed at by a selection whose `x` is its place counted from nought.
Okuyucunun gösterdiği; verilmezse izleyicinin kendisininki. Bir blok, `x`'i sıfırdan sayılan yeri olan bir seçimle gösterilir.

### style

> This tracker's own changes to the theme's `PantrixChartStyle`.
Bu izleyicinin, temanın `PantrixChartStyle`'ında yaptığı değişiklikler.

### tagKey

> The tracker's automation key: the tracker is `StatusTracker_<tagKey>`, and inside it are its row `Blocks`, a block `Block_<number>` counted from one and the line under the row `Caption`.
İzleyicinin otomasyon anahtarı: izleyici `StatusTracker_<tagKey>`, içinde de sırası `Blocks`, birden sayılan bir blok `Block_<number>` ve sıranın altındaki satır `Caption` olur.

### highlighted

> The places of the blocks a line is drawn under, counted from nought, or nil for none: what of the range the row has no blocks for is left out. The line is in the first of the chart's colours, and its room is kept while a range is given, so that the row does not move as it changes.
Altına çizgi çizilen blokların, sıfırdan sayılan yerleri; hiçbiri için nil. Aralığın, sırada bloğu olmayan kısmı atlanır. Çizgi grafiğin renklerinin ilkindedir ve bir aralık verildiği sürece yeri durur; böylece aralık değişirken sıra yerinden oynamaz.

## PantrixStatusBlock

> One block of a status tracker: what was the case at one step of a run, as a colour and a few words.
Bir durum izleyicinin tek bir bloğu: bir dizinin bir adımında ne olduğu, bir renk ve birkaç sözcük olarak.

### color

> The colour of the block, or nil for a step of which nothing is known.
Bloğun rengi; hakkında hiçbir şey bilinmeyen bir adım için nil.

### name

> What the block stands for, in words.
Bloğun neyi gösterdiği, sözcüklerle.

### pattern

> The texture the block is drawn with besides its colour, or nil for the tracker's way.
Bloğun, renginin yanı sıra çizildiği desen; izleyiciye bırakmak için nil.

### color

> The colour of the block. Left out, the block is in the colour of a chart's grid: a step of which nothing is known.
Bloğun rengi. Verilmezse blok bir grafiğin kılavuz çizgilerinin rengindedir: hakkında hiçbir şey bilinmeyen bir adım.

### pattern

> The texture the block is drawn with besides its colour. Left out, none, and where the tracker's patterns are on (`PantrixChartStyle.patterns`), the turn of its colour among the row's colours, in the order they first come: a status is one texture, as it is one colour, and the first status none.
Bloğun, renginin yanı sıra çizildiği desen. Verilmezse desen yoktur; izleyicinin desenleri açıksa (`PantrixChartStyle.patterns`) blokların renklerinin ilk görüldüğü düzende kendi rengine düşen desendir: bir durum tek bir renk olduğu gibi tek bir desendir ve ilk durumun deseni olmaz.

### name

> What the block stands for, in words: its step and what was the case at it. Written under the row when the block is pointed at, and said to a screen reader.
Bloğun sözle karşılığı: adımı ve o adımda ne olduğu. Blok gösterilince sıranın altına yazılır, ekran okuyucuya söylenir.

### fraction

> How much of the block is in its colour, from its foot up, from nought to one. The rest is in the colour of a chart's grid, as a block of which nothing is known. The name says the amount in words: nothing else tells a screen reader of it.
Bloğun ne kadarının kendi renginde olduğu: altından yukarı, sıfırdan bire. Geri kalanı bir grafiğin ızgarasının rengindedir, hakkında bir şey bilinmeyen bir blok gibi. Miktarı sözle ad söyler: ekran okuyucuya onu başka bir şey anlatmaz.

> How much of the block is in its colour, from its foot up, from nought to one.
Bloğun ne kadarının kendi renginde olduğu: altından yukarı, sıfırdan bire.
