İç içe tema: ekranın bir bölümü farklı görünecekse o bölüm ikinci bir `PantrixTheme` ile sarılır ve yalnızca değişen şey verilir. İçteki tema, kendisine verilmeyen her ayarı dıştakinden alır; verilen onun olur.

Örneklerde temanın o noktadaki değerleri satır satır yazar. Dıştaki temanınkinden farklı olan satırın sonunda "(değişti)" durur: içteki temanın neyi değiştirdiği, neyi dıştakinden aldığı oradan okunur.

- **Yalnızca verilen değişir.** Yoğunluk, dil ve metinleri, stiller ve olayların gittiği yer içteki temada da dıştakinindir.
- **Koyu ya da açık bölüm.** `darkTheme` verilmeyen bir tema, çevresindeki kadar koyudur ve onun renklerini korur. Açık bir temanın içinde koyu olması söylenirse dıştaki temanın kurulduğu preset'in koyu renklerini, preset yoksa Pantrix'in kendi koyu setini alır.
- **Kendi renkleri.** `colors` verilen bölüm o setle çizilir: tek bir rolü değişmiş bir set de olabilir.
- **Yoğunluk bir kez uygulanır.** `density` boşlukları ve yükseklikleri içteki temanın yoğunluğuyla ölçekler: dıştakinin üstüne değil, onun yerine. `compact` dokunma hedefini küçültmez.
- **Dil ve yazı yönü.** `locale` verilen bölümde bileşenlerin kendiliğinden söyledikleri o dildedir ve yazı yönü o dilin yönüdür.
- **Olaylar.** `analytics` verilmeyen bir bölümün bileşenleri olaylarını dıştaki temanın verdiği yere bildirir.
- **Preset.** `PantrixTheme(preset:)` bir bölümü bir markanın görünüşüne sokar: renkler, tipografi, şekiller ve bileşen ayarları preset'indir, gerisi dıştaki temanın. Bölüm, sistem ne derse desin, çevresindeki tema kadar koyudur.
- **Okurun seçtiği koyuluk.** `darkTheme` preset'i açık ya da koyu renklerine sokar. En dıştaki tema durum çubuğunu, klavyeyi ve sistemin kendi kontrollerini ona uydurur; onları kendisi ayarlayan uygulama `followSystemBars: false` verir.
- **Tema zemin çizmez.** Koyu bir bölümün zeminini, temanın içine konan bir `PantrixSurface` ya da bir kart çizer.
- **Tema bir düzen değildir.** İçindekileri, temanın içinde durduğu düzen yerleştirir: tema orada yokmuş gibi.
- **Önizlemenin teması.** `PantrixPreviewTheme` bir önizlemeyi verilen koyulukta, pencerede ve saatte çizer; uygulamanın teması onun içine konur ve bunları korur.

## NestedThemeOppositeColors: Tersi renkte bölüm
Çevresinin tersi renkte bir bölüm: açık temada koyu, koyu temada açık. İçteki temaya yalnızca `darkTheme` verilir; yoğunluk, dokunma hedefi ve dil dıştaki temanınkidir. Satırlara bak: yalnızca "Renkler" değişti.

Tema zemin çizmez. Bölümün zeminini içindeki `PantrixSurface` çizer: içteki temanın `surface` rengiyle. Yazı, checkbox ve satırlar da renklerini içteki temadan okur.

Anahtarı kapat: bölüme çevresinin kendi rengi söylenir, tema dıştakinin renklerini korur ve hiçbir satır değişmez.

Bölümün içindeki `theme.isDark` bölümün koyu olup olmadığını söyler: renklerini kendisi seçen bir uygulama teması, bir kod düzenleyicinin sözdizimi renkleri, onu okur ve çevresindeki koyu temaya uyar.

## NestedThemeEvents: Dıştaki temaya giden olaylar
Dıştaki temaya yalnızca bileşenlerin olaylarını sayan bir `analytics` verildi. Satırlar onun içinde yazar: renkler, yoğunluk ve dil uygulamanın temasından gelir, hiçbiri değişmedi.

Onun içindeki bölüm de bir temadır ve ona yalnızca `darkTheme` verildi. "Kaydet"e bas: olay, bölümün temasının içinden, dıştaki temanın sayacına gider. Bölümün teması `analytics` vermez; dıştakininkini alır.

## NestedThemeDensePart: Sıkışık bölüm: yalnızca yoğunluk değişir
Aynı kontroller, önce sayfanın yoğunluğunda, sonra `compact` bir bölümde: sıkışık bir tablo ya da bir araç çubuğu için. İçteki temaya yalnızca `density` verilir. Yoğunluk havayı ölçekler: boşlukları ve yükseklikleri. Renkler ve dil dıştaki temanınkidir.

Yoğunluk bir kez uygulanır, dıştakinin üstüne değil: uygulamanın yoğunluğu "Ferah" iken de sıkışık bölümün boşluğu `compact`'in boşluğudur. "Ayarlar"da yoğunluğu değiştirip satırlara bak.

