## PantrixFunnelChart

> A funnel: the stages of something that fewer and fewer get through, one under another, each as wide as the number that reached it. It shows where the others were lost: the visitors who signed up, the sign-ups who tried, the trials who paid.
Bir huni: gittikçe daha azının geçtiği bir yolun aşamaları, alt alta, her biri ona ulaşanların sayısı kadar geniş. Ötekilerin nerede kaybedildiğini gösterir: ziyaret edenlerden üye olanlar, üye olanlardan deneyenler, deneyenlerden ödeyenler.

> The chart is given its `stages`, in the order they follow one another. The largest is as wide as the chart, and each narrows down to the width of the one after it, so that the stages make one funnel; the last keeps its width. A stage that is larger than the one before it widens instead: the funnel draws what it is given. Drawn as `bars`, each stage is a bar as wide as it counts for, and drawn as `steps` each bar stands on the chart's edge. A funnel whose `orientation` is horizontal lays its stages side by side from where lines start, each as tall as it counts for. Drawn as bars, a funnel given a `loss` shows what each stage lost against the one before it.
Grafiğe `stages`, birbirini izledikleri sırayla verilir. En büyüğü grafik kadar geniştir ve her biri kendinden sonrakinin genişliğine doğru daralır, böylece aşamalar tek bir huni oluşturur; sonuncusu genişliğini korur. Kendinden öncekinden büyük olan aşama daralmaz, genişler: huni kendisine verileni çizer. `bars` olarak çizilince her aşama değeri kadar geniş bir çubuktur, `steps` olarak çizilince her çubuk grafiğin kenarına oturur. `orientation`'ı yatay olan huni aşamalarını satırların başladığı yandan yan yana dizer, her biri değeri kadar yüksektir. Çubuklarla çizilen ve `loss` verilen huni, her aşamanın bir öncekine göre kaybettiğini gösterir.

> `stageHead` and `stageFoot` put what the caller has of a stage at its two ends, outside the chart's plot: over and under its column where the stages stand side by side, as a step's reach over it and its number and name under it, and before and after its row where they go down. The plot gives them the room they ask for. They are not in the chart's file, and a screen reader reads them where they stand, before and after the stages.
`stageHead` ve `stageFoot`, çağıranın bir aşamaya ait parçasını aşamanın iki ucuna, grafiğin çizim alanının dışına koyar: aşamalar yan yanayken sütununun üstüne ve altına, bir adıma ulaşanları üstüne, numarasını ve adını altına yazar gibi; alt alta dururken satırının önüne ve arkasına. Çizim alanı onlara istedikleri yeri verir. Grafiğin dosyasında yer almazlar; ekran okuyucu onları durdukları yerde, aşamalardan önce ve sonra okur.

> A stage has its name and its value written in it, the value with its shares after it as `rate` says, in the one of black and white that reads better on its colour. A stage too small for them has them beside it, or under it in a horizontal funnel; where they have room in none of these places its name is written by itself, and a stage with no room for that has nothing. The `tooltip` and a screen reader always have both.
Aşamanın adı ve değeri içine yazılır, değerin ardında `rate`'in söylediği paylarıyla; renginin üstünde daha iyi okunan siyah ya da beyazla. Bunlara dar gelen aşamada yanına, yatay bir hunide altına yazılırlar; bu yerlerin hiçbirine sığmazlarsa aşamanın adı tek başına yazılır, ona da yeri olmayan aşamaya hiçbir şey yazılmaz. `tooltip` ve ekran okuyucu her zaman ikisini de söyler.

> A pointer over a stage's row points at it; a finger does by a tap, and a tap on the stage it points at lets go of it. With the keyboard the chart is one stop: the arrows go from stage to stage, up and down, or right and left in a horizontal funnel; Home and End go to the first and the last, and Escape lets go. The stage is ringed. A press, Return or the space bar on it calls `onSelect`.
Bir aşamanın satırının üstündeki imleç onu gösterir; parmak dokunarak gösterir, gösterdiği aşamaya yeniden dokununca onu bırakır. Klavyede grafik tek bir duraktır: oklar aşamadan aşamaya gider, yukarı ve aşağı, yatay bir hunide sağa ve sola; Home ve End ilkine ve sonuncusuna gider, Escape bırakır. Aşama halkalanır. Üstünde bir basış, Return ya da boşluk tuşu `onSelect`'i çağırır.

