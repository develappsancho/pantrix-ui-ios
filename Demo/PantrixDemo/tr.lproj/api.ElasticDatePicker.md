## PantrixElasticDatePicker

> A range of time that can move with the clock, as a dashboard is filtered by: "the last 15 minutes" is still the last 15 minutes at the next refresh. It is Elastic UI's super date picker, built again.
Saatle birlikte kayabilen bir zaman aralığı; bir pano onunla süzülür: "son 15 dakika" bir sonraki yenilemede yine son 15 dakikadır. Elastic UI'ın super date picker'ı, yeniden kurulmuş hâliyle.

> A field holds the range and a button beside it refreshes it or takes an edit. Every part opens a panel:
Bir alan aralığı tutar, yanındaki düğme onu yeniler ya da bir düzenlemeyi alır. Her parça bir panel açar:

> The quick menu's button, the calendar at the field's start: the last or the next amount of a unit, buttons that move the range by its own length, the ranges offered by name, and those used lately. A choice there is set at once.
Hızlı menünün düğmesi, alanın başındaki takvim: bir birimin son ya da sonraki miktarı, aralığı kendi uzunluğu kadar kaydıran düğmeler, adıyla sunulan aralıklar ve son kullanılanlar. Oradaki seçim hemen verilir.

> The range's name, "Last 15 minutes" or "Today", which stands in the field while the range has one. A press on it shows the two ends and opens the start's panel.
Aralığın adı, "Son 15 dakika" ya da "Bugün"; aralığın bir adı olduğu sürece alanda durur. Ona basmak iki ucu gösterir ve başlangıcın panelini açar.

> An end: a moment on a calendar with the times of the day beside it; an amount of time from now; or now itself. An edit waits: the field is painted in the success colour and the button beside it says Update, which sets the range. An end before the start paints it in the danger colour, and Update takes nothing.
Bir uç: yanında günün saatleriyle bir takvimde bir an; şimdiden bir süre; ya da şimdinin kendisi. Bir düzenleme bekler: alan başarı renginde boyanır ve yanındaki düğme Güncelle der; ona basmak aralığı verir. Başlangıçtan önceki bir son alanı tehlike renginde boyar ve Güncelle hiçbir şey almaz.

> Refresh reads the range again where no edit waits: by `onRefresh`, or by setting the same range again.
Yenile, bir düzenleme beklemezken aralığı yeniden okur: `onRefresh` ile ya da aynı aralığı yeniden vererek.

### autoRefresh

> How often the range is read again by itself, or nil for never. While it is not paused the field ends in how often, written short, and Refresh is done at each turn.
Aralığın kendiliğinden ne sıklıkla yeniden okunduğu; hiç okunmaması için nil. Duraklatılmamışken alanın sonunda ne sıklıkla olduğu kısaca yazar ve her turda Yenile yapılır.

### commonlyUsed

> The ranges the quick menu offers by name: Elastic UI's eight unless given. A range on show that is one of these is called by its name.
Hızlı menünün adıyla sunduğu aralıklar: verilmezse Elastic UI'ın sekizi. Gösterilen aralık bunlardan biriyse adıyla anılır.

### customQuickPanels

> Panels of the app's own in the quick menu, after the ranges used lately.
Hızlı menüde uygulamanın kendi panelleri, son kullanılan aralıklardan sonra.

### disabledText

> What a picker that takes no choice shows in place of its range, or nil for the range.
Seçim almayan bir seçicinin aralığının yerinde gösterdiği; aralık için nil.

### firstDayOfWeek

> The day the calendar's weeks start on and a week is rounded to, 1 for Monday to 7 for Sunday: the language's unless given.
Takvimin haftalarının başladığı ve bir haftanın yuvarlandığı gün, pazartesi için 1'den pazar için 7'ye: verilmezse dilinki.

### is24Hour

> Whether a moment is written and chosen by a clock of twenty-four hours, or of twelve.
Bir anın 24 saatlik bir saatle mi, yoksa 12 saatlikle mi yazılıp seçildiği.

### layout

> What the field shows: the range, the quick menu's button alone, or the refresh by itself alone.
Alanın ne gösterdiği: aralık, yalnız hızlı menünün düğmesi ya da yalnız otomatik yenileme.

### loading

> Whether what the range filters loads: the button beside the field spins and takes no press.
Aralığın süzdüğünün yüklenip yüklenmediği: alanın yanındaki düğme döner ve basış almaz.

