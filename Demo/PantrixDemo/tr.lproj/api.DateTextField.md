## PantrixDateTextField

> A field a day is typed in, in digits, or chosen from a calendar that a button at the box's end opens.
Bir günün rakamlarla yazıldığı ya da kutunun sonundaki bir düğmenin açtığı takvimden seçildiği alan.

> It is drawn as a `PantrixTextField` is and takes digits alone: the format's mark comes in by itself as each part of the day is whole, so `18102026` shows as `18.10.2026` in Turkish and `10182026` as `10/18/2026` in American English. While it is empty it shows the pattern, `GG.AA.YYYY` or `MM/DD/YYYY`. A day that is pasted written out is read as it is written, in the format's order or else with the year first.
Bir `PantrixTextField` gibi çizilir ve yalnız rakam alır: günün her parçası tamamlanınca biçimin ayracı kendiliğinden gelir; `18102026` Türkçede `18.10.2026`, `10182026` Amerikan İngilizcesinde `10/18/2026` görünür. Boşken düzeni gösterir, `GG.AA.YYYY` ya da `MM/DD/YYYY`. Yazılmış olarak yapıştırılan bir gün yazıldığı gibi okunur: biçimin sırasıyla, olmazsa yılı başta.

> `value` is the day the field holds: a whole one that it takes, as it is typed or chosen, and nil while the field is empty, half typed, or holds digits that make no day or one it does not take. The field keeps what is typed itself, so a day that is half typed stays on the screen while `value` is nil.
`value` alanın tuttuğu gündür: yazılan ya da seçilen, alanın aldığı tam bir gün; alan boşken, yarım yazılmışken ya da gün olmayan rakamlar veya almadığı bir gün tutarken nil. Alan yazılanı kendisi tutar, bu yüzden yarım yazılmış bir gün `value` nil iken ekranda kalır.

> The field says itself what is wrong with what is typed: digits that make no whole day, once the person has left it; a day that the calendar has not, the 31st of February; and one before `minDate`, after `maxDate` or that `isDateEnabled` turns down. A day pressed in the calendar is the field's at once and closes it.
Alan yazılanda neyin yanlış olduğunu kendisi söyler: kişi alandan çıkınca, tam bir gün yapmayan rakamlar; takvimde olmayan bir gün, 31 Şubat; ve `minDate`'ten önceki, `maxDate`'ten sonraki ya da `isDateEnabled`'ın geri çevirdiği bir gün. Takvimde basılan bir gün hemen alanındır ve takvimi kapatır.

### accessibilityLabel

> What a screen reader calls the field where it has no label.
Etiketi olmayan alana ekran okuyucunun verdiği ad.

### error

> Whether the day is wrong for a reason of the caller's: one that is taken already.
Günün çağıranın bir nedeniyle yanlış olup olmadığı: çoktan alınmış bir gün.

### firstDayOfWeek

> The day the calendar's weeks start on, 1 for Monday to 7 for Sunday: the language's unless given.
Takvimin haftalarının başladığı gün, Pazartesi için 1'den Pazar için 7'ye: verilmezse dilinki.

### format

> The order the parts are typed in and the mark between them: the language's and its region's unless given.
Parçaların yazıldığı sıra ve aralarındaki ayraç: verilmezse dilin ve bölgesininki.

### isDateEnabled

> Whether the field takes a day between the two, or nil for every one.
Alanın ikisi arasındaki bir günü alıp almadığı ya da hepsi için nil.

### label

> What the field is for, over the box. A screen reader hears it as the field's name, and its calendar's.
Alanın ne için olduğu, kutunun üstünde. Ekran okuyucu onu alanın ve takviminin adı olarak duyar.

### maxDate

> The last day the field takes, or nil for no last.
Alanın aldığı son gün ya da sonu yoksa nil.

### minDate

> The first day the field takes, or nil for no first. Not after `maxDate`.
Alanın aldığı ilk gün ya da ilki yoksa nil. `maxDate`'ten sonra olamaz.

### pickerStyle

> The calendar's own changes to the theme's `PantrixDatePickerStyle`.
Takvimin, temanın `PantrixDatePickerStyle`'ındaki kendi değişiklikleri.

### placeholder

> What stands in the field while it is empty, in place of the pattern it shows by itself.
Alan boşken, kendisinin gösterdiği düzenin yerinde duran.

### presentation

> What the calendar opens in: a sheet in a window as narrow as a phone and a popover under the box in a wider one, unless told.
Takvimin neyde açıldığı: başkası söylenmedikçe telefon kadar dar bir pencerede bir sheet, daha geniş bir pencerede kutunun altında bir popover.

