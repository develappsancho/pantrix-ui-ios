Bir uygulamanın kabuğunun içindeki bir ekran: başında adı ve yapabildikleri, altında gösterdiği. Kabuk bir kez bir `PantrixScaffold` ile kurulur, gezinmesi dar pencerede altta, geniş pencerede yanda; her ekranı bu çerçeveler. Bu sayfadaki sayfalar kenarlı bir yüzeyin içindedir: sınırları böyle görünür. Kartın pencere seçicisiyle aynı sayfanın dar ve geniş hâli görülür.

- **Bar.** Sayfa kendi `PantrixTopBar`'ını çizer, scaffold çizmez: sayfa değişirken başlık da sayfayla gider. Bar'da başlık, `subtitle`, `onBack` verilince bir geri düğmesi ve eylemler durur. Bar'ın başlığı içerikle aynı hizadan, sayfanın kenar boşluğundan başlar. İçerik bar'ın altına kayınca bar'ın alt kenarına bir çizgi çekilir.
- **Kaydırıp geri dönmek.** Kendi bar'ı gizlenmiş bir `NavigationStack`'te `onBack` verilen sayfadan kenardan kaydırarak da dönülür, verilmeyenden dönülmez. Kaydırma yığınındır ve `onBack`'i çağırmaz: kaydedilmemiş değişiklikleri olan bir form gibi önce bir şey soran sayfa onu `swipeBackDisabled(_:)` ile kapatır.
- **Geniş sayfada başlık.** `titlePlacement: .adaptive` ile Expanded'dan itibaren bar yoktur: başlık içeriğin başında büyük yazılır, altında alt başlık, yanında eylemler etiketli düğmelerdir. Daha dar sayfada bar'dadırlar. `.content` ile başlık her genişlikte içeriktedir ve sayfanın hiç barı yoktur: kendi barını çizen bir kabuğun sayfası.
- **Büyük başlık.** `largeTitle` ile başlık bar'ın altında büyük yazılır ve içerik kaydıkça bar'a çıkar.
- **Başlığın üstündeki.** `overline` başlığın üstünde, alt başlık kadar uzağında durur: sayfanın açıldığı yere dönen iz, sayfanın neye ait olduğu. Başlık bar'dayken içeriğin başında, `header`'ın üstündedir.
- **Sayfanın kendi başlığı.** `heading`, başlık içerikteyken başlığın ve alt başlığın yerinde durur: bir projenin adının önünde işareti, yanında durumu, altında ayrıntı satırları. `overline` üstünde, geri düğmesi önünde, eylemler arkasında kalır. Başlık sayfayı VoiceOver için yine adlandırır; `heading` kendi adını `PantrixTextRole.heading(level:)` ile sayfanın başlığı yapar. Başlık bar'dayken bar başlığı yazar, `heading` çizilmez.
- **Başın zemini.** `colors`'ın `head`'i, barı olmayan bir sayfanın üstünde duran kısmın kenardan kenara zeminidir: kendisi kayan bir içeriğin üstündeki başlık ve `header` (`scroll: .none`) ile yapışkan başlık. Verilmezse sayfanın zemini.
- **Başlığın altındakiler.** `header` başlığın altında içerikle birlikte kayar: bir açıklama, bir uyarı. `stickyHeader` bar'ın altında durur: sekmeler, arama, süzgeçler. Çizgi o zaman onun altındadır.
- **Eylemler.** `actions` yere göre dizilir: geniş sayfada etiketli düğmeler, birincil olan dolu; Compact'ta ikonlar, adları tooltip'te ve VoiceOver'da. Sığmayan, Compact'ta ikonu olmayan, verildiği sırayla "…" menüsündedir. `onAction` basılanın anahtarını alır. `trailing` her zaman onların arkasındadır: uygulamanın kendi düğmeleri.
- **Kaydırma.** `scroll: .page` ile başlık, `header` ve içerik birlikte kayar. `.none` ile içerik bar'ın altındaki yeri doldurur ve kendisi kayar: sayfanın kenar boşlukları onun güvenli alanıdır, bir `ScrollView` sayfanın kenarlarına kadar uzanır ve gösterdiğinin çevresinde o boşlukları bırakır. Bir listenin sayfası `PantrixLazyPageScaffold`'dur: `header`'ı satırlarıyla birlikte kayar, satırları göründükçe kurulur.
- **Genişlik.** Sayfa varsayılan olarak (`width: .full`) geniş pencerede de bütün genişliği alır: kartlar, bir tablo, bir pano. `.content` okunan bir sayfayı temanın içerik genişliğinde, başlığın hizasında tutar; `.centered` o sütunu sayfanın ortasına koyar.
- **Paylar ve klavye.** Çevresindeki `PantrixScaffold`'un bar'ları sayfanın güvenli alanıdır: içindekiler, söylenmesine gerek kalmadan alt bar'ın üstünde biter. Sayfa klavyenin üstünde biter; odak alan bir alan bar'ın arkasında kalmaz.
- **VoiceOver, olay ve etiketler.** Başlık sayfanın başlığı ve VoiceOver için adıdır. `tagKey` verilen sayfa her açılışında bir `show` olayı bildirir, başlığını değil etiketini; içine konanlar `PantrixTestScope(tagKey)` içindedir.

