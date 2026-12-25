Ekranın asıl içeriği ve onu destekleyen bir panel: belge ve yorumları, grafik ve filtreleri, harita ve sonuçları. Yer varsa yan yana durur; yoksa destek paneli ana içeriğin üstünde bir sheet'te ya da onun yerinde açılır.

`PantrixSupportingPaneScaffold` kendi yerine bakar, pencereye değil. Stilin `besideFrom`'undan itibaren, söylenmedikçe `.expanded`, ana içerik stilin `minMainWidth`'inin altına inmeyecekse destek paneli stilin `side`'ında, söylenmedikçe sonda, 360 punto genişliğinde durur; ana içerik kalanı alır. Daha dar bir yerde destek paneli kapalıdır, `show()` onu açar.

Ne gösterildiğini `PantrixSupportingPaneState` tutar, ekran da onu `@State`'te: cihaz döndürülünce ve pencerenin boyutu değişince kaybolmaz. `show()` ve `hide()` paneli o anki yerine göre açar ve kapatır.

- **Yanda.** Geniş bir yerde destek paneli baştan açıktır; `hide()` onu kaldırır, ana içerik bütün yeri alır. Geri uygulamanındır: scaffold dokunmaz.
- **Dar yerde sheet.** `presentation` varsayılanı `.sheet`: destek paneli scaffold'un kendi yerinde, ana içeriğin üstünde bir sheet'te açılır. `compact` bir yerde, dik tutulan bir iPhone'da, alttan gelir ve aşağı sürüklenince kapanır; daha geniş bir yerde yandan gelir ve o yana sürüklenince kapanır. Başlığı `supportingTitle`, yanında bir kapatma düğmesi durur; scrim'e basmak, scaffold'un baştaki kenarından kaydırmak, Escape ve VoiceOver'ın kapatma hareketi de kapatır.
- **Dar yerde ana içeriğin yerinde.** `.pane` destek panelini ana içeriğin yerine, sondan kaydırarak getirir. Baştaki kenarından kaydırmak, panel parmakla gider, Escape ve VoiceOver'ın kapatma hareketi ana içeriğe döndürür.
- **Klavye birlikte gider.** Ana içerikte yazılan bir alan, üstüne panel gelince klavyeyi bırakır, panel gidince geri alır.
- **Yer değişince.** Pencere daralınca sheet kendiliğinden açılmaz, ana içeriği örtmez. Üstte açık olan destek paneli pencere genişleyince yanda kalır.
- **Panellere söylenen.** Her panele bir `PantrixSupportingPaneScope` verilir: `supportingPlace` destek panelinin nerede olduğunu (`.beside`, `.sheet`, `.inPlaceOfMain`), `isSupportingShown` görünüp görünmediğini söyler. Yanda panel kendi başlığını ve gizle düğmesini çizer; sheet'te başlık scaffold'undur.
- **Genişliği değişebilir.** `resizable: true` yan yana duran panellerin arasına bir tutamaç koyar: sürüklenir, klavyenin odağı ondayken ok tuşlarıyla kaydırılır, VoiceOver değerini değiştirebilir. Genişlik durumun `supportingWidth`'inde kalır.
- **Katlanan iPhone.** Kitap gibi tutulunca iki panel her genişlikte kat yerinde buluşur; masaya konunca ana içerik kat yerinin üstünde, destek paneli altında durur.
- **Her panel bir pencere.** Ana içerikte ya da, nerede durursa dursun, destek panelinde ne varsa, o panelin ölçüsünü pencere olarak okur: ortamdaki `\.pantrixWindow`.
- **Durum korunur.** Yer değişirken ana içerik aynı görünüm olarak kalır: kaydırma yeri, yazılan metin kaybolmaz. Destek paneli her açılışında ve yandan sheet'e geçerken yeniden kurulur: yazılan yorum, seçilen filtre ekranla birlikte tutulur ve panele verilir.
- **Başta.** Stildeki `side: .start` destek panelini ana içeriğin başına koyar: bir sohbetin konuşmaları gibi. Yan sheet'i de o yandan gelir.
- **Okuma yönü.** Sağdan sola düzende sondaki destek paneli soldadır, baştaki sağdadır.

## AdaptiveSupportingPaneDocument: Belge ve yorumlar
Bir rapor ve yorumları. Geniş bir yerde yorumlar raporun yanında durur; üstündeki "Yorumları gizle" onları kaldırır, rapor bütün yeri alır.

