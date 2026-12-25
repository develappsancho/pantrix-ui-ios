Örnek vaka: bir sipariş tablosu. Yer genişken sütunlu düz bir tablo, dar yerde kartlardan bir liste.

Bu bir ekran değil bileşendir, o yüzden pencereye değil kendisine verilen yere bakar. Aynı tablo geniş bir pencerede dar bir panelin içine konabilir; pencereye sorsaydı orada da tablo çizer ve sığmazdı. Bileşen kendi yerini `PantrixWindowReader` ile öğrenir: içeriğine verilen yeri bir pencere gibi söyler ve bir ekranın pencereye sorduğu her şeyi o yer için cevaplar.

Kütüphanenin kendi tablosu bunu kendiliğinden yapar: `PantrixDataTable` dar yerde bir kayıt listesidir ("Data Table" sayfası). Bu sayfa onu yere sorarak elle kurmayı gösterir.

- **Kendi yeri.** `PantrixWindowReader { room in … }` içeriğine verilen yeri söyler: altında bir `GeometryReader` vardır, söylediği onun boyutudur.
- **Aynı yardımcılar.** `room` bir `PantrixWindow`'dur: `room.isNarrow`, `room.byWidth(…)`, `room.widthClass >= .expanded`. Ekran pencereye ne soruyorsa bileşen kendi yerine onu sorar.
- **Pencerenin sınırları.** Yer, pencere hangi sınırlarla sınıflanıyorsa onlarla sınıflanır; bileşenin kendi eşikleri `breakpoints` ile verilir.
- **Yeri doldurur.** Bir `GeometryReader` gibi, kendisine sunulan yerin tamamını alır ve kendi boyutu yoktur. Kaydırılan bir sayfada yüksekliğin sonu yoktur, orada ona bir yükseklik verilir. Yüksekliği içerik belirleyecekse içeriğin arkasında, `background`'unda durur ve içeriğin kapladığı yeri söyler: `OrdersTable` böyle yapar.
- **Sınıf değişince yeniden çizilir.** `PantrixWindowReader`'a verilen kapanış her boyutta çalışır. Durumunda yalnızca sınıfı tutan bir bileşen her boyutta değil, sınıf değişince yeniden çizilir.
- **Yükseklik pencereden.** Kaydırılan bir sayfada bir yerin yüksekliği pencere hakkında bir şey söylemez: birkaç satırlık bir bileşen her cihazda `compact` okur. Genişlik yere, yükseklik pencereye sorulur.
- **Yer düzdür.** Kat yeri pencerenindir: duruş pencereye sorulur. Bileşeni kesen bir kat yerinin nerede olduğunu `PantrixFoldsReader` söyler; "İki panel" sayfası onu anlatır.
- **Yerin ölçüleri.** `theme.layout(for: room)` kenar boşluğunu ve sütun arasını pencerenin değil yerin sınıfına göre verir.
- **İçindekilere pencere olarak.** İçeride `@Environment(\.pantrixWindow)` yine penceredir; her şey yere sorsun istenirse yer içeriğe `.environment(\.pantrixWindow, room)` ile verilir.
- **İçeriğin yeri.** `contentAlignment` kendisine verilen yerden küçük içeriği yerleştirir; verilmezse içerik üstte ve baştadır. İçeriğe yerin tamamı sunulur: büyüyen bir görünüm onu doldurur.

## AdaptiveTableOwnRoom: Aynı bileşen, iki ayrı yerde
`OrdersTable` iki kez durur: sayfanın genişliğinde ve 280 puntoluk bir kutuda. Bileşen pencereye değil kendi yerine sorar: 600 puntodan dar yerde liste, 600'den itibaren tablodur. Tarih sütunu 840 puntodan itibaren görünür. Tablonun yüksekliği satırlarınınkidir; bu yüzden `PantrixWindowReader` onun arkasında, `background`'unda durur: orada tablonun boyutunu alır.

Dik tutulan bir telefonda ikisi de listedir. Telefonu çevirince ya da pencereyi genişletince üstteki, kendisine 600 punto kaldığında tabloya döner; alttaki liste kalır. Karttaki pencere seçicisi aynı şeyi pencereye dokunmadan gösterir: "Dar"da ikisi de listedir, "Geniş"te üstteki tablo, alttaki listedir. "Gerçek"te üstteki, pencere `medium` okurken de liste olabilir: yandaki gezinme ve sayfanın kenarları pencerenin genişliğinden pay alır. Pencereye sorsaydı kalan o dar yere tablo dizerdi.

