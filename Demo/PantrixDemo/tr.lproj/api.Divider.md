## PantrixDivider

> A line that separates content, across its container or down it.
İçeriği ayıran bir çizgi, bulunduğu yerde enine ya da boyuna.

> Given no colour, the line is the theme's `divider` on the theme's own grounds. On a fill, where that line would not read, it is a share of the colour that is written there. A line without a label is decoration, and a screen reader passes it by.
Renk verilmeyen çizgi, temanın kendi zeminlerinde temanın `divider`'ıdır. O çizginin okunmayacağı bir dolgunun üstünde, orada yazılan rengin bir payıdır. Etiketsiz bir çizgi süstür ve ekran okuyucu üstünde durmadan geçer.

### align

> Where the label sits along the line.
Etiketin çizgi boyunca nerede durduğu.

### color

> The line's colour, or nil for the theme's.
Çizginin rengi; temanınki için nil.

### dash

> How the line is broken into dashes, or nil for a solid one.
Çizginin kesiklere nasıl bölündüğü; düz bir çizgi için nil.

### label

> What stands on a horizontal line, `or`, or nil for a line alone.
Yatay bir çizginin üstünde duran, `or` gibi; yalnızca çizgi için nil.

### orientation

> Which way the line runs.
Çizginin hangi yönde uzandığı.

### startIndent

> The gap before a horizontal line without a label, or over a vertical one.
Etiketsiz yatay bir çizginin önündeki ya da dikey bir çizginin üstündeki boşluk.

### thickness

> How thick the line is.
Çizginin ne kadar kalın olduğu.

## PantrixHorizontalDivider

> A line as wide as its container, alone or with a label on it.
Bulunduğu yer kadar geniş bir çizgi, tek başına ya da üstünde bir etiketle.

### label

> What stands on the line, or nil for a line alone.
Çizginin üstünde duran; yalnızca çizgi için nil.

### startIndent

> The gap before a line without a label.
Etiketsiz bir çizginin önündeki boşluk.

## PantrixVerticalDivider

> A line as tall as its container.
Bulunduğu yer kadar yüksek bir çizgi.

### startIndent

> The gap over the line.
Çizginin üstündeki boşluk.

## PantrixDividerOrientation

> Which way a `PantrixDivider` runs.
Bir `PantrixDivider`'ın hangi yönde uzandığı.

### horizontal

> Across its container.
Bulunduğu yerde enine.

### vertical

> Down its container.
Bulunduğu yerde boyuna.

## PantrixDividerAlign

> Where a horizontal divider's label sits along the line. At the start or the end, a short stretch of line stays on the label's side.
Yatay bir çizginin etiketinin çizgi boyunca nerede durduğu. Başta ya da sonda, etiketin o yanında kısa bir çizgi parçası kalır.

### start

> Near the start of the line: the left, and the right in a language read from the right.
Çizginin başına yakın: solda, sağdan okunan bir dilde sağda.

### center

> In the middle of the line.
Çizginin ortasında.

### end

> Near the end of the line.
Çizginin sonuna yakın.

## PantrixDividerDash

> How a line is broken into dashes: a length of line, then a length of nothing, from the line's start, as a form's actions or a list's rows are set apart by a dashed rule: `PantrixDivider(dash: PantrixDividerDash(3))`.
Bir çizginin kesiklere nasıl bölündüğü: çizginin başından başlayarak bir parça çizgi, sonra bir parça boşluk; bir formun eylemlerinin ya da bir listenin satırlarının kesikli bir çizgiyle ayrılması gibi: `PantrixDivider(dash: PantrixDividerDash(3))`.

> The dashes start at the line's start, which is its right in a language read from the right, and the last one is cut where the line ends. Neither length follows the density: a dash is a mark, not air.
Kesikler çizginin başından başlar, sağdan okunan bir dilde bu sağıdır; sonuncusu çizginin bittiği yerde kesilir. İki uzunluk da yoğunluğu izlemez: bir kesik hava değil, işarettir.

### dash

> How long each dash is.
Her kesiğin ne kadar uzun olduğu.

### gap

> How long the room after each dash is: as long as the dash unless given.
Her kesiğin ardındaki boşluğun ne kadar uzun olduğu: verilmezse kesik kadar.

> How long the room after each dash is.
Her kesiğin ardındaki boşluğun ne kadar uzun olduğu.