### maxDate

> The last day it offers, or nil for none so late.
Sunduğu son gün; o kadar geç bir sınır yoksa nil.

### minAutoRefresh

> The shortest refresh by itself the person can set.
Kullanıcının ayarlayabileceği en kısa otomatik yenileme.

### minDate

> The first day an end's calendar offers, or nil for none so early.
Bir ucun takviminin sunduğu ilk gün; o kadar erken bir sınır yoksa nil.

### onAutoRefreshChange

> Is given the refresh by itself as the person sets it in the quick menu, where it has a part of its own, and paused where an `onRefresh` failed; nil for no such part.
Kullanıcı hızlı menüdeki kendi bölümünde ayarladıkça otomatik yenilemeyi alır; bir `onRefresh` başarısız olunca da onu duraklatılmış olarak alır. Böyle bir bölüm olmaması için nil.

### onRefresh

> What Refresh does where no edit waits, the button spinning while it runs, or nil to set the same range again. What it throws stops the spinning and goes no further: what went wrong is the app's to tell.
Bir düzenleme beklemezken Yenile'nin yaptığı; bu sürerken düğme döner. Aynı aralığı yeniden vermek için nil. Fırlattığı hata dönmeyi durdurur ve öteye gitmez: neyin yanlış gittiğini söylemek uygulamaya kalır.

### presentation

> What the panels open in: a sheet in a window as narrow as a phone and a popover beside the part that was pressed in a wider one, unless told.
Panellerin neyde açıldığı: başkası söylenmedikçe telefon kadar dar bir pencerede bir sheet, daha genişte basılan parçanın yanında bir popover.

### quickMenu

> The quick menu's parts in an order of the app's own, some left out or panels of its own put in among them: Elastic UI's order unless given.
Hızlı menünün parçaları, uygulamanın kendi sırasında, bazıları dışarıda bırakılmış ya da aralarına kendi panelleri konmuş: verilmezse Elastic UI'ın sırası.

### range

> The range on show. Its ends can be relative to now. One that is set drops an edit that waits.
Gösterilen aralık. Uçları şimdiye göre olabilir. Yeni verilen bir aralık bekleyen düzenlemeyi bırakır.

### recentlyUsed

> The ranges the person chose lately, which the quick menu lists and each range the person applies is recorded in, or nil for none.
Kullanıcının son seçtiği aralıklar; hızlı menü onları listeler ve kullanıcının uyguladığı her aralık onlara kaydedilir. Hiçbiri için nil.

### roundRelativeUnits

> Whether an end that is an amount from now is put in the unit that reads best, "~ 2 hours ago" for 90 minutes, or keeps its own.
Şimdiden bir süre olan bir ucun en iyi okunan birime mi konduğu, 90 dakika için "~ 2 saat önce", yoksa kendi birimini mi koruduğu.

### style

> This field's own changes to the theme's `PantrixElasticDatePickerStyle`.
Bu alanın, temanın `PantrixElasticDatePickerStyle`'ında yaptığı değişiklikler.

### tagKey

> The picker's automation key: it is `ElasticDatePicker_<tagKey>`, its parts are named inside it, `.Button_quick_menu`, `.Button_name`, `.Button_start`, `.Button_end` and `.Button_auto_refresh`, and the button beside the field is `Button_<tagKey>_update`, or `IconButton_<tagKey>_update` as its icon alone.
Seçicinin otomasyon anahtarı: seçici `ElasticDatePicker_<tagKey>` olur, parçaları onun içinde adlandırılır, `.Button_quick_menu`, `.Button_name`, `.Button_start`, `.Button_end` ve `.Button_auto_refresh`; alanın yanındaki düğme `Button_<tagKey>_update`, yalnız ikonuyken `IconButton_<tagKey>_update` olur.

### timeWindowButtons

> Buttons that move the range by its length and zoom it, beside the field or under a narrow one, or nil for none.
Aralığı uzunluğu kadar kaydıran ve onu yakınlaştırıp uzaklaştıran düğmeler, alanın yanında ya da dar bir alanın altında; hiçbiri için nil.

### timeZoneName

> The time zone the moments are in, named in the ends' panels with its difference from UTC. It names, and changes nothing. Nil for no such line.
Anların bulunduğu saat dilimi; uçların panellerinde UTC'den farkıyla adlandırılır. Yalnızca adlandırır, bir şey değiştirmez. Böyle bir satır olmaması için nil.

