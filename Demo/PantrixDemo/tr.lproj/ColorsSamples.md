Temanın renkleri: `theme.colors`. Bir bileşen rengini adıyla değil işiyle ister: ana iş `primary`'dir, bir hata `danger`, bir kartın zemini `surface`. O işin hangi renk olduğunu tema söyler; açık temadan koyuya geçildiğinde bileşenin kodu değişmez, rengi değişir.

Rollerin, zeminlerin ve çizgilerin örnekleri renklerini `theme.colors`'tan okur, bir renk kodu yazmaz: "Ayarlar"da tema açıktan koyuya çevrildiğinde onunla birlikte değişirler. Palet temaya bakmaz: skalaları iki temada da aynıdır.

- **Altı rol.** `primary` markanın rolüdür: ana iş ve seçili olan. `success`, `info`, `warning` ve `danger` bir durumu söyler; `neutral` kendi rengi olmayan, göze batmaması gerekenin rolüdür.
- **Bir rolün dört rengi.** Her rol bir `PantrixColor`'dır: `color` rolün tam gücü, `container` yumuşağı; `onColor` ve `onContainer` onların üstüne çizilen yazının ve ikonun rengi.
- **İki zemin.** `background` uygulamanın arka zeminidir; `surface` öne çıkan ya da gruplanan alanın: bir kart, bir sheet, bir dialog, bir menü.
- **Yazı renkleri.** Zeminlerin üstünde asıl metin `textPrimary`, yardım metni `textSecondary`, kullanılamayanın metni `textDisabled` ile yazılır. `textInverse` temanın tersi tonda bir dolgunun üstündeki yazıdır.
- **Kenarlar ve çizgiler.** `border` bir kutunun yumuşak kenarı, `borderHover` imlecin altındaki hâli, `borderStrong` yalnızca işaretinden ibaret bir kontrolün işareti, `divider` öğelerin arasındaki çizgidir.
- **Devre dışı, odak, scrim.** `disabledContainer` ve `disabledContent` kullanılamayan bir kontrolün dolgusu ve üstündekidir; `focusRing` klavye odağındakinin çevresindeki halka, `scrim` bir modalın arkasına serilen renk.
- **İçerik rengi.** Bir dolgu, üstüne ne renkle yazıldığını içindekilere söyler: renk verilmeyen yazı ve ikon onu alır. `contentColor(for:)` bir dolgunun eşini temadan bulur.
- **Grafik renkleri.** `chart`, bir grafiğin serilerini birbirinden ayırdığı renklerdir, dağıtıldıkları sırayla. Bir rol değildirler: serinin ne olduğunu söylemezler, yalnızca onu ötekilerden ayırırlar.
- **Palet.** `PantrixPalette` on sekiz rengin her birini on bir basamakta verir. Roller basamaklarını oradan seçer; bileşenler rolleri okur, paleti değil.
- **Kendi renklerin.** `PantrixColors` bir değerdir: `PantrixColors.light` ve `PantrixColors.dark` hazır iki settir, bir kopyası setin tek bir rolünü değiştirir, `PantrixTheme(colors:)` seti temaya verir.

## ColorsRoles: Altı rol
Her satır bir rol, her kutu o rolün bir dolgusu. Önce gelen `color`, rolün tam gücüdür: dolu bir düğmenin dolgusu. Sonraki `container`, rolün yumuşağıdır: yumuşak bir düğmenin ya da renklendirilmiş bir alanın dolgusu. Kutunun içindeki iki satır o dolgunun üstünde okunan renkle yazıldı: `color`'ın üstünde `onColor`, `container`'ın üstünde `onContainer`.

Renklerin hiçbiri burada yazılı değil, hepsi `theme.colors`'tan okunur. "Ayarlar"da temayı koyuya çevir: aynı altı rol, koyu zeminde okunan renkleriyle gelir.

