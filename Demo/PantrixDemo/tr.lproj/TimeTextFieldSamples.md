Günün bir saati için metin alanı: saat rakamlarla yazılır ya da kutunun sonundaki düğmenin açtığı saat seçiciden seçilir. Etiket kutunun üstünde durur; alan bir `PantrixTextField` gibi çizilir.

- **Yalnız rakam.** Alan en çok dört rakam alır; saat tamamlanınca iki nokta kendiliğinden gelir: `1430` `14:30` olur. Saatin başı olamayan bir ilk rakam tek haneli bir saattir: `930` `09:30` olur. Klavye rakamlarıyla açılır.
- **Yapıştırılan saat.** Yazılmış bir saat yazıldığı gibi okunur: `14:30`, `14.30`, `1430`, ya da günün yarısıyla `2:30 PM`, Türkçede `ÖS 2:30`. Dakikadan sonra yazılan saniye bırakılır.
- **12 saat.** `is24Hour: false` ile saatler 01–12 yazılır ve günün yarısı kutuda rakamların yanında bir düğme olarak durur: basmak onu çevirir, alana yazılan bir A ya da P de onu belirler. Varsayılan 24 saattir, seçicideki gibi.
- **Değer.** `value` bir bağdır ve alanın saati her değiştiğinde yazılır: alanın aldığı tam bir saat, ya da alan boş, yarım, saat olmayan rakamlar ya da almadığı bir saat tuttuğunda nil. Yarım yazılan saat `value` nil iken ekranda kalır; dışarıdan gelen başka bir saat alana yazılır, saniyesi saat ile dakika yeniden yazılana dek korunur.
- **Kendi hatası.** Alan yanlış yazılanı kutunun altına kendisi yazar: alandan çıkınca tamamlanmamış bir saat, saatte olmayan bir saat (25:00), `minTime` ile `maxTime` dışında bir saat. `minTime` `maxTime`'dan sonraysa saatler gece yarısını geçer, bir gece vardiyası gibi. Uygulamanın `error`'u önce gelir; mesajı `supportingText`'tir.
- **Seçici.** Düğmeyle, bir klavyede ⌥↓ ile ve salt okunur alanda kutuya basınca açılır; `presentation` neyde açılacağını seçer: varsayılan dar pencerede sheet, daha genişte popover; ya da her pencerede popover, sheet ya da dialog. Seçicide her basış saati hemen alana yazar ve seçici açık kalır, böylece önce saat, sonra dakika seçilir; Escape ve dışarı basmak kapatır. Klavyeyle açılınca odak seçili saate, yoksa şimdiki saate geçer. `minuteStep` yalnız seçicinin dakikalarını belirler; aradaki bir dakika yazılabilir.
- **Üç biçim.** `value` alan biçim; `state` alan biçim (`PantrixTimeTextFieldState`): `time` alanın saatidir, `text` yarım yazılmış alanı boş alandan ayırır; `field` alan biçim bir formun alanına bağlanır.
- **Saat türü.** Saatler `PantrixTime`'dır: bir saat, bir dakika ve bir saniye; günü yoktur. Bir gün ve bir saat `PantrixDate.at(_:offsetAt:)` ile cihazın saatinde bir `Date` olur.

## TimeTextFieldMeeting: Toplantı başlangıcı, çeyrek saatlerle
Bir toplantının başlangıcı, çeyrek saatlerle: seçicinin dakikaları on beşer dakika arayla gelir. Yazarken aradaki bir dakika da alınır. Saat tamamlanınca altta yazılır.

## TimeTextFieldWorkingHours: Çalışma saatleri içinde
Çalışma saatleri içinde bir arama: 09:00'dan önce ya da 18:00'den sonra yazılan bir saat alınmaz ve alan iki ucu söyler. Seçicide aralık dışındaki saatler soluktur ve basılmaz.

## TimeTextFieldTwelveHours: 12 saatlik saat
12 saatlik bir saat: saatler 01–12 yazılır, günün yarısı kutuda rakamların yanında durur. Ona basmak ÖÖ ile ÖS arasında çevirir; seçicide de üçüncü bir sütun olarak gelir.

## TimeTextFieldPresentations: Seçici bir sheet'te ya da dialog'da
Seçici bir sheet'te açılır: telefonda parmağa yakın, ekranın genişliğinde. `presentation: .dialog` onu pencerenin ortasında bir dialog'da açar. Sheet her basışta açık kalır; dışarı basmak ya da aşağı sürüklemek onu kapatır.

## TimeTextFieldErrorAndDisabled: Uygulamanın hatası ve devre dışı
Uygulamanın kendi hatası alanınkinden önce gelir: dolu bir saat `error` ve `supportingText` ile söylenir. Altındaki alan devre dışıdır: odak almaz, seçicisi açılmaz.

## TimeTextFieldReadOnly: Salt okunur: yalnız seçiciden
Salt okunur bir alan yazılmaz: saat yalnız seçiciden seçilir. Kutuya basmak da düğmesi gibi seçiciyi açar. Saatin bir listeden seçilmesi gereken yerler için.

## TimeTextFieldForm: Forma bağlı
Bir formun alanına bağlı: saat boşken "Kaydet" hatayı gösterir ve odağı alana gönderir. Hata alandan çıkınca da görünür; seçiciye geçmek alandan çıkmak sayılmaz. Saat olmayan rakamlar değeri nil bırakır, kural onu yakalar.

## TimeTextFieldOnAState: Bir durumla
Bir durumla: `state.time` alanın saati, `state.text` yazılan rakamlar. İkisi birlikte boş alanı yarım yazılmış alandan ayırır. Düğme durumun saatini değiştirir; alan onu kendisi yazar, 12 saatte günün yarısıyla birlikte.