> To a screen reader the chart is its `accessibilityLabel`, then each stage with its name, its value and its shares, in their order. The chart fills the room it is given, and in a page that scrolls is as tall as the chart's style says.
Ekran okuyucu için grafik önce `accessibilityLabel`'ıdır, sonra sırasıyla her aşama: adı, değeri ve paylarıyla. Grafik kendisine verilen yeri doldurur; kayan bir sayfada grafiğin stilinin söylediği kadar yüksektir.

### accessibilityLabel

> What the chart shows, in a few words, for a screen reader. Left out, the chart is announced by the names of its stages.
Grafiğin ne gösterdiği, birkaç sözcükle, ekran okuyucu için. Verilmezse grafik, aşamalarının adlarıyla duyurulur.

### labels

> What is written at the stages: each stage's name and its value, written as `format` says or in the theme's language where it says nothing, with its shares. Nil writes nothing at them.
Aşamalara ne yazıldığı: her aşamanın adı ve paylarıyla değeri; `format`'ın söylediği gibi ya da o bir şey söylemiyorsa temanın diliyle yazılır. Nil verilirse aşamalara hiçbir şey yazılmaz.

### loss

> How a funnel drawn as bars shows what each stage lost against the one before it, or nil for nothing.
Çubuklarla çizilen bir huninin, her aşamanın bir öncekine göre kaybettiğini nasıl gösterdiği; hiçbir şey göstermemesi için nil.

### onSelect

> Called with the stage that is pressed: its key is its `series` and its `x`, its name its `name` and its `label`, and its `text` its value with its shares after it.
Basılan aşamayla çağrılır: anahtarı `series`'inde ve `x`'inde, adı `name`'inde ve `label`'ında, değeri de ardında paylarıyla `text`'indedir.

### orientation

> Which way the stages follow one another: down the chart, one under another, or across it, side by side from where lines start.
Aşamaların birbirini hangi yönde izlediği: grafik boyunca aşağı, alt alta; ya da enine, satırların başladığı yandan yan yana.

### rate

> Which shares a stage's value is written with: of the first stage, of the stage before it, or both. At a stage they stand in brackets after the value; to a tooltip and a screen reader one of the stage before it, and each of two, says which it is.
Bir aşamanın değerinin hangi paylarla yazıldığı: ilk aşamaya göre, bir önceki aşamaya göre ya da ikisi. Aşamada değerin ardında, ayraç içinde dururlar; tooltip'te ve ekran okuyucuda bir öncekine göre olan pay, ikisi birlikteyken de her biri, neye göre olduğunu söyler.

### shape

> How the stages are drawn: as one funnel, or as bars.
Aşamaların nasıl çizildiği: tek bir huni olarak ya da çubuklar olarak.

### stageFoot

> What stands at a stage's end, outside the plot: under its column, or after its row.
Bir aşamanın sonunda, çizim alanının dışında duran: sütununun altında ya da satırının arkasında.

### stageHead

> What stands at a stage's start, outside the plot: over its column where the stages stand side by side, and before its row, in its middle, where they go down.
Bir aşamanın başında, çizim alanının dışında duran: aşamalar yan yanayken sütununun üstünde; alt alta dururken satırının önünde, ortasında.

### stages

> The stages, in the order they follow one another. Their keys tell them apart.
Aşamalar, birbirini izledikleri sırayla. Anahtarları onları birbirinden ayırır.

### state

> What the reader points at: the chart's own where none is given. A stage is pointed at by a selection whose `x` is its key.
Okuyucunun gösterdiği yer; verilmezse grafiğin kendisininki. Bir aşama, `x`'i onun anahtarı olan bir seçimle gösterilir.

### style

> This chart's own changes to the theme's `PantrixChartStyle`. Two stages are a `sliceGap` apart.
Bu grafiğin, temanın `PantrixChartStyle`'ında yaptığı değişiklikler. İki aşamanın arası `sliceGap` kadardır.

### tagKey

