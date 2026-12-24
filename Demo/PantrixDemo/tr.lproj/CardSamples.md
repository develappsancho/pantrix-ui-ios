Tek bir konuyu toplayan kapsayıcı: kendi yüzeyinde bir başlık, bir gövde ve eylemler, üstlerinde kenardan kenara duran bir görsel. Bir sipariş, bir makale, bir ayar grubu.

Kart içindekiler kadar geniştir. İçindeki bir şey genişliği doldurduğunda, bir görsel ya da `.frame(maxWidth: .infinity)` verilen bir yazı, kart da bulunduğu yeri doldurur: görseli o genişliğe yayılır ve eylemleri kartın bitiş kenarında durur.

- **Üç varyant.** `variant` kartın durduğu yerden nasıl ayrıldığını söyler: `.elevated` temanın yüzey rengiyle, `.filled` bir dolguyla, `.outlined` ince bir kenarla.
- **Yuvalar.** `header` gövdenin üstünde, `footer` altında durur; `media` hepsinin üstünde, kartın iç boşluğunu almadan kenardan kenara çizilir. Gövdedeki satırların arasında temanın küçük boşluğu (`spacing.sm`) vardır.
- **Yükseklik.** Yükseklik verilen bir kartta gövdedeki bir `Spacer` artan yeri alır: ardından gelen ve `footer` kartın dibinde durur. Bir satırın kartları böylece aynı boyda olur.
- **Tek bir düğme.** `action` verilen kartın tamamı tek bir düğmedir: VoiceOver tek bir hedef duyar.
- **Basılamayan kart.** `.disabled(true)` ile, `action`'ı olan bir kart basış almaz ve içindekilere temanın devre dışı rengini verir; kendi rengini veren bir görünüm onu korur.
- **İçerik rengi.** Temanın `surface`'ı üstünde, yani `.elevated` ve `.outlined` kartta, kart içindekilere renk vermez: her görünüm kendi varsayılanıyla çizilir. `.filled` kart ve bir rolün dolgusu verilen kart, o dolguda okunan rengi verir.
- **Kendi renkleri.** `PantrixCardColors` dolguyu, içeriğin rengini ve kenarı verir; verilmeyen varyantınki kalır.
- **Köşeler ve gölge.** `PantrixCardStyle` kartın köşelerini, temanın `.large`'ını, ve `.elevated` kartın gölgesini verir. Verilmedikçe gölge yoktur: iOS bir kartı dolgusuyla ayırır.
- **İskelet.** `PantrixCardSkeleton` verisi gelmemiş bir kartın yerini tutar: kartın kendi yüzeyi, içinde başlığın, satırların ve düğmelerin yerinde çubuklar. VoiceOver onu bir kez, kartın tamamı için duyar.
- **Otomasyon.** `tagKey` karta `Card_<tagKey>` etiketini verir; bir basış, varyantıyla birlikte `Card` olayı olarak bildirilir.

## CardPlain: En yalın hâli
En az yazılan hâli: bir `PantrixCard` ve gövdesi. Varyant verilmedi, `.elevated`'dır. Gövdedeki satırlar alt alta durur, aralarında temanın küçük boşluğu vardır.

İlk kart en geniş satırı kadar geniştir. İkincisinde bir satıra `.frame(maxWidth: .infinity)` verildi: satır genişliği, kart da bulunduğu yeri doldurur.

## CardVariants: Üç varyant
`variant` kartın durduğu yerden nasıl ayrıldığını seçer. `.elevated` temanın `surface` rengindedir ve onu yalnızca bu renk ayırır: gölgesi ancak stili verirse olur. `.filled` nötr rolün dolgusuyla ayrılır: zaten yükselmiş bir yüzeyin üstündeki kart içindir. `.outlined` temanın `divider` renginde ince bir kenarla çevrilir: sık kart listeleri içindir.

## CardSlots: Görsel, başlık ve eylemler
Kartın üç yuvası. `media` en üstte, başlığın da üstünde durur ve kartın iç boşluğunu almaz: kartın kenarlarına kadar uzanır, köşelerini kart keser. `header` gövdenin üstündedir, çoğunlukla kartın başlığıdır. `footer` eylemleri bir satırda, kartın bitiş kenarında toplar; ana eylem sonda durur.

