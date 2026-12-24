Bir şeyin üstünde duran küçük bir işaret: bir sayı ya da yalnızca bir nokta. Okunmamış mesajları, bekleyen bildirimleri, bir kişinin çevrimiçi olup olmadığını söyler. Kendi başına bir şey anlatmaz; üstünde durduğu ikonla ya da avatarla birlikte okunur.

- **Sayı ya da nokta.** `count` verilirse sayıyı yazan bir haptır, verilmezse bir nokta. Tek haneli sayı bir dairenin içindedir.
- **Taşan sayı.** `maxCount`'u aşan sayı "99+" diye yazılır ve hap orada büyümeyi bırakır.
- **Kısa yazılan sayı.** `compact: true` sayıyı temanın dilinde binlerle kısaltır: "884.4K".
- **Sıfır da bir sayıdır.** Sıfır "0" olarak çizilir: sayacak bir şey kalmadığında rozeti kaldırmak çağıranın işidir. Sıfırın altındaki bir sayı da "0" olur.
- **Altı ton.** `tone` rozeti temanın bir rolüyle doldurur; `colors` rol dışı bir renk verir.
- **Bir şeyin köşesinde.** `PantrixBadgedBox` rozeti içeriğinin köşesine oturtur; yuvarlak bir içerikte kutunun değil çemberin üstüne (`overlap: .circular`).
- **VoiceOver.** `accessibilityLabel` verilmeyen rozet VoiceOver'dan gizlidir: tek başına okunan bir "3" bir şey anlatmaz, sayıyı üstünde durduğu öğenin etiketi söyler.
- **Dynamic Type.** Sayı temanın `caption` stiliyle yazılır ve sistemin yazı boyutuyla birlikte büyür, hap da onunla.

## BadgeDotAndCount: Nokta ve sayı
`count` verilmeyen rozet bir noktadır; verilen, sayısıyla birlikte genişleyen bir hap. Tek haneli sayı tam bir dairedir, hap hiçbir zaman boyundan dar olmaz.

## BadgeMaxCount: Taşan sayı
`maxCount`'u aşan sayı yazılmaz, yerine sınır ve bir artı yazılır: varsayılan sınır 99'dur. Hap orada büyümeyi bırakır ve üstünde durduğu ikonu örtmez. Son rozetin sınırı 9'dur.

## BadgeCompact: Kısa yazılan sayı
`compact: true` sayıyı binlerle ve temanın dilinde kısaltır: İngilizcede "884.4K", Türkçede "884,4 B". Binin altındaki sayı tam yazılır, `maxCount` onu kesmez. Bir günlüğün kayıtları ya da bir sayfanın görüntülenmeleri milyarları bulabilir, son rozetteki gibi.

VoiceOver `accessibilityLabel`'ı okur: sayının tamamı orada söylenirse kısası ardından okunmaz.

## BadgeTones: Tonlar
`tone` rozeti temanın bir rolünün rengiyle doldurur ve sayıyı o rengin üstünde okunan renkle yazar. Varsayılan ton `.danger`'dır: bir rozet çoğunlukla bakılması gereken bir şeyi söyler. Üst satırda her tonda bir sayı, altta her tonda bir nokta var.

## BadgeOnAnIcon: Bir ikonun köşesinde
`PantrixBadgedBox` rozeti içeriğinin köşesine oturtur: varsayılan köşe, satırın bittiği yandaki üst köşedir.

Rozet VoiceOver'dan gizlidir; sayıyı ikonun kendi etiketi söyler ("Gelen kutusu, 5 okunmamış"). Sayı sıfıra inince rozet hiç konmaz: bunu rozet değil, çağıran yapar. Düğmelerle sayıyı artır: 99'u geçince "99+" olur ve hap ikonun dışına doğru uzar.

## BadgeOnAvatars: Avatarların üstünde
Yuvarlak bir içerikte rozet kutunun köşesinde değil çemberin üstünde durur: `overlap: .circular`. `alignment` hangi köşe olduğunu söyler; durum noktası altta, satırın bittiği yandadır.

Durum noktaları `PantrixBadgeStyle(dotSize: 12)` ile büyütüldü: bir avatarın üstünde seçilecek kadar. Noktanın ne anlama geldiğini avatarın etiketi söyler ("İbrahim Öztürk, çevrimiçi"); nokta VoiceOver'dan gizlidir.

## BadgeOwnColors: Kendi rengi ve kendi etiketi
`colors` rozete bir tonun değil, verilen rengin dolgusunu verir: burada temanın hiçbir rolünde olmayan, uygulamanın kendi moru. Yalnızca verilen alanlar değişir; verilmeyeni yine ton belirler.

Bu rozetler tek başına durur, bir ikonun üstünde değil. Bu yüzden ne söylediklerini kendileri söyler: `accessibilityLabel` verildi ve VoiceOver "4 yeni teklif" diye okur.

## BadgeBesideText: Bir yazının yanında
Rozet bir yazının üstünde de durabilir. `PantrixBadgedBox` içeriğinin satır çizgisini korur: `.firstTextBaseline`'a hizalanan bir `HStack`'te "yeni" etiketi yanındaki başlıkla aynı satırda durur, nokta da etiketin köşesinde.

## BadgeLive: Canlı nokta
Atan bir nokta (`pulse`): canlı bir şeyin işareti, akan bir kayıt gibi. Halka yer kaplamaz; sistem daha az hareket isterse çizilmez. Sayılı bir rozet atmaz.
