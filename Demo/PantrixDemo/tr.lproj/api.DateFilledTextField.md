## PantrixDateFilledTextField

> It is drawn as a `PantrixFilledTextField` is and takes digits alone: the format's mark comes in by itself as each part of the day is whole, so `18102026` shows as `18.10.2026` in Turkish and `10182026` as `10/18/2026` in American English. While it is empty it shows the pattern, `GG.AA.YYYY` or `MM/DD/YYYY`. A day that is pasted written out is read as it is written, in the format's order or else with the year first.
Bir `PantrixFilledTextField` gibi çizilir ve yalnız rakam alır: günün her parçası tamamlanınca biçimin ayracı kendiliğinden gelir; `18102026` Türkçede `18.10.2026`, `10182026` Amerikan İngilizcesinde `10/18/2026` görünür. Boşken düzeni gösterir, `GG.AA.YYYY` ya da `MM/DD/YYYY`. Yazılmış olarak yapıştırılan bir gün yazıldığı gibi okunur: biçimin sırasıyla, olmazsa yılı başta.

### label

> What the field is for, in the box: over the text once there is one. A screen reader hears it as the field's name, and its calendar's.
Alanın ne için olduğu, kutunun içinde: bir metin olunca onun üstünde. Ekran okuyucu onu alanın ve takviminin adı olarak duyar.

### tagKey

> The field's automation key: the field is `DateFilledTextField_<tagKey>`, its button `DateFilledTextFieldCalendar_<tagKey>`, the one that empties it `DateFilledTextFieldClear_<tagKey>` and its calendar `DatePicker_<tagKey>`. Without one they have no tag.
Alanın otomasyon anahtarı: alan `DateFilledTextField_<tagKey>`, düğmesi `DateFilledTextFieldCalendar_<tagKey>`, onu boşaltan düğme `DateFilledTextFieldClear_<tagKey>`, takvimi `DatePicker_<tagKey>` adını alır. Anahtar verilmezse etiketleri yoktur.