Görsel verilen genişliği doldurur; kart da bulunduğu yer kadar, en çok 360 punto geniştir ve eylemler bitiş kenarına yaslanır.

## CardsOfOneHeight: Bir satırda aynı boyda
Bir satırdaki kartlar en uzununun boyunda: `.fixedSize(horizontal: false, vertical: true)` satırı o yükseklikte tutar, satır da onu her karta verir. Gövdedeki `Spacer` artan yeri alır: kısa açıklamalı planın fiyatı ve düğmesi de kartının dibinde durur.

Yükseklik verilmeyen bir kart içindekiler kadar uzundur ve `footer` gövdenin hemen altında durur.

## CardAsAButton: Tamamı tek bir düğme
`action` verilen kartın tamamı tek bir düğmedir. Bir şey açan kartı kurmanın erişilebilir yolu budur: VoiceOver tek bir hedef duyar, kartın yazısıyla ya da verildiyse `accessibilityLabel`'ıyla. İlk karta bas: uygulamanın snackbar'ı haber verir.

İkinci karta `.disabled(true)` verildi: basılamaz ve içindekilere temanın devre dışı rengini verir; basılamadığını yazısının bu rengi söyler. `action`'ı olmayan bir kart devre dışıyken de renklerini korur.

## CardOwnColors: Kendi renkleriyle
`colors` karta varyantının değil, verilen renkleri verir; verilmeyen alan varyantınki kalır.

İlk karta yalnızca dolgu verildi ve o dolgu temanın bir rolünün rengi: tema, üstünde okunan rengi kendisi eşleştirir. İkincinin dolgusu temanın hiçbir rolünde yok, uygulamanın kendi moru: üstünde ne okunacağını tema bilemez, `content` de verilir. Üçüncü, `.outlined` kartın yalnızca kenarı değişti.

## CardShapePaddingAndStyle: Şekil, iç boşluk ve stil
`shape` tek bir kartın köşelerini değiştirir ve stilin köşesinin önüne geçer. `contentPadding` başlığın, gövdenin ve eylemlerin çevresindeki boşluktur; varsayılanı `spacing.lg`'dir, ikinci karta `spacing.sm` verildi.

`style` kartın geometrisini değiştirir: son kartta `PantrixCardStyle(elevation: 8)` ile bir gölge. Yalnızca verilen alan değişir; köşeler yine temanınkidir.

## CardSkeleton: Veri gelene kadar: iskelet
"Yenile"ye bas: iki kart iki saniyeliğine iskeletleriyle yer değiştirir. `PantrixCardSkeleton` bir karta benzetilerek çizilmez, kartın kendi şekli, dolgusu, gölgesi, iç boşluğu ve aralıklarıyla kurulur. Çubukları, yerini tuttukları şeyin kapladığı yeri kaplar: veri gelince kartın yüksekliği değişmez ve altındaki hiçbir şey yerinden oynamaz.

İskelet kartın içinde ne olduğunu bilemez: `showHeader`, `lines`, `footerButtons` ve `mediaHeight` yerine geçtiği karta göre verilir. İlk kartın bir başlığı, bir satırı ve iki düğmesi var: `lines: 1`, `footerButtons: 2`.

"Kampanya" kartının dolgusu ve içeriğinin rengi dışarıdan verildi. İskeleti de kartın renklerini `colors` ile alır; çubukları `skeletonColors` ile verilen renklerde çizilir.

## CardSkeletonList: Yüklenen liste
Yüklenen bir liste: iki kenarlı kartın iskeleti. `mediaHeight` kartın göstereceği görselin yerini tutar, `lines` gövdenin satırlarının, `footerButtons` eylemlerin.

VoiceOver tek başına duran bir iskeleti bir kez, kartın tamamı için duyar: temanın kendi sözüyle, "Yükleniyor". Burada iki iskelet onu iki kez söylerdi; bu yüzden liste bir kez söyler: `.accessibilityElement(children: .ignore)` listeyi tek bir öğe yapar ve içindeki iskeletleri susturur, `accessibilityLabel` bütünü adlandırır.