### updateButton

> The button beside the field: its words and icon, its icon alone, or none, every edit then set at once.
Alanın yanındaki düğme: sözü ve ikonu, yalnız ikonu ya da hiç; o zaman her düzenleme hemen verilir.

### utcOffset

> How far the clock the moments are read and written by is ahead of UTC: the screen's clock's unless given.
Anların okunup yazıldığı saatin UTC'den ne kadar ileride olduğu: verilmezse ekranın saatininki.

## PantrixElasticDatePickerUpdateButton

> The button beside an elastic date picker's field.
Bir elastic date picker'ın alanının yanındaki düğme.

### text

> Refresh, or Update while an edit waits, in words with an icon; its icon alone where the field is narrow.
Yenile, bir düzenleme beklerken Güncelle; sözle ve bir ikonla; alan darken yalnız ikonu.

### icon

> The icon alone, named for a screen reader.
Yalnız ikon, ekran okuyucu için adlandırılmış.

### none

> No button: every edit is set at once.
Düğme yok: her düzenleme hemen verilir.

## PantrixElasticDatePickerStyle

> `PantrixElasticDatePicker`'s field: how tall it is, its corners, the room inside it, the gap between it and the button beside it, and how wide it gets.
`PantrixElasticDatePicker`'ın alanı: ne kadar yüksek olduğu, köşeleri, içindeki boşluk, yanındaki düğmeyle arası ve ne kadar genişlediği.

> The field is as tall as a text field and has its corners, since it stands beside a form's fields and a screen's search. What it opens is drawn with the styles of a popover, a sheet, a calendar and tabs.
Alan bir metin alanı kadar yüksektir ve onun köşelerine sahiptir; çünkü bir formun alanlarının ve bir ekranın arama alanının yanında durur. Açtıkları bir popover'ın, bir sheet'in, bir takvimin ve sekmelerin stilleriyle çizilir.

> A style that sets what it is given of `height`, `shape`, `padding`, `gap`, `maxWidth` and `fillsWidth`.
Şunlardan verilenleri belirleyen bir stil: `height`, `shape`, `padding`, `gap`, `maxWidth` ve `fillsWidth`.

### height

> How tall the field is.
Alanın yüksekliği.

### shape

> The field's corners.
Alanın köşeleri.

### padding

> The room between the field's edge and what is in it, at either end.
Alanın kenarı ile içindekiler arasındaki boşluk, iki uçta da.

### gap

> The room between the field and the button beside it, and between the parts in the field.
Alan ile yanındaki düğme arasındaki ve alanın içindeki parçalar arasındaki boşluk.

### maxWidth

> The widest the field and its button get. `.infinity` is as wide as they are given.
Alanın ve düğmesinin en geniş hâli. `.infinity` verildiği kadar geniştir.

### fillsWidth

> Whether the field fills the width it is given, up to `maxWidth`: yes unless told. Set to false, the field is as wide as what it shows, and grows and shrinks with it: a pill among a filter bar's others.
Alanın verilen genişliği `maxWidth`'e kadar doldurup doldurmadığı: başkası söylenmedikçe doldurur. false verilince alan gösterdiği kadar geniştir ve onunla büyüyüp küçülür: bir süzgeç çubuğunun öteki haplarının arasında bir hap.

## PantrixElasticDatePickerColors

> What a `PantrixElasticDatePicker`'s field is painted with, for one that does not take the theme's colours: a colour that is set is used, and one that is left out stays the theme's.
Temanın renklerini almayan bir `PantrixElasticDatePicker`'ın alanının boyandığı renkler: verilen renk kullanılır, verilmeyen temanınki kalır.

> Colours that set what they are given of `container`, `border`, `content`, `icon`, `active`, `pendingContainer`, `pendingContent`, `invalidContainer`, `invalidContent` and `disabled`.
`container`, `border`, `content`, `icon`, `active`, `pendingContainer`, `pendingContent`, `invalidContainer`, `invalidContent` ve `disabled` renklerinden verilenleri belirleyen renkler.

### container

> The field's ground: the theme's `surface`, as a text field's.
Alanın zemini: bir metin alanınınki gibi temanın `surface`'ı.

### border

> The field's edge, and the line between the quick menu's button and the range: the theme's `border`.
Alanın kenarı ve hızlı menünün düğmesi ile aralık arasındaki çizgi: temanın `border`'ı.