> The chart's automation key: the chart is `Funnel_<tagKey>`, and inside it are its stages together `Plot`, a stage `Stage_<number>`, counted from one, and the tooltip `Tooltip`.
Grafiğin otomasyon anahtarı: grafik `Funnel_<tagKey>` olur; içinde aşamaların tamamı `Plot`, bir aşama, birden sayılarak `Stage_<number>`, tooltip `Tooltip` olur.

### tooltip

> What is shown for the stage that is pointed at: its name and its value with its shares. With both shares each has a row of its own under the stage's, which a tooltip of the caller's own is handed as a point of the stage named by the share, with the share as its value and no text. `shared` and `crosshair` are not read. Nil shows none.
Gösterilen aşama için ne yazıldığı: adı ve paylarıyla değeri. İki pay birden yazılıyorsa her biri aşamanınkinin altında kendi satırında durur; çağıranın kendi tooltip'ine bu satırlar aşamanın birer noktası olarak verilir: adı pay, değeri o pay, metni yok. `shared` ve `crosshair` okunmaz. Nil verilirse tooltip gösterilmez.

## PantrixFunnelStage

> One stage of a funnel: a step of what is followed, and how many reached it.
Bir huninin bir aşaması: izlenen yolun bir adımı ve ona kaç kişinin ulaştığı.

### color

> The colour the stage is drawn in, or nil for the theme's chart colour of its place.
Aşamanın çizildiği renk; temanın grafik renklerinden sırasına düşen için nil.

### key

> What tells the stage from the others of its funnel.
Aşamayı hunisinin ötekilerinden ayıran şey.

### name

> What the stage is called.
Aşamanın adı.

### pattern

> The texture the stage is drawn with besides its colour, or nil for the chart's way.
Aşamanın renginin yanında çizildiği desen; grafiğin seçtiği için nil.

### value

> How many reached the stage.
Aşamaya kaç kişinin ulaştığı.

### key

> What tells the stage from the others of its funnel, and stays the same while its value changes: what a selection names, and what an event reports. Written as a test tag's key is, in small letters and digits.
Aşamayı hunisinin ötekilerinden ayıran ve değeri değişirken aynı kalan şey: bir seçimin söylediği, bir olayın bildirdiği anahtar. Bir test etiketinin anahtarı gibi, küçük harflerle ve rakamlarla yazılır.

### value

> How many reached the stage. One that is no number, has no end or is under nought counts for nothing.
Aşamaya kaç kişinin ulaştığı. Sayı olmayan, sonsuz olan ya da sıfırın altında kalan bir değer hiçbir şey saymaz.

### color

> The colour the stage is drawn in. Left out, it is the theme's chart colour for its place among the stages.
Aşamanın çizildiği renk. Verilmezse temanın grafik renklerinden aşamalar arasındaki sırasına düşendir.

### pattern

> The texture the stage is drawn with besides its colour. Left out, none, and where the chart's patterns are on (`PantrixChartStyle.patterns`), its turn by its place among the stages: none for the first.
Aşamanın renginin yanında çizildiği desen. Verilmezse deseni yoktur; grafiğin desenleri açıksa (`PantrixChartStyle.patterns`) aşamalar arasındaki sırasına düşeni alır: ilkinin deseni yoktur.

### name

> What the stage is called: at the stage, in the tooltip and to a screen reader.
Aşamanın adı: aşamanın üstünde, tooltip'te ve ekran okuyucuya.

## PantrixFunnelShape

> How the stages of a funnel are drawn.
Bir huninin aşamalarının nasıl çizildiği.

### funnel

> As one funnel: each stage narrows or widens to the size of the stage after it.
Tek bir huni olarak: her aşama kendinden sonrakinin büyüklüğüne doğru daralır ya da genişler.

### bars

> As bars, each as large as it counts for all along its row, in the middle of the chart across it.
Çubuklar olarak: her biri satırı boyunca hep değeri kadar büyük, grafiğin enine ortasında.

### steps

> As bars standing on one edge of the chart, each as large as it counts for: on its bottom where the stages stand side by side, and at the edge where lines start where they go down. A product's funnel is read so, each step as tall as its share of those who entered, what it lost since the step before over it (`PantrixFunnelLoss`).
Grafiğin bir kenarına oturan çubuklar olarak, her biri değeri kadar büyük: aşamalar yan yanayken grafiğin altına, alt alta dururken satırların başladığı kenara. Bir ürünün hunisi böyle okunur: her adım girenlerden aldığı pay kadar yüksektir, bir önceki adımdan beri kaybettiği de üstündedir (`PantrixFunnelLoss`).