### readOnly

> Whether the day can only be chosen from the calendar, and not typed. A press on the box opens it.
Günün yazılmayıp yalnızca takvimden seçilebilir olup olmadığı. Kutuya basmak takvimi açar.

### showClearButton

> Whether a field that is not empty has a button that empties it.
Boş olmayan bir alanın onu boşaltan bir düğmesi olup olmadığı.

### supportingText

> Help under the box, where what the field itself finds wrong stands while there is any, or the message while `error` is true.
Kutunun altındaki yardım metni; alanın kendi bulduğu bir yanlış varken onun yerinde o durur, `error` doğruyken de bu metin mesajdır.

### tagKey

> The field's automation key: the field is `DateTextField_<tagKey>`, its button `DateTextFieldCalendar_<tagKey>`, the one that empties it `DateTextFieldClear_<tagKey>` and its calendar `DatePicker_<tagKey>`. Without one they have no tag.
Alanın otomasyon anahtarı: alan `DateTextField_<tagKey>`, düğmesi `DateTextFieldCalendar_<tagKey>`, onu boşaltan düğme `DateTextFieldClear_<tagKey>`, takvimi `DatePicker_<tagKey>` adını alır. Anahtar verilmezse etiketleri yoktur.

### today

> The day the calendar marks as today: the one the screen's clock shows unless given.
Takvimin bugün olarak işaretlediği gün: verilmezse ekranın saatinin gösterdiği gün.

### value

> The day the field holds, or nil. One that is set to another day is written in, and nil empties a field that holds one.
Alanın tuttuğu gün ya da nil. Başka bir gün verilirse alana yazılır, nil ise gün tutan bir alanı boşaltır.

> Makes a field on a state its caller keeps.
Çağıranının tuttuğu bir durum üstünde bir alan oluşturur.

### state

> The digits typed and the day they make, for a caller that keeps them: its `text` tells a field that is half typed from an empty one.
Yazılan rakamlar ve onların yaptığı gün, bunları tutan bir çağıran için: `text`'i yarım yazılmış bir alanı boş bir alandan ayırır.

> Makes the field of a form, which shows the form's message and is in it by its name. The field is checked as the person leaves it; going to its calendar and back is not leaving it.
Bir formun alanını oluşturur; alan formun mesajını gösterir ve formda kendi adıyla yer alır. Kişi alandan çıkınca alan denetlenir; takvimine gidip dönmek çıkmak sayılmaz.

### field

> The form's field: its value is the day, its error the message under the box, and its name the automation key. Digits that make no day leave the value nil, for a rule that a day is required.
Formun alanı: değeri gün, hatası kutunun altındaki mesaj, adı otomasyon anahtarıdır. Gün yapmayan rakamlar değeri nil bırakır; bir günün zorunlu olduğunu söyleyen bir kural bunu yakalar.

### form

> The form the return key submits, or nil where the key only puts the keyboard away.
Return tuşunun gönderdiği form ya da tuşun yalnızca klavyeyi kapattığı yerde nil.

### supportingText

> Help under the box. The form's message, and what the field itself finds wrong, take its place.
Kutunun altındaki yardım metni. Formun mesajı ve alanın kendi bulduğu yanlış onun yerini alır.

## PantrixDateTextFieldState

> What a date field holds, for a caller that keeps it itself: the digits typed into it so far, and the day they make.
Bir tarih alanının tuttuğu, onu kendisi tutan bir çağıran için: alana o ana dek yazılan rakamlar ve onların yaptığı gün.

### initial

> The day the field starts with, or nil for an empty one.
Alanın başladığı gün ya da boş bir alan için nil.

### date

> The day the field takes: nil while it is empty, while what is typed is no whole day, names no day of the calendar, or is a day the field does not take. Setting it writes the day into the field, and nil empties it.
Alanın aldığı gün: alan boşken, yazılan tam bir gün değilken, takvimde olmayan bir günü ya da alanın almadığı bir günü yazarken nil. Ona yazmak günü alana koyar, nil alanı boşaltır.

### text

> The digits typed so far, without the marks the field shows between the parts: `1810` for `18.10.`. It tells a field that is half typed from an empty one, where `date` is nil for both.
O ana dek yazılan rakamlar, alanın parçalar arasında gösterdiği ayraçlar olmadan: `18.10.` için `1810`. İkisinde de `date` nil iken, yarım yazılmış bir alanı boş bir alandan ayırır.

### clear

> Empties the field: no digit is left, and no day.
Alanı boşaltır: ne rakam kalır ne gün.

## PantrixDateFieldFormat