### content

> The words of the range and of its ends: the theme's `textPrimary`.
Aralığın ve uçlarının sözleri: temanın `textPrimary`'si.

### icon

> The field's icons: the quick menu's calendar and the arrow between the ends: the theme's `textSecondary`.
Alanın ikonları, hızlı menünün takvimi ve uçların arasındaki ok: temanın `textSecondary`'si.

### active

> The edge drawn round the end whose panel is open: the primary role's `color`.
Paneli açık olan ucun çevresine çizilen kenar: birincil rolün `color`'ı.

### pendingContainer

> The field's ground while an edit waits for Update: the success role's `container`.
Bir düzenleme Güncelle'yi beklerken alanın zemini: başarı rolünün `container`'ı.

### pendingContent

> The words, the arrow and the mark on it: the success role's `onContainer`.
Üstündeki sözler, ok ve işaret: başarı rolünün `onContainer`'ı.

### invalidContainer

> The field's ground while its end comes before its start: the danger role's `container`.
Sonu başlangıcından önce gelirken alanın zemini: tehlike rolünün `container`'ı.

### invalidContent

> The words, the arrow and the mark on it: the danger role's `onContainer`.
Üstündeki sözler, ok ve işaret: tehlike rolünün `onContainer`'ı.

### disabled

> The words and icons of a field that takes no choice: the theme's `textDisabled`.
Seçim almayan bir alanın sözleri ve ikonları: temanın `textDisabled`'ı.

## PantrixQuickRange

> A range an elastic date picker's quick menu offers by its name: "Today", "This week". A range the picker shows that is one of these is called by the name too.
Bir elastic date picker'ın hızlı menüsünün adıyla sunduğu bir aralık: "Bugün", "Bu hafta". Seçicinin gösterdiği aralık bunlardan biriyse o da adıyla anılır.

### label

> The range's name, in the reader's language.
Aralığın adı, okuyucunun dilinde.

### range

> The range.
Aralık.

### commonlyUsed

> Elastic UI's eight, by name: today, this week, this month and this year, from the start of each to its end; yesterday; and the week, the month and the year to now.
Elastic UI'ın sekizi, adlarıyla: her birinin başından sonuna bugün, bu hafta, bu ay ve bu yıl; dün; ve şimdiye kadar hafta, ay ve yıl.

### commonlyUsed strings

> The words they are named in, `theme.strings`.
Adlarının yazıldığı sözler, `theme.strings`.

## PantrixRecentRanges

> The ranges a person chose lately, the latest first: what an elastic date picker that is given these lists under its quick menu's "Recently used", and records each range the person applies in. A range the app sets is not recorded.
Kullanıcının son seçtiği aralıklar, en yenisi başta: bunlar verilen bir elastic date picker onları hızlı menüsünün "Son kullanılanlar"ında listeler ve kullanıcının uyguladığı her aralığı onlara kaydeder. Uygulamanın verdiği bir aralık kaydedilmez.

### initial

> The ranges it starts with, the latest first.
Başlangıçtaki aralıklar, en yenisi başta.

### max

> How many are kept.
Kaç tanesinin tutulduğu.

### ranges

> The ranges, the latest first.
Aralıklar, en yenisi başta.

### record

> Puts a range first, and drops it where it was before, and the oldest past `max`.
Bir aralığı başa koyar; onu daha önce durduğu yerden ve `max`'ı aşan en eskiyi düşürür.

### clear

> Forgets every range.
Bütün aralıkları unutur.

## PantrixAutoRefresh

> How often an elastic date picker reads its range again by itself: every so many of a unit while it is not paused.
Bir elastic date picker'ın aralığını kendiliğinden ne sıklıkla yeniden okuduğu: duraklatılmamışken bir birimin şu kadarında bir.

> The picker counts the time and does what Refresh does at each turn: `onRefresh`, which is waited for before the next turn is counted, or the same range set again where it has none.
Seçici zamanı sayar ve her turda Yenile'nin yaptığını yapar: bir sonraki tur sayılmadan önce bitmesi beklenen `onRefresh`, o yoksa yeniden verilen aynı aralık.

### every

> How many of the unit come between two refreshes: one at the least.
İki yenileme arasında birimden kaç tane olduğu: en az bir.

### paused

> Whether it waits.
Bekleyip beklemediği.

### unit

> What `every` counts.
`every`'nin saydığı.

### paused

