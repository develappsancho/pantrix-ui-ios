## PantrixDatePicker

> A calendar to choose a day or a stretch of days from, a month at a time: the month's title between the arrows that turn it, the days of the week over its columns, and its days.
Ay ay gezilen, bir gün ya da bir gün aralığı seçilen bir takvim: ayı çeviren okların arasında ayın başlığı, sütunlarının üstünde haftanın günleri ve ayın günleri.

> The calendar is the choice itself, and stands where it is put: in the page, or in a popover, a dialog or a sheet that a button opens. It paints no ground of its own. The month on show starts at the chosen day's, or today's, and goes to the chosen day's when one is chosen elsewhere.
Takvim seçimin kendisidir ve konduğu yerde durur: sayfada ya da bir düğmenin açtığı bir popover, dialog ya da sheet içinde. Kendi zeminini boyamaz. Gösterilen ay seçili günün, yoksa bugünün ayından başlar ve başka bir yerde bir gün seçilince onun ayına geçer.

> The days it cannot take are drawn faint and cannot be chosen: those before `minDate` and after `maxDate`, which the arrows do not turn to either, and those between that `isDateEnabled` leaves out. Pressing the title shows the years in place of the days.
Alamadığı günler soluk çizilir ve seçilemez: `minDate`'ten önceki ve `maxDate`'ten sonraki günler, oklar oralara da çevirmez, ve aradakilerden `isDateEnabled`'ın dışarıda bıraktıkları. Başlığa basmak günlerin yerine yılları gösterir.

> It is as wide as its place, up to `PantrixDatePickerStyle.maxCellWidth` a column. `.fixedSize(horizontal: true, vertical: false)` keeps it to its own width. A keyboard walks it as calendars are: the arrows a day or a week, Page Up and Page Down a month, with Shift a year, Home and End the week's first and last day.
Sütun başına `PantrixDatePickerStyle.maxCellWidth`'e kadar, bulunduğu yer kadar geniştir. `.fixedSize(horizontal: true, vertical: false)` onu kendi genişliğinde tutar. Bir klavye onu takvimler gibi gezer: oklar bir gün ya da bir hafta, Page Up ve Page Down bir ay, Shift ile bir yıl, Home ve End haftanın ilk ve son günü.

> Makes a calendar that chooses a day.
Bir gün seçtiren bir takvim oluşturur.

### colors

> The calendar's own colours, in place of the theme's.
Takvimin kendi renkleri, temanınkilerin yerine.

### firstDayOfWeek

> The day the weeks start on, 1 for Monday to 7 for Sunday: the language's unless given.
Haftaların başladığı gün, Pazartesi için 1'den Pazar için 7'ye: verilmezse dilinki.

### isDateEnabled

> Whether a day between them can be chosen, or nil where every one can.
Aradaki bir günün seçilip seçilemeyeceği ya da hepsi seçilebiliyorsa nil.

### maxDate

> The last day that can be chosen, or nil for none so late.
Seçilebilen son gün ya da öyle geç bir sınır yoksa nil.

### minDate

> The first day that can be chosen, or nil for none so early. Not after `maxDate`.
Seçilebilen ilk gün ya da öyle erken bir sınır yoksa nil. `maxDate`'ten sonra olamaz.

### selected

> The chosen day, or nil while none is.
Seçili gün ya da hiçbiri seçili değilken nil.

### style

> This calendar's own changes to the theme's `PantrixDatePickerStyle`.
Bu takvimin, temanın `PantrixDatePickerStyle`'ında yaptığı değişiklikler.

### tagKey

> The calendar's automation key: it is `DatePicker_<tagKey>`, and its days are `DatePicker_<tagKey>.Day_2026_10_17`. Without one they have no tag.
Takvimin otomasyon anahtarı: takvim `DatePicker_<tagKey>`, günleri `DatePicker_<tagKey>.Day_2026_10_17` adını alır. Anahtar verilmezse etiketleri yoktur.

### today

> The day marked as today: the one the screen's clock shows unless given, which turns at midnight.
Bugün olarak işaretlenen gün: verilmezse ekranın saatinin gösterdiği, gece yarısı dönen gün.

> Makes a calendar that chooses a stretch of days: a stay, a leave, the days a report is of.
Bir gün aralığı seçtiren bir takvim oluşturur: bir konaklama, bir izin, bir raporun kapsadığı günler.

