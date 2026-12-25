## PantrixWaterfallChart

> How an amount comes about: each bar starts where the one before it ended, up for what was added and down for what was taken away, with totals that stand on nought.
Bir miktarın nasıl oluştuğu: her çubuk bir öncekinin bittiği yerden başlar, eklenen için yukarı, götürülen için aşağı gider; toplamlar sıfırın üstünde durur.

> It is a `PantrixChart` of one `PantrixWaterfallSeries`, which says how the steps are counted and what a total is.
Tek bir `PantrixWaterfallSeries` taşıyan bir `PantrixChart`'tır; adımların nasıl sayıldığını ve toplamın ne olduğunu o seri söyler.

### color

> The colour of the totals, or nil for the theme's.
Toplamların rengi; temanınki için nil.

### connectors

> Whether a line leads from the end of each bar to the next.
Her çubuğun ucundan bir sonrakine bir çizgi gidip gitmediği.

### total

> Whether a row is a total, or nil for a chart that has none.
Bir satırın toplam olup olmadığı; toplamı olmayan bir grafik için nil.

### y

> What a row adds, or under nought what it takes away.
Bir satırın eklediği, sıfırın altındaysa götürdüğü.

## PantrixWaterfallSeries

> A series whose values are steps: each bar starts where the one before it ended, so that the chart shows how an amount comes about, what was added to it and what was taken from it on the way.
Değerleri adım olan bir seri: her çubuk bir öncekinin bittiği yerden başlar; böylece grafik bir miktarın nasıl oluştuğunu, yolda ona ne eklendiğini ve ondan ne götürüldüğünü gösterir.

> A row's value is what the row adds, and under nought what it takes away. A step that adds is drawn in the chart's `rising` colour and one that takes away in its `falling` colour, which a chart's `colors` say; a thin line leads from the end of each bar to where the next begins.
Bir satırın değeri satırın eklediğidir, sıfırın altındaysa götürdüğü. Ekleyen adım grafiğin `rising` renginde, götüren adım `falling` renginde çizilir; bu renkleri grafiğin `colors`'ı söyler. Her çubuğun ucundan bir sonrakinin başladığı yere ince bir çizgi gider.

> A row that `total` says is a total stands on nought and shows what the steps before it come to: its own value is not asked for. A total that does have a value is where the count starts again: an opening amount before the first step, or a count taken up again from a known figure. Totals are drawn in the series' own `color`.
`total`'ın toplam dediği satır sıfırın üstünde durur ve kendinden önceki adımların vardığı yeri gösterir: kendi değeri sorulmaz. Değeri olan bir toplam, sayımın yeniden başladığı yerdir: ilk adımdan önceki bir açılış tutarı ya da bilinen bir rakamdan yeniden alınan bir sayım. Toplamlar serinin kendi `color`'ında çizilir.

> A row with no value is a step of nothing, and has no bar. A waterfall does not stack, and its axis takes nought in.
Değeri olmayan satır hiçbir şey eklemeyen bir adımdır ve çubuğu yoktur. Bir şelale yığılmaz ve ekseni sıfırı içine alır.

> In the tooltip and to a screen reader a step is what it adds, with its sign, and a total what it comes to. A press is handed the step as the point's `value` and the level it starts from as its `from`.
Tooltip'te ve ekran okuyucuda bir adım eklediğiyle, işaretiyle; bir toplam vardığı yerle söylenir. Bir basış, noktanın `value`'sunda adımı, `from`'unda adımın başladığı seviyeyi alır.

### data

> The rows, in the order their steps are counted.
Satırlar, adımlarının sayıldığı sırayla.

### labels

> What each bar stands for written at its end, or nil for none.
Her çubuğun ucuna yazılan, çubuğun gösterdiği değer; yazılmaması için nil.

### total

> Whether a row is a total, or nil for a series that has none.
Bir satırın toplam olup olmadığı; toplamı olmayan bir seri için nil.

### y

> What a row adds, under nought what it takes away, or nil where it has no value. For a total, the amount the count starts again from, or nil for what the steps before it come to.
Bir satırın eklediği, sıfırın altındaysa götürdüğü; değeri yoksa nil. Bir toplam için, sayımın yeniden başladığı tutar; kendinden önceki adımların vardığı yer için nil.

### total

> Whether a row is a total. Nil, the series has none.
Bir satırın toplam olup olmadığı. Nil ise serinin toplamı yoktur.

### stack

> The steps of a waterfall stand on one another along the chart, and on nothing at a place.
Bir şelalenin adımları grafik boyunca birbirinin üstünde durur, bir yerde ise hiçbir şeyin üstünde durmaz.
