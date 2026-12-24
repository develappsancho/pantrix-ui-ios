Temanın yazı ölçeğinde bir metin: bir paragraf, bir başlık, bir etiket. `style` metnin nasıl yazıldığını, `role` VoiceOver'ın onu ne olarak duyduğunu söyler: ikisi ayrı şeylerdir ve biri ötekinin yerini tutmaz.

Metin stilinin boyutunda yazılır, o boyut da Dynamic Type'ı izler; yerine sığmayan kısmı kesilir. Sığmak için küçülmesi gereken metin `PantrixAutoText`'tir.

- **Yazı ölçeği.** `style` temanın dokuz stilinden birini alır: büyükten küçüğe `display`'den `caption`'a sekiz stil, ve eş aralıklı `code`. Stil verilmeyen metin durduğu yerin temel yazısıyla yazılır; tema onu `label`'la başlatır.
- **Rol.** `role` metnin ne olduğunu söyler: düz yazı (`.paragraph`, varsayılan), başlık (`.heading(level:)`), etiket (`.label`) ya da süs (`.decorative`). Başlık gibi yazılmış ama başlık olarak işaretlenmemiş bir metne, VoiceOver'la başlıktan başlığa gezen kişi uğramaz.
- **Renk.** Sırayla: `color`, stilin kendi rengi, metnin durduğu yerin içerik rengi, temanın `textPrimary`'si. Sayfada, bir yüzeyde ve bir kartta metin `textPrimary` ile yazılır; bir dolgunun üstünde, orada okunan rengi kendiliğinden alır.
- **Satırlar ve taşma.** `maxLines` metnin en çok, `minLines` en az kaç satır tutacağını söyler. Sığmayan kısmın yerini üç nokta alır, `overflow`'un dediği yerde: varsayılanı sonudur.
- **Hizalama.** `textAlign` satırları metnin kendi genişliği içinde hizalar.
- **Seçilebilir metin.** `selectable` ile kişi metne basılı tutar ve onu kopyalar.
- **Biçimli metin.** `AttributedString` alan ikinci bir `PantrixText` vardır: bir cümlenin içinde kalın, renkli ya da başka boyda parçalar, ve bağlantılar. Satırın içindeki bir ikon için SwiftUI'ın kendi `Text`'i vardır: sözlerinin arasına bir `Image` alır ve `pantrixTextStyle(_:)` ile temanın stilinde yazılır.
- **Otomasyon.** `tagKey` verilen metin `Text_<tagKey>` etiketini taşır. Anahtar verilmeyen metin etiketlenmez.

## TextWithoutAStyle: Stil verilmeyen metin
En az yazılan hâli: yalnızca metin. Stil verilmediği için temanın `label` stilinde, renk verilmediği için temanın `textPrimary` rengiyle yazılır. İkinci satır aynı metnin `label` stili açıkça verilmiş hâlidir: ikisi aynıdır.

`label` bir kontrolün etiketinin stilidir. Bir paragrafa `body`, bir başlığa `title` ya da `headline` stilini sen verirsin: üçüncü satır `body` ile yazıldı.

## TextTypeScale: Yazı ölçeği
Temanın dokuz stili, büyükten küçüğe: her satır kendi stiliyle yazıldı ve o stilin ne için olduğunu söylüyor. Bir stil yazının boyutunu, satır yüksekliğini, ağırlığını ve harf aralığını birlikte taşır.

`code` eş aralıklı bir yazıyla yazılır. Stillerin ölçüleri "Tipografi" sayfasında, temadan okunarak yazar.

## TextRoles: Roller
`role` metnin ne olduğunu söyler; nasıl göründüğünü `style` söyler. `.heading(level:)` metni VoiceOver'a başlık olarak bildirir: onunla başlıktan başlığa gezen kişi ona uğrar. `level` başlığın derinliğidir: 1 sayfanın başlığı, 2 bölümleri. Büyük ve kalın yazılmış ama rolü verilmemiş bir metin VoiceOver için düz yazıdır.

