Bir gün için dolu bir metin alanı: `PantrixDateTextField`'ın dolu kutudaki hâli. Etiket kutunun içindedir: alan boş ve odaksızken yazının yerinde durur, odaklanınca yukarı çıkar ve düzen (`GG.AA.YYYY`) görünür.

- **Aynı alan.** Rakamlar, biçim, kendi hataları, takvim ve üç biçimi (`value`, `state`, `field`) `PantrixDateTextField`'ınkilerin aynısıdır; yalnız kutusu `PantrixFilledTextField` gibi çizilir.
- **Stil ve renkler.** `style` (`PantrixFilledTextFieldStyle`) ve `colors` (`PantrixFilledTextFieldColors`) kutunun, `pickerStyle` ve `pickerColors` takvimindir.

## DateFilledTextFieldBirthday: Doğum günü
Bir doğum günü, dolu kutuda: bugünden sonrası alınmaz. Etiket odaklanınca yukarı çıkar, düzen görünür.

## DateFilledTextFieldDialog: Takvim bir dialog'da
Hafta içi bir teslim günü; takvim pencerenin ortasında bir dialog'da açılır.

## DateFilledTextFieldErrorAndDisabled: Uygulamanın hatası ve devre dışı
Uygulamanın hatası ve devre dışı bir alan, dolu kutuda.

## DateFilledTextFieldForm: Forma bağlı
Bir formun alanına bağlı, dolu kutuda: gün boşken "Kaydet" hatayı gösterir.

## DateFilledTextFieldOnAState: Bir durumla
Bir durumla: `state.date` alanın günü, `state.text` yazılan rakamlar. İkisi birlikte boş alanı yarım yazılmış alandan ayırır. Düğme durumun gününü değiştirir; alan onu kendisi yazar.