> The first press chooses the first day of the stretch and the second the last, or the first again for a stretch of one day. One before the first day starts the stretch again from there. A stretch may run over days that cannot be chosen; its first and its last are ones that can.
İlk basış aralığın ilk gününü, ikincisi son gününü, tek günlük bir aralık için yine ilkini seçer. İlk günden önceki bir güne basmak aralığı oradan yeniden başlatır. Bir aralık seçilemeyen günlerin üstünden geçebilir; ilk ve son günü seçilebilen günlerdir.

### isDateEnabled

> Whether a day between them can be the first or the last of a stretch, or nil where every one can.
Aradaki bir günün bir aralığın ilk ya da son günü olup olamayacağı ya da hepsi olabiliyorsa nil.

### selectedRange

> The chosen stretch, or nil while none is. It is set once both of its days are chosen.
Seçili aralık ya da hiçbiri seçili değilken nil. İki günü de seçilince belirlenir.

### tagKey

> The calendar's automation key, as for one that chooses a day.
Takvimin otomasyon anahtarı, bir gün seçtirendeki gibi.

### today

> The day marked as today: the one the screen's clock shows unless given.
Bugün olarak işaretlenen gün: verilmezse ekranın saatinin gösterdiği gün.

## PantrixDatePickerStyle

> `PantrixDatePicker`'s geometry: the room of a day, the round mark a chosen day is drawn in, and the room around the month.
`PantrixDatePicker`'ın geometrisi: bir günün yeri, seçili bir günün çizildiği yuvarlak işaret ve ayın çevresindeki boşluk.

> A day's room is as wide as a column of the week and as tall as a row of it, and the days touch: a press anywhere in the room is the day's. A place too narrow for the month makes every day's room narrower, and its mark with it. One that is wider makes the columns wider, up to `maxCellWidth`; the rows and the marks keep their size.
Bir günün yeri haftanın bir sütunu kadar geniş, bir satırı kadar yüksektir ve günler birbirine değer: yerin herhangi bir noktasına basmak o günündür. Aya dar gelen bir yer her günün yerini, onunla birlikte işaretini de daraltır. Daha geniş bir yer sütunları `maxCellWidth`'e kadar genişletir; satırlar ve işaretler boyutlarını korur.

> A style that sets what it is given of `cellSize`, `daySize`, `padding`, `gap` and `maxCellWidth`.
Şunlardan verilenleri belirleyen bir stil: `cellSize`, `daySize`, `padding`, `gap` ve `maxCellWidth`.

### cellSize

> The width and the height of a day's room: the column and the row. The title and the years are as tall.
Bir günün yerinin genişliği ve yüksekliği: sütun ve satır. Başlık ve yıllar da bu yüksekliktedir.

### daySize

> The width and the height of the round mark a chosen day, today and the day under a pointer are drawn in, in the middle of its room. A stretch of days is a band as tall.
Seçili günün, bugünün ve imlecin altındaki günün çizildiği, yerinin ortasındaki yuvarlak işaretin genişliği ve yüksekliği. Bir gün aralığı bu yükseklikte bir şerittir.

### padding

> The room between the calendar's edge and what it holds.
Takvimin kenarı ile içindekiler arasındaki boşluk.

### gap

> The room between the title and the days of the week over the month.
Başlık ile ayın üstündeki haftanın günleri arasındaki boşluk.

### maxCellWidth

> The widest a column grows to where the calendar is given more width than seven days' rooms.
Takvime yedi günün yerinden daha geniş bir yer verildiğinde bir sütunun en çok ne kadar genişlediği.

### scaled

> The room around the month and the gap under its title follow the density. A day's room does not, as a touch target does not.
Ayın çevresindeki boşluk ve başlığının altındaki ara yoğunluğa uyar. Bir günün yeri, bir dokunma hedefi gibi, uymaz.

## PantrixDatePickerColors

> What a `PantrixDatePicker` is painted with, for one that does not take the theme's colours: a colour that is set is used, and one that is left out stays the theme's.
Temanın renklerini almayan bir `PantrixDatePicker`'ın boyandığı renkler: verilen renk kullanılır, verilmeyen temanınki kalır.

> A `selectedContainer` that is one of the theme's role colours brings the colour the theme pairs with it for the chosen day's number, unless `selectedContent` is given too, and a `rangeContainer` brings its pair for the days of a stretch, unless `rangeContent` is given. The calendar paints no ground of its own.
Temanın rol renklerinden biri olan bir `selectedContainer`, `selectedContent` de verilmedikçe seçili günün sayısı için temanın onunla eşlediği rengi getirir; bir `rangeContainer` da, `rangeContent` verilmedikçe, bir aralığın günleri için kendi eşini. Takvim kendi zeminini boyamaz.

