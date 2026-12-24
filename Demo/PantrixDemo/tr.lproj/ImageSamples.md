Bir resim: bir fotoğraf, bir çizim, bir logo. `PantrixIcon`'dan farkı renklerdir: ikon bulunduğu yerin tek rengine boyanır, resim kendi renklerini korur.

Resmi kendisi yüklemez: hazır bir `Image` ya da bir çizim, bir `PantrixVector` alır.

- **İki kaynak.** Uygulamanın kaynaklarından ya da bir `UIImage`'dan gelen bir `Image`, ya da bir `PantrixVector`: her biri için bir `PantrixImage` vardır, `interpolation` dışında öteki parametreleri aynıdır.
- **Kendi renkleri.** Bir `Image` çevresindeki içerik rengine boyanmaz. Renklerini yalnızca `tint` değiştirir. Bir `PantrixVector`'ün kendi renkleri yoktur, `tint` verilmedikçe o içerik rengiyle çizilir.
- **Anlatan ya da süsleyen.** `accessibilityLabel` resmin ne gösterdiğini VoiceOver'a söyler. Süs olan resim bunu `accessibilityLabel: nil` ile söyler ve ondan gizlenir.
- **Boyut.** Boyutu `frame` verir. Verilmezse resim, kaynağının kendi boyutu ne olursa olsun, yerinin izin verdiği kadar büyüktür.
- **Sığdırma.** `contentMode` resmin kendisine verilen yere nasıl sığacağını söyler. Varsayılanı `.fit`'tir: resmin tamamı, oranı korunarak görünür. Yerini dolduran resme, `.fill`, hem bir genişlik hem bir yükseklik verilir.
- **Hizalama.** `alignment` resmin yerinin neresinde duracağını söyler; varsayılanı ortasıdır.
- **Saydamlık.** `alpha` resmi soluk çizer.
- **Örnekleme.** Bir `Image` için `interpolation`, kendi boyutundan başka bir boyutta ne kadar yumuşak çizileceğini söyler.
- **Otomasyon.** Resim yalnızca `tagKey` verildiğinde bir test etiketi taşır: `tagKey: "picture"` için `Image_picture`.

## ImagePlain: Bir resim
En yalın hâli: bir `Image` ve bir boyut. Resim kendi renkleriyle çizilir ve verilen kareye oranını koruyarak sığar: dörde üç.

`accessibilityLabel`'ı ne gösterdiğini söyler, VoiceOver onu okur.

## ImageOwnSize: Yeri kadar büyük
Boyut verilmeyen resim kaynağının kendi boyutunda kalmaz: yerinin genişliğini ve oranının istediği yüksekliği alır. Buradaki yer en fazla 400 punto genişliğindedir, resim büyük bir pencereyle birlikte büyümesin diye.

Düğmeye bas: resim görünür; yeniden basınca gizlenir.

## ImageDescribedAndDecorative: Anlatan resim ve süs
`accessibilityLabel` resmin ne gösterdiğini VoiceOver'a söyler: ilki "Güneşin altında tepeler" diye okunur. İkincisine `nil` verildi: süs olduğunu söyler ve VoiceOver'dan gizlenir. Bir şey anlatan resme bir söz verilir, yalnızca süsleyen resme `nil`.

Resim yalnızca `tagKey` verildiğinde bir test etiketi taşır: ilkinin etiketi `Image_picture`'dur, ikincinin etiketi yoktur.

## ImageContentScale: Sığdırma
`contentMode` resmin kendisine verilen yere nasıl sığacağını söyler. İlk iki yer aynı boyda, 144'e 72 punto; resim dörde üçtür.

`.fit` (varsayılan) resmin tamamını gösterir, yanlarında boşluk kalır. `.fill` yeri doldurur, taşan üstü ve altı kesilir. Üçüncü yer bir karedir, resim ondan geniştir ve `.fill` yanlarını keser. İkisi de resmi germez: oranı ikisinde de korunur.

## ImageAlignment: Hizalama
`alignment` resmin yerinin neresinde duracağını söyler; varsayılanı ortasıdır. Burada resim yerine `.fit` ile sığıyor ve yanlarında boşluk kalıyor: `.leading` resmi satırın başladığı yana, `.trailing` bittiği yana yaslar.

Yerini `.fill` ile dolduran bir resimde `alignment` hangi parçanın görüneceğini seçer.

## ImageColorFilterAndAlpha: Boyama ve saydamlık
Resim kendi renklerini korur; `tint` hepsini tek bir renge boyar. Sırayla: resmin kendisi, `tint` ile boyanmış hâli, SwiftUI'ın `grayscale(1)`'iyle gri tonlu hâli ve `alpha: 0.4` ile soluk hâli.

Boyanan resmin yalnızca şekli kalır. Manzara kenardan kenara boyalıdır, ondan geriye tek renkli bir kutu kalır: `tint` saydam zeminde bir çizim içindir, bir logo gibi.

## ImageFromAVector: Bir vektörden: ikonla farkı
Kendi renkleri olan bir çizim, uygulamanın kaynaklarında bir SVG'dir ve bir `Image` olarak gelir: ilk resim. Kaynak kataloğunda "Preserve Vector Data" açıksa her boyutta aynı keskinliktedir.

İkinci `PantrixImage` bir `PantrixVector`, tek renkli bir çizim alır ve onu `PantrixIcon` gibi çizer: durduğu yerin içerik rengiyle. Resim olarak çizilen yıldızla ikon olarak çizilen aynı görünür. Farkları boyuttur: ikonun boyutu stilinden gelir, resim ise kendisine verilen yeri alır, ona sığar ya da onu doldurur. Bir yazının yanındaki işaret `PantrixIcon`'dur, ekranda kendi yeri olan bir çizim `PantrixImage`. Son yıldıza `tint` verildi.

## ImageFromABitmap: Bir bitmap'ten ve örnekleme
Bir bitmap `Image(uiImage:)` ile verilir. `interpolation`, kendi boyutundan büyük ya da küçük çizilirken ne kadar yumuşak çizileceğini söyler.

Buradaki bitmap sekize sekiz piksellik bir dama tahtası ve 96 puntoya büyütülüyor. İlkine `.none` verildi: pikseller keskin kalır. İkincisi varsayılanda, `.low`'da: pikseller kenarlarında birbirine karışır.

## ImageShapeAndGround: Şekil ve zemin
Resmin şekil, zemin ya da iç boşluk parametresi yoktur: üçünü de modifier'lar verir. Burada `padding` resmi kenarlardan içeri alır, `background` zemini boyar, `clipShape` onu keser.

İlki bir daire (`shapes.full`), ikincisi yuvarlak köşeli bir kare (`shapes.lg`).

## ImageBehindContent: Bir içeriğin arkasında, süs olarak
Bir başlığın arkasında soluk bir resim: yazının `background`'unda durur ve onu `contentMode: .fill` ile kaplar, taşan kısmı kesilir. `alpha` onu yazının arkasında soluk bırakır.

`accessibilityLabel`'ı `nil`'dir: süstür, VoiceOver yalnızca yazıyı okur.