Karttaki pencere seçicisinden "Dar"ı seç ve "Yorumlar"a bas: yorumlar alttan açılan bir sheet'te gelir. Aşağı sürükle, scrim'e bas ya da kapatma düğmesine bas: kapanır. "Orta"da sheet sondan gelir.

Yorum alanına bir şey yaz ve "Dar"dan "Geniş"e geç: yazdığın kalır. Destek paneli sheet'ten çıkarken yeniden kurulur; metin bu yüzden örnekte, `draft`'ta tutulur ve panele onun bağı verilir. Yanda dururken başlığını ve gizle düğmesini panel kendisi çizer (`supportingPlace == .beside`); sheet'te başlık ve kapatma düğmesi scaffold'undur.

## AdaptiveSupportingPaneChart: Grafik ve filtreler: genişliği sürüklenir
Bir grafik ve filtreleri. Filtrelerin değeri örnekte tutulur (`channels`, `isStacked`): iki panel de onu okur, grafik filtre değişince kendini çizer.

`resizable: true`: geniş bir yerde panellerin arasındaki tutamacı sürükle; bir klavye bağlıyken ve Tam Klavye Erişimi açıkken Tab ile ona gel ve ok tuşlarıyla kaydır: sol ok filtreleri genişletir. Genişlik `supportingWidth`'te kalır, "Geniş"ten "Dar"a geçip dönünce de yerindedir. Buradaki stil, `PantrixSupportingPaneScaffoldStyle(minSupportingWidth: 240)`, tutamacın filtreleri 240 puntodan dar yapmasına izin vermez.

## AdaptiveSupportingPaneMap: Harita ve sonuçlar: dar yerde haritanın yerinde
Bir harita ve sonuçları, `presentation: .pane` ile: dar bir yerde sonuçlar sheet'te değil, haritanın yerinde açılır. Üstlerindeki geri düğmesi, baştaki kenarlarından kaydırmak ve VoiceOver'ın kapatma hareketi haritaya döndürür; geri düğmesi yalnızca o zaman durur (`supportingPlace == .inPlaceOfMain`).

Bir sonuca bas: haritadaki işareti büyür. Seçim örnekte tutulur, iki panel de onu okur.

## AdaptiveSupportingPaneToggle: Yanda gizlemek ve göstermek
Durumun iki yarısı: `isShownBeside` geniş bir yerde, `isOpenOver` dar bir yerde ne gösterildiğini tutar; `isShown` o anki yerinkini okur. İkisi ayrıdır: pencere daralınca sheet kendiliğinden açılmaz.

"Geniş"te "Gizle"ye bas, sonra "Dar"a geç ve "Göster"e bas: sheet açılır. "Geniş"e dön: destek paneli yanda durur, `isShownBeside` yeniden "evet" olur. `PantrixSupportingPaneState(initiallyShownBeside: false)` geniş bir yerde de kapalı başlatır.

## AdaptiveSupportingPaneFold: Katlanan iPhone'da: kat yerinde ayrılır
Katlanan bir iPhone'da iki panel kat yerinde ayrılır. Her panel okuduğu pencerenin ölçüsünü ve sınıfını yazar; ikisi de panelin kendisinindir.

"Kitap"ı seç: pencere 951 punto genişliğinde, kat yeri dikeydir; ana içerik ve destek paneli kat yerinin iki yanında, aradaki boşluk kat yerinin iki yanındaki 20'şer puntoluk şerittir. "Masa"yı seç: kat yeri yataydır, ana içerik üstte, destek paneli altta. 669 puntoluk pencere düz bir ekranda tek panel gösterirdi; masaya konmuş katlanan bir iPhone'da iki panel gösterir.

Scaffold kat yerini kendi yerinde arar. "Masa"da kat yeri 951 punto yüksekliğindeki pencerenin ortasındadır: örnek orada pencere kadar uzundur ki kat yeri onu kessin. Bir ekranda scaffold zaten bütün pencereyi alır, yükseklik yazılmaz.

## AdaptiveSupportingPaneAtStart: Başta duran konuşmalar
Başta duran bir destek paneli: bir sohbetin konuşmaları gibi, ana içeriğin gösterdiklerinin listesi onun başında durur (`side: .start`). `besideFrom: .medium` onu `medium` bir pencerede, dik tutulan bir iPad'de de yanda tutar: "Orta"yı seç. "Dar"da konuşmalar alttan açılan bir sheet'te gelir.