> Whether it waits: the picker counts nothing.
Bekleyip beklemediği: seçici hiçbir şey saymaz.

### interval

> How long the picker waits between two refreshes.
Seçicinin iki yenileme arasında ne kadar beklediği.

## PantrixAutoRefreshUnit

> What a refresh by itself is counted in.
Otomatik yenilemenin sayıldığı birim.

### seconds

> Seconds.
Saniye.

### minutes

> Minutes.
Dakika.

### hours

> Hours.
Saat.

## PantrixElasticDatePickerLayout

> What an elastic date picker's field shows.
Bir elastic date picker'ın alanının ne gösterdiği.

### full

> The quick menu's button, the range and the button beside it.
Hızlı menünün düğmesi, aralık ve yanındaki düğme.

### quickSelectOnly

> The quick menu's button alone, with the button beside it: the range is shown somewhere else.
Yalnız hızlı menünün düğmesi, yanındaki düğmeyle birlikte: aralık başka bir yerde gösterilir.

### autoRefreshOnly

> The refresh by itself alone, "Auto refresh" and how often or off, which opens a menu that sets it.
Yalnız otomatik yenileme, "Otomatik yenileme" ve ne sıklıkla ya da kapalı olduğu; onu ayarlayan bir menü açar.

## PantrixElasticTimeWindowButtons

> The buttons beside an elastic date picker's field that move its range back and on by its own length, widen it by a share of its length and narrow it by as much. The range they set is of moments.
Bir elastic date picker'ın alanının yanındaki, aralığı kendi uzunluğu kadar geri ve ileri kaydıran, uzunluğunun bir payı kadar genişleten ve aynı kadar daraltan düğmeler. Verdikleri aralık anlardan oluşur.

> Buttons that set what they are given of `shift`, `zoomOut`, `zoomIn` and `zoomFactor`.
`shift`, `zoomOut`, `zoomIn` ve `zoomFactor` değerlerinden verilenleri belirleyen düğmeler.

### shift

> Whether the two that move the range are there.
Aralığı kaydıran iki düğmenin olup olmadığı.

### zoomOut

> Whether the one that widens it is there.
Aralığı genişleten düğmenin olup olmadığı.

### zoomIn

> Whether the one that narrows it is there.
Aralığı daraltan düğmenin olup olmadığı.

### zoomFactor

> How much of the range's length a zoom adds or takes away, half at each end: more than nought, and one at the most.
Bir yakınlaştırmanın ya da uzaklaştırmanın aralığın uzunluğundan ne kadarını ekleyip çıkardığı, her uçta yarısı: sıfırdan büyük, en çok bir.

## PantrixElasticQuickPanel

> A panel of an app's own in an elastic date picker's quick menu: a title over what it holds, with a line between it and the menu's other parts.
Bir elastic date picker'ın hızlı menüsünde uygulamanın kendi paneli: tuttuğunun üstünde bir başlık, menünün öteki parçalarıyla arasında bir çizgi.

### content

> What the panel holds. What is chosen in it is the app's to set.
Panelin tuttuğu. İçinde seçileni vermek uygulamaya kalır.

### title

> What the panel is called, a heading over it.
Panelin adı, üstünde bir başlık.

## PantrixElasticQuickMenu

> The parts of an elastic date picker's quick menu, for a menu in an order of the app's own.
Bir elastic date picker'ın hızlı menüsünün parçaları, uygulamanın kendi sırasıyla kurulan bir menü için.

> Each part stands where it is put, and the menu draws a line between each two. One with nothing to show, the ranges used lately where there are none, takes no room and no line. A part that is left out is not in the menu.
Her parça konduğu yerde durur ve menü her ikisinin arasına bir çizgi çeker. Gösterecek bir şeyi olmayan bir parça, hiç yokken son kullanılan aralıklar gibi, ne yer ne çizgi alır. Dışarıda bırakılan bir parça menüde yoktur.

### quickSelect

> The last or the next amount of a unit, the buttons that move the range by its length, and Apply.
Bir birimin son ya da sonraki miktarı, aralığı uzunluğu kadar kaydıran düğmeler ve Uygula.

### commonlyUsed

> The ranges the picker offers by name, in two columns.
Seçicinin adıyla sunduğu aralıklar, iki kolonda.

### recentlyUsed

> The ranges used lately, the latest first, where there are any.
Son kullanılan aralıklar, en yenisi başta, varsa.

### customPanels

