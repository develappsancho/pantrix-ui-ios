Ay ay gezilen bir takvimden bir gün ya da bir aralık seçmek. Takvim seçimin kendisidir: sayfada durur ya da bir popover'ın, bir dialog'un, bir sheet'in içine konur. Seçilen gün verilen bağa, `selected`'a, seçilen aralık `selectedRange`'e yazılır.

- **Gezinme.** Oklar ayı çevirir; başlığa basınca günlerin yerine yıllar açılır, bir yıl seçilince takvim o yılın aynı ayına döner. Seçilen gün ekranda değilse takvim onun ayına gider.
- **Seçilemeyen günler.** `minDate` ve `maxDate` dışındaki günler ve `isDateEnabled`'ın almadığı günler soluk çizilir ve basılamaz; oklar iki ucun ötesine geçmez.
- **Aralık.** İlk basış aralığın başını, ikincisi sonunu seçer; baştan önceki bir güne basmak aralığı oradan yeniden başlatır. Son gün seçilirken imlecin altındaki güne kadar olan günler daha açık bir renkle gösterilir.
- **Klavye.** Takvim bağlı bir klavye için tek bir duraktır. Oklar bir gün ya da bir hafta, Page Up ve Page Down bir ay, Shift ile bir yıl, Home ve End haftanın ilk ve son gününe götürür; Return ve Boşluk seçer.
- **VoiceOver.** Her gün haftanın günüyle tam okunur ("17 Ekim 2026 Cumartesi"); seçili, bugün, aralığın başı, arası ve sonu söylenir. Ay değişince yeni ay kibarca duyurulur.
- **Hafta.** Dilin gününden başlar: İngilizcede Pazar, Türkçede Pazartesi, Arapçada Cumartesi; `firstDayOfWeek` ile değişir.
- **Bugün.** Halkalı gün ekranın saatinin bugünüdür ve gece yarısı kendiliğinden döner. Ekranın saati ortamdaki `pantrixClock`'tur, varsayılanı cihazınki (`PantrixClock.system`); başka bir yerin günü `today` ile ya da bütün ekran için `pantrixClock` ile verilir.
- **Boyut.** Bir günün yeri 44 puntodur, bir parmağın en az istediği kadar. Dar bir yerde günler sığacak kadar küçülür; yer çoksa sütunlar genişler, her biri en çok 66 puntoya.
- **Tarih türü.** Günler `PantrixDate`'tir: bir yıl, bir ay ve bir gün; saati ve saat dilimi yoktur. `PantrixDate(_:offset:)` bir `Date`'in düştüğü günü, `PantrixDate.at(_:offsetAt:)` bir günün bir saatteki `Date`'ini verir.

## DatePickerInPopover: Popover'da tek gün
Bir düğme seçilen günü gösterir ve takvimi altında bir popover'da açar; bir gün seçilince popover kapanır. Bugünden önceki günler seçilemez. Bir popover kendiliğinden en çok 320 punto yüksekliktedir: `maxHeight` buna bütün ayın sığacağı yeri verir.

## DatePickerWeekdayRange: Sayfada hafta içi bir aralık
Sayfada duran bir takvimden bir izin aralığı: yalnızca hafta içi günler uç olabilir, hafta her dilde Pazartesi başlar. Seçilen aralık takvimin altında yazılır.

## DatePickerInDialog: Dialog'da sınırlı günler
Bir dialog'da önümüzdeki otuz günden biri. Takvimdeki seçim bir taslaktır: "Tamam" onu kabul eder, "Vazgeç" ya da dialog'un dışına basmak bırakır.

## DatePickerInSheet: Sheet'te doğum günü, yıllarla
Bir sheet'te doğum günü: bugünden sonrası seçilemez. Uzak bir yıl başlığa basıp yıllardan seçilir; takvim o yılın aynı ayına döner. Takvim sheet'in genişliğini doldurur: sütunları genişler, çok geniş bir sheet'te ortada durur (`.frame(maxWidth: .infinity)`).

## DatePickerAnotherToday: Başka bir yerin bugünü
Takvimin bugünü cihazın saatine göre değil, bir otelin saatine göre: `today` bugünün halkasını verir, `minDate` de onunla seçilebilen ilk günü. Kiritimati (UTC+14) ile Pago Pago (UTC-11) arasında 25 saat vardır, ikisinde her an başka bir gündür: yer değişince halka ve ilk gün bir ya da iki gün kayar.

Verilmezse `today` ekranın saatinin günüdür ve gece yarısı kendiliğinden döner; `PantrixToday` da içeriğine o günü verir. Bu örnek otelin gününü yalnızca çizilirken okur.

## DatePickerScreenClock: Ekranın saati
Bütün bir ekranın saati: `.environment(\.pantrixClock, clock)` otelin saatini verir ve içindeki her şey onu okur. Takvime `today` verilmedi; halkası, `PantrixToday` ve saatin kendisi otelin saatindedir. Bir önizleme ya da bir test ekranı böyle bir günde ve bir saatte gösterir: `PantrixClock(now:utcOffset:)` kendi anını da alır.

## DatePickerColorsAndDisabled: Kendi renkleri ve devre dışı
Takvimin kendi renkleri ve ölçüsü, bir anahtarla devre dışı. Aralığın uçları başarı renginde, arası onun açık dolgusunda, bugünün halkası uyarı renginde; verilmeyen her renk temanındır. Takvimin kenar boşluğu yok (`padding: 0`): kartın kendi boşluğunda durur. Anahtar kapalıyken takvim soluktur: ne gün seçilir ne ay değişir, seçili aralık yerinde kalır.
