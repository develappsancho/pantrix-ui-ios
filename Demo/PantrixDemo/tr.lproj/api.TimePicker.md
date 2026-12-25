## PantrixTimePicker

> A time of day to choose from columns: the hours, the minutes, and by a clock of twelve hours the half of the day, each a column of five rows that scrolls through the rest, the chosen value filled in the middle of it.
Sütunlardan seçilen bir saat: saatler, dakikalar ve 12 saatlik bir saatte günün yarısı; her biri beş satırlık, kalanı kayarak gelen bir sütundur, seçili değer ortasında dolguludur.

> The picker is the choice itself, and stands where it is put: in the page, or in a popover, a dialog or a sheet that a button opens. It paints no ground of its own. A press on a value chooses the whole time it makes, the other columns kept as they are. With nothing chosen, an hour comes with its first minute, and a minute with the first hour the picker takes.
Seçici seçimin kendisidir ve konduğu yerde durur: sayfada ya da bir düğmenin açtığı bir popover, dialog ya da sheet içinde. Kendi zeminini boyamaz. Bir değere basmak onun oluşturduğu bütün saati seçer, öteki sütunlar olduğu gibi kalır. Hiçbir şey seçili değilken bir saat ilk dakikasıyla, bir dakika seçicinin aldığı ilk saatle gelir.

> The values it cannot take are drawn faint and cannot be pressed: the minutes before `minTime` and after `maxTime`, and the hours none of whose minutes are between them. With nothing chosen, each column is shown from the first value it takes. A keyboard walks each column with the arrows, and types its values.
Alamadığı değerler soluk çizilir ve basılamaz: `minTime`'dan önceki ve `maxTime`'dan sonraki dakikalar ve hiçbir dakikası arada kalmayan saatler. Hiçbir şey seçili değilken her sütun aldığı ilk değerden başlayarak gösterilir. Bir klavye her sütunu oklarla gezer ve değerlerini yazar.

### colors

> The picker's own colours, in place of the theme's.
Seçicinin kendi renkleri, temanınkilerin yerine.

### is24Hour

> Whether the hours are counted by twenty-four, in two columns, or by twelve, with a third column of the half of the day.
Saatlerin iki sütunda yirmi dörde kadar mı, yoksa günün yarısının üçüncü bir sütunuyla on ikiye kadar mı sayıldığı.

### maxTime

> The last time that can be chosen, or nil for none so late. Where it comes before `minTime` the times run past midnight, a night's, and by a clock of 24 hours the column of the hours starts at `minTime`'s: 22, 23, 00.
Seçilebilen son saat ya da öyle geç bir sınır yoksa nil. `minTime`'dan önceyse saatler gece yarısını geçer, bir gecenin saatleri gibi, 24 saatlik düzende saat sütunu da `minTime`'ınkinden başlar: 22, 23, 00.

### minTime

> The first time that can be chosen, or nil for none so early.
Seçilebilen ilk saat ya da öyle erken bir sınır yoksa nil.

### minuteStep

> How far apart the minutes in their column are, 1 to 60. A chosen minute between them is shown all the same.
Sütunlarındaki dakikaların arası, 1 ile 60 arasında. Aralarına düşen seçili bir dakika yine de gösterilir.

### selected

> The chosen time, or nil while none is. Its seconds are kept in every time a press makes of it.
Seçili saat ya da hiçbiri seçili değilken nil. Saniyesi, bir basışın ondan oluşturduğu her saatte korunur.

### style

> This picker's own changes to the theme's `PantrixTimePickerStyle`.
Bu seçicinin, temanın `PantrixTimePickerStyle`'ında yaptığı değişiklikler.

### tagKey

> The picker's automation key: it is `TimePicker_<tagKey>`, and its values are `TimePicker_<tagKey>.Hour_14`, `.Minute_30` and `.Period_pm`. Without one they have no tag.
Seçicinin otomasyon anahtarı: seçici `TimePicker_<tagKey>`, değerleri `TimePicker_<tagKey>.Hour_14`, `.Minute_30` ve `.Period_pm` adını alır. Anahtar verilmezse etiketleri yoktur.

## PantrixTimePickerStyle

> `PantrixTimePicker`'s geometry: the room of a value in a column, the pill a chosen value is drawn in, how wide a column is, and the room around the columns.
`PantrixTimePicker`'ın geometrisi: bir değerin sütundaki yeri, seçili bir değerin çizildiği hap, bir sütunun genişliği ve sütunların çevresindeki boşluk.

> A value's room is as wide as its column and as tall as a row, and the rows touch: a press anywhere in the room is the value's. A column shows five rows and scrolls through the rest.
Bir değerin yeri sütunu kadar geniş, bir satır kadar yüksektir ve satırlar birbirine değer: yerin herhangi bir noktasına basmak o değerindir. Bir sütun beş satır gösterir, kalanı kayarak gelir.

