Bakılan bir içerik ve ona dokunulan denetimler, katlanan bir iPhone'un nasıl tutulduğuna göre: video ve oynatıcının düğmeleri, görüntülü görüşme ve düğmeleri, kameranın görüntüsü ve deklanşörü.

`PantrixTabletopLayout` iki parça alır: `content` ve `controls`. Katlanan bir iPhone masaya yarı açık, menteşesi yatay konunca içerik kat yerinin üstündeki yarıyı, denetimler alttaki yarıyı doldurur: bakılan yukarıda, eller aşağıda. Kitap gibi tutulunca ikisi kat yerinin iki yanında durur. Katlanmayan bir ekranda denetimler içeriğin altında ya da üstündedir.

- **Düzken.** `flatControls` başka bir şey denmedikçe `.below`'dur: denetimler altta, kendi yüksekliğinde durur, içerik kalan yeri alır. `.overlay` ile içerik bütün yeri alır, denetimler onun alt kısmının üstüne biner.
- **Masada.** İçerik kat yerinin üstündeki yarıyı, denetimler alttaki yarıyı doldurur; kat yerinin şeridi boş kalır. Alt yarının tamamı denetimlere verilir, içinde kendilerini nasıl dizeceklerine kendileri karar verir.
- **Kitap gibi.** İçerik kat yerinden önce, denetimler sonra durur.
- **Parçalara söylenen.** İki closure'a da `arrangement` verilir: `.flat`, `.tabletop` ya da `.book`. Denetimler masada daha büyük çizilmeyi seçebilir.
- **Kendi yerine bakar.** Kat yeri düzenin kendi yerinden geçmiyorsa düzen düz davranır.
- **Durum korunur.** Duruş değişince iki parça aynı görünümler olarak kalır, yeni yerlerini bir anda ve hareketsiz alır: video kaldığı yerden sürer.
- **Her parça bir pencere.** Parçanın içindeki her şey parçanın yerini kendi penceresi olarak okur (`pantrixWindow`).
- **Okuma yönü.** Sağdan sola yazılan bir dilde, kitap gibi tutulunca, içerik kat yerinin sağındadır.

## AdaptiveTabletopPlayer: Video oynatıcı
Bir video ve oynatıcısı. Düzken düğmeler videonun altında, kendi yüksekliklerinde durur.

Karttaki pencere seçicisinden "Masa"yı seç: video kat yerinin üstüne, düğmeler altına geçer ve alt yarıyı alır; orada `arrangement` `.tabletop` olduğu için düğmeler büyür ve videonun adı da yazılır. Orada oynat'a bas ve "Kitap"ı seç: video kaldığı yerden sürer, iki parça da yeniden kurulmaz.

"Masa"da kat yeri 951 punto yüksekliğindeki pencerenin ortasındadır: örnek orada pencere kadar uzundur ki kat yeri içinden geçsin. Bir uygulamanın ekranında düzen, kendisine verilen yerin tamamını kendiliğinden alır.

## AdaptiveTabletopOverlay: Denetimler videonun üstünde
Aynı oynatıcı, `flatControls: .overlay` ile: düzken video bütün yeri alır, düğmeler onun alt kısmının üstüne biner. Masada yine kat yerinin altına geçerler. Videonun üstündeyken, `arrangement` `.flat` iken, düğmelerin yarı saydam koyu bir zemini vardır; okunsunlar diye üstündekilere beyaz çizilmelerini `pantrixContentColor` söyler.

## AdaptiveTabletopCall: Görüntülü görüşme
Görüntülü bir görüşme: kişiler üstte, düğmeler altta. Mikrofonun ve kameranın açık olup olmadığı örnekte tutulur; kişilerin kutuları onu okur.

"Masa"da kişiler kat yerinin üstünde kalır, düğmeler altında yan yana büyür: telefon masada dururken eller oradadır.

## AdaptiveTabletopMeasured: Katlanan iPhone'da: parçalar ölçülerini yazar
Her parça kendi ölçüsünü ve pencere sınıfını yazar, ikisini de `pantrixWindow`'dan okur. "Kitap"ta 951 punto genişliğindeki pencere kat yerinde ikiye ayrılır: içerik solda, denetimler sağda. "Masa"da içerik kat yerinin üstünde, denetimler altındadır; ikisi de 669 punto genişliğindedir. Düz bir pencerede denetimler kendi yüksekliğindedir.
