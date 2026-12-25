## PantrixTimeTextField

> A field a time is typed in, in digits, or chosen from a picker that a button at the box's end opens.
Bir saatin rakamlarla yazıldığı ya da kutunun sonundaki düğmenin açtığı seçiciden seçildiği alan.

> It is drawn as a `PantrixTextField` is and takes digits alone: the colon comes in by itself after the hour, and a first digit that cannot start an hour is an hour of one digit, so `930` shows as `09:30`. While it is empty it shows the pattern, `SS:DD` in Turkish and `HH:MM` in English. A time that is pasted written out is read as it is written: `14:30`, `14.30`, `1430`, or `2:30 PM`. By a clock of twelve hours the half of the day stands in the box beside the digits, as a button that turns it, and `A` and `P` typed in the field set it.
Bir `PantrixTextField` gibi çizilir ve yalnız rakam alır: iki nokta saatten sonra kendiliğinden gelir, saatin başı olamayan bir ilk rakam da tek haneli bir saattir; böylece `930` `09:30` görünür. Boşken düzeni gösterir: Türkçede `SS:DD`, İngilizcede `HH:MM`. Yazılmış olarak yapıştırılan bir saat yazıldığı gibi okunur: `14:30`, `14.30`, `1430` ya da `2:30 PM`. 12 saatlik bir saatte günün yarısı kutuda rakamların yanında, onu çeviren bir düğme olarak durur; alana yazılan `A` ve `P` de onu belirler.

> `value` is the time the field holds: a whole one that it takes, as it is typed or chosen, and nil while the field is empty, half typed, or holds digits that make no time or one it does not take. The field keeps what is typed itself, so a time that is half typed stays on the screen while `value` is nil.
`value` alanın tuttuğu saattir: yazıldıkça ya da seçildikçe alanın aldığı tam bir saat; alan boşken, yarım yazılmışken, saat etmeyen rakamlar ya da almadığı bir saati tutarken nil. Alan yazılanı kendisi tutar; böylece yarım yazılmış bir saat `value` nil iken ekranda kalır.

> The field says itself what is wrong with what is typed: digits that make no whole time, once the person has left it; a time that the clock has not, 25 o'clock; and one before `minTime` or after `maxTime`. A value pressed in the picker is the field's at once and leaves it open, so that the minute can be chosen after the hour.
Alan yazılanın nesinin yanlış olduğunu kendisi söyler: kullanıcı alandan çıkınca tam bir saat etmeyen rakamlar; saatte olmayan bir saat, 25:00 gibi; `minTime`'dan önce ya da `maxTime`'dan sonra bir saat. Seçicide basılan bir değer hemen alanındır ve seçiciyi açık bırakır, böylece saatten sonra dakika seçilebilir.

### error

> Whether the time is wrong for a reason of the caller's: one that is taken already.
Saatin çağırana ait bir nedenle yanlış olup olmadığı: önceden alınmış bir saat gibi.

### is24Hour

> Whether the hours of a day are counted, 00 to 23, or those of its halves, by a clock of twelve.
Saatlerin günün tamamıyla, 00'dan 23'e mi, yoksa 12 saatlik bir saatle, günün yarılarıyla mı sayıldığı.

### label

> What the field is for, over the box. A screen reader hears it as the field's name, and its picker's.
Alanın ne için olduğu, kutunun üstünde. Ekran okuyucu onu alanın ve seçicisinin adı olarak duyar.

### maxTime

> The last time the field takes, or nil for no last.
Alanın aldığı son saat; sınır yoksa nil.

### minTime

> The first time the field takes, or nil for no first. Where it is after `maxTime` the times run past midnight, a night's.
Alanın aldığı ilk saat; sınır yoksa nil. `maxTime`'dan sonraysa saatler gece yarısını geçer, bir gecenin saatleri gibi.

### minuteStep

> How many minutes apart the picker's minutes are, 1 to 60. A minute typed between them is taken.
Seçicinin dakikalarının kaç dakika arayla geldiği, 1 ile 60 arası. Aralarında yazılan bir dakika alınır.

### pickerStyle

