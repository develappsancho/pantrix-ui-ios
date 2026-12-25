## PantrixHeatmap

> A heatmap: a grid of cells, each in a shade that says how much its value is. It suits what has two names and a number: the hours of the days of a week, the months of several years, one list set against another. What is much and what is little is seen at a glance, where a table of the same numbers would have to be read.
Bir ısı haritası: hücrelerden bir ızgara, her hücre değerinin ne kadar olduğunu söyleyen bir tonda. İki adı ve bir sayısı olan şeye yakışır: haftanın günlerinin saatleri, birkaç yılın ayları, bir listenin ötekiyle karşılaştırılması. Neyin çok, neyin az olduğu bir bakışta görülür; aynı sayıların tablosunu ise okumak gerekir.

> The chart is given its `data` and three ways to read a datum: the column it stands in, `x`, its row, `y`, and its `value`. The columns and the rows are those the data name, each once, in the order it is first named. A datum whose value is no number fills no cell, and a cell that no datum fills is drawn faint; of two that name the same cell, the later is the cell's.
Grafiğe `data` ve bir veriyi okumanın üç yolu verilir: durduğu kolon (`x`), satırı (`y`) ve değeri (`value`). Kolonlar ve satırlar verinin adlandırdıklarıdır, her biri bir kez, ilk adlandırıldığı sırayla. Değeri sayı olmayan veri hücre doldurmaz ve hiçbir verinin doldurmadığı hücre soluk çizilir; aynı hücreyi adlandıran iki veriden sonraki hücrenindir.

> Around the cells stand the parts a chart has, each given by what describes it and taken away by nil: the names of the columns and of the rows, the `legend`, which here is the scale of shades with its least and its most, and the `tooltip`, which shows the value of the cell that is pointed at.
Hücrelerin çevresinde bir grafiğin parçaları durur; her biri kendisini tarif eden değerle verilir, nil ile kaldırılır: kolonların ve satırların adları, burada en küçüğü ve en büyüğüyle ton ölçeği olan `legend`, bir de gösterilen hücrenin değerini gösteren `tooltip`.

> A pointer over a cell points at it; a finger does by a tap, and a tap on the cell it points at lets go of it. With the keyboard the chart is one stop: the arrows go from cell to cell, past the cells that nothing fills, Home and End to the first cell and the last, and Escape lets go. The cell is ringed. A press, Return or the space bar on it calls `onSelect`.
Bir hücrenin üstündeki imleç onu gösterir; parmak dokunarak gösterir, gösterdiği hücreye yeniden dokununca bırakır. Klavyede grafik tek duraktır: oklar hücreden hücreye gider, hiçbir şeyin doldurmadığı hücreleri atlar; Home ve End ilk ve son hücreye gider, Escape bırakır. Gösterilen hücre çerçevelenir. Üstünde bir basış, Return ya da boşluk `onSelect`'i çağırır.

> To a screen reader the chart is its `accessibilityLabel`, then each cell with its column, its row and its value, row after row. A chart of more than two hundred cells is told by its label alone.
Ekran okuyucu için grafik `accessibilityLabel`'ıdır, ardından satır satır, kolonu, satırı ve değeriyle her hücre. İki yüzden çok hücresi olan grafik yalnızca etiketiyle anlatılır.

> The chart fills the room it is given, and in a page that scrolls its cells are as tall as the chart's style says, a scale above or under them adding its own. Every column is as wide as the next and every row as tall. In a language read from the right the columns run from the right, and the rows' names are written at the right.
Grafik kendisine verilen yeri doldurur; kayan bir sayfada hücreleri grafik stilinin söylediği kadar yüksektir ve üstlerindeki ya da altlarındaki ölçek kendi yüksekliğini ekler. Her kolon öteki kadar geniş, her satır öteki kadar yüksektir. Sağdan sola okunan dilde kolonlar sağdan başlar, satırların adları sağda yazılır.

### accessibilityLabel

> What the chart shows, in a few words, for a screen reader. Left out, the chart is announced by the names of its rows.
Grafiğin ne gösterdiği, birkaç sözcükle, ekran okuyucu için. Verilmezse grafik satırlarının adlarıyla duyurulur.

### data

> The data, a datum for each cell that has a value.
Veriler, değeri olan her hücre için bir veri.

### export

> What lets the reader take the chart out of the app as a file, or nil for no such button. The scale of shades stands under the cells in the file.
Okuyucunun grafiği uygulamanın dışına bir dosya olarak çıkarmasını sağlayan şey; böyle bir düğme olmaması için nil. Ton ölçeği dosyada hücrelerin altında durur.

### labels