`.paragraph` ve `.label` oldukları gibi okunur. `.decorative` metin VoiceOver'dan gizlenir ve sözleri hiç okunmaz: başka bir şeyin zaten söylediğini yineleyen metin içindir. Burada büyük "%72", altındaki cümlenin resmidir; VoiceOver yalnızca cümleyi okur.

## TextColours: Renk ve durduğu yerin rengi
Renk verilmeyen metin sayfada temanın `textPrimary` rengiyle yazılır. `color` onu değiştirir: ikincil bir bilgiye `textSecondary`, bir hataya `danger` rolünün rengi.

Bir dolgunun üstünde renk yine verilmez. `PantrixSurface` bir rolün rengiyle doldurulunca içindeki metin, o dolgunun üstünde okunan rengi kendiliğinden alır: ilk kutuda `primary.onColor`, ikincisinde `success.onContainer`. Temanın kendi yüzeyi bir dolgu değil, bir zemindir: üçüncü kutudaki metin yine `textPrimary` ile yazılır.

## TextMaxLinesAndOverflow: En çok satır ve taşma
Aynı paragraf üç kez, en fazla 320 punto genişliğinde bir sütunda. İlki istediği kadar satır tutar. İkincisi `maxLines: 2` ile iki satırda kalır ve sığmayan kısmı üç noktayla biter: `overflow`'un varsayılanı `.tail`'dir. Üçüncüsüne `softWrap: false` verildi: genişliği bitince alt satıra geçmez, ilk satırında kesilir.

## TextMiddleAndStartEllipsis: Ortasından ve başından kesilen metin
Tek satırlık bir metin sonundan başka bir yerden de kesilebilir: `overflow: .middle` ortasından keser, dosya adının uzantısı görünür kalır; `overflow: .head` başından keser, yolun sonundaki klasör kalır. VoiceOver metnin tamamını okur.

Anahtarı kapat: yer genişleyince metinler bütün olarak yazılır.

## TextMinLines: En az satır
`minLines` kısa bir metne de o kadar satırlık yer tutturur. Yan yana duran iki kutunun başlıkları `minLines: 2` ve `maxLines: 2` ile yazıldı: biri tek satıra sığar, öteki iki satırdan uzundur, ama ikisi de iki satır yer tutar. Böylece altlarındaki fiyatlar aynı hizada durur ve kutular aynı boydadır.

## TextAlignment: Hizalama
`textAlign` bir metnin satırlarını birbirine göre, metnin kendi genişliği içinde hizalar: o genişlik en uzun satırınınkidir. Yerinden dar bir metnin o yerin neresinde duracağını, yeri veren `frame`'in `alignment`'ı söyler. Bu yüzden buradaki her metne ikisi de verildi.

`.leading` ve `.trailing` okuma yönünü izler: sağdan yazılan bir dilde satır sağda başlar.

## TextSelectable: Seçilebilir metin
`selectable: true` ile kişi metne basılı tutar ve onu açılan menüden kopyalar. Başka bir yere taşınacak metin içindir: bir sipariş numarası, bir IBAN, bir hata kodu. VoiceOver onu öteki metinler gibi okur.

İkinci satırdaki numaraya basılı tut; üstündeki etiket kopyalanamaz.

## TextAnnotated: Biçimli metin
`AttributedString` alan `PantrixText`: tek bir metnin içinde ayrı biçimde parçalar. Stili, rengi, satırları ve rolü düz metindekiyle aynıdır.

İlk satırda tutarın kuruşunun kendi `font`'u var: `headline` stilinin 28 puntosunun yanında 17 puntoyla sistemin yazı tipi. `@ScaledMetric` onu, çevresindeki yazı gibi, Dynamic Type ile büyütür. İkinci satırda bir parça kalın, bir parça `danger` rolünün renginde.

Üçüncü satırda bir bağlantı var. `PantrixText` onu temanın `primary` rengiyle çizer ve altını kendiliğinden çizer, çünkü cümlesinden yalnızca renkle ayrılan bir bağlantıyı renkleri ayırt edemeyen göremez. Basınca ne olacağını SwiftUI'ın `openURL`'ü söyler: bağlantının adresi açılır, ekran ona buradaki gibi kendisi yanıt vermedikçe. Bağlantıya bas: uygulamanın snackbar'ı haber verir.
