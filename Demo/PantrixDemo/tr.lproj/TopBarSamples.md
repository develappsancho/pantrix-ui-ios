Ekranın üstündeki bar: ekranın adı, başında bir gezinme ikonu, sonunda eylemler.

Bar bulunduğu yerin genişliğindedir ve stilinin söylediği yüksekliktedir; yalnızca içindeki gerektirdiğinde uzar, daha büyük yazılmış bir başlıkta olduğu gibi. Bir ekranda çoğunlukla `PantrixScaffold`'un `topBar` yuvasında durur. Bu sayfadaki bar'lar ekranın üst kenarında durmadığı için kenarlı bir yüzeyin içindedir: sınırları böyle görünür.

- **Başlık ve alt başlık.** Başlık ekranın adıdır ve tek satırdır; `subtitle` altında, daha küçük yazılır: bir sayı, bir durum. İkisi de gezinme ikonu ile eylemlerin arasındaki yere sığmadığında kısaltılır, onların altına girmez. Yazı stilleri `titleStyle` ve `subtitleStyle` ile verilir; verilmezse temanın `title` ve `footnote` stilleridir.
- **Başlığın yeri.** Sığdığı sürece bar'ın tam ortasıdır; sığmayınca başlık geniş olan yandan uzaklaşır. `PantrixTopBarStyle(titleAlignment: .start)` onu başa koyar. Bar 54 punto yüksekliğindedir.
- **Gezinme ikonu ve eylemler.** `navigationIcon` başlığın önünde durur: bir geri düğmesi ya da bir menüyü açan düğme. `actions` başlığın arkasında bir satırdır: ekranın yapabildikleri için ikon düğmeleri, en çok kullanılan başta.
- **Geri düğmesi.** `PantrixBackButton` iOS'un ok başını çizer, bar'ın stili öyle derse bir ok; ikisi de sağdan sola düzende döner. VoiceOver ona temanın dilinde "Geri" der.
- **Kayan içeriğin çizgisi.** `scrolled` true iken bar'ın alt kenarında bir çizgi çizilir. Çizgi bar'ın yüksekliğinin içindedir; belirip kaybolurken hiçbir şey yerinden oynamaz.
- **Çöken başlık.** `state` verilen bar açıkken başlığı, satırın altındaki bir bantta büyük yazar; içerik yukarı kaydıkça bant kapanır ve başlık satıra geçer. İçerik kaydırmasını bar'a `topBarScroll(_:)` ile verir.
- **Başlığın yerinde.** Bar bir metin yerine bir `title` yuvası da alır: bir logo, bir arama, bir seçici başlığın yerinde durur; bar yüksekliğini ve çizgisini korur.
- **Güvenli alan.** Bar kenarlarındaki güvenli alanı açık bırakır: durum çubuğunun ve çentiğin yerini. Dolgusu onların arkasına uzanır.
- **Renk.** Bar temanın `surface`'ındadır, başlık `textPrimary`, alt başlık `textSecondary` ile yazılır. `PantrixTopBarColors` dolguyu, içeriğin rengini ve çizgiyi verir; dolgulu bir bar'da hepsi tek renkle yazılır.
- **Okuma sırası.** VoiceOver bar'ı okunduğu sırayla gezer: gezinme ikonu, başlık ve altındaki alt başlık, eylemler. Başlık VoiceOver için bir başlıktır.
- **Otomasyon.** `tagKey` ile bar `TopBar_<tagKey>` olur. Geri düğmesi bir ikon düğmesidir: `IconButton_<tagKey>` etiketini taşır ve basışı öyle bildirilir.

## TopBarPlain: Yalnızca başlık
En az yazılan hâli: yalnızca başlık. iOS'un gezinme çubuğundaki gibi bar'ın ortasında durur; başa konan bir başlık, önünde gezinme ikonu olmadığında bar'ın kendi iç boşluğundan başlar.

## TopBarConversation: Geri düğmesi, eylemler ve altında kayan içerik
Bir konuşma ekranı: geri düğmesi, iki eylem ve bar'ın altında kayan bir liste. `navigationIcon`, yani başlıktan sonraki closure, başlığın önüne bir `PantrixBackButton` koyar; geri düğmesine kaç kez basıldığı alt başlıkta yazar. `actions` başlığın arkasına iki ikon düğmesi koyar: kendi hâlleriyle, markanın renginde.

Listeyi kaydır: liste başından ayrılınca bar'ın alt kenarında bir çizgi belirir (`scrolled`) ve liste geri kayabildiği sürece görünür. Çizgi bar'ın yüksekliğinin içindedir; belirip kaybolurken hiçbir şey yerinden oynamaz.

## TopBarSubtitle: Alt başlık
`subtitle` başlığın altına daha küçük yazılan bir satır koyar: bir sayı, bir durum. Gezinme ikonu burada bir geri düğmesi değil, bir menüyü açan ikon düğmesidir.