> The values written in the cells, each in the one of black and white that reads better on its shade, where the cell has room for it. Nil writes none.
Hücrelere yazılan değerler; her biri, hücrede yeri varsa, tonunun üstünde daha iyi okunan siyahla ya da beyazla. Nil ise hiçbiri yazılmaz.

### legend

> Where the scale of shades stands. Nil shows none. A scale has nothing to take out of the chart: only where it stands is read.
Ton ölçeğinin durduğu yer. Nil ise hiç gösterilmez. Bir ölçeğin grafikten çıkaracağı bir şey yoktur: yalnızca durduğu yer okunur.

### onSelect

> Called with the cell that is pressed: its `x` is the datum's place among `data`, counted from nought, its `label` its column, its `name` its row, and its `value` its value.
Basılan hücreyle çağrılır: `x`'i verinin `data` içindeki sıfırdan sayılan yeri, `label`'ı kolonu, `name`'i satırı, `value`'su değeridir.

### plainColumns

> The columns whose cells are not shaded, as `x` names them: a figure that is no part of the scale, as how large each cohort of a retention grid was. Their values are written whether the chart writes its values or not, and are left out of the scale's least and most.
Hücreleri gölgelenmeyen kolonlar, `x`'in adlandırdığı gibi: ölçeğin parçası olmayan bir rakam, bir elde tutma ızgarasında her kohortun büyüklüğü gibi. Değerleri, grafik değerlerini yazsa da yazmasa da yazılır ve ölçeğin en küçüğüne ve en büyüğüne katılmaz.

### scale

> How a value becomes a shade.
Bir değerin nasıl bir tona dönüştüğü.

### state

> What the reader points at: the chart's own where none is given. A cell is pointed at by a selection whose `x` is its datum's place among `data`, counted from nought.
Okuyucunun gösterdiği; verilmezse grafiğin kendisininki. Bir hücre, `x`'i verisinin `data` içindeki sıfırdan sayılan yeri olan bir seçimle gösterilir.

### style

> This chart's own changes to the theme's `PantrixChartStyle`. Two cells are a `sliceGap` apart, and their corners as round as `barRadius` says.
Bu grafiğin, temanın `PantrixChartStyle`'ında yaptığı değişiklikler. İki hücrenin arası bir `sliceGap` kadardır, köşeleri de `barRadius`'un söylediği kadar yuvarlaktır.

### tagKey

> The chart's automation key: the chart is `Heatmap_<tagKey>`, and inside it are its cells together `Plot`, a cell `Cell_<number>`, counted from one row after row among the cells that are filled, the scale `Legend` and the tooltip `Tooltip`.
Grafiğin otomasyon anahtarı: grafik `Heatmap_<tagKey>`, içinde de hücrelerinin tamamı `Plot`, dolu hücreler arasında satır satır birden sayılan bir hücre `Cell_<number>`, ölçek `Legend` ve tooltip `Tooltip` olur.

### tooltip

> What is shown for the cell that is pointed at: its column as the heading, and under it its row and its value, written as `format` says. `shared` and `crosshair` are not read. Nil shows none.
Gösterilen hücre için gösterilen: başlık olarak kolonu, altında satırı ve `format`'ın söylediği gibi yazılan değeri. `shared` ve `crosshair` okunmaz. Nil ise hiç gösterilmez.

### value

> Its value, or nil where it has none.
Değeri; yoksa nil.

### x

> The column a datum stands in: a name, an hour, anything that is equal to itself.
Bir verinin durduğu kolon: bir ad, bir saat, kendisine eşit olan herhangi bir şey.

### xAxis

> The columns: whether their names are written under the cells (`labels`) and how a name is written (`label`). Nothing else of it is read. Nil writes none.
Kolonlar: adlarının hücrelerin altına yazılıp yazılmadığı (`labels`) ve bir adın nasıl yazıldığı (`label`). Başka hiçbir şeyi okunmaz. Nil ise hiçbiri yazılmaz.

### y

> Its row, in the same way.
Satırı, aynı biçimde.

### yAxis

> The rows: whether their names are written beside the cells, and how. Nil writes none.
Satırlar: adlarının hücrelerin yanına yazılıp yazılmadığı ve nasıl yazıldığı. Nil ise hiçbiri yazılmaz.

## PantrixChartColorScale

> How a chart turns a value into a shade: the two ends of its scale, how many shades it has, and its colours. A `PantrixHeatmap` shades its cells by one, and a `PantrixTreemap` given one its tiles.
Bir grafiğin bir değeri nasıl tona çevirdiği: ölçeğinin iki ucu, kaç tonu olduğu ve renkleri. Bir `PantrixHeatmap` hücrelerini, ölçek verilen bir `PantrixTreemap` karolarını onunla tonlar.

