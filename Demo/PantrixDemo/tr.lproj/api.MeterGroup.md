## PantrixMeterGroup

> A meter group: several amounts of one whole, side by side on one bar. What a storage is filled with, how a budget is spent: the parts are read against each other and against what is left.
Bir ölçüm grubu: bir bütünün birkaç miktarı, tek bir çubukta yan yana. Bir depolamanın neyle dolduğu, bir bütçenin nasıl harcandığı: parçalar birbirine ve kalana göre okunur.

> The bar is as long as `max`. Each of the `items` takes as much of it as its value, one after the other from where lines start, in the theme's chart colour for its place unless it names its own; what no item takes shows the bar's track. What the items come to past `max` is cut off at the bar's end.
Çubuk `max` kadar uzundur. `items`'ın her biri çubuktan değeri kadar yer alır; satırın başından sırayla dizilirler ve her biri, kendi rengini söylemedikçe, yerine düşen tema grafik rengindedir. Hiçbir parçanın almadığı yer çubuğun izini gösterir. Parçaların toplamının `max`'i aşanı çubuğun ucunda kesilir.

> The `legend` writes each item's name with its value after it, beside a patch of its colour. It stands above the bar or under it: a legend at the start is above, and one at the end under. Its entries are no switches here: a meter group shows what it is given.
`legend` her parçanın adını, ardından değerini, renginin bir örneğinin yanında yazar. Çubuğun üstünde ya da altında durur: başta duran lejant üstte, sonda duran alttadır. Kayıtları burada anahtar değildir: bir ölçüm grubu kendisine verileni gösterir.

> To a screen reader the bar is a picture with its `accessibilityLabel`, and the legend's entries say the items. A group with no legend says the items with the bar. In a language read from the right the first item stands at the right.
Ekran okuyucu için çubuk `accessibilityLabel`'ıyla bir resimdir; parçaları lejantın kayıtları söyler. Lejantı olmayan grup parçaları çubukla birlikte söyler. Sağdan sola okunan dilde ilk parça sağda durur.

### accessibilityLabel

> What the bar measures, in a few words, for a screen reader.
Çubuğun neyi ölçtüğü, birkaç sözcükle, ekran okuyucu için.

### colors

> This group's own colours, in place of the theme's.
Bu grubun kendi renkleri, temanınkilerin yerine.

### export

> What lets the reader take the chart out of the app as a file, or nil for no such button. The legend stands under the bar in the file.
Okuyucunun grafiği uygulamanın dışına bir dosya olarak çıkarmasını sağlayan şey; böyle bir düğme olmaması için nil. Lejant dosyada çubuğun altında durur.

### format

> How a value is written in the legend. Left out, it is written as a number in the theme's language.
Bir değerin lejantta nasıl yazıldığı. Verilmezse temanın diliyle sayı olarak yazılır.

### items

> The amounts, in the order they lie on the bar. Their keys tell them apart.
Miktarlar, çubukta durdukları sırayla. Anahtarları onları birbirinden ayırır.

### legend

> Where the names of the items stand, above the bar or under it. Nil shows none.
Parçaların adlarının durduğu yer: çubuğun üstü ya da altı. Nil ise hiç gösterilmez.

### max

> How much the whole bar is: more than nought.
Çubuğun tamamının ne kadar olduğu: sıfırdan büyük.

### style

> This group's own changes to the theme's `PantrixChartStyle`.
Bu grubun, temanın `PantrixChartStyle`'ında yaptığı değişiklikler.

### tagKey

> The group's automation key: the group is `MeterGroup_<tagKey>`, and inside it are its bar `Bar` and the legend's entry of an item `Legend_<item's key>`.
Grubun otomasyon anahtarı: grup `MeterGroup_<tagKey>`, içinde de çubuğu `Bar` ve bir parçanın lejant kaydı `Legend_<item's key>` olur.

## PantrixMeterItem

> One of the amounts a meter group sets side by side on its bar.
Bir ölçüm grubunun çubuğunda yan yana koyduğu miktarlardan biri.

### color

> The colour the item is drawn in, or nil for the theme's chart colour of its place.
Parçanın çizildiği renk; yerine düşen tema grafik rengi için nil.

### key

> What tells the item from the others of its group.
Parçayı grubunun öteki parçalarından ayıran.

### name

> What the item is called.
Parçanın adı.

### pattern

> The texture the item is drawn with besides its colour, or nil for the group's way.
Parçanın, renginin yanı sıra çizildiği desen; gruba bırakmak için nil.

### value

> How much of the bar the item takes, or nil for none.
Parçanın çubuktan ne kadar yer aldığı; hiç almaması için nil.

### key

> What tells the item from the others of its group, and stays the same while its value changes. Written as a test tag's key is, in small letters and digits.
Parçayı grubunun öteki parçalarından ayıran ve değeri değişirken aynı kalan. Bir test etiketinin anahtarı gibi, küçük harflerle ve rakamlarla yazılır.

### value

> How much of the bar the item takes, counted in what the bar's `max` is counted in. An item whose value is no number, or is not over nought, takes none of it, and keeps its name in the legend.
Parçanın çubuktan ne kadar yer aldığı, çubuğun `max`'i neyle sayılıyorsa onunla. Değeri sayı olmayan ya da sıfırı aşmayan parça hiç yer almaz, lejanttaki adı durur.

### color

> The colour the item is drawn in. Left out, it is the theme's chart colour for its place among the items.
Parçanın çizildiği renk. Verilmezse parçalar arasındaki yerine düşen tema grafik rengidir.

### pattern

> The texture the item is drawn with besides its colour. Left out, none, and where the group's patterns are on (`PantrixChartStyle.patterns`), its turn by its place among the items: none for the first.
Parçanın, renginin yanı sıra çizildiği desen. Verilmezse desen yoktur; grubun desenleri açıksa (`PantrixChartStyle.patterns`) parçalar arasındaki yerine göre sırası gelen desendir: ilkinin deseni olmaz.

### name

> What the item is called, in the legend and to a screen reader.
Öğenin adı: lejantta ve ekran okuyucuya.