## PantrixFunnelRate

> Which shares a stage's value is written with in a funnel.
Bir hunide bir aşamanın değerinin hangi paylarla yazıldığı.

### first

> Of the first stage: how much of all that was followed reached it.
İlk aşamaya göre: izlenenlerin tamamından ne kadarının bu aşamaya ulaştığı.

### previous

> Of the stage before it: how much of those that reached that one went on to it. The first stage has none.
Bir önceki aşamaya göre: ona ulaşanların ne kadarının bu aşamaya geçtiği. İlk aşamanın böyle bir payı yoktur.

### both

> Of the first stage and of the stage before it.
İlk aşamaya göre ve bir önceki aşamaya göre.

## PantrixFunnelLoss

> How a funnel drawn as bars shows what a stage lost against the stage before it: a box as large as that stage, behind the stage's own bar, so that what the bar does not cover is those who did not go on. In a chart of `steps` it stands over the bar, and in one of `bars` on both of its sides. A funnel drawn as one funnel narrows by itself and draws no box. The first stage has none before it, and a stage larger than the one before it lost nothing.
Çubuklarla çizilen bir huninin, bir aşamanın bir önceki aşamaya göre kaybettiğini nasıl gösterdiği: aşamanın kendi çubuğunun arkasında, önceki aşama kadar büyük bir kutu; çubuğun örtmediği, devam etmeyenlerdir. `steps` ile çizilen grafikte çubuğun üstünde, `bars` ile çizilende iki yanında durur. Tek bir huni olarak çizilen huni kendiliğinden daralır ve kutu çizmez. İlk aşamanın öncesi yoktur; kendinden öncekinden büyük bir aşama da hiçbir şey kaybetmemiştir.

### border

> The colour of the box's edge, or nil for the danger role's colour.
Kutunun kenarının rengi; tehlike rolünün rengi için nil.

### color

> What the box is filled with, or nil for the danger role's soft fill.
Kutunun dolgusu; tehlike rolünün soluk dolgusu için nil.

### countColor

> The colour the count is written in, or nil for the chart's label colour.
Sayının yazıldığı renk; grafiğin etiket rengi için nil.

### countWeight

> The weight the count is written in, or nil for the chart's type's own.
Sayının yazıldığı kalınlık; grafiğin yazısının kendi kalınlığı için nil.

### dash

> How the edge is broken into dashes, or nil for a solid edge.
Kenarın kesiklere nasıl bölündüğü; kesiksiz bir kenar için nil.

### format

> How the count is written, or nil for the stages' way.
Sayının nasıl yazıldığı; aşamaların yazımı için nil.

### writesCount

> Whether how many were lost is written in the box, where it has room.
Kaç kişinin kaybedildiğinin, yeri varsa kutuya yazılıp yazılmadığı.

### color

> What the box is filled with, or nil for the danger role's soft fill, its container.
Kutunun dolgusu; tehlike rolünün soluk dolgusu, yani container'ı için nil.

### border

> The colour of the box's edge, or nil for the danger role's colour. `Color.clear` draws no edge.
Kutunun kenarının rengi; tehlike rolünün rengi için nil. `Color.clear` kenar çizmez.

### writesCount

> Whether how many were lost is written in the box, where the part the bar leaves of it has room for it. The tooltip and a screen reader do not say it: it is the difference of two values they say.
Kaç kişinin kaybedildiğinin, kutunun çubuktan kalan kısmında yeri varsa kutuya yazılıp yazılmadığı. Tooltip ve ekran okuyucu bunu söylemez: söyledikleri iki değerin farkıdır.

### format

> How the count is written, given how many were lost: short and signed, as a product's funnel writes a drop. Left out, as the stages' values are written, or in the theme's language where the stages write none.
Sayının nasıl yazıldığı; kaç kişinin kaybedildiği ona verilir: bir ürünün hunisinin bir düşüşü yazdığı gibi kısa ve işaretli. Verilmezse aşamaların değerleri gibi, aşamalara değer yazılmıyorsa temanın diliyle yazılır.
