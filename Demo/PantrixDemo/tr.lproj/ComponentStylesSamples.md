Bir bileşenin ölçüleri ve biçimi, stilidir: yüksekliği, iç boşluğu, köşesi, ikonunun boyu. Her stilin bir hazır ayarı vardır; üstüne sırayla markanınki, temanınki ve bir bölümünki biner. Bir bileşenin kendi parametresi hepsinden önce gelir.

- **Uygulamanın tamamı.** `PantrixTheme(styles: PantrixStyles(…))` stilleri içindeki her yere verir. Her biri yalnızca değiştirdiği alanları söyler: `PantrixButtonStyle(shape: .small)`.
- **Bir bölüm.** `pantrixStyles(_:)` stilleri yalnızca içindekilere verir, dıştakilerin üstüne.
- **Markanın yolları.** `PantrixComponentTokenOverrides` bir markanın değişikliklerini yolla söyler: `"button.shape"`, `"icon.size"`. Bir hazır ayar onları taşır; `PantrixTheme(componentOverrides:)` da verir.
- **Okumak.** `theme.style(PantrixButtonStyle.self)` bir stilin o yerde geçerli hâlidir: hazır ayar, marka, tema, bölüm ve yoğunluk birlikte.
- **Kendi bileşenin.** Bir `PantrixStyleKey` uygulamanın kendi bileşenini de aynı düzene sokar: hazır ayarı olur, temada ve bölümde ezilir, yoğunlukla ölçeklenir.

## ComponentStylesForTheApp: Uygulamanın stilleri
Uygulamanın tamamına stiller: dıştaki `PantrixTheme`'e `styles` verilir. Burada içteki tema aynı şeyi bir bölüme yapıyor: düğmelerin köşesi küçük (`.small`), ikonlar 28 punto. Hiçbir bileşene parametre verilmedi; ikinci satır stilleri değişmemiş hâliyle aynı bileşenler.

## ComponentStylesForAPart: Bir bölümün stilleri
`pantrixStyles(_:)` stilleri yalnızca içindekilere verir, dıştaki stillerin üstüne: ilk kartın köşesi küçüktür (`.small`), ikincisininki temadaki gibidir.

## ComponentStylesBrandPaths: Markanın yolları
Bir markanın değişiklikleri yolla söylenir: ilk parça stilin adı, gerisi alanı. `PantrixComponentTokenOverrides` onları şekiller, ölçüler, açılıp kapananlar (`flags`) ve süreler (`millis`) olarak taşır; bir markanın hazır ayarı (`PantrixDesignPreset`) da böyle verir. Burada düğmeler `"button.shape"` ile orta yuvarlak, ikonlar `"icon.size"` ile 16 punto, anahtarın topu `"switch.thumbAlwaysLight"` ile her durumda beyaz. `theme.style(PantrixButtonStyle.self)` geçerli stili okur.

## ComponentStylesOwnComponent: Kendi bileşenin stili
Uygulamanın kendi bileşeni de stillenir. `PromoStyle` bir `PantrixStyleKey`'dir: her alanı boş bırakılabilir, `merged(with:)` verilenleri üstüne alır, `scaled(by:)` havasını yoğunlukla çarpar. Anahtar tipin kendisidir: hazır ayarı tutar ve markanın yollarını (`"promo.padding"`) okur. Bileşen stilini `theme.style(PromoStyle.self)` ile alır, şeklini `theme.shape(_:)` ile.

Üstteki kutu hazır ayarındadır; alttakinin bölümü onu `pantrixStyles(PromoStyle(…))` ile hap biçimine sokar.

## ComponentStylesOwnStates: Kendi kontrolünün hâlleri
Kendi çizdiğin bir kontrol imlece ve basışa kütüphaneninkiler gibi yanıt verir: `PantrixOpacity` onların kullandığı payları verir. Kutunun içerik rengi, imleç üstündeyken `hover`, basılıyken `press` kadar üstüne serilir; kenarı bir dolgunun üstündeki çizgiler gibi `lineOnFill` kadardır. Kutuya bas ya da imleci üstüne getir.