## PageScaffoldOrders: Bir yönetim sayfası
Bir yönetim panelinin siparişler sayfası. `titlePlacement: .adaptive`: kartın seçicisinde "Geniş"e geç, başlık ve eylemler içeriğin başına iner ve bar kalkar; "Dar"da bar'dadırlar ve eylemler ikonlara döner. "Arşivle"nin ikonu yoktur: dar sayfada "…" menüsündedir. Basılan eylemin anahtarı sayfanın içinde yazar.

## PageScaffoldProducts: Bar'ın altında sekmeler, kendi kayan bir liste
Sekmeler bar'ın altında durur (`stickyHeader`), liste kendisi kayar (`scroll: .none`). Sayfanın kenar boşlukları listenin güvenli alanıdır: liste sayfanın kenarlarına kadar uzanır, satırları o boşlukları bırakır, sonuncusu altta da. Listeyi kaydır: çizgi sekmelerin altında belirir. Geri düğmesine basınca alt başlık sayar.

## PageScaffoldInbox: Büyük başlık ve bir liste
Bir listenin sayfası: `PantrixLazyPageScaffold`. Satırlar göründükçe, `spacing` kadar arayla kurulur; `header` onlarla birlikte kayar. `largeTitle: true`: başlık bar'ın altında büyük yazılır, liste kaydıkça bar'a çıkar. `trailing` bar'ın sonuna uygulamanın kendi düğmesini koyar. `width: .content`: okunan bir liste geniş pencerede temanın içerik genişliğinde kalır.

## PageScaffoldInShell: Kabuğun içinde, kendi ölçüleriyle
Kabuğun içinde bir sayfa: `PantrixScaffold`'un alt bar'ı sayfanın güvenli alanına girer ve sayfa son satırını bar'ın üstünde bırakır. Birinden ötekine hiçbir şey verilmez. `style` sayfanın kenar boşluğunu ve bölümlerin arasını değiştirir.

## PageScaffoldTitleInContent: Kendi barı olan bir kabuğun içinde
Kendi barını çizen bir kabuğun içinde bir sayfa: kabuğun barında uygulamanın adı ve belgelerin sekmeleri var, sayfanın ikinci bir barı olmaz. `titlePlacement: .content`: başlık her genişlikte içeriğin başında, büyük yazıyla, eylemi yanında bir düğmedir; VoiceOver'daki adı, `show` olayı ve klavyeye bıraktığı yer sayfanınkiler olarak kalır. Geniş pencerede başlık `titleStyle` ile temanın display yazısında, altındaki satır `subtitleStyle` ile callout'ta durur, bir açılış ekranı gibi. `width: .centered`: sayfa temanın içerik genişliğinde, başlığıyla birlikte ortada durur; bunu yalnızca bir Large pencere gösterir, içerik genişliği oradan sınırlanır. `PantrixPageScaffoldStyle`'ın `headingGap`'i başlıkla altındaki satırın arasına 8 punto koyar, `subtitleMaxWidth` o satırı en çok 720 punto tutar. Kartın seçicisinde "Dar"a geç: başlık yine içeriktedir, temanın headline'ında.

## PageScaffoldWayBack: Başlığının üstünde geri dönüş yolu olan bir form
Bir listeden açılan bir form: başlığının üstünde, açıldığı yere dönen bir iz durur (`overline`). İz başlıkla aynı hizadan başlar ve başlıktan alt başlık kadar uzaktadır: ikisinin arası `PantrixPageScaffoldStyle`'ın `headingGap`'idir. Başlık içerikteyken (`titlePlacement: .content`) iz başlığın üstündedir; başlık bar'dayken içeriğin başında durur. `overline`'a konan sayfanın `PantrixTestScope`'undadır: izin etiketi `new_project.Breadcrumb_trail`'dir.

İzdeki "Projeler"e bas: sayfa kaç kez geri dönüldüğünü yazar. Kartın seçicisinde "Dar"a geç: başlık yine içeriktedir, iz de onun üstünde.

## PageScaffoldColumnWidth: Kendi sütun genişliği olan bir form
Kendi sütun genişliği olan bir form: `width: .centered` sütunu sayfanın ortasına koyar, `PantrixPageScaffoldStyle`'ın `maxContentWidth`'i de onun en çok ne kadar geniş olacağını söyler; burada temanın içerik genişliği yerine 480 punto. Başlık sütunla birlikte ortada durur. Yer sütundan darsa sütun o yeri alır ve sayfanın kenar boşlukları çevresinde kalır.

Kartın seçicisinde "Geniş"e geç: kart 480 puntoda kalır ve ortalanır; "Dar"da sayfanın genişliğini alır.

## PageScaffoldOwnHeading: Kendi başlığı olan bir sayfa
Bir projenin sayfası, kendi başlığıyla (`heading`): adının önünde işareti, yanında durumu, altında uygulama kimliği ve platformu. Başlık, düz bir başlığın ve alt başlığın yerinde durur; eylem arkasında kalır. Sayfanın adı yine kendi başlığıdır, VoiceOver onu söyler; `heading`'deki ad `role: .heading(level: 1)` ile sayfanın başlığıdır. Başlığa konan sayfanın `PantrixTestScope`'undadır: durumun etiketi `project.Tag_status`'tur. `scroll: .none` ile başlık içeriğin üstünde durur ve onunla kaymaz; başın zemini kartların yüzeyidir (`PantrixPageScaffoldColors`), altındaki zeminden ayrılır.

Durumun etiketine bas: proje etkinle pasif arasında değişir.