> Colours that set what they are given of `content`, `weekday`, `selectedContainer`, `selectedContent`, `rangeContainer`, `rangeContent`, `today`, `hover` and `disabled`.
`content`, `weekday`, `selectedContainer`, `selectedContent`, `rangeContainer`, `rangeContent`, `today`, `hover` ve `disabled`'dan verilenleri belirleyen renkler.

### content

> The days' numbers, the title and the arrows: the theme's `textPrimary`.
Günlerin sayıları, başlık ve oklar: temanın `textPrimary` rengi.

### weekday

> The days of the week over the columns: the theme's `textSecondary`.
Sütunların üstündeki haftanın günleri: temanın `textSecondary` rengi.

### selectedContainer

> The round mark of a chosen day, and of a stretch's first and last: the primary role's `color`.
Seçili bir günün, bir aralığın ilk ve son gününün yuvarlak işareti: primary rolünün `color` rengi.

### selectedContent

> The number on it: the primary role's `onColor`.
Onun üstündeki sayı: primary rolünün `onColor` rengi.

### rangeContainer

> The band under the days between a stretch's first and last: the primary role's `container`. While the last is being chosen, the band to the day under a pointer is drawn in half of it.
Bir aralığın ilk ve son günü arasındaki günlerin altındaki şerit: primary rolünün `container` rengi. Son gün seçilirken, imlecin altındaki güne kadar olan şerit bu rengin yarı saydam hâliyle çizilir.

### rangeContent

> The numbers on the band: the primary role's `onContainer`.
Şeridin üstündeki sayılar: primary rolünün `onContainer` rengi.

### today

> The ring around today, and its number: the primary role's `color`.
Bugünün çevresindeki halka ve sayısı: primary rolünün `color` rengi.

### hover

> The round mark under a pointer: a share of `content`.
İmlecin altındaki yuvarlak işaret: `content`'in bir payı.

### disabled

> The numbers of the days that cannot be chosen, and everything of a calendar that takes no choice: the theme's `textDisabled`.
Seçilemeyen günlerin sayıları ve seçim almayan bir takvimin her şeyi: temanın `textDisabled` rengi.

## PantrixDate

> A day of the calendar, with no time and no time zone: a birthday, a due date.
Takvimin, saati ve saat dilimi olmayan bir günü: bir doğum günü, bir son tarih.

> Foundation's `Date` is a moment, which falls on one day in Istanbul and on another in New York. This is the day itself, by the Gregorian calendar.
Foundation'ın `Date`'i bir andır; o an İstanbul'da bir güne, New York'ta başka bir güne düşer. Bu ise, Gregoryen takvime göre, günün kendisidir.

### day

> The day of the month, one the month has.
Ayın günü, o ayda bulunan bir gün.

### month

> The month, 1 for January.
Ay, Ocak için 1.

### year

> The year.
Yıl.

> The day a number of days after 1 January 1970, or before it where the number is negative.
1 Ocak 1970'ten belli bir sayıda gün sonraki ya da sayı negatifse önceki gün.

### epochDays

> The number of days.
Gün sayısı.

> The day a moment falls on.
Bir anın düştüğü gün.

### moment

> The moment.
An.

### offset

> How far the clock on the wall is ahead of UTC then, in seconds: the device's own unless given.
Duvardaki saatin o sırada UTC'den kaç saniye ileride olduğu: verilmezse cihazınki.

### day

> The day of the month.
Ayın günü.

### today

> Today, by the device's own clock. A view that is to change at midnight reads `PantrixClock` instead.
Cihazın kendi saatine göre bugün. Gece yarısı değişmesi gereken bir görünüm bunun yerine `PantrixClock`'u okur.

### parse

> The day an ISO 8601 text writes, `2026-10-17`, or nil for a text that writes none.
Bir ISO 8601 metninin yazdığı gün, `2026-10-17`, ya da gün yazmayan bir metin için nil.

### daysInMonth

> How many days a month has.
Bir ayın kaç gün olduğu.

### daysInMonth year

> The year, which February asks for.
Yıl; Şubat için gerekir.

### isLeapYear

> Whether a year has a 29 February.
Bir yılda 29 Şubat olup olmadığı.

### dayOfWeek

