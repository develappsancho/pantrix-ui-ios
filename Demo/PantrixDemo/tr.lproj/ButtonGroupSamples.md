Aynı önemde birkaç eylem, tek bir kontrol gibi çizilmiş ya da aralarında aynı boşlukla yan yana: bir araç çubuğu, bir sayaç, bir dialog'un altındaki iki düğme.

Grup hiçbir şey seçmez ve hiçbir düğmesi seçili kalmaz. Birkaç seçenekten birinin seçili kaldığı yerde `PantrixSegmentButton` kullanılır: hangisinin seçili olduğunu o söyler.

- **Bitişik ya da ayrık.** `attached` açıkken, ki varsayılanı budur, düğmeler birbirine değer: grubun tek bir şekli, çevresinde tek bir kenarı ve düğmelerin arasında birer çizgisi vardır. Kapalıyken aynı düğmeler aralarında bir boşlukla, her biri kendi şekli ve kenarıyla durur.
- **Satır ya da sütun.** `orientation` düğmeleri yan yana ya da alt alta dizer. Sütunda hepsi en geniş olan kadar geniştir.
- **Genişlik.** Satırda her düğme söylediği kadar geniştir. Dar bir yerde kısa olanlar bütün kalır, uzun olanlar kalan yeri paylaşır; `equalWidth` ile hepsi grubun genişliğini eşit paylaşır.
- **Etiketli ya da yalnızca ikon.** `PantrixGroupButton`'ın iki başlatıcısı vardır: bir etiket, önünde bir ikonla ya da ikonsuz; ya da yalnızca bir ikon. Yalnızca ikon olan düğmede `accessibilityLabel` zorunludur.
- **Her düğme bir düğmedir.** VoiceOver her birinde durur, adını ve rolünü söyler; her biri kendi odak halkasını çizer ve kendi basışını bildirir.
- **Düğmenin kendi hâli.** `enabled`, `loading`, `variant` ve `colors` her `PantrixGroupButton`'da ayrı verilebilir. Grubun `variant`, `size` ve `colors` değerleri bütün düğmeler içindir, gruba verilen `.disabled(_:)` de.
- **Dokunma hedefi.** Bitişik grup 44 puntoluk dokunma hedefini bir kez, kendi çevresinde ayırır; düğmelerinin her biri grup boyunca en az o kadar uzundur.
- **Otomasyon.** Düğmeler grubun test etiketi içinde adlandırılır: `ButtonGroup_clipboard.Button_copy`. Yalnızca ikon olan düğme `IconButton` olarak, anahtarı olmayan düğme sırasıyla etiketlenir.

## ButtonGroupToolbar: Bitişik bir araç çubuğu
En az yazılan hâli: bir düğme listesi. Grup bitişiktir ve varyantı `.outline`'dır: çevresinde tek kenar, düğmelerin arasında birer çizgi vardır, köşeler yalnızca grubun iki ucundadır.

İlk düğmenin etiketinin önünde bir ikon var; sonuncusu yalnızca bir ikondur ve ne yaptığını `accessibilityLabel` ile söyler. Her düğme kendi başına bir düğmedir: VoiceOver her birinde durur ve adını söyler. Bir düğmeye bas: alttaki satır son eylemi söyler.

## ButtonGroupStepper: Yalnızca ikonlardan bir sayaç
Yalnızca ikonlardan oluşan bir sayaç, `.soft` varyantında. Yalnızca ikon olan düğme `PantrixGroupButton`'ın ikinci başlatıcısıyla yazılır ve `accessibilityLabel` orada zorunludur: bir düğme hiçbir zaman süs değildir.

`enabled` her düğmede ayrı verilir: alt sınırda eksi düğmesi basılamaz, artı basılır.

## ButtonGroupDescribedLabels: Açıklamasıyla okunan etiketler
Yazı boyutunu değiştiren iki düğme. Etiketleri "A-" ve "A+": görene yeter, ama sesli okununca bir anlam taşımaz. Bu yüzden her birinin bir `accessibilityLabel`'ı vardır ve VoiceOver etiketi değil yalnızca onu okur: "Yazıyı küçült", "Yazıyı büyüt".