> The picker's own panels, each a part of its own.
Seçicinin kendi panelleri, her biri ayrı bir parça.

### autoRefresh

> The refresh by itself, where the picker takes a change of it.
Otomatik yenileme, seçici onun bir değişikliğini alıyorsa.

### panel

> A panel of the app's own.
Uygulamanın kendi paneli.

### panel content

> What the panel holds.
Panelin tuttuğu.

## PantrixTimeRange

> A stretch of time between two moments, each said as a person says it: from an hour ago to now.
İki an arasındaki bir zaman aralığı; her biri bir insanın söylediği gibi söylenir: bir saat önceden şimdiye.

### end

> What it ends at.
Bittiği yer.

### start

> What it starts at.
Başladığı yer.

### resolve

> The two moments, or nil where the end falls before the start.
İki an; son başlangıçtan önce düşüyorsa nil.

### resolve now

> The moment that is now: the device's own unless given.
Şimdi olan an: verilmezse cihazınki.

### resolve offsetAt

> How far the clock on the wall is ahead of UTC at a moment: the device's own unless given.
Duvardaki saatin bir anda UTC'den ne kadar ileride olduğu: verilmezse cihazınki.

### toDateMath

> The two ends in date math: `now-15m` and `now`.
İki uç tarih matematiğiyle: `now-15m` ve `now`.

## PantrixTimePoint

> A moment as a person says it: now, an amount of time from now, or a day and a time.
Bir insanın söylediği gibi bir an: şimdi, şimdiden bir süre ya da bir gün ve bir saat.

> An end of a range that is said from now moves with now: "the last 15 minutes" is another stretch each time it is read. Date math writes it in one word, `now-15m`, as a server's query takes it.
Bir aralığın şimdiye göre söylenen ucu şimdiyle birlikte kayar: "son 15 dakika" her okunuşunda başka bir aralıktır. Tarih matematiği onu tek sözcükle yazar, `now-15m`; bir sunucunun sorgusu onu böyle alır.

### now

> This moment.
Bu an.

### relative

> An amount of time from now, behind it where negative, rounded to the start of a unit where one is given.
Şimdiden bir süre, negatifse öncesi; bir birim verildiyse o birimin başına yuvarlanır.

### absolute

> A moment that does not move.
Kaymayan bir an.

### resolve

> The moment it is.
Düştüğü an.

### resolve asEnd

> Whether it ends a range: a moment that is rounded is then the last of its unit, and not the first.
Bir aralığı bitirip bitirmediği: o zaman yuvarlanan bir an biriminin ilk anı değil, son anıdır.

### toDateMath

> The moment in date math: `now-15m`, `now/d`, or the moment in ISO 8601.
An tarih matematiğiyle: `now-15m`, `now/d` ya da ISO 8601 ile yazılmış an.

### parseDateMath

> The moment a text in date math says, or nil for a text that says none.
Tarih matematiğiyle yazılmış bir metnin söylediği an; hiçbir an söylemeyen bir metin için nil.

> A moment that is written with no offset from UTC, `2026-10-17T14:15:00`, is one on the clock on the wall, and a day alone its first moment there. A search server reads both in UTC: give `{ _ in 0 }` for a text it wrote.
UTC'den farkı yazılmayan bir an, `2026-10-17T14:15:00`, duvardaki saatteki andır; yalnız bir gün de o günün oradaki ilk anıdır. Bir arama sunucusu ikisini de UTC'de okur: onun yazdığı bir metin için `{ _ in 0 }` ver.

### parseDateMath text

> The text: `now`, `now-15m`, `now-1d/d`, or a moment in ISO 8601.
Metin: `now`, `now-15m`, `now-1d/d` ya da ISO 8601 ile yazılmış bir an.

## PantrixTimeUnit

> A unit that time is counted in.
Zamanın sayıldığı bir birim.

### seconds

> Seconds: `s` in date math.
Saniyeler: tarih matematiğinde `s`.

### minutes

> Minutes: `m`.
Dakikalar: `m`.

### hours

> Hours: `h`.
Saatler: `h`.

### days

> Days: `d`. A day of the calendar, which is not always twenty-four hours.
Günler: `d`. Takvimin bir günüdür; her zaman yirmi dört saat değildir.

### weeks

> Weeks: `w`.
Haftalar: `w`.

### months

> Months: `M`.
Aylar: `M`.

### years

> Years: `y`.
Yıllar: `y`.
