Yalnızca bir ikondan oluşan düğme: kapat, yenile, ara. Karedir, aynı boyuttaki bir `PantrixButton` kadar yüksektir ve varsayılan olarak tam yuvarlaktır. Bir etiketi olmadığı için ne yaptığını `accessibilityLabel` söyler.

- **Altı varyant.** `variant` düğmenin renklerini seçer: `PantrixButton`'ın varyantlarıdır. Varsayılanı `.text`'tir: yüzeyi yoktur, bir araç çubuğundaki işler içindir.
- **Beş boyut.** `size` düğmenin kenarını ve ikonunun boyutunu birlikte seçer: düğme 24 puntodan 56 puntoya, ikonu 16'dan 32'ye.
- **Dokunma hedefi.** Düğmeye her yönde en az 44 punto yer ayrılır: küçük çizilen düğmeye de parmakla basılır.
- **Şekil.** Tam yuvarlaktır; `shape` temanın şekillerinden birini ya da herhangi bir `PantrixShape`'i verir.
- **Açıklama.** `accessibilityLabel` VoiceOver'ın okuduğu addır ve işi söyler, ikonu değil: "Kapat", "çarpı" değil.
- **Açıklamasız düğme.** `nil` yalnızca, VoiceOver'ın zaten ulaştığı bir şeyin yaptığını yineleyen düğmeye verilir. Öyle bir düğme ondan gizlenir; parmak ve imleç ona yine basar.
- **Kendi içeriği.** İkon yerine içerik alan ikinci bir `PantrixIconButton` vardır: rozetli bir ikon, Apple'ın bir simgesi, hareketli bir ikon. VoiceOver yalnızca açıklamayı okur.
- **Renkler.** `colors` varsayılan olarak varyantın `primary` rolündeki renkleridir, `.destructive`'te `danger` rolündeki; `PantrixColor.buttonColors(_:)` başka bir rolde, `PantrixButtonColors` tamamen kendi renginde verir.
- **Devre dışı.** SwiftUI'ın kendi `.disabled(true)`'su düğmeyi soluk çizer ve düğme basış almaz. Dolgusu olmayan varyant devre dışıyken de dolgusuz kalır.

## IconButtonPlain: En yalın hâli
En az yazılan hâli: bir ikon, ne yaptığını söyleyen bir açıklama ve basılınca olacak iş. Varyantı `.text`, boyutu `.medium`'dur: dolgusuz, 40 puntoluk yuvarlak bir düğme.

Düğmeye bas: altındaki satır kaç kez basıldığını söyler. Dolgusu olmadığı için düğmenin yuvarlağı basılıyken ve imleç üstündeyken görünür.

## IconButtonVariants: Varyantlar
`variant` düğmenin renklerini seçer; altısı da `PantrixButton`'ın varyantlarıdır. `.solid` ekrandaki ana iştir, `.outline`, `.soft` ve `.subtle` ikincil işlerdir, `.destructive` geri alınamayan işi söyler.

Varsayılan `.text`'tir: yüzeyi yoktur, yalnızca ikonu çizilir. Bir araç çubuğundaki işler içindir.

## IconButtonSizes: Boyutlar
`size` beş boyuttan birini seçer: düğme 24, 32, 40, 48 ve 56 puntoluk bir karedir, ikonu 16, 20, 24, 28 ve 32 punto. Varsayılan `.medium`'dur. Aynı boyuttaki bir `PantrixButton` ile yan yana durduğunda ikisi aynı yüksekliktedir.

Küçük düğmelerin çevresindeki boşluk dokunma hedefidir: düğme küçük çizilir ama en az bir parmağın istediği 44 punto kadar yer tutar.

## IconButtonShapeAndStyle: Şekil ve stil
İkon düğmesi tam yuvarlaktır. `shape` onu değiştirir: ikinci düğme temanın orta yuvarlaklığında (`shapes.md`), üçüncüsü köşeli (`shapes.none`).

`style` düğmenin ölçülerini değiştirir: ikon düğmesinin kendi stili `PantrixIconButtonStyle`'dır, metin düğmelerinin `PantrixButtonStyle`'ından ayrı. Son düğme yine `.medium`'dur, ama ikonu ölçeğin `xl`'i (24 punto) yerine `md`'si (16 punto) ile çizildi. Yalnızca verilen alan değişir, gerisi temanın stilinden gelir.

## IconButtonDisabled: Devre dışı
SwiftUI'ın kendi `.disabled(true)`'su düğmeyi soluk çizer ve düğme basış almaz. Dolgusu olan varyant temanın devre dışı dolgusunu alır; dolgusu olmayan `.text` ve `.outline` devre dışıyken de dolgusuz kalır, gri bir şekle dönüşmez.

## IconButtonRolesAndOwnColors: Başka bir rolde ve kendi renginde
Bir varyantın renkleri temanın `primary` rolünden gelir, `.destructive`'inkiler `danger` rolünden. `PantrixColor.buttonColors(_:)` aynı varyantı başka bir rolde verir: ilk iki düğme `success` ve `danger` rolünde.

Son düğmenin rengi temanın hiçbir rolünde yok: `PantrixButtonColors` dolguyu ve ikonun rengini doğrudan alır. İkonun rengi ayrıca verilmez: düğmenin içerik rengini kendiliğinden alır.

## IconButtonOwnContent: Kendi içeriği: rozetli ikon
İkon yerine içerik alan `PantrixIconButton`: burada köşesinde rozet olan bir ikon. İçerik düğmenin içerik rengiyle çizilir.

Düğmenin içindekiler, açıklamanın söylediği şeyin resmidir: VoiceOver yalnızca açıklamayı okur. Bu yüzden rozetin sayısı açıklamaya yazılır, "Gelen kutusu, 3 okunmamış"; rozetin kendisi okunmaz. "Yeni mesaj" sayıyı artırır, ikon düğmesine basmak sıfırlar.

## IconButtonWithoutADescription: Açıklaması olmayan düğme
`accessibilityLabel: nil` yalnızca, başka bir şeyin zaten yaptığını yineleyen düğmeye verilir. Burada kartın tamamı basılır ve siparişi açar; sonundaki ok aynı işi yapar ve yalnızca gözle görene bir işarettir.

Böyle bir düğme VoiceOver'dan gizlenir: orada okunacak şeyin bir adı yoktur ve kartın söylemediği bir şey söylemez. Parmak ve imleç ona yine basar. Bir işe giden tek yol olan düğmenin her zaman bir açıklaması olur.
