Örnek vaka: başında tanıtım, sonunda giriş formu olan bir ekran. Dar pencerede tanıtım gider, form kalır.

Bu bir ekrandır, o yüzden pencereye sorar (`@Environment(\.pantrixWindow)`). En önemli kuralı: form tek bir yerde kurulur. Tanıtım `if` ile gelir ve gider, form ise her düzende aynı `SignInForm()`'dur. Bu yüzden e-posta alanına yazılan metin, pencere daralıp genişlerken ya da telefon çevrilirken yerinde kalır. Dar ve geniş düzen için iki ayrı yerde kurulan bir form, sınıf değişince yazılanı kaybederdi.

Gerçek bir uygulamada bu ekran pencerenin tamamını kaplar; burada sayfanın içinde, bir çerçevede durur. Kütüphane bu düzeni hazır da verir: `PantrixShowcaseScaffold` ("Showcase Scaffold" sayfası). Bu sayfa onu pencereye sorarak elle kurmayı gösterir.

- **Tanıtım yalnızca yer varken.** `if !window.isNarrow { MarketingPanel() }`: tanıtım yalnızca dar olmayan pencerede gösterilir. Gelip giden, hatırlayacak bir şeyi olmayan bir ek için düz `if` yeter.
- **Form tek yerde.** SwiftUI bir görünümün `@State`'te tuttuklarını görünümün koddaki yerine bağlar: form hep aynı yerde durduğu için tanıtım gelip giderken durumu kalır.
- **Sınıfa göre pay ve yazı stili.** `window.byWidth(compact: 1, large: 1.25)`: tanıtımın payı `large`'dan itibaren büyür. Başlığının yazı stili de sınıfa göre seçilen bir değerdir. Değer verilmeyen sınıf kendinden önceki sınıfın değerini alır.
- **İç boşluk.** `.padding(window.byWidth(compact: 16, medium: 24, large: 40))`: iç boşluk sınıfla birlikte artar.
- **Kısa pencere.** Tanıtımın maddeleri `if !window.isShort` içindedir: her biri için bir `Benefit`. Yatay telefonda genişlik yeter ama yükseklik yetmez; maddelere yer yoktur, başlık kalır.
- **Yüksekliğe göre değer.** `window.byHeight(compact: 300, medium: 460)`: ekranın yüksekliği kısa pencerede küçülür, formun satır aralığı da.
- **Form genişlemez.** `.frame(maxWidth: 360)`: form en çok 360 punto genişliğindedir ve kendisine ayrılan yerin ortasında durur; o yer kısaysa kendi içinde kayar. Her şey sınıfla çözülmez.

## AdaptiveLoginScreen: Tanıtım ve giriş formu
Ekranın tamamı, bir çerçevede. Dar pencerede yalnızca form vardır. Dar olmayan pencerede tanıtım formun yanına gelir: `large`'a kadar formla eşit payda, `large`'dan itibaren daha geniş ve daha büyük bir başlıkla. Kısa pencerede, yani yatay tutulan telefonda, tanıtımın maddeleri gider ve başlığı kalır; çerçeve alçalır, formun satırları birbirine yaklaşır.

Karttaki pencere seçicisinden "Dar"ı seç, e-postanı yaz, sonra "Geniş"i seç: tanıtım gelir, yazdığın kalır. Bir uygulamada da telefon çevrilirken ya da bir iPad'in penceresi daraltılırken aynı biçimde kalır.

Seçici örneğe sabit boyutlu bir pencere verir ve uygulamanınkine dokunmaz. "Dar" 360 × 800 puntoluk bir telefon, "Orta" 768 × 1024'lük dik tutulan bir iPad, "Kısa" 880 × 400'lük yatay bir telefon, "Geniş" yatay tutulan büyük bir iPad'deki gibi 1280 × 800'lük bir penceredir; "Gerçek" uygulamanın penceresidir. Çerçeve seçilen pencerenin genişliğinde kurulur: "Dar" geniş bir ekranda da telefon genişliğindedir. İki panelli düzen dar bir yere sıkıştırılmaz. Karta sığmayan pencere küçültülerek bütünüyle çizilir ve seçicinin altındaki satır ölçeği söyler; %60'tan küçük çizilmesi gerekiyorsa, telefonda "Geniş" gibi, kendi boyutunda kalır ve yana kayar.

## AdaptiveLoginCallSites: İki yerde ve tek yerde kurulan alan
Bu ekranın asıl dersi, tek bir alanla. Üstteki alan dar ve geniş düzen için iki ayrı yerde kurulur; SwiftUI bunları iki ayrı alan sayar. Alttaki her düzende aynı alandır: yalnızca yanındaki tanıtım gelir ve gider.

Karttaki pencere seçicisinden "Dar"ı seç, iki alana da bir şey yaz, sonra "Geniş"i seç: iki yerde kurulan alan boşalır, tek yerde kurulan yazdığını korur. Kullanıcı için ilki, telefonu çevirdiğinde yazdığı e-postanın silinmesidir.