## ColorsGroundsAndText: Zeminler ve yazı renkleri
Temanın iki zemini var. `background` uygulamanın arka zeminidir, her şeyin arkasında durur. `surface` öne çıkan ya da gruplanan alanın zeminidir: bir kart, bir sheet, bir dialog, bir menü. İkisinin üstünde de yazı aynı renklerle yazılır: asıl metin `textPrimary`, yardım metni `textSecondary`, kullanılamayan bir şeyin metni `textDisabled`. Yazı olmayan, başka bir şeyin renk vermediği bir ikon gibi, `onSurface` ile çizilir.

Alttaki kutu temanın tersi tonda bir dolgudur: üstündeki yazı `textInverse`'tür, açık temada beyaz, koyuda siyaha yakın. Tooltip böyle çizilir: dolgusu `onSurface`, yazısı `textInverse`.

## ColorsBordersAndDividers: Kenarlar ve çizgiler
`border` bir kutunun kenarıdır: bir metin alanının, bir chip'in. Bilerek yumuşaktır: `divider`'dan güçlü, yazıdan çok daha sessiz. `borderHover` aynı kenarın imlecin altındaki hâlidir, bir basamak güçlüsü. `borderStrong` yalnızca işaretinden ibaret bir kontrolün işaretidir: bir checkbox'ın kutusu, bir radio button'ın halkası, kapalı bir switch. Durduğu zemine karşı 3:1'dir (WCAG 1.4.11): kontrol seçilmeden önce de görünür. Alttaki checkbox'ın boş kutusu onunla çizilir.

`border` o 3:1'in altındadır. Alanlarının kenarı için bunu karşılaması gereken bir ürün temasına burada daha güçlü bir renk verir.

`divider` öğelerin ya da bölümlerin arasındaki çizgidir, `border`'dan açıktır: ayırır, bir kontrolün kenarı değildir. Renk verilmeyen bir `PantrixHorizontalDivider` temanın zeminlerinde onunla çizilir.

## ColorsDisabledFocusAndScrim: Devre dışı, odak halkası ve scrim
Kullanılamayan bir kontrolün dolgusu `disabledContainer`, üstündeki yazı ve ikon `disabledContent`'tir: yanındaki devre dışı düğme o ikisiyle çizilir. Bir dolgunun üstünde durmayan devre dışı metin `textDisabled`'dır: devre dışı bir checkbox'ın etiketi.

`focusRing` klavye odağını alan bileşenin çevresindeki halkanın rengidir. Buradaki kutunun kenarı o renkle ve halkanın kalınlığıyla (`theme.platform.focusRingWidth`) çizildi. `scrim` bir modalın, bir dialog'un ya da bir sheet'in arkasında uygulamanın üstüne serilen renktir: son kutunun yazısı onun altında kalır.

## ColorsContentColor: Dolgunun söylediği içerik rengi
Bir dolgu, üstüne ne renkle yazıldığını içindekilere söyler. `PantrixSurface` bir rolün rengiyle doldurulduğunda temanın o renkle eşlediğini içerik rengi olarak verir: `color` için `onColor`, `container` için `onContainer`. İlk iki kutunun içindeki ikona, yazıya ve çizgiye renk verilmedi; üçü de o rengi aldı. Çizgi o rengin yüzde otuzudur.

Temanın kendi zeminleri bir içerik rengi vermez. Üçüncü kutu `surface` ile dolu: içindeki her bileşen kendi varsayılanıyla çizilir, yazı `textPrimary`, ikon `onSurface`, çizgi `divider` ile.

Son kutunun dolgusu temanın hiçbir rolünde yok. Tema onun üstünde neyin okunduğunu bilemez: içerik rengini çağıran verir, `contentColor` ile.

## ColorsChart: Grafik renkleri
`chart`, bir grafiğin serilerine dağıttığı renklerdir: ilk seri ilkini alır, ikinci ikincisini. Seri sayısı renk sayısını geçerse `chartColor(_:)` baştan başlar. Varsayılan setlerde on renk vardır.

Üç şey gözetilerek seçildiler. Her biri temanın iki zemininde de bir çizginin ya da bir çubuğun görünmesine yetecek kadar ayrışır: en az 3:1. Açık set ile koyu set aynı renk ailelerini aynı sırada taşır: tema değişince bir seri rengini değil, yalnızca tonunu değiştirir. Sıra da, yan yana gelen iki rengin kırmızıyla yeşili ya da maviyle sarıyı ayırmayan bir göz için de ayrı kalacağı biçimde kuruldu; basamakların bir kısmının komşusundan bir açık ya da bir koyu olması bundandır.