> The picker's own changes to the theme's `PantrixTimePickerStyle`.
Seçicinin, temanın `PantrixTimePickerStyle`'ında yaptığı değişiklikler.

### presentation

> What the picker opens in: a sheet in a window as narrow as a phone and a popover under the box in a wider one, unless told.
Seçicinin neyde açıldığı: başkası söylenmedikçe telefon kadar dar bir pencerede bir sheet, daha genişte kutunun altında bir popover.

### readOnly

> Whether the time can only be chosen from the picker, and not typed. A press on the box opens it.
Saatin yazılamayıp yalnız seçiciden mi seçilebildiği. Kutuya basmak seçiciyi açar.

### tagKey

> The field's automation key: the field is `TimeTextField_<tagKey>`, its button `TimeTextFieldClock_<tagKey>`, its half of the day `TimeTextFieldPeriod_<tagKey>`, the one that empties it `TimeTextFieldClear_<tagKey>` and its picker `TimePicker_<tagKey>`. Without one they have no tag.
Alanın otomasyon anahtarı: alan `TimeTextField_<tagKey>`, düğmesi `TimeTextFieldClock_<tagKey>`, günün yarısı `TimeTextFieldPeriod_<tagKey>`, alanı boşaltan düğme `TimeTextFieldClear_<tagKey>`, seçicisi `TimePicker_<tagKey>` olur. Anahtar verilmezse etiketleri yoktur.

### value

> The time the field holds, or nil. One that is set to another time is written in, and nil empties a field that holds one.
Alanın tuttuğu saat ya da nil. Verilen başka bir saat alana yazılır, nil ise saat tutan bir alanı boşaltır.

### state

> The digits typed and the time they make, for a caller that keeps them: its `text` tells a field that is half typed from an empty one.
Yazılan rakamlar ve onların ettiği saat, bunları kendisi tutan bir çağıran için: `text`'i yarım yazılmış bir alanı boş bir alandan ayırır.

> Makes the field of a form, which shows the form's message and is in it by its name. The field is checked as the person leaves it; going to its picker and back is not leaving it.
Bir formun alanını kurar: alan formun mesajını gösterir ve formda adıyla yer alır. Kullanıcı alandan çıkınca denetlenir; seçicisine gidip dönmek alandan çıkmak değildir.

### field

> The form's field: its value is the time, its error the message under the box, and its name the automation key. Digits that make no time leave the value nil, for a rule that a time is required.
Formun alanı: değeri saattir, hatası kutunun altındaki mesajdır, adı otomasyon anahtarıdır. Saat etmeyen rakamlar değeri nil bırakır; saati zorunlu kılan bir kural bunun içindir.

## PantrixTimeTextFieldState

> What a time field holds, for a caller that keeps it itself: the digits typed into it so far, and the time they make.
Bir saat alanının tuttuğu, onu kendisi tutan bir çağıran için: şimdiye dek yazılan rakamlar ve onların ettiği saat.

### initial

> The time the field starts with, or nil for an empty one.
Alanın başladığı saat; boş bir alan için nil.

### time

> The time the field takes: nil while it is empty, while what is typed is no whole time, names no time of the clock, or is a time the field does not take. Setting it writes the time into the field, and nil empties it. Its second is kept while its hour and minute are not typed over.
Alanın aldığı saat: alan boşken, yazılan tam bir saat değilken, saatte olmayan bir saati söylerken ya da alanın almadığı bir saatken nil. Onu yazmak saati alana koyar, nil alanı boşaltır. Saniyesi, saat ile dakika yeniden yazılmadıkça korunur.

### text

> The digits typed so far, without the mark the field shows between the hour and the minute: `143` for `14:3`. It tells a field that is half typed from an empty one, where `time` is nil for both.
Şimdiye dek yazılan rakamlar, alanın saatle dakika arasında gösterdiği işaret olmadan: `14:3` için `143`. `time` ikisi için de nil iken yarım yazılmış bir alanı boş bir alandan ayırır.

### clear

> Empties the field: no digit is left, and no time.
Alanı boşaltır: ne rakam kalır ne saat.