> A style that sets what it is given of `cellSize`, `markHeight`, `columnWidth`, `padding` and `gap`.
Şunlardan verilenleri belirleyen bir stil: `cellSize`, `markHeight`, `columnWidth`, `padding` ve `gap`.

### cellSize

> The height of a value's room: a row.
Bir değerin yerinin yüksekliği: bir satır.

### markHeight

> The height of the pill a chosen value and the value under a pointer are drawn in, in the middle of its room. It is most of the column wide.
Seçili değerin ve imlecin altındaki değerin çizildiği, yerinin ortasındaki hapın yüksekliği. Hap, sütunun genişliğinin çoğunu kaplar.

### columnWidth

> The width of a column of values.
Bir değer sütununun genişliği.

### padding

> The room between the picker's edge and its columns.
Seçicinin kenarı ile sütunları arasındaki boşluk.

### gap

> The room between the columns' names and their values.
Sütunların adları ile değerleri arasındaki boşluk.

### scaled

> The room around the columns and the gap under their names follow the density. A row does not, as a touch target does not.
Sütunların çevresindeki boşluk ve adlarının altındaki ara yoğunluğa uyar. Bir satır, bir dokunma hedefi gibi, uymaz.

## PantrixTimePickerColors

> What a `PantrixTimePicker` is painted with, for one that does not take the theme's colours: a colour that is set is used, and one that is left out stays the theme's.
Temanın renklerini almayan bir `PantrixTimePicker`'ın boyandığı renkler: verilen renk kullanılır, verilmeyen temanınki kalır.

> A `selectedContainer` that is one of the theme's role colours brings the colour the theme pairs with it for the chosen value's number, unless `selectedContent` is given too. The picker paints no ground of its own.
Temanın rol renklerinden biri olan bir `selectedContainer`, `selectedContent` de verilmedikçe seçili değerin sayısı için temanın onunla eşlediği rengi getirir. Seçici kendi zeminini boyamaz.

> Colours that set what they are given of `content`, `heading`, `selectedContainer`, `selectedContent`, `hover` and `disabled`.
`content`, `heading`, `selectedContainer`, `selectedContent`, `hover` ve `disabled`'dan verilenleri belirleyen renkler.

### content

> The values' numbers and the mark between the hours and the minutes: the theme's `textPrimary`.
Değerlerin sayıları ve saatlerle dakikalar arasındaki işaret: temanın `textPrimary` rengi.

### heading

> The columns' names over them: the theme's `textSecondary`.
Sütunların üstündeki adları: temanın `textSecondary` rengi.

### selectedContainer

> The pill of a chosen value: the primary role's `color`.
Seçili bir değerin hapı: primary rolünün `color` rengi.

### hover

> The pill under a pointer: a share of `content`.
İmlecin altındaki hap: `content`'in bir payı.

### disabled

> The values that cannot be chosen, and everything of a picker that takes no choice: the theme's `textDisabled`.
Seçilemeyen değerler ve seçim almayan bir seçicinin her şeyi: temanın `textDisabled` rengi.

## PantrixTime

> A time by the clock on the wall, with no day and no time zone: an alarm, an opening hour.
Duvardaki saate göre, günü ve saat dilimi olmayan bir saat: bir alarm, bir açılış saati.

### hour

> The hour, 0 to 23.
Saat, 0 ile 23 arasında.

### minute

> The minute, 0 to 59.
Dakika, 0 ile 59 arasında.

### second

> The second, 0 to 59.
Saniye, 0 ile 59 arasında.

> The time a number of seconds after midnight.
Gece yarısından belli bir sayıda saniye sonraki saat.

### secondOfDay

> The number of seconds, 0 to 86399.
Saniye sayısı, 0 ile 86399 arasında.

> The time a clock on the wall shows at a moment.
Duvardaki bir saatin bir anda gösterdiği saat.

### offset

> How far the clock is ahead of UTC then, in seconds: the device's own unless given.
Saatin o sırada UTC'den kaç saniye ileride olduğu: verilmezse cihazınki.

### now

> The time now, by the device's own clock.
Cihazın kendi saatine göre şu anki saat.

### parse

> The time an ISO 8601 text writes, `14:05` or `14:05:30`, or nil for a text that writes none.
Bir ISO 8601 metninin yazdığı saat, `14:05` ya da `14:05:30`, ya da saat yazmayan bir metin için nil.

### secondOfDay

> How many seconds the time is after midnight.
Saatin gece yarısından kaç saniye sonra olduğu.

### description

> The time as ISO 8601 writes it: `14:05`, with its second only where it has one.
ISO 8601'in yazdığı biçimde saat: `14:05`, saniyesi yalnızca varsa.
