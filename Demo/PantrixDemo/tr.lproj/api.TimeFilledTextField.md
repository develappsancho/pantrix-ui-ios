## PantrixTimeFilledTextField

> It is drawn as a `PantrixFilledTextField` is and takes digits alone: the colon comes in by itself after the hour, and a first digit that cannot start an hour is an hour of one digit, so `930` shows as `09:30`. While it is empty it shows the pattern, `SS:DD` in Turkish and `HH:MM` in English. A time that is pasted written out is read as it is written: `14:30`, `14.30`, `1430`, or `2:30 PM`. By a clock of twelve hours the half of the day stands in the box beside the digits, as a button that turns it, and `A` and `P` typed in the field set it.
Bir `PantrixFilledTextField` gibi çizilir ve yalnız rakam alır: iki nokta saatten sonra kendiliğinden gelir, saatin başı olamayan bir ilk rakam da tek haneli bir saattir; böylece `930` `09:30` görünür. Boşken düzeni gösterir: Türkçede `SS:DD`, İngilizcede `HH:MM`. Yazılmış olarak yapıştırılan bir saat yazıldığı gibi okunur: `14:30`, `14.30`, `1430` ya da `2:30 PM`. 12 saatlik bir saatte günün yarısı kutuda rakamların yanında, onu çeviren bir düğme olarak durur; alana yazılan `A` ve `P` de onu belirler.

### label

> What the field is for, in the box: over the text once there is one. A screen reader hears it as the field's name, and its picker's.
Alanın ne için olduğu, kutunun içinde: yazı varken onun üstünde. Ekran okuyucu onu alanın ve seçicisinin adı olarak duyar.

### tagKey

> The field's automation key: the field is `TimeFilledTextField_<tagKey>`, its button `TimeFilledTextFieldClock_<tagKey>`, its half of the day `TimeFilledTextFieldPeriod_<tagKey>`, the one that empties it `TimeFilledTextFieldClear_<tagKey>` and its picker `TimePicker_<tagKey>`. Without one they have no tag.
Alanın otomasyon anahtarı: alan `TimeFilledTextField_<tagKey>`, düğmesi `TimeFilledTextFieldClock_<tagKey>`, günün yarısı `TimeFilledTextFieldPeriod_<tagKey>`, alanı boşaltan düğme `TimeFilledTextFieldClear_<tagKey>`, seçicisi `TimePicker_<tagKey>` olur. Anahtar verilmezse etiketleri yoktur.