Seçili sipariş bileşenin dışında, iki görünümün üstünde tutulur: içlerinde dursaydı görünüm değişince kaybolurdu. Alttaki listede bir karta bas: aynı sipariş üstteki görünümde de seçilidir.

## AdaptiveTableBoxWidths: Genişliği seçilen kutu
Bileşenin üç hâli, pencereye dokunmadan: kutunun genişliği seçilir. 320 puntoda liste, 700'de dört sütunlu tablo, 900'de tarih sütunuyla beş sütun. Kutu ekrandan genişse yana kaydırılır.

Pencere hiç değişmedi; değişen, bileşene verilen yerdir. Listeyi `widthClass == .compact`, tarih sütununu `widthClass >= .expanded` seçer. Bir satır seç ve genişliği değiştir: seçim kalır.

## AdaptiveTableBreakpoints: Kutunun sınırları
Kutu, pencere hangi sınırlarla sınıflanıyorsa onlarla sınıflanır: ürün pencereye kendi sınırlarını verdiyse bileşenleri de onlara uyar, bir şey yazmak gerekmez. Bileşenin kendi eşikleri varsa `breakpoints` ile verilir.

İki kutu da 240 punto genişliğindedir. İlki pencerenin sınırlarıyla sınıflanır ve `compact`'tır. İkincisine `medium`'u 200 puntoda başlayan sınırlar verildi: aynı genişlikte `medium` okunur ve dar değildir. Pencerenin boyutu ikisini de değiştirmez.

## AdaptiveTableHeight: Genişlik kutudan, yükseklik pencereden
Kaydırılan bir sayfanın içinde bir kutunun yüksekliği içeriğininkidir ya da ona verilendir: pencere hakkında bir şey söylemez. Birkaç satırlık bir kutu en büyük iPad'de de `compact` okur ve kısadır. Bu yüzden bileşen genişliği kendi yerine, yüksekliği pencereye sorar.

İlk kutuya yükseklik verilmedi: `PantrixWindowReader` yazının arkasında durur ve yazının kapladığı yeri söyler. İkincisine 72 punto yükseklik verildi. Pencere ne olursa olsun ikisi de kısadır. Son satır pencerenin cevabıdır: yatay tutulan bir telefonda ya da 480 puntodan kısa bir pencerede evet yazar. Karttaki pencere seçicisinden "Kısa"yı seç: son satır değişir, iki kutunun cevabı değişmez.

## AdaptiveTableLayoutOfTheBox: Kutunun ölçüleri
`theme.layout(for: window)` ölçüleri pencerenin sınıfına göre verir. Kendi yerine bakan bir bileşen `theme.layout(for: room)` diye sorar ve o yerin sınıfının ölçülerini alır: onun yeri pencereninki değildir.

Kutu 240 punto genişliğindedir, içindeki iki dikdörtgenin arası onun sütun arasıdır. Altındaki satırlar iki sütun arasını alt alta yazar: 840 puntodan itibaren pencereninki büyür, kutununki aynı kalır. Ondan dar bir pencerede ikisi eşittir. Karttaki pencere seçicisinden "Dar" ve "Geniş"i dene: yalnızca pencereninki değişir.

## AdaptiveTableBoxAsWindow: Kutuyu içindekilere pencere olarak vermek
`PantrixWindowReader`'ın içinde `@Environment(\.pantrixWindow)` yine penceredir. İçteki her şey kutuya sorsun isteniyorsa, içeriği kendi başına bir ekran olan bir panelde olduğu gibi, kutu içeriğe pencere olarak verilir: `.environment(\.pantrixWindow, room)`.

Kutu 240 punto genişliğindedir ve aynı görünümü iki kez tutar: penceresine genişliğini soran bir satır. İlki olduğu gibi durur: cevabı pencereninkidir. İkincisine kutu verildi: cevabı kutununkidir, dar. Dar bir pencerede iki satır aynı şeyi yazar; farkı görmek için karttaki pencere seçicisinden "Geniş"i seç, telefonu çevir ya da pencereyi en az 600 punto genişliğinde yap.

## AdaptiveTableContentPlacement: İçeriğin kutudaki yeri
`contentAlignment` kutudan küçük içeriği kutunun içinde yerleştirir: ilk kutuda yazı ortadadır. Verilmezse içerik üstte ve başta durur.

`PantrixWindowReader` içeriğine kutunun tamamını sunar. İkinci kutuda yüzeyin içindeki yazı büyür, `.frame(maxWidth: .infinity, maxHeight: .infinity)`, ve yüzey, kendisine bir boyut verilmediği hâlde, kutuyu doldurur.