> A cell is drawn in `color`, the more of it the further its value is along the scale: a little of it for the least, and all of it for the most. The colour lies on what the chart stands on, so that a scale reads in a light theme and in a dark one. Given a `low` colour, the scale goes from it to `color` instead: the two are mixed in Oklab, where each step along looks as large as the next, and the least is drawn in `low` itself. A value under `min` is drawn as the least, and one over `max` as the most.
Bir hücre `color` ile çizilir; değeri ölçek boyunca ne kadar ilerideyse renkten o kadar çok alır: en küçük için birazını, en büyük için tamamını. Renk grafiğin durduğu zeminin üstünde durur; böylece ölçek açık temada da koyu temada da okunur. Bir `low` rengi verilirse ölçek bunun yerine ondan `color`'a gider: iki renk, her adımın bir öncekiyle aynı büyüklükte göründüğü Oklab'da karıştırılır ve en küçük, `low`'un kendisiyle çizilir. `min`'in altındaki değer en küçük gibi, `max`'in üstündeki en büyük gibi çizilir.

### bands

> Ranges of a colour and a name each, in place of the shades.
Tonların yerine, her birinin bir rengi ve bir adı olan aralıklar.

### color

> The colour of the most, or nil for the theme's first.
En büyüğün rengi; temanın ilk rengi için nil.

### low

> The colour of the least, or nil for a little of `color`.
En küçüğün rengi; `color`'ın birazı için nil.

### max

> The value the full colour stands for, or nil for the largest of the chart's values.
Rengin tamamının karşıladığı değer; grafiğin değerlerinin en büyüğü için nil.

### min

> The value the lightest shade stands for, or nil for the least of the chart's values.
En açık tonun karşıladığı değer; grafiğin değerlerinin en küçüğü için nil.

### steps

> How many shades the scale has, or nought for a shade of its own for every value.
Ölçeğin kaç tonu olduğu; her değerin kendi tonu olması için sıfır.

### min

> The value the lightest shade stands for. Left out, it is the least of the chart's values.
En açık tonun karşıladığı değer. Verilmezse grafiğin değerlerinin en küçüğüdür.

### max

> The value the full colour stands for. Left out, it is the largest of the chart's values.
Rengin tamamının karşıladığı değer. Verilmezse grafiğin değerlerinin en büyüğüdür.

### steps

> How many shades the scale has: with five, the scale is cut into five even ranges and every value of a range has that range's shade. Nought, every value has a shade of its own.
Ölçeğin kaç tonu olduğu: beşle ölçek beş eşit aralığa bölünür ve bir aralığın her değeri o aralığın tonunu alır. Sıfırsa her değerin kendi tonu vardır.

### color

> The colour of the most. Left out, it is the first of the theme's chart colours.
En büyüğün rengi. Verilmezse temanın grafik renklerinin ilkidir.

### low

> The colour of the least. Left out, the least is a little of `color` on what the chart stands on.
En küçüğün rengi. Verilmezse en küçük, grafiğin durduğu zeminin üstünde `color`'ın birazıdır.

### bands

> Ranges of a colour and a name each, in place of the shades: on target, watch, breach. A value has the colour of the last band whose `from` it reaches, and of the first where it reaches none, and the legend writes each band's name by its colour. Given bands, the scale's other five values say nothing.
Tonların yerine, her birinin bir rengi ve bir adı olan aralıklar: hedefte, izle, aşım. Bir değer, `from`'una eriştiği son bandın rengini, hiçbirine erişmiyorsa ilkinin rengini alır; lejant her bandın adını renginin yanına yazar. Bantlar verilince ölçeğin öteki beş değeri bir şey söylemez.

## PantrixChartColorBand

> A range of a `PantrixChartColorScale` cut into bands: the values from `from` up to the next band's, in one colour, called by one name in the legend. A band's colour is the caller's to choose for the light theme and the dark one, as a project's state is drawn: on target in the success role, watch in the warning role, breach in the danger role.
Bantlara bölünmüş bir `PantrixChartColorScale`'in bir aralığı: `from`'dan bir sonraki bandınkine kadar olan değerler, tek bir renkte ve lejantta tek bir adla. Bandın rengini açık tema ve koyu tema için çağıran seçer, bir projenin durumu çizilirken olduğu gibi: hedefte başarı rolünde, izle uyarı rolünde, aşım tehlike rolünde.

### color

> What a cell of the band is filled with.
Bandın bir hücresinin dolgusu.

### from

> The least value of the band.
Bandın en küçük değeri.

### name

> What the legend calls the band.
Lejantın banda verdiği ad.
