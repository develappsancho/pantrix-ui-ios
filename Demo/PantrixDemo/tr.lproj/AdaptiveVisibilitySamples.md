Örnek vaka: bir parçanın yalnızca bazı pencerelerde görünmesi. Göstermek ve gizlemek için düz `if` yeter. Dikkat edilecek tek şey durumdur: `if`'in içindeki bir parça gizlenince ekranın görünümlerinden çıkar ve `@State`'i onunla gider.

Soru pencerenin ne kadar yer verdiğidir, uygulamanın hangi cihazda çalıştığı değil. Pencereye bakan örneklerin kartında bir pencere seçicisi durur: "Dar", "Orta", "Kısa" ve "Geniş" o örneğe sabit bir pencere verir, "Gerçek" uygulamanınkini; katlanmaya bakan örneklerde "Kitap", "Masa" ve "Kapak" da. Telefonda geniş pencerenin, iPad'de dar pencerenin, katlanmayan bir cihazda katlanan birinin hâli böylece pencereye dokunmadan görülür.

- **Pencere ne kadar yer veriyor?** `window.isNarrow`, `window.isShort`, `window.widthClass >= .expanded`. Telefonda da, o kadar daraltılmış bir iPad penceresinde de aynı cevabı verir: "telefon görünümü" çoğu zaman budur.
- **Hangi cihaz olduğu değil.** Bir iPad penceresi bir telefonunki kadar dar olabilir, katlanan bir iPhone'un ekranı uygulama çalışırken değişir: cihaza soran bir düzen ikisinde de yanılır. Parmak mı fare mi diye de sorulmaz: iPhone ve iPad, yanlarına ne bağlanırsa bağlansın, hep dokunmatiktir ve bileşenler bir parmağın yerini korur, `theme.platform.minTouchTarget`.
- **Gizlemek yerine değiştirmek.** Aynı bileşen iki düzende de varsa gizlenip başka bir yerden çağrılmaz; ona verilen değer değişir. Bir değiştiriciye kapalı olduğunu söyleyen bir değer verilir: `.frame(maxWidth: isNarrow ? .infinity : nil)`.
- **Gizlenenin durumu.** Aynı içerik iki ayrı yerden çağrılırsa SwiftUI onu iki ayrı görünüm sayar: pencere sınıf değiştirince biri gider, öteki sıfırdan başlar. Tek yerden çağrılır, değişen parametreyle verilir.
- **Taşımak.** İçeriğin içinde durduğu şey değişmek zorundaysa, dar pencerede alt alta ve genişte yan yana, `AnyLayout` dizilimi değiştirir; içerik, hatırladıklarıyla birlikte aynı görünümler olarak kalır.
- **Kalması gereken durum.** Gizlenen bir parçadan uzun yaşaması gereken, `if`'in üstünde, onu gösterip gizleyen görünümde tutulur ve aşağıya bir bağ olarak verilir.
- **Bir parçaya kendi penceresi.** `PantrixWindowFrame` ekranın bir parçasına başka bir pencere verir: bir önizlemeyi ya da bir testi belli bir boyutta kurmanın yolu, kartlardaki pencere seçicisinin de yaptığı.

## AdaptiveVisibilityByWindow: Pencereye göre
Pencerenin verdiği yere göre gelen ve giden parçalar. `isNarrow` yalnızca dar pencerede, `!isNarrow` dar olmayan her pencerede tutar. Sınıflar sıralıdır: `widthClass >= .expanded` bir sınıftan itibaren, sınıfların bir aralığı iki sınıf arasında tutar. `isShort` yalnızca kısa pencerede. Gizlenen parça ekranın görünümleri arasında yoktur: yer de tutmaz, VoiceOver onu okumaz da.

Dikey telefonda yalnızca "dar pencerede" satırı görünür; yatay çevrilince çoğu telefonda öteki dördü. 1200 punto ya da daha geniş bir iPad penceresinde "dar olmayan" ve "expanded'dan itibaren" satırları kalır.