## TopBarOwnType: Başlık ve alt başlık kendi yazı stilleriyle
Başlığın ve alt başlığın yazı stili verilebilir: `titleStyle` ve `subtitleStyle`. Verilmezse temanın `title` ve `footnote` stilleridir; burada `callout` ve `caption` verildi. Stilin kendi rengi yoksa yazı bar'ın renginde kalır. Daha büyük bir stil bar'ı satırının gerektirdiği kadar uzatır.

## TopBarLongTitle: Sığmayan başlık kısaltılır
Başlık gezinme ikonunun ve eylemlerin altına girmez: aralarında kalan yere sığmayan başlık kısaltılır. Bar burada en fazla 360 punto genişliğindedir; başlık geri düğmesi ile yıldızın arasına sığmaz ve sonu kesilir.

## TopBarTitlePlaces: Başlığın yeri: başta ve ortada
Başlığın yerini stil söyler: `PantrixTopBarStyle(titleAlignment:)`. Söylenmezse iOS'taki gibi bar'ın ortasıdır; bir uygulama temasının stiliyle onu bütün bar'larda başa koyabilir. Burada aynı bar iki kez çizildi: başlığı bir başta, bir ortada.

Ortadaki başlık, yanında ne durursa dursun bar'ın ortasındadır: geri düğmesi onu yana itmez.

## TopBarBackIcons: Geri düğmesinin ikonu
`PantrixBackButton` hangi ikonu çizeceğini bar'ın stilinden alır: `PantrixTopBarStyle(backIcon:)`. Söylenmezse iOS'un kendi ikonudur, bir ok başı. Burada iki bar'a `style` ile birer ikon verildi; bir bar'ın `navigationIcon`'ındaki geri düğmesi o bar'a verilen stili kullanır.

İkisi de sağdan sola düzende döner: uygulamanın üst bar'ındaki "Yazı tipi ve yön" menüsünden yazı yönünü çevirip bak.

## TopBarBackDisabled: Dönülecek yer yokken
Bir akışın ilk ekranında dönülecek yer yoktur: `PantrixBackButton`'a `.disabled(true)` verilir ve düğme basılamaz. Sondaki düğmeyle ilerle: geri düğmesi ikinci adımdan itibaren açılır.

## TopBarCollapsing: Liste kaydıkça çöken büyük başlık
Çöken başlık: durum uygulamanındır, `@State` ile tutulan bir `PantrixTopBarState`; liste kaydırmasını bar'a `topBarScroll(_:)` ile verir. Bar açıkken başlık, satırın altındaki bir bantta büyük yazılır: temanın `headline` stiliyle, ya da `expandedTitleStyle` ne verirse onunla; burada kalın verildi. Büyük başlık bar'ın başında durur; satırdaki başlık stilin söylediği yerde, ortada. VoiceOver görüneni, bir başlık olarak okur.

Listeyi yukarı kaydır: bant onunla birlikte kapanır ve başlık satıra geçer; ondan sonra yalnızca liste kayar ve bar'ın altında çizgi belirir. Bar yeniden yalnızca liste başına dönünce açılır. Bir parmak onu iki yüksekliğin arasında bırakırsa yakın olana gider.

Bar ile liste bir `PantrixScaffold`'un içindedir, bir uygulamada olduğu gibi: liste scaffold'un tamamını doldurur, bar'ın ve bandının yeri ilk satırının üstünde açık bırakılır. Alttaki düğme listeyi başa alır ve `collapsedFraction`'ı sıfırlayarak bar'ı açar.

## TopBarInsets: Bar'ın açık bıraktığı pay
Bar'ın kenarlarında açık bıraktığı pay için bir parametresi yoktur: güvenli alanın içinde kalır, dolgusu durum çubuğunun ve çentiğin arkasına uzanır. Bir `PantrixScaffold`'da bu ekranın kendi payıdır; burada SwiftUI'ın `safeAreaPadding(.top, 28)`'i ile elle 28 puntoluk bir pay verildi. Başlık ve geri düğmesi payın altında kalır: bar, stilinin yüksekliğine ek olarak pay kadar uzundur.

## TopBarOwnColors: Kendi renkleriyle
`colors` bar'a temanın değil, verilen renkleri verir. İlk bar'ın dolgusu temanın bir rolünün rengi ve yalnızca o verildi: başlığın, alt başlığın ve geri düğmesinin rengini tema eşleştirir.

İkinci bar temada olmayan bir renkte, uygulamanın kendi morunda: üstünde okunan renk `content` ile verilir. Başlık, alt başlık, geri düğmesi ve ikon düğmesi o rengi alır; kendi `colors`'ı verilen bir ikon düğmesi onu korur.

## TopBarOwnTitle: Başlığın yerinde kendi içeriği
Başlığın yerinde uygulamanın kendi içeriği: bir logo, bir komut paletini açan arama ya da bir çalışma alanı seçicisi. `title` bir metin yerine bir yuva alır; içerik başlığın durduğu yerde, gezinme ikonuyla eylemlerin arasında durur ve bar yüksekliğini ve çizgisini korur. Kendi rengini vermeyen içerik başlığın rengini alır. VoiceOver'a kendini içerik söyler: burada ikon bir süs, adı yanındaki yazı.
