Adını gösterdiği kontrolün yanında duran kısa etiket: yalnızca ikon gösteren bir düğmenin adı, kesilen bir etiketin tamamı. Kontrolün zaten söylediği şeyi gösterir: VoiceOver kontrolün kendisini okur, etiket ondan gizlidir. Bu yüzden kontrolün `accessibilityLabel`'ı ya da metni aynı sözcükler olmalıdır; tooltip yeni bir şey söylenecek yer değildir.

Kendiliğinden çıkar ve uygulamadan hiçbir şey almaz: odak almaz, kontrol çalışmaya devam eder. Adı soran uzun basış dışında hiçbir basışı kontrolden almaz.

- **İmleç.** İmleç kontrolün üzerinde stilin `pointerRestMillis` süresi kadar durunca çıkar, ayrılınca gider. İmleç etiketin üzerine geçip orada durabilir. Kontrole tıklamak etiketi kaldırır; imleç ayrılıp geri gelene kadar yeniden çıkmaz.
- **Klavye.** Escape etiketi kaldırır, odak olduğu yerde kalır. Tek başına odak etiket çıkarmaz.
- **Dokunma.** Kontrole uzun basınca çıkar ve yanına bir sonraki basışa kadar kalır. Adı soran uzun basış kontrole basmaz; kısa dokunuş yalnızca kontrole basar ve etiket çıkarmaz.
- **Yön.** `side` etiketin kontrolün hangi yanında duracağını söyler: söylenmezse üstte. Etiket o yanda kontrole ortalanır; yer yoksa karşı yana geçer ve pencerenin kenarlarına stilin `margin`'inden fazla yaklaşmaz.
- **Durum.** Etiketin açık olup olmadığı tek bir durumdur (`state`): imleç ve uzun basış onu değiştirir. Ekran da değiştirebilir: `@State`'inde bir `PantrixTooltipState` tutar, `show()` ve `dismiss()` çağırır.
- **Kapatılabilir.** `enabled: false` etiketi kaldırır ve çıkmasını engeller: adı zaten görünen bir kontrol için.
- **Kendiliğinden kalkar.** Kontrol bir dialog'un, sheet'in ya da açık bir popover'ın altında kalınca, görünür alandan kayıp çıkınca ve pencerenin boyutu değişince etiket kaldırılır.
- **Tek etiket.** Pencerede aynı anda tek etiket durur: yenisi çıkınca öncekisi gider.
- **Renkler ve stil.** Etiket temanın ters tonundadır: açık temada koyu, koyu temada açık. `colors` (`PantrixTooltipColors`) kendi rengini; `style` (`PantrixTooltipStyle`) köşeleri, boşlukları, en çok genişliği ve imlecin bekleyişini verir.
- **Hangi kontrole.** Çapa basılan bir kontroldür, bir düğme ya da bir ikon, ya da yalnızca okunan bir metin. Kendi uzun basışı olan bir kontrol, bir metin alanı ya da seçilebilen bir metin, o basışı tooltip'e kaptırır.

## TooltipToolbar: Araç çubuğu
En yalın hâli: `PantrixTooltip` adını gösterdiği kontrolü sarar. Yalnızca ikon gösteren dört düğmenin adını tooltip gösterir, VoiceOver'a `accessibilityLabel` söyler: ikisi aynı sözcüklerdir.

Parmağını bir düğmenin üzerinde tut ya da imleçle üzerinde dur: adı çıkar. Kısa dokunuş ve tıklama düğmeye basar; adı soran uzun basış basmaz. Kartın "Son olay" satırı en son hangi düğmeye basıldığını söyler.

## TooltipSides: Yön
`side` etiketin kontrolün hangi yanında duracağını söyler; etiket o yanda kontrole ortalanır. Söylenmezse üstte durur: `.top`. `.start` ve `.end` yazı yönüne göre değişir: soldan sağa yazılan bir satırda `.start` soldur. İstenen yanda yer yoksa etiket karşı yana geçer.

## TooltipCutLabel: Kesilen etiket
Sütununa sığmadığı için tek satırda kesilen bir dosya adı: tooltip adın tamamını gösterir. Etiket stilin `maxWidth`'inden geniş olmaz; uzun ad onda satır atlar.

Çapa burada basılan bir kontrol değil, yalnızca okunan bir metindir: parmak üzerinde tutulunca ya da imleç üzerinde durunca etiket çıkar.

