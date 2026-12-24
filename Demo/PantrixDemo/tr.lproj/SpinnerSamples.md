Bir işin sürdüğünü söyleyen, dönen bir yay: bir sayfa yüklenirken, bir kayıt sürerken. İşin ne kadarının bittiğini söylemez, bir ilerleme değeri almaz; yalnızca beklenmesi gerektiğini söyler.

- **Boyut.** `size` spinner'ın bir kenarıdır; spinner karedir. Verilmezse stilin boyutudur: 18 punto.
- **Kalınlık boyutla büyür.** Yayın kalınlığı boyutun dokuzda biridir: bir düğmenin içindeki 16 puntoluk spinner ile boş bir sayfadaki 48 puntoluk aynı ağırlıkta okunur.
- **Renk.** `color` verilmezse spinner bulunduğu yerin içerik rengindedir, dolu bir düğmenin içinde olduğu gibi. İçerik rengi yoksa temanın `primary` rengindedir: temanın kendi zeminleri içerik rengi vermez; sayfada, bir surface'te ve bir kartta spinner markanın rengiyle döner.
- **Ekran okuyucu.** VoiceOver spinner'ı `accessibilityLabel`'ıyla okur. Varsayılanı temanın dilindeki "Yükleniyor"dur.
- **Zaten söyleniyorsa.** Yüklendiğini kendisi söyleyen bir şeyin içinde spinner `.accessibilityHidden(true)` ile gizlenir. `PantrixButton`'ın `loading`'i içine koyduğu spinner'a böyle yapar.
- **Hareketi azalt.** Sistem hareketin azaltılmasını istediğinde yay dönmez, yerinde durur.
- **Stil.** `PantrixSpinnerStyle` boyut verilmeyen spinner'ın boyutunu taşır. Bir marka `"spinner.size"` yoluyla, bir tema `styles` ile, ekranın bir bölümü `pantrixStyles(_:)` ile değiştirir. Uygulamanın yoğunluğu onu ölçeklemez.
- **Otomasyon.** `tagKey` test etiketini kurar: `tagKey: "orders_loading"` verilen spinner'ın etiketi `Spinner_orders_loading`'dir.

## SpinnerPlain: Tek başına
En yalın hâli: hiçbir parametre verilmedi. Spinner stilin boyutundadır (18 punto) ve VoiceOver onu "Yükleniyor" diye okur.

Renk de verilmedi. Örnek temanın zemini üstünde duruyor ve zemin içerik rengi vermiyor: spinner kendi varsayılanında, markanın renginde döner.

## SpinnerSizes: Boyutlar
`size` spinner'ın kenarıdır: burada 16, 24, 32 ve 48 punto. Yayın kalınlığı boyutla birlikte büyür, bu yüzden hepsi aynı ağırlıkta okunur.

İkincisinin boyutu bir sayı değil, temanın aralık ölçeğinden bir adım: `theme.spacing.xl`, 24 punto. Ölçekten alınan boyut uygulamanın yoğunluğuyla birlikte ölçeklenir, sayıyla verilen ölçeklenmez.

## SpinnerInOtherColors: Renkler
`color` yayı verilen renkte çizer. Sırayla: temanın `success` ve `danger` rolleri, ikincil yazı rengi ve temanın hiçbir rolünde olmayan, uygulamanın kendi moru.

## SpinnerOnAFill: Bir dolgunun üstünde
Renk verilmeyen spinner bulunduğu yerin içerik rengini alır. İlk yüzey temanın `primary` renginde: spinner rolün `onColor`'ıyla döner. İkincisi `success` rolünün `container`'ında: spinner `onContainer`'dadır. Hiçbirine `color` verilmedi.

Düğmenin spinner'ı düğmenin kendisinindir: `loading: true` onu öndeki ikonun yerine, düğmenin içerik renginde koyar.

## SpinnerLoadingAPage: Bir sayfa yüklenirken
İçerik gelene kadar onun yerinde, ortada duran büyük bir spinner: `size: theme.spacing.xxl`, 32 punto.

`accessibilityLabel` neyin yüklendiğini söyler: VoiceOver "Yükleniyor" yerine "Siparişler yükleniyor" der. `tagKey` de verildi: otomasyon spinner'ı `Spinner_orders_loading` etiketiyle bulur. Düğmeye bas: içerik gelir, spinner kalkar.

## SpinnerBesideItsText: Yüklendiğini söyleyen bir yazının yanında
`.accessibilityHidden(true)` verilen spinner VoiceOver'a bir şey söylemez. Yanındaki yazı işin sürdüğünü zaten söylüyor: spinner'ın ayrıca söylemesi gerekmez.

## SpinnerStyleOverride: Stille varsayılan boyut
`PantrixSpinnerStyle` boyut verilmeyen spinner'ın boyutunu taşır. `pantrixStyles(_:)` onu ekranın bir bölümü için değiştirir; aynı değişiklik `PantrixTheme`'in `styles` parametresiyle uygulamanın tamamına verilir.

İlk spinner boyutunu stilden alır: burada 28 punto. İkincisine `size` verildi: parametre stilin üstündedir.