Dokunma hedefi ayrı durur: `spacious` onu büyütür, `compact` küçültmez. Platformun değeri bir tabandır; sıkışık bir bölümde de parmağın basacağı yer küçülmez.

## NestedThemeOtherLanguage: Başka dilde bölüm: bileşenlerin kendi metinleri değişir
Uygulamanın konuşmadığı dilde bir bölüm: uygulama Türkçeyken İngilizce, İngilizceyken Türkçe. İçteki temaya yalnızca `locale` verilir: bileşenlerin kendiliğinden söyledikleri ("Yükleniyor", "Kapat") o dilinkilerdir. Satırlarda dil ve bileşenin kendi metni değişti; renkler, yoğunluk ve gerisi dıştaki temanınkidir.

Uygulamanın kendi yazdığı metinleri tema çevirmez: satırların adları uygulamanın dilinde kaldı.

## NestedThemeRightToLeft: Sağdan sola bölüm
Yazı yönü dilden gelir: tema, kendisine verilen dilin yönünü içindekilere söyler. `PantrixLocale.arabic` sağdan sola yazılır; bu bölümde satırın başı sağdadır ve "Birinci" düğmesi orada durur. Satıra ve düğmelere yön verilmedi: bir bileşen dile bakmaz, yönü temanın söylediği yerden, SwiftUI'ın `layoutDirection`'ından okur.

Tema bir düzen olmadığı için yönü içindeki düzenler okur: sütun satırlarını, satır düğmelerini sağdan başlatır. Alttaki satır temanın dilini ve o noktadaki yazı yönünü yazar.

## NestedThemeOwnColors: Kendi renginde bölüm
`colors` verilen tema içindekilere o seti verir. Burada dıştaki temanın renkleri alınır ve yalnızca `primary` rolü uygulamanın kendi moruyla değiştirilir. Bölümdeki düğmelere ve chip'e renk verilmedi; `primary`'yi okuyan, moru alır.

Yoğunluk, dil ve gerisi dıştaki temanınkidir: iki satırdaki kontroller yalnızca renkleriyle ayrılır.

## NestedThemeNoLayoutOfItsOwn: Tema bir düzen değildir
İçteki temanın içeriğini, temanın içinde durduğu düzen yerleştirir: tema araya bir kutu koymaz. "İleri" ve "Bitir" bir temanın içindedir ama "Geri" ile aynı `HStack`'te dururlar; yan yana dizilirler ve aralarını `HStack` verir.

Sıkışık olan yalnızca içteki temanın iki düğmesidir.

## NestedThemePreset: Bir markanın hazır ayarı
Bir markanın görünüşü tek bir yerde: bir `PantrixDesignPreset` renklerini (açık ve koyu), tipografisini, şekillerini ve bileşen ayarlarını verir. `PantrixTheme(preset: Harbor())` bölümü o markaya sokar; gerisi, dil, yoğunluk, olaylar, dıştaki temanındır. Bölüm çevresi kadar koyudur: koyu bir sayfada markanın koyu renkleriyle çizilir.

Markanın renkleri temanın dışında da okunur: `Harbor().colors(dark:)` markanın setini verir, bir araç takımı ya da bir bildirim için. Alttaki çizgi onun ana rengidir.

## NestedThemeChosenDark: Okurun seçtiği koyuluk
Okur koyu ya da açık temayı uygulamanın kendi ayarından seçer: `darkTheme` preset'i o koyuluktaki renklerine sokar. Sistemin modu ne derse desin bölüm seçilen koyuluktadır.

Uygulamanın kökündeki, en dıştaki tema sistemin çizdiği parçaları da bu seçime uydurur: durum çubuğunu, klavyeyi ve sistemin kendi kontrollerini. Buradaki tema içte durduğu için onlara dokunmaz. Onları kendisi ayarlayan bir uygulama en dıştaki temaya `followSystemBars: false` verir.

## NestedThemeLocals: Ortamdaki tema
Temanın bütün değerleri ortamın tek bir değeridir, `pantrixTheme`: buradaki her örnek onu `theme` diye okur. Ekranın bir bölümünden ötekine değişenin, onun yanında kendi değeri vardır: bir bölümün yazıldığı yazı, bir dolgunun söylediği renk, bir bölümün içinde durduğu pencere, saat.

Tema verdiği değerleri birbirine uydurur ve boşlukları yoğunlukla ölçekler. Bir bölüm bu yüzden ortama yazarak değil, iç içe bir temayla değiştirilir: alttaki düğme, yalnızca `shapes` verilmiş bir temanın içindedir.

## NestedThemePreview: Bir önizlemenin teması
Bir ekranın önizlemesi: `PantrixPreviewTheme` koyuluğu, pencereyi ve saati sabitler; uygulamanın teması, burada Harbor preset'i, onun içine konur ve onları korur. Bölüm koyu ve 24 Ekim 2026 öğlesinde: hangi cihazda çizilirse çizilsin aynıdır. Bir `#Preview` aynı satırları yazar; ekran görüntüsü testi aynı hâli `PantrixTestTheme`'de çizer.
