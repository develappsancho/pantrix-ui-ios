Sütunlardan bir saat seçmek: saatler, dakikalar ve 12 saatlik bir saatte günün yarısı. Seçici seçimin kendisidir: sayfada durur ya da bir popover'ın, bir dialog'un, bir sheet'in içine konur. Seçilen saat verilen bağa, `selected`'a yazılır.

- **Seçim.** Bir değere basmak bütün bir saati verir, öteki sütun olduğu gibi kalır. Henüz seçim yoksa bir saat ilk izinli dakikasıyla, bir dakika ilk izinli saatle gelir. Seçili değer sütunun ortasına kayar.
- **Seçilemeyen saatler.** `minTime` ve `maxTime` dışındaki dakikalar ve hiçbir dakikası arada kalmayan saatler soluk çizilir ve basılamaz. `maxTime` `minTime`'dan önceyse seçilebilen saatler gece yarısını geçer; 24 saatte saat sütunu `minTime`'ın saatiyle başlar.
- **Dakika adımı.** `minuteStep` dakikaların arasını verir: 15 ile 00, 15, 30 ve 45.
- **12 ya da 24 saat.** `is24Hour` seçicinin şeklini verir: `true` iki sütunla 22:00, `false` günün yarısının sütunuyla 10:00 PM (AM/PM, ÖÖ/ÖS, ص/م). Varsayılan her dilde 24 saattir. Ekranda aynı düzenle yazmak için `theme.strings.time(hour:minute:is24Hour:)`.
- **Klavye.** Her sütun bağlı bir klavye için tek bir duraktır. Oklar bir değer, Page Up ve Page Down altı saat ya da on beş dakika, Home ve End ilk ve son değeri seçer; rakam yazmak o değere atlar ("1" sonra "4" saat 14). ← ve → sütunlar arasında gezer.
- **VoiceOver.** Her sütunun adı değerlerinden önce, her değer bir düğme olarak okunur; seçilen saat kibarca duyurulur.
- **Boyut.** Bir satır 44 punto yüksekliktedir, bir parmağın en az istediği kadar. Sütun beş satır gösterir, gerisi kaydırılır.
- **Saat türü.** Saatler `PantrixTime`'dır: bir saat, bir dakika ve bir saniye; günü yoktur. Bir gün ve bir saat `PantrixDate.at(_:offsetAt:)` ile cihazın saatinde bir `Date` olur; `PantrixTime(_:offset:)` bir `Date`'in saatini verir.

## TimePickerInPopover: Popover'da çeyrek saatlik randevu
Bir düğme seçilen saati gösterir ve seçiciyi altında bir popover'da açar. Dakikalar çeyrek saat arayla; popover saat ve dakika seçilirken açık kalır, dışına basınca kapanır.

## TimePickerWorkingHours: Sayfada çalışma saatleri
Sayfada duran bir seçiciden çalışma saatleri içinde bir saat: 09:00 ile 17:30 arası, yarım saat arayla. Dışarıda kalan saatler soluk; seçilen saat altında yazılır.

## TimePickerWithDate: Dialog'da gün ve saat birlikte
Bir dialog'da bir toplantının günü ve saati. Saat, yer olduğunda takvimin yanında durur; ikisine yetmeyen bir pencerede, bir telefonda olduğu gibi, takvimin altına iner (`ViewThatFits`). Takvimdeki ve saatteki seçim bir taslaktır: "Tamam" ikisini `PantrixDate.at(_:offsetAt:)` ile cihazın saatinde bir `Date`'e çevirir; o an UTC olarak da yazılır.

## TimePickerTwelveOrTwentyFour: 12 ya da 24 saat
Bir hatırlatmanın saati, seçilen saat düzeniyle. `is24Hour` seçicinin şeklini verir: `true` iki sütun (00'dan 23'e, 22:00), `false` saatler 12'den 11'e ve günün yarısının sütunu (10:00 PM). Saat yine 24 saatlik bir `PantrixTime`'dır; yalnızca gösterimi değişir.

## TimePickerNightShift: Gece yarısını geçen saatler
Bir gece vardiyasının başlangıcı: 22:00 ile 06:00 arası, yarım saat arayla. `maxTime` `minTime`'dan önce olduğu için seçilebilen saatler gece yarısını geçer ve saat sütunu 22'den başlar: 22, 23, sonra 00'dan 06'ya, gecenin saatleri bir arada; ötekiler soluk, sütunun sonunda. Gece yarısından sonraki bir saat ertesi güne düşer, altta öyle yazılır.

## TimePickerColorsAndDisabled: Kendi renkleri ve devre dışı
Seçicinin kendi renkleri ve ölçüsü, bir anahtarla devre dışı. Seçili saatin dolgusu ve sütunların adları bilgi renginde; verilmeyen her renk temanındır. Seçicinin kenar boşluğu yok (`padding: 0`): kartın kendi boşluğunda durur. Anahtar kapalıyken seçici soluktur ve basılamaz, seçili saat yerinde kalır.