> The day of the week, 1 for Monday to 7 for Sunday.
Haftanın günü, Pazartesi için 1'den Pazar için 7'ye.

### epochDays

> How many days the day is after 1 January 1970, or before it where negative.
Günün 1 Ocak 1970'ten kaç gün sonra ya da negatifse önce olduğu.

### adding

> The day a number of days later, or earlier where negative.
Belli bir sayıda gün sonraki ya da negatifse önceki gün.

### adding days

> How many.
Kaç tane olduğu.

### adding

> The same day of a month a number of months later, or its last day where it has no such day: 31 January and one month is 28 February.
Belli bir sayıda ay sonraki ayın aynı günü ya da o ayda öyle bir gün yoksa son günü: 31 Ocak ve bir ay, 28 Şubat'tır.

> The same day a number of years later, or 28 February where the year has no 29th.
Belli bir sayıda yıl sonraki aynı gün ya da o yılın 29'u yoksa 28 Şubat.

### at

> The moment this day has a time at.
Bu günün belli bir saatindeki an.

> On the day a clock is put forward a time is skipped, and the moment is as far after the change as the time was asked for; on the day it is put back a time comes twice, and the moment is the first.
Saatin ileri alındığı gün bir saat atlanır; an, istenen saat atlanan aralığın ne kadar içindeyse değişiklikten o kadar sonradır. Geri alındığı gün bir saat iki kez gelir; an ilkidir.

### at offsetAt

> How far that clock is ahead of UTC at a moment: the device's own unless given.
O saatin bir anda UTC'den ne kadar ileride olduğu: verilmezse cihazınki.

### at time

> The time by the clock on the wall.
Duvardaki saate göre saat.

### description

> The day as ISO 8601 writes it: `2026-10-17`.
ISO 8601'in yazdığı biçimde gün: `2026-10-17`.

## PantrixDateRange

> A stretch of days, with its first and its last in it.
İlk ve son günü içinde olan bir gün aralığı.

### end

> The last day, the first or one after it.
Son gün; ilk gün ya da ondan sonraki bir gün.

### start

> The first day.
İlk gün.

### end

> The last day.
Son gün.

### contains

> Whether a day is one of the stretch.
Bir günün aralığın günlerinden olup olmadığı.

### contains date

> The day.
Gün.

### description

> The stretch as ISO 8601 writes it: `2026-10-01/2026-10-17`.
ISO 8601'in yazdığı biçimde aralık: `2026-10-01/2026-10-17`.

## PantrixToday

> Gives its content the day it is, and gives it the next one when midnight comes.
İçeriğine içinde bulunulan günü verir, gece yarısı gelince de sonrakini.

> It gives the right one too when the person sets the clock of the device or travels to another time zone.
Kişi cihazın saatini değiştirdiğinde ya da başka bir saat dilimine gittiğinde de doğru günü verir.

### content

> Draws what depends on the day.
Güne bağlı olanı çizer.

## PantrixClock

> The time a screen reads: its today, the hour a time picker opens at, a chart's moments.
Bir ekranın okuduğu zaman: bugünü, bir saat seçicinin açıldığı saat, bir grafiğin anları.

> It is the device's own unless a test or a preview gives another, which makes a screen the same on every day it is drawn.
Bir test ya da bir önizleme başkasını vermedikçe cihazınkidir; başkası, bir ekranı çizildiği her gün aynı yapar.

### now

> Gives the moment that is now.
Şu anki anı verir.

### utcOffset

> How far the clock on the wall is ahead of UTC at a moment, in seconds: the device's own unless given.
Duvardaki saatin bir anda UTC'den kaç saniye ileride olduğu: verilmezse cihazınki.

> How far the clock on the wall is ahead of UTC at a moment, in seconds.
Duvardaki saatin bir anda UTC'den kaç saniye ileride olduğu.

### system

> The device's own clock, in its own time zone.
Cihazın kendi saati, kendi saat diliminde.

### systemUTCOffset

> How far the device's clock is ahead of UTC at a moment, in seconds. It follows the time zone the device is in, and the days its clock is put back and forward.
Cihazın saatinin bir anda UTC'den kaç saniye ileride olduğu. Cihazın bulunduğu saat dilimini ve saatinin geri ve ileri alındığı günleri izler.

### today

> The day it is.
İçinde bulunulan gün.

### time

> The time it is.
O andaki saat.

## EnvironmentValues.pantrixClock

> The time the components inside read.
İçindeki bileşenlerin okuduğu zaman.