Yine de on seriyi yalnızca renk taşımaz, hiçbir göz için: çok serili bir grafik serilerini renkten fazlasıyla işaretler. Kendi markanın renkleri için setin `chart`'ı değiştirilmiş bir kopyası yeter.

## ColorsPalette: Paletin skalaları
`PantrixPalette` temanın renklerinin seçildiği ham skalalardır: on sekiz renk, her biri on bir basamakta, 50, 100, 200 ve yüzer yüzer 900'e, sonra 950. Hepsi `PantrixPalette.all` ile adlarıyla birlikte gelir.

Varsayılan temalarda bir rolün `color`'ı açık temada skalasının 600'ü ya da 700'üdür, koyuda 400'ü; `container`'ı açık temada 100'ü, koyuda 900'üdür, `neutral` için 800'ü. Orada `primary` rolü `blue`, `success` rolü `green`, `info` rolü `cyan`, `warning` rolü `amber`, `danger` rolü `red` skalasındandır; `neutral` rolü, zeminler, yazı ve çizgiler `slate` skalasından. Açık temadaki beyazlar hiçbir skalanın basamağı değildir: `surface`, `textInverse` ve rollerin `onColor`'ı.

Bir bileşen paleti okumaz, rolleri okur. Palet, bir temanın rollerini kurarken basamak seçmek içindir.

## ColorsOwnRole: Paletten kurulan kendi rolün
Temanın altı rolünde olmayan bir renk gerektiğinde rol paletten kurulur: bir `PantrixColor`, dört rengiyle. Burada `violet` skalasından, temanın kendi rollerinin basamaklarıyla: açık temada 600 ve üstünde beyaz, koyu temada 400 ve üstünde 950. Böylece renk iki temada da zeminden ayrılır ve üstündeki yazı okunur. İkisinden hangisi olduğunu `theme.isDark` söyler.

Kurulan rol temanın rolleri gibi kullanılır: `buttonColors(_:)` ondan bir düğmenin renklerini çıkarır. Öteki sayfalardaki "uygulamanın kendi rengi" örnekleri bu mordur.

## ColorsOwnBrand: Markanın rengini değiştiren tema
Markanın rengi `primary` rolüdür ve onu tema verir. `PantrixColors` bir değer olduğu için bir kopyasında tek bir rol değiştirilir; `PantrixTheme(colors:)` yeni seti içindekilere verir. Buradaki düğmelere, checkbox'a ve switch'e renk verilmedi: `primary`'yi okurlar ve temanın verdiği morla çizilirler.

Uygulamanın tamamı için aynı şey en dıştaki temada yapılır. `focusRing` ayrı bir renktir: `primary` değişince o değişmez, istenirse o da verilir.

## ColorsOwnComponentContent: Kendi bileşeninin içerik rengi
Uygulamanın kendi bileşeni de içerik rengini temadan bulur. `Pill` bir dolgu alır ve üstüne çizeceğinin rengini `contentColor(on:usual:otherwise:)` ile sorar: dolgu bir rolün rengiyse onunla eşlenen renk (`contentColor(for:)`'un bulduğu), temanın zeminiyse `textPrimary`, temanın bilmediği bir renkse bileşenin kendi varsayılanı. Ortamın `pantrixContentColor`'ı o rengi içindekilere verir: yazıya ve ikona renk verilmedi, ikisi de onu aldı.

Alttaki satır `contentColor(for:)`'u doğrudan sorar: başarının dolgusunda `onColor` verir.

## ColorsTwoSets: Pantrix'in iki seti
Pantrix'in kendi iki seti, `PantrixColors.light` ve `PantrixColors.dark`, uygulamanın markası ne olursa olsun: bir uygulama kendi setini onların bir kopyasından kurar. Burada iki bölüm iki seti alıyor; her biri zeminini kendi `surface`'iyle çizer.