## ButtonGroupVariants: Varyantlar
`variant` kendi varyantı olmayan her düğmenin varyantıdır; verilmezse `.outline`. Kenarı olan varyantlarda, `.outline` ve `.subtle`'da, grubun çevresinde tek bir kenar vardır ve aradaki çizgiler o renktedir. Kenarı olmayanlarda yalnızca düğmelerin arasındaki çizgiler çizilir.

## ButtonGroupSizes: Boyutlar
`size` gruptaki bütün düğmelerin boyutudur, böylece hepsi aynı hizada durur: burada `.small`, `.medium` ve `.large`. Verilmezse `.medium`'dur.

## ButtonGroupColumn: Alt alta eylemler
`orientation: .vertical` düğmeleri alt alta dizer: hepsi en geniş olan kadar geniştir. Bitişik bir sütunda köşeler grubun üstünde ve altındadır, çizgiler düğmelerin arasında yatay durur.

Silen eylem kendi varyantını taşır: `PantrixGroupButton`'ın `variant`'ı o düğmede grubunkinin yerine geçer.

## ButtonGroupApartAndEqual: Ayrık ve eşit genişlikte
Bir dialog'un altındaki iki eylem. `attached: false` ile ayrık dururlar: her biri kendi şekli ve kenarıyla, stilin boşluğu kadar arayla. `equalWidth: true` ile grubun genişliğini eşit paylaşırlar; grup burada en fazla 360 punto genişliğindedir.

`loading` düğmenin kendi hâlidir: "Sil" basılınca kısa bir süre yükleniyor görünür ve o sırada basılamaz. "Vazgeç" yüklemeyi durdurur.

## ButtonGroupNarrowRoom: Dar bir yerde
Aynı üç düğme, 280 punto genişliğinde bir yerde iki kez. Satırda her düğme söylediği kadar geniştir; yer yetmeyince kısa olanlar bütün kalır ve uzun olan kalan yeri alır, etiketi üç noktayla kesilir.

İkinci grupta `equalWidth: true`: üç düğme genişliği eşit paylaşır, uzun etiket daha erken kesilir.

## ButtonGroupRoleColors: Bir rolün renklerinde
`colors` grubun düğmelerini bir varyantın `primary` renkleri yerine verilen renklerle çizer. Burada `PantrixColor.buttonColors(.outline)` ile `success` rolünün çerçeveli düğme renkleri verildi. Bitişik grupta kenarın rengi grubun tek kenarının ve aradaki çizgilerin rengidir.

## ButtonGroupOwnColors: Kendi renginde
İlk grubun rengi temanın hiçbir rolünde yok: `PantrixButtonColors` dolguyu, içeriğin rengini ve kenarı doğrudan alır.

İkinci grupta yalnızca bir düğmenin kendi rengi var. `PantrixGroupButton`'ın `colors`'ı o düğmede grubun renklerinin ve kendi varyantının yerine geçer; düğme yine grubun kenarının içinde durur.

## ButtonGroupShapeAndStyle: Şekil ve stil
`shape` bitişik grupta grubun bütününün şeklidir: her düğme yalnızca kendi ucundaki köşeleri taşır. Ayrık grupta her düğmenin şeklidir. İlk grup temanın az yuvarlak şekliyle (`shapes.sm`) çizildi.

`style` grubun geometrisini değiştirir: ikinci grupta `PantrixButtonGroupStyle(gap: 16)` ayrık düğmelerin arasını açar. Düğmelerin boyutları grubun stilinden değil, düğmenin kendi stilinden gelir.

## ButtonGroupDisabled: Devre dışı grup
Gruba verilen, SwiftUI'ın kendi `.disabled(true)`'su bütün düğmeleri devre dışı bırakır: hiçbiri basış almaz, etiketleri ve grubun kenarı soluk çizilir.