> How a date field takes a day: the order of its parts, and the mark that stands between them. The day and the month are two digits each and the year four, whatever the order, so a whole day is eight digits.
Bir tarih alanının bir günü nasıl aldığı: parçalarının sırası ve aralarında duran ayraç. Sıra ne olursa olsun gün ve ay ikişer, yıl dört rakamdır; tam bir gün sekiz rakamdır.

> Only the digits are typed: the field puts the mark in itself as each part is filled, and a press on the delete key after it takes the digit before it away.
Yalnızca rakamlar yazılır: her parça dolunca alan ayracı kendisi koyar, ayraçtan sonra silme tuşuna basmak da ondan önceki rakamı siler.

### order

> The order the parts are typed and shown in.
Parçaların yazıldığı ve gösterildiği sıra.

### separator

> What stands between the parts: a mark, never a letter, a digit or a space.
Parçaların arasında duran: bir ayraç; asla bir harf, bir rakam ya da bir boşluk değil.

> What stands between the parts on the screen: a mark, never a letter, a digit or a space.
Ekranda parçaların arasında duran: bir ayraç; asla bir harf, bir rakam ya da bir boşluk değil.

### dayMonthYearDots

> `18.10.2026`: Turkish, German, Russian, Polish and the Nordic languages but Swedish.
`18.10.2026`: Türkçe, Almanca, Rusça, Lehçe ve İsveççe dışındaki İskandinav dilleri.

### dayMonthYearSlashes

> `18/10/2026`: British English, French, Spanish, Italian, Portuguese, Greek and Arabic.
`18/10/2026`: İngiliz İngilizcesi, Fransızca, İspanyolca, İtalyanca, Portekizce, Yunanca ve Arapça.

### monthDayYearSlashes

> `10/18/2026`: American English.
`10/18/2026`: Amerikan İngilizcesi.

### iso

> `2026-10-18`: ISO 8601, and Swedish and Lithuanian.
`2026-10-18`: ISO 8601, ayrıca İsveççe ve Litvanca.

### of

> The format a language writes a day in with digits, and for English its region: the United States and an English with no region name the month first, Canada writes ISO 8601, and the rest of the English speaking world the day first. A language Pantrix knows no order for is given ISO 8601, which reads the same everywhere.
Bir dilin, İngilizce için de bölgesinin, bir günü rakamlarla yazdığı biçim: Amerika Birleşik Devletleri ve bölgesi olmayan bir İngilizce ayı başa alır, Kanada ISO 8601 yazar, İngilizce konuşulan dünyanın kalanı günü başa alır. Pantrix'in sırasını bilmediği bir dile, her yerde aynı okunan ISO 8601 verilir.

### of locale

> The language.
Dil.

## PantrixDateFieldOrder

> The order a date field takes a day's parts in.
Bir tarih alanının bir günün parçalarını aldığı sıra.

### dayMonthYear

> The day, the month, then the year: `18.10.2026`.
Gün, ay, sonra yıl: `18.10.2026`.

### monthDayYear

> The month, the day, then the year: `10/18/2026`.
Ay, gün, sonra yıl: `10/18/2026`.

### yearMonthDay

> The year, the month, then the day: `2026-10-18`, as ISO 8601 writes a day.
Yıl, ay, sonra gün: `2026-10-18`, ISO 8601'in bir günü yazdığı gibi.

## PantrixDatePickerPresentation

> What a date control opens what it shows in: a field's calendar, or an elastic date picker's panels. A sheet and a dialog stand over a scrim, and none of them has a title over what it holds.
Bir tarih kontrolünün gösterdiğini, bir alanın takvimini ya da bir elastic tarih seçicinin panellerini neyde açtığı. Bir sheet ve bir dialog bir scrim'in üstünde durur; hiçbirinin içindekinin üstünde başlık yoktur.

### popover

> A popover beside the part that was pressed: under a field's box, or beside a part of an elastic date picker.
Basılan parçanın yanında bir popover: bir alanın kutusunun altında ya da bir elastic tarih seçicinin bir parçasının yanında.

### sheet

> A sheet from the bottom edge.
Alt kenardan gelen bir sheet.

### dialog

> A dialog in the middle of the window, as wide as what it holds.
Pencerenin ortasında, içindeki kadar geniş bir dialog.

### adaptive

> A sheet in a window as narrow as a phone, within the thumb's reach, and a popover in a wider one. It is chosen as the picker opens, and stays while it is open.
Telefon kadar dar bir pencerede, başparmağın erişebildiği yerde bir sheet; daha geniş bir pencerede bir popover. Seçici açılırken seçilir ve açık olduğu sürece değişmez.