## TooltipHintFromTheScreen: Ekranın gösterdiği ipucu
Etiketin açık olup olmadığı bir durumdur ve ekran onu kendisi tutabilir: bir `PantrixTooltipState`. `hint.show()` etiketi kimse kontrole dokunmadan çıkarır: ilk açılışta bir ipucu, az önce değişen bir kontrolün adı. `hint.dismiss()` ya da başka bir yere basmak kaldırır.

İmleç ve uzun basış da aynı durumu değiştirir: `hint.visible`, kim çıkarmış olursa olsun, etiketin açık olup olmadığını söyler.

## TooltipTurnedOff: Kapatılabilir
`enabled` false iken hiçbir şey etiketi çıkarmaz; açıkken çıkmış olan da kalkar. Adı zaten görünen bir kontrol içindir. Anahtarı aç: düğmenin tooltip'i çalışmaya başlar.

## TooltipOwnStyle: Kendi stili
`style` yalnızca bu tooltip'in geometrisini değiştirir: `PantrixTooltipStyle`'ın verilen alanları değişir, gerisi temanın stilinden gelir. İlk düğmenin etiketi imleç üzerine gelir gelmez çıkar: `pointerRestMillis: 0`. İkincisinin etiketi tam yuvarlak köşelidir (`.full`), metnin çevresinde daha çok boşluk vardır ve düğmeden 12 punto uzakta durur.

`pointerRestMillis` yalnızca imlecin bekleyişidir, kütüphanenin stilinde 400 milisaniye: parmak etiketi yarım saniye basılı tutulunca çıkarır.

## TooltipOwnColors: Kendi renkleri
Renk verilmeyince etiket temanın ters tonundadır: açık temada koyu, koyu temada açık. `colors` etikete verilen renkleri verir: burada temanın hiçbir rolünde olmayan, uygulamanın kendi moru. `PantrixTooltipColors`'ın yalnızca verilen alanları değişir.

Rolü olmayan bir dolguda `content` de verilir: o dolgunun üstünde neyin okunduğunu tema bilmez. Dolgu temanın bir rolünün rengiyse, `theme.colors.primary.color` gibi, metin kendiliğinden o rolün eş rengini alır.

## TooltipOnAPopoversButton: Popover açan düğmede
Popover açan bir düğmenin tooltip'i: `PantrixTooltip` popover'ın `anchor`'ının içindedir. Popover açılınca düğme onun altında kalır ve etiket kalkar. Popover kapanınca da geri gelmez: o sırada kimse düğmenin adını sormuyordur.

## TooltipInADialog: Dialog içinde
Dialog'un içindeki düğmelerin tooltip'i: etiket dialog'un içindeki kontrolün yanında, yer gerekince dialog'un üstünde durur. Dialog açıkken alttaki sayfaya, onun tooltip'lerine de, ulaşılmaz. Dialog kapanınca etiket onunla birlikte gider; Escape önce etiketi, sonra dialog'u kapatır.

## TooltipIconWhereItIsNarrow: Dar yerde ikon, geniş yerde yazı
Yer darken yalnızca ikon, genişken yazılı düğme. Düğme kendi yerini `PantrixWindowReader` ile öğrenir: dar yerde, dik tutulan bir iPhone'da olduğu gibi, adını tooltip gösterir; geniş yerde, bir iPad'de olduğu gibi, ad düğmenin üzerinde yazar ve tooltip yoktur.

`PantrixWindowReader` verilen yeri doldurur, bu yüzden ona bir yükseklik verilir. Yer sınırı geçince bir düğme ötekinin yerini alır ve açık bir etiket adını gösterdiği düğmeyle birlikte gider; pencerenin boyutu değişince etiket ayrıca kaldırılır.

## TooltipRoomThatNarrows: Pencere aynıyken daralan yer
Pencere aynı kalırken daralan bir yer: sürüklenen bir bölme ya da kayarak açılan bir yan menü gibi. Düğmeye bas: kutu üç saniye sonra genişler ya da daralır. O üç saniye içinde ikonun etiketini ya da popover'ı aç: yer değişince onları taşıyan düğmeler gider, etiket ve popover da onlarla birlikte.

`ViewThatFits` ikisi yan yana sığıyorsa adları yazılı düğmeleri, sığmıyorsa iki ikonu gösterir. Açık bir etiket ve açık bir popover pencerenin üstünde birer katmandır ve bir katman, açıldığı görünüm ekrandan ayrılınca kapanır.
