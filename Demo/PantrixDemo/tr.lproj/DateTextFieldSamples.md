Bir gün için metin alanı: gün rakamlarla yazılır ya da kutunun sonundaki düğmenin açtığı takvimden seçilir. Etiket kutunun üstünde durur; alan bir `PantrixTextField` gibi çizilir.

- **Yalnız rakam.** Alan yalnız rakam alır; her parça tamamlanınca ayraç kendiliğinden gelir: Türkçede `18102026` `18.10.2026` olur, Amerikan İngilizcesinde `10182026` `10/18/2026`. Klavye rakamlarıyla açılır. Ayraçtan sonra silme tuşu önündeki rakamı siler.
- **Yapıştırılan gün.** Yazılmış bir gün yazıldığı gibi okunur: önce alanın sırasıyla, olmazsa yılı başta, ISO 8601 gibi. Türkçede `2026-10-18` de `18.10.2026` olur; iki haneli bir yıl bugünün çevresindeki yüz yıldandır (`18.10.26`, 2026). Böyle okunmayan bir metin rakamlarıyla girer.
- **Biçim.** `format` parçaların sırasını ve aralarındaki ayracı verir; varsayılanı temanın dilinden ve bölgesinden gelir: Türkçe ve Almanca `GG.AA.YYYY`, İngiltere ve Arapça `DD/MM/YYYY`, ABD `MM/DD/YYYY`, bilinmeyen bir dil ISO 8601 (`YYYY-MM-DD`). Alan boşken düzeni gösterir; VoiceOver onu parçaların sırası olarak okur ("Gün, Ay, Yıl").
- **Değer.** `value` bir bağdır ve alanın günü her değiştiğinde yazılır: takvimin aldığı tam bir gün, ya da alan boş, yarım, gün olmayan rakamlar ya da almadığı bir gün tuttuğunda nil. Yarım yazılan gün `value` nil iken ekranda kalır; dışarıdan gelen başka bir gün alana yazılır.
- **Kendi hatası.** Alan yanlış yazılanı kutunun altına kendisi yazar: alandan çıkınca tamamlanmamış bir tarih, takvimde olmayan bir gün (31 Şubat), `minDate` ile `maxDate` dışında bir gün, `isDateEnabled`'ın almadığı bir gün. Uygulamanın `error`'u önce gelir; mesajı `supportingText`'tir.
- **Takvim.** Düğmeyle, bir klavyede ⌥↓ ile ve salt okunur alanda kutuya basınca açılır. `presentation` neyde açılacağını söyler: varsayılan dar bir pencerede bir sheet, daha geniş pencerede kutunun altında bir popover; ya da her pencerede bir popover, bir sheet ya da bir dialog. Takvimde bir güne basmak günü alır ve takvimi kapatır; Escape ve dışarı basmak bir şey değiştirmeden kapatır. Klavyeyle açılınca odak seçili güne, yoksa bugüne geçer; kapanınca alana döner.
- **Üç biçim.** `value` alan biçim; `state` alan biçim (`PantrixDateTextFieldState`): `date` alanın günüdür, yazmak günü alana koyar, `text` yarım yazılmış alanı boş alandan ayırır; `field` alan biçim bir formun alanına bağlanır.
- **Tarih türü.** Günler `PantrixDate`'tir: bir yıl, bir ay ve bir gün; saati ve saat dilimi yoktur. `PantrixDate(_:offset:)` bir `Date`'in düştüğü günü, `PantrixDate.at(_:offsetAt:)` bir günün bir saatteki `Date`'ini verir.

## DateTextFieldBirthday: Doğum günü, yazarak
Bir doğum günü, yazarak: bugünden sonrası alınmaz. Takvim de açılır, ama uzak bir yılı yazmak daha çabuktur. Gün tamamlanınca altta yazılır; yarım bırakıp alandan çıkınca alan düzeni söyleyen hatasını gösterir.

## DateTextFieldDelivery: Hafta içi bir teslim günü
Önümüzdeki bir ay içinde, hafta içi bir teslim günü. Takvimde hafta sonları soluktur. Yazılan bir cumartesi alınmaz ve alan "Bu gün seçilemez" der; bir ay sonrası sınırı söyler.

## DateTextFieldPresentations: Takvim bir sheet'te ya da dialog'da
Takvim bir sheet'te açılır: telefonda parmağa yakın, ekranın genişliğinde. `presentation: .dialog` onu pencerenin ortasında bir dialog'da açar. Bir gün seçilince sheet kapanır ve gün alana yazılır.

## DateTextFieldErrorAndDisabled: Uygulamanın hatası ve devre dışı
Uygulamanın kendi hatası alanınkinden önce gelir: dolu bir gün `error` ve `supportingText` ile söylenir. Altındaki alan devre dışıdır: odak almaz, takvimi açılmaz.

## DateTextFieldReadOnly: Salt okunur: yalnız takvimden
Salt okunur bir alan yazılmaz: gün yalnız takvimden seçilir. Kutuya basmak da düğmesi gibi takvimi açar. Bir gün seçimi zorunlu olan, yazılanın yanlış anlaşılmaması gereken yerler için.

## DateTextFieldForm: Forma bağlı
Bir formun alanına bağlı: gün boşken "Kaydet" hatayı gösterir ve odağı alana gönderir. Hata alandan çıkınca da görünür; takvime geçmek alandan çıkmak sayılmaz. Gün olmayan rakamlar değeri nil bırakır, kural onu yakalar.

## DateTextFieldOnAState: Bir durumla, ISO 8601 biçiminde
Bir durumla: `state.date` alanın günü, `state.text` yazılan rakamlar. İkisi birlikte boş alanı yarım yazılmış alandan ayırır. ISO 8601 biçimi her dilde aynı okunur. Düğme durumun gününü değiştirir; alan onu kendisi yazar.

## DateTextFieldOwnFormat: Kendi biçimin
Alanın biçimi temanın dilinden gelir; `format` başkasını söyler. Dillerin çoğunun biçimi `PantrixDateFieldFormat`'ta hazırdır (`.dayMonthYearDots`, `.monthDayYearSlashes`, `.iso`, …); kendi biçimin parçaların sırası (`PantrixDateFieldOrder`) ve bir ayraçtır: buradaki ilki Japoncadaki gibi yıl başta, eğik çizgiyle. Biçimi değiştir: alanın günü aynı kalır, yalnızca yazılışı değişir.

## DateTextFieldAdaptive: Dar pencerede sheet
Varsayılan `presentation`, `.adaptive`: dar bir pencerede takvim alttan bir sheet'te açılır, parmağa yakın ve pencerenin genişliğinde; daha geniş pencerede kutunun altında bir popover'da. Karttaki pencere seçicisinden "Dar"ı, sonra "Orta"yı seç ve takvimi aç. Neyde açılacağı takvim açılırken seçilir: açıkken pencere değişse de değişmez.