Karttaki pencere seçicisi bu örneğe kendi penceresini verir: "Dar" 360 × 800, "Orta" 768 × 1024, "Kısa" 880 × 400, "Geniş" 1280 × 800 puntoluk sabit bir pencere, "Gerçek" uygulamanınki. Altındaki satır örneğin o an hangi pencereye baktığını söyler. "Orta" dik tutulan bir tablettir ve `medium`'dur: "dar olmayan" ve "medium ve expanded'da" satırları görünür. "Kısa" yatay tutulan bir telefondur, 880 punto ile `expanded`'dır ve 400 punto ile kısadır: "dar pencerede" dışındaki dört satır da görünür.

## AdaptiveVisibilitySameComponent: Aynı bileşen, değişen değer
Gizlenmeyen ama pencereye göre değişen tek bir bileşen: düğme dar pencerede satırı doldurur, genişte kendi genişliğindedir. Bileşen aynı çağrıdır; değişen yalnızca ona verilen değerdir, burada `fullWidth`. Bir değiştirici de aynı yolla, bir değerle kapatılır: `.frame(maxWidth: isNarrow ? .infinity : nil)`.

Karttaki pencere seçicisinden "Dar" ve "Geniş"i dene ya da telefonu çevir: düğme yerinde kalır, genişliği değişir.

## AdaptiveVisibilityState: Gizlenince durum ne olur
İki sayaç, aynı iş, iki yazım. İlki dar ve geniş pencere için iki ayrı yerden çağrılır: SwiftUI bunları iki ayrı görünüm sayar, pencere sınıf değiştirince biri gider, öteki sıfırdan başlar. İkincisi tek bir yerden çağrılır ve yalnızca etiketi değişir: sayısı durur.

Karttaki pencere seçicisinden "Dar"ı seç ve ikisini de artır, sonra "Geniş"i seç: iki yerden çağrılan sıfırlanır, öteki kalır. Bir ek için, bir ipucu ya da bir afiş gibi, bu sorun değildir; iki düzende de olan içerik tek yerden çağrılır.

Sayaç sayısını `@State` ile hatırlar; o da görünüm yerini koruduğu sürece yaşar. Görünümü gidince kalması gereken bir sayı `if`'in üstünde, onu gösterip gizleyen görünümün `@State`'inde tutulur ve aşağıya bir bağ olarak verilir.

## AdaptiveVisibilityMovedContent: Aynı içerik, başka dizilim
Aynı içerik, başka bir dizilimde: dar pencerede alt alta, genişte yan yana. Bir `if`'in bir dalındaki `VStack` ile öteki dalındaki `HStack` iki ayrı yerdir: birinden ötekine geçen içerik hatırladıklarını bırakırdı. `AnyLayout` içeriğin çevresindeki dizilimi değiştirir: sayaçlar ikisinde de aynı görünümlerdir ve sayılarını korur. Tek bir çağrı yetmediğinde, yani içeriğin içinde durduğu şey değişmek zorunda olduğunda kullanılır.

Karttaki pencere seçicisinden "Dar"ı seç ve sayaçları artır, sonra "Geniş"i seç: dizilim değişir, sayılar kalır.

## AdaptiveVisibilityOwnWindow: Bir parçaya kendi penceresi
Kartlardaki pencere seçicisinin yaptığı, en yalın hâliyle: `PantrixWindowFrame` ekranın bir parçasına başka bir pencere verir. İçinde `\.pantrixWindow`'u okuyan her görünüm o pencereye sorar. Sabit pencere `PantrixWindow(size:breakpoints:)` ile kurulur ve çevredeki pencerenin sınırlarıyla sınıflanır: ürün temaya kendi sınırlarını verdiyse o da onlara uyar.

İlk satır örneğin gördüğü pencereyi yazar: uygulamanınkini, ya da karttaki seçici bir pencere verdiyse onu. Altındaki iki parçaya birer sabit pencere verildi: biri hep dar, öteki hep geniş düzeni seçer, çevrelerindeki pencere ne olursa olsun. Karttaki pencere seçicisinde "Dar" ve "Geniş"i dene: ilk satır değişir, altındaki ikisi değişmez. Aynı teknik bir önizlemeyi ya da bir testi belli bir boyutta kurmak için de kullanılır.

Çerçeve içeriğine bir pencere söyler, onu boyutlandırmaz: bütün bir ekranın örneğine genişliği ve yüksekliği yanında `.frame(width:height:)` ile verilir.
