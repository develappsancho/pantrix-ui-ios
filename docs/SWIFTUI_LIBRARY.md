# 🍎 SwiftUI Kütüphanesi: Kurgu

Bu belge, Pantrix UI'ın yalnızca iOS için, Swift ve SwiftUI ile yazılacak yerel sürümünün kurgusudur: ne için olduğu, sahibinin kararları, ölçülenler, projenin düzeni, kodun yazılışı, eşitlik denetimi ve adımlar. Adımların numaraları (13.1–13.8) Pantrix UI'ın yol haritasındandır. Örneği, Android'e özgü kütüphanenin kurgusudur.

**Durum (2026-12-25):** sahibi kurgunun on bir sorusunu cevapladı (2. bölüm) ve başlattı. 13.2, iskelet, ve 13.3, temel, 2026-12-22'de; 13.4'ün ilk dört aşaması, `elements`, `inputs`, `container` ile `navigation` ve `overlay`, ve `date`, 2026-12-23'te, 5. ve 6. aşaması, `data` ve ayrı bir ürün olarak `chart` (`PantrixCharts`), 2026-12-24'te tamamlandı: 108 bileşenin hepsi yazıldı. 13.5, bütünün turu, aynı gün bitti. 13.6, demo, 2026-12-25'te tamamlandı: 127 sayfa, 986 örnek, iki dilde, analitik örneğiyle. 13.7, rehberler, asistan belgeleri ve MCP sunucusu, aynı gün bitti; depo o gün açıldı. 13.8'in hazırlığı, 1.0.0'ın belgeleri ve yayın komutu, aynı gün yazıldı; etiketi sahibi atar. Güncel olan bu belgedir: Compose Multiplatform kütüphanesindeki kopya 4. aşamanın sonunda kaldı.

## 1. Ne İçin

*   Swift ile yazılan yerel bir iOS projesi Pantrix'i SwiftUI görünümleri olarak kullanabilsin: aynı bileşenler, aynı token'lar, preset'ler, sözcükler ve otomasyon etiketleriyle.
*   Bir geliştirici kütüphaneyi projesinin türüne göre seçer: Compose Multiplatform projesi bugünkü kütüphaneyi, yerel bir Android projesi `com.pantrixui.android`'i, yerel bir iOS projesi bunu alır.
*   Bugünkü kütüphanenin iOS çıktısı bunun yerini tutmaz: SwiftUI görünümleri değil, Compose'un çizdiği bir `UIViewController`'dır. Bir SwiftUI ekranının içine tek tek bileşen olarak konamaz, erişilebilirliği de Compose'un köprüsünden geçer.

## 2. Sahibinin Kararları

2026-10-27:

*   Ayrı bir kod tabanıdır, bu deponun dışında, kendi projesinde yazılır.
*   Swift ve SwiftUI ile yazılır. Yalnızca iOS.
*   Web sitesinde "Later" olarak görünür; sürümü kurguyla belli olur.

2026-12-22:

*   "pantrixui android özelinde jetpackcompose projesini geliştirdik. aynı mantık birde bunu swiftui projesi ni geliştirmek istiyorum. kurgunu ve planlamanı yeni bir oturum açarak yap": Android projesinin kararları burada varsayılandır, Swift'in resmi değiştirdiği yerde sorulur.
*   Web sitesi en son güncellenir: iki yerel kütüphane bittikten sonra, onlarla birlikte.

Kurgunun on bir sorusuna, aynı gün: "hepsi önerdiğin gibi olsun"; yalnızca 9. soruda başka bir karar: "proje açık kaynak olacak github ta paylaşacağım spm olarak dağıtırız. Proje pantrix-ui-ios olur paket burdan dağıtılır".

| # | Soru | Karar |
| :--- | :--- | :--- |
| 1 | API Swift'te nasıl okunur | Kotlin'in parametreleri, aynı adlarla; SwiftUI'ın her görünüm için zaten bir yolu varsa o yol (`$text`, `.disabled`). `tagKey` bir parametre |
| 2 | Tiplerin adları | Hepsi `Pantrix` önekiyle: `ButtonStyle` → `PantrixButtonStyle` |
| 3 | Metinlerin türü | `String`, bugünkü gibi; uygulama `String(localized:)` verir |
| 4 | Ne çizilir, ne sistemindir | Görünen her şey Pantrix'in, grafikler dahil; altında sistemin metin girişi, kaydırması ve hizmetleri |
| 5 | En düşük iOS | iOS 18 |
| 6 | Cihazlar | iPhone, iPad ve katlanan iPhone (menteşe, dış ekranın dikey bar'ı) |
| 7 | Eşitlik denetimi | API, token'lar, sözcükler ve görüntülerin ölçüleri; yazının kenarlarına bir pay |
| 8 | Başlangıç noktası | Bugünkü kütüphanenin başı, `f1f08390`; şimdi başlanır |
| 9 | Dağıtım | **Açık kaynak:** paket, projenin kendi deposundan (`pantrix-ui-ios`) Swift Package Manager ile dağıtılır; ayrı bir paket deposu yok |
| 10 | Adlar ve yer | `develappsancho/pantrix-ui-ios`, klasörü öteki projelerin yanında; modüller `PantrixFoundation`, `PantrixComponents`, `PantrixTesting` |
| 11 | Sürümler | Kendi numaraları; ilk yayın 1.0.0, bugünkü kütüphanenin 1.0.0'ından sonra |

## 3. Ölçülenler

### 3.1 Bugünkü kütüphanede

2026-12-22'de `f1f08390` üzerinde ölçüldü.

| Ne | Ölçülen |
| :--- | :--- |
| Ortak kod | `ui/foundation` 99 dosya, 14.762 satır; `ui/components` 620 dosya, 131.227 satır; `ui/testing` 763, `ui/material3` 357 satır |
| Ortak testler | `ui/foundation` 70 dosya, 12.708 satır; `ui/components` 424 dosya, 159.008 satır, 5.552 test |
| iOS'a özgü kod | `ui/foundation` 23 dosya, 995 satır; `ui/components` 4 dosya, 66 satır; `ui/testing` 1 dosya, 42 satır |
| Bileşenler | 108: elements 26, inputs 8, date 7, container 18, navigation 4, overlay 11, data 14, chart 20 |
| Genel API | `pantrix-ui.json`'da 805 bildirim, 433'ü tip; `Pantrix…` adlı 114 bileşen işlevinin 161 aşırı yüklemesi. En uzunu `PantrixDataTable`, 37 parametre |
| En sık parametreler (161'de) | `modifier` 161, `style` 137, `tagKey` 136, `colors` 127, `enabled` 74, `contentDescription` 70, `interactionSource` 51 |
| iOS görüntüleri | 127 sahne, açık ve koyu 254 görüntü, nokta başına bir pikselle |
| Demo | 127 sayfa: 108 bileşen, 19 temel konu; `app/maestro`'da 150 dosya |
| 1.0.0'dan önceki kırıcı API işi | Döküm 14 madde saymıştı; 14'ü de `f1f08390`'da kapandı |
| Değişimin hızı | 0.2.1'den 0.4.0'a `ui/` altında 583 dosya; Android projesi bunu 619 dosyalık tek bir teslimle geçti. 0.4.0'dan `f1f08390`'a bir günde 205 dosya |

### 3.2 Bileşenlerin dayandıkları ve SwiftUI'daki karşılıkları

Dosya sayısı `ui/components`'in ortak kodundandır, önizlemeler hariç. En düşük sürümler iOS 27.3 SDK'sının arayüz dosyalarından okundu.

| Compose'da | Dosya | SwiftUI'da | iOS |
| :--- | ---: | :--- | :--- |
| Çizim (`Canvas`, `drawBehind`) | 99 | `Canvas`, `Path`, `Shape` | 15 |
| Kendi yerleşimi (`Layout`, içsel ölçüler) | 72 | `Layout` protokolü | 16 |
| Semantik | 114 | Erişilebilirlik değiştiricileri; grafikte `accessibilityChartDescriptor` | 15 |
| Odak | 62 | `@FocusState`, `focusable` | 17 |
| Tuşlar | 38 | `onKeyPress`, `keyboardShortcut` | 17 |
| Dokunuş ve sürükleme | 34 | `DragGesture`, `MagnifyGesture`; ince ayar için `UIGestureRecognizerRepresentable` | 18 |
| Metin ölçme | 33 | `Canvas`'ın çözülmüş metni, `Layout` | 16 |
| Uzun listeler | 30 | `LazyVStack`, `ScrollPosition`, `onScrollGeometryChange` | 18 |
| Metin girişi | 28 | `TextField(text:selection:)`, `SecureField`, çok satırda `TextEditor`; kod editöründe `UITextView` | 18 |
| Animasyon | 27 | `Animation`, `Animatable` | 13 |
| İşaretçi | 16 | `onContinuousHover`, `hoverEffect` (iPad) | 17 |
| Açılan pencereler | 7 | Kendi katmanımız, uygulamanın penceresinde (6. bölüm) | 16.4 |
| İç içe kaydırma | 5 | `onScrollGeometryChange` | 18 |
| Sayfalı kaydırma | 1 | `scrollTargetBehavior(.paging)` | 17 |
| Katlanma | iOS köprüsü | `onHingeChange`, `GeometryProxy.reservedRegions` | 27.1 |

İki sonuç:

*   **iOS 18 bir eşiktir.** Metnin seçimi (`TextSelection`), kaydırmanın yeri ve UIKit hareketlerinin SwiftUI'a bağlanması o sürümle geldi. iOS 17'de üçü de UIKit sarmalayıcısı ister.
*   **Katlanma için UIKit gerekmiyor.** SwiftUI'ın kendi menteşe API'si var; bugünkü kütüphanenin Objective-C köprüsünün karşılığı burada yazılmaz. UIKit'te kalan, dış ekranın dikey bar'ıdır (`UITraitCollection.verticalBarEdge`).

### 3.3 Denenenler

Kararı belirleyen varsayımlar, depoya girmeyen bir deneme paketinde sınandı (Xcode 27.3, Swift 6.4.4, iOS 27.3 simülatörü, en düşük hedef iOS 18).

| Denenen | Görülen |
| :--- | :--- |
| Tek `init`, birkaç `@ViewBuilder` yuvası, varsayılanı boş | Derleniyor: yuva sayısı kadar aşırı yükleme gerekmiyor |
| Satırı alan bir yuva (`rowDetail`) için aynı varsayılan | Yuva verilmeyince çağrı derlenmiyor. İkinci bir `init` (yuvasız) ile derleniyor; bugün yalnızca 10 aşırı yüklemede böyle bir yuva var |
| Beş bileşenin çağrıları (5. bölüm) | Derleniyor |
| Tarih maskesi, SwiftUI'ın kendi alanında | `25122026` → `25/12/2026`; ortaya yazılan rakamdan sonra imleç doğru yerde. UIKit gerekmedi |
| Dışarıdan verilen `.keyboardType`, `.textContentType`, `.submitLabel`, `.disabled` | Bizim görünümümüzün içindeki alana ulaşıyor: bunlar için parametre gerekmiyor |
| Plus Jakarta Sans, paketin kaynaklarından | Yükleniyor; ağırlıklar doğru |
| Bir düğme satırı, bugünkü kütüphanenin iOS görüntüsüyle | Ölçüler piksel piksel aynı (166 × 40). 12.800 pikselin 296'sı farklı (yüzde 2,3), en büyük fark 255'te 128'in altında |
| Genel API'nin Swift paketinden okunması (sembol grafiği) | Adlar, etiketler, türler, varsayılanlar ve belgeler geliyor; önbellek dolunca bir saniyenin altında |
| Kotlin kaynaklarının okunması | 30 satırlık bir okuyucu 319 işlevin 303'ünü buldu; eksikleri ABI dökümüyle sayım gösterdi |
| Etiketin bir kutuya konması | SwiftUI onu çocuklarına da yazıyor: aynı etiket iki kez. Kutu `accessibilityElement(children: .contain)` ister |
| Uygulamanın `.accessibilityIdentifier`'ı | Bileşeninkinin yerine geçiyor, bugünkü `Modifier.testTag` gibi |
| Erişilebilirlik ağacı bir testte | Uygulamasız paket testinde boş. Bir uygulamanın içinde, test açılırken özel bir sistem anahtarı çevrilince dolu; düğme etiketinden bulunup basıldı |
| `LocalizedStringResource` alan bir parametre | Yazılan söz çeviri kataloğuna düşüyor, ama `String` bir değişken verilince derlenmiyor |

Sonra denendi (2026-12-23, 13.4'ün 3. aşaması): kendi açılan pencere katmanımız, sistem sayfalarının üstünde de (6. bölüm). Denenmeyenler: uzun tablo ve kod editörünün hızı, VoiceOver ile dinlemek, menteşe hareketi, iOS 18'in kendisi (bu Mac'te simülatörü yok).

## 4. Proje

| Ne | Değer |
| :--- | :--- |
| Proje | `pantrix-ui-ios` |
| Depo | `develappsancho/pantrix-ui-ios`: açık kaynak, paketin de kendisi (12. bölüm). Lisansı Apache 2.0, öteki ikisi gibi |
| Demo uygulaması | `com.pantrixui.ios.demo`, adı "Px iOS"; bağlantısı `pantrixui-ios://page/<anahtar>` |
| iOS | En düşük 18.0; iOS 27.3 SDK'sıyla derlenir. Yeni sistemlerin API'si `#available` ile |
| Swift | Paket biçimi 6.2, dil kipi Swift 6: eşzamanlılık denetimi tam. Bileşenler `@MainActor`, token'lar ve stiller `Sendable` |
| Bağımlılık | Yayımlanan pakette hiçbiri: yalnızca Apple'ın çatıları |

Bir Swift modülünün adında nokta olamaz; paketler `Pantrix` önekli modüllere döner:

| Modül | Ne | Bugünkü karşılığı |
| :--- | :--- | :--- |
| `PantrixFoundation` | Tema, preset, token'lar, erişilebilirlik, uyarlanabilir pencere, diller, platform hizmetleri | `com.pantrixui:foundation` |
| `PantrixComponents` | 108 bileşen; klasörleri bugünkü gruplar | `com.pantrixui:components` |
| `PantrixTesting` | Bir uygulamanın testleri için: etiketle bulmak, test teması, hizmetlerin sahteleri | `com.pantrixui:testing` |

```
pantrix-ui-ios/
  Package.swift            üç modül, bağımlılıksız
  Sources/                 PantrixFoundation, PantrixComponents, PantrixTesting
  Tests/                   testler ve ekran görüntüleri
  Demo/                    Xcode projesi: demo, testlerin koştuğu uygulama, Maestro akışları
  Samples/                 analitik örneği (13.6'da)
  Tools/                   ayrı bir paket: eşitlik, lint, genel API, denetimler
  Parity/                  izlenen commit, ondan okunanlar, ad eşlemeleri, bilinen farklar
  API/                     genel API'nin dökümleri
  docs/                    bu belge, açık maddeler, bulgular, rehberler
  pantrix                  deponun komutları: ./pantrix check
```

*   `Tools/` ayrı bir pakettir: Apple'ın `swift-syntax`'ı gibi araç bağımlılıkları kütüphaneyi alan uygulamaya geçmez.
*   Bugünkü kütüphanenin hiçbir modülü, aracı ya da testi kullanılmaz, Android'deki gibi. Ondan yalnızca eşitlik denetiminin karşılaştırdığı dosyalar okunur, `git show` ile.
*   `Package.swift` deponun kökündedir: Swift Package Manager paketi oradan okur.
*   Demo'nun Xcode projesi depoda durur; onu üreten üçüncü taraf bir araç yoktur.

## 5. API'nin Swift'te Okunuşu

**Kural:** bir parametre Kotlin'deki adıyla ve sırasıyla gelir. Ayrıldığı tek yer, SwiftUI'ın aynı şeyi her görünüm için zaten yaptığı yerdir; orada SwiftUI'ın yolu kullanılır. Bu eşleme tek bir tablodur ve eşitlik denetimi onu okur.

| Kotlin | Swift |
| :--- | :--- |
| `modifier` | Yok: SwiftUI'ın kendi değiştiricileri |
| `enabled = false` | `.disabled(true)` |
| `value` + `onValueChange`, `selected` + `onSelect`, `visible` + `onDismissRequest` | Tek bir `Binding`: `text: $email`, `selected: $country`, `visible: $isOpen` |
| `PantrixDialog(…)`, `PantrixModal`, `PantrixSheet`, `PantrixCommandPalette` | Değiştirici: `.pantrixDialog(visible: $isDeleting, …) { }` |
| `padding`, `insets`, `windowInsets` | Yok: çubukların yeri güvenli alandır |
| Yuvanın alıcısı (`SidebarSlotScope.collapsed`) | Yuvanın kapanışına verilen değer: `header: { isRail in }` |
| `ToolbarItem.Button(…)`, `StatusBarScope.button(…)` | `.button(key: …)` |
| `onClick` | `action`, sondaki kapanış |
| `@Composable` yuva | `@ViewBuilder` kapanış, adıyla |
| `keyboardOptions`, `contentType`, `onKeyboardAction` | `.keyboardType`, `.submitLabel`, `.textContentType`, `.onSubmit` |
| `interactionSource` | Yok: SwiftUI'da karşılığı yok |
| `contentDescription` | `accessibilityLabel` parametresi |
| `variant`, `size`, `style`, `colors`, `shape` | Aynı parametreler; "verilmedi" `nil`'dir |
| `rememberDataTableState()` | `@State private var state = PantrixDataTableState()`, `@Observable` bir sınıf |
| `PantrixTheme(…) { }`, `PantrixTheme.colors` | `PantrixTheme(…) { }`, `@Environment(\.pantrixTheme) private var theme` |
| `tagKey` | Aynı parametre, kapanışlardan önceki son yerde |
| `TestScope("Checkout") { }` | `PantrixTestScope("Checkout") { }` |
| `Dp`, `sp`, `Color` | `CGFloat`, Dynamic Type'la büyüyen ölçü, SwiftUI'ın `Color`'ı |

**Neden tipler önekli:** Kotlin'in 433 tip adından 7'si bugün SwiftUI'da da var: `ButtonStyle`, `TextFieldStyle`, `DatePickerStyle`, `MenuStyle`, `ShapeRole`, `ToolbarItem`, `CommandGroup`. İki kütüphaneyi birden `import` eden her dosyada o adlar belirsiz kalır; Apple her yıl yenilerini ekler. Çağrı yerinde önek çoğu zaman görünmez: `variant: .soft`.

**Neden `tagKey` parametre:** bir değiştirici ortamdan akardı ve içteki bileşenlere de geçerdi; analitik olayı ve form alanı da etiketi bileşenin kendisinden okur.

Beş bileşen, artan zorlukla. Swift çağrıları taslak imzalarla derlendi.

**Düğme**

```kotlin
PantrixButton(
    text = stringResource(Res.string.save),
    onClick = { viewModel.save() },
    variant = ButtonVariant.Soft,
    enabled = email.isNotEmpty(),
    loading = saving,
    leadingIcon = { PantrixIcon(PantrixIcons.Check, contentDescription = null) },
    tagKey = "save"
)
```

```swift
PantrixButton(String(localized: "save"), variant: .soft, loading: saving, tagKey: "save") {
    model.save()
} leadingIcon: {
    PantrixIcon(.check)
}
.disabled(email.isEmpty)
```

**Metin alanı**

```kotlin
PantrixTextField(
    value = email,
    onValueChange = { email = it },
    label = "Email",
    supportingText = problem,
    error = problem != null,
    keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Email),
    tagKey = "email"
)
```

```swift
PantrixTextField(
    text: $email,
    label: "Email",
    supportingText: problem,
    error: problem != nil,
    tagKey: "email"
)
.keyboardType(.emailAddress)
```

**Seçim**

```kotlin
PantrixSelect(
    options = countries.map { SelectOption(value = it.code, label = it.name, tagKey = it.code) },
    selected = country,
    onSelect = { country = it },
    label = "Country",
    searchable = true,
    tagKey = "country"
)
```

```swift
PantrixSelect(
    options: countries.map { .init(value: $0.code, label: $0.name, tagKey: $0.code) },
    selected: $country,
    label: "Country",
    searchable: true,
    tagKey: "country"
)
```

**Veri tablosu**

```kotlin
PantrixDataTable(
    rows = orders,
    columns = listOf(
        DataTableColumn.text(key = "customer", header = "Customer", sortable = true) { it.customer },
        DataTableColumn(key = "state", header = "State", width = 120.dp) { PantrixTag(text = it.state) }
    ),
    rowKey = { it.id },
    sort = sort,
    onSortChange = { sort = it },
    selected = chosen,
    onSelectionChange = { chosen = it },
    variant = DataTableVariant.Bordered,
    tagKey = "orders"
)
```

```swift
PantrixDataTable(
    rows: orders,
    columns: [
        .text(key: "customer", header: "Customer", sortable: true) { $0.customer },
        .init(key: "state", header: "State", width: 120) { PantrixTag($0.state) }
    ],
    rowKey: \.id,
    sort: $sort,
    selected: $chosen,
    variant: .bordered,
    tagKey: "orders"
)
```

**Çizgi grafiği**

```kotlin
PantrixLineChart(
    data = sales,
    x = { it.month },
    values = listOf(
        ChartValue(key = "web", name = "Web") { it.web },
        ChartValue(key = "store", name = "Store") { it.store }
    ),
    curve = ChartCurve.Smooth,
    tagKey = "sales"
)
```

```swift
PantrixLineChart(
    data: sales,
    x: \.month,
    values: [
        .init(key: "web", name: "Web", y: \.web),
        .init(key: "store", name: "Store", y: \.store)
    ],
    curve: .smooth,
    tagKey: "sales"
)
```

*   **Elle, sıfırdan:** kod bu projede yazılır, bir araçla Kotlin'den dönüştürülmez. Ölçü bugünkü kütüphanedir: API'si, KDoc'u, testleri, görüntüleri, token'ları, sözcükleri, etiketleri.
*   **iOS'un kendi yolları:** pano, titreşim, dosyalar, paylaşma, sistem ayarları ve katlanma Apple'ın API'leriyle yazılır. Swift belgeleri yalnızca iOS'u anlatır.
*   **Düşen parçalar,** Android'deki ilkeyle (iOS'ta bir şey yapmayan API boş kabuk olarak kalmaz):
    *   platform kavramı: `PlatformType`, `PlatformPresets`, temanın platform parametresi; her stilin tek preset'i olur, bugünkü iOS değerleriyle;
    *   web ve masaüstü parçaları: yazı tipi kapısı ve `fallbacks`, Pantrix Symbols, `keepFromBrowser`, `PantrixWindowTitle`, `DocumentLanguage`, masaüstünün pencereleri, metin alanını sürükleyerek uzatan tutamaç;
    *   Compose'a özgü yardımcılar: `interactionSource`, `Modifier` uzantılarından SwiftUI'da karşılığı olanlar;
    *   Material 3 köprüsü ve örneği: iOS'ta Material yok.
*   **Kalan, Android'de düşmüştü:** dış ekranın dikey bar'ı (`NavigationBarOrientation`, `VerticalBar`), menteşenin boşluğu, `⌘` ile yazılan kısayollar.
*   **Bilinen bir fark:** Kotlin'de `tagKey` verilmeyen bir bileşen çağrıldığı yerden bir etiket türetir (`Button#1k3z9`). SwiftUI'da bunun karşılığı yok: anahtarı olmayan bileşen etiketsizdir.

## 6. Çizilen ve Sistemin Olan

| Pantrix çizer | Sistem taşır |
| :--- | :--- |
| Bütün bileşenlerin görünüşü: düğme, alanın kutusu ve etiketi, seçim, menü, popover, dialog, sayfa, snackbar | Metin girişi: klavye, imleç, seçim, düzeltme, yapıştırma |
| Takvim, saat, tarih alanları | Kaydırmanın fiziği, sistemin geri hareketi |
| Gezinme çubuğu, üst bar, kenar menüsü, bölmeler | VoiceOver, Dynamic Type, Reduce Motion, titreşim |
| Yirmi grafiğin hepsi | Paylaşma, dosya seçme ve kaydetme, pano |

*   **Neden kendi çizimi:** token'lar ve preset'ler ancak böyle aynı sonucu verir. Sistemin denetimleri iOS 26'dan beri Liquid Glass'la çizilir ve her sürümde değişir.
*   **Neden Swift Charts değil:** çizgi, çubuk, alan, nokta ve pasta için kurulu; radar, sankey, treemap, huni ve gösterge orada hazır yok. Ekseni, işareti, yakınlaştırması ve dışa aktarması da kendi görünüşünü taşır: iki ayrı grafik dili çıkar.
*   **Açılan pencereler en riskli parçaydı; çözüldü (2026-12-23).** Menü, popover, dialog ve sayfa uygulamanın kendi `UIWindow`'una, açıldıkları anda her şeyin üstüne konan bir görünümde çizilir. Sistemin açık bir sayfasının üstünde durur, sonradan açılan bir sistem sayfasının altında kalır. Temanın kökünde bir katman gerekmez.
*   **UIKit** yalnızca SwiftUI'ın karşılığı olmadığı yerde: kod editörünün metni, dikey bar, sistemin paylaşma sayfası. Üçüncü taraf bir arayüz kütüphanesi yok (sahibinin 13. bölümdeki sınırı).

## 7. Eşitlik Denetimi

Android'de iki kütüphanenin ABI dökümü doğrudan karşılaştırılıyordu; Kotlin ile Swift arasında bu olmaz. Karşılaştırılan, iki taraftan çıkarılan aynı biçimde bir listedir.

*   **İzlenen sürüm:** bugünkü kütüphanenin bir commit'i, `Parity/`'de tek bir yerde.
*   **Depo açık, bugünkü kütüphaneninki özel:** denetim, katkı veren birinin makinesinde de koşabilmelidir. İzlenen commit'ten çıkarılan API listesi, token'lar ve sözcükler `Parity/`'de durur ve commit ilerleyince yeniden yazılır. Bugünkü görüntülerle karşılaştırma yalnızca o deponun bulunduğu makinede koşar; bulunmadığında atlandığını söyler.
*   **API:**
    *   Kotlin tarafı: genel bildirimler o commit'in kaynaklarından okunur (ad, parametreler ve sıraları, varsayılanlar, enum değerleri, stillerin alanları). ABI dökümü parametre adı taşımaz, ama sayımı verir: okuyucunun kaçırdığı bir bildirim denetimi düşürür.
    *   Swift tarafı: derlemenin sembol grafiği.
    *   Eşleme: 5. bölümün tablosu, dosya olarak. Eksik olan yapılacak iştir ve her aşamanın listesini verir; fazlası ya bir hatadır ya da `Parity/known-differences.txt`'de gerekçesiyle durur.
*   **Token'lar:** Android'deki yol. Bir test, Swift değerlerini `tooling/design-system/project/tokens.json`'un izlenen commit'teki hâliyle karşılaştırır. Üç kütüphaneye ortak bir dosyadan kod üretilmez: o dosyayı bugünkü kütüphanenin kendi değerleri yazar, ikinci bir kaynak olmaz.
*   **Sözcükler:** `PantrixStrings`'in 227 alanı, üç dilde, kodda; kendi testi aynı sözleri sabitler. Çeviri kataloğuna taşınmaz: bir uygulama kendi paketini bugünkü gibi verir.
*   **Görüntüler,** iki ayrı denetim:
    *   Kendi kayıtları: her sahne açık ve koyu temada, tek bir simülatörde, kendi önceki görüntüsüyle piksel piksel.
    *   Bugünkü iOS görüntüleriyle: aynı ad, aynı boyut, kutuların ve kenarların aynı yeri; yazının kenarlarına küçük bir pay. Payın sayısı 1. aşamanın görüntüleriyle kondu (14. bölüm).
*   **Aynı olamayacaklar, açıkça:**
    *   harflerin kenarları: bugünkü kütüphanede Skia, burada Apple'ın metin motoru çizer; bir satır nadiren başka yerden kırılabilir;
    *   gölgelerin bulanıklığı, emoji, imleç ve seçim tutamaçları;
    *   sistemin parçaları: klavye, paylaşma sayfası, kaydırmanın hızı;
    *   VoiceOver'ın okuyuş sırası ve sözleri: Apple'ın kendi yolu izlenir;
    *   parametre türleri birebir değil, eşlemeyle karşılaştırılır.
*   **Ne zaman ilerler:** izlenen commit her aşamanın sonunda bilerek ilerletilir, aradaki fark aynı teslime girer, Android'deki gibi.

## 8. Kaynaklar ve Diller

*   **Yazı tipi:** Plus Jakarta Sans `PantrixFoundation`'ın kaynaklarında; ilk kullanımda kendiliğinden kaydedilir, uygulamanın `Info.plist`'ine satır gerekmez. Lisansı (OFL) yanında.
*   **İkonlar:** `PantrixIcons` kodda çizilmiş yollardır; SF Symbols'a dönmez, ama yuvalara konabilir.
*   **Diller:** İngilizce, Türkçe, Arapça. Sağdan sola yerleşim SwiftUI'ın `layoutDirection`'ından. Sayılar ve tarihler bugünkü kurallarla yazılır; `PantrixDate` ve `PantrixTime` kalır, Foundation'ın `Date`'ine çevirileriyle.
*   **Gizlilik:** bir `PrivacyInfo.xcprivacy` pakette gelir; kütüphane veri toplamaz.

## 9. Testler

*   **Swift Testing,** simülatörde. Testler demo projesinin içindeki boş bir uygulamada koşar: uygulamasız koşuda erişilebilirlik ağacı boş (3.3).
*   **Bileşen testi** bileşeni bir pencerede gösterir, ağacı okur, etiketiyle bulur ve eylemini çalıştırır. Bunun için sistemin özel bir erişilebilirlik anahtarı çevrilir; yalnızca test kodunda durur, kütüphaneye ve App Store'a giden uygulamaya girmez.
*   **Android'den en büyük ayrılık:** SwiftUI'da bir testin içinden parmak, fare ya da tuş göndermenin açık bir yolu yok. Bugünkü testlerin 82 dosyası dokunuş, 69'u fare, 95'i tuş gönderiyor (bir dosya birden çoğunu gönderebilir). Karşılığı:
    *   hareketin ve tuşun hesabı görünümden ayrı, düz bir tipte yazılır ve doğrudan sınanır;
    *   hareketin kendisi XCUITest ve Maestro ile, az sayıda ve her bileşenin asıl davranışı için.
*   **Renkler `TOLD_APART`'ta,** bugünkü gibi: rollerin renkleri birbirinden ayrı bir temada.
*   **Önizlemeler:** her bileşenin `#Preview`'ları, açık ve koyu.
*   **Maestro:** aynı akışlar, aynı etiketler. Değişen uygulama kimliği ve bağlantı şemasıdır.
*   **Cihazda:** her aşamanın sonunda simülatörde dokunarak; sahibinin iPhone'unda bir tur.

## 10. Demo ve Örnekler

*   Bugünkü demo'nun sayfaları, aynı sırayla ve aynı Türkçe ve İngilizce metinlerle; web'e, masaüstüne ve Material'a özgü örnekler gelmez.
*   Kabuk iOS'undur: iPhone'da liste ve sayfa, iPad'de kenar menüsü.
*   Her örnek gerçek, derlenen bir Swift dosyasıdır; sayfadaki kod ondan okunur. `@PantrixComponent` gibi işaretlerin yerine örneğin dosyası ve belge yorumu geçer: bir Swift makrosu `swift-syntax`'ı kütüphaneyi alan her uygulamaya taşırdı.
*   Analitik örneği gelir; Material 3 örneği gelmez.
*   **Sayfanın kaynağı kendisidir (13.6):** örneklerin dosyaları ve kütüphanenin `Sources`'u uygulamanın içinde olduğu gibi durur. Sayfanın özeti, özellikleri, örneğin açıklaması ve kodu örneğin dosyasından, API'si kütüphanenin kaynağından çalışırken okunur. Üretilen dosya yoktur; kod ile sayfa ayrılamaz.
*   **İki dil:** kod İngilizce yazılır, bir uygulamadaki gibi: `String(localized: "Save")`. Türkçesi `tr.lproj`'da, dosyanın adıyla: açıklamalar `.md`, örneklerin sözleri `.strings`. Demo'nun dili uygulamanın içinde değişir.
*   **Denetim:** `./pantrix lint`, Türkçesi olmayan metni, artık söylenmeyen çeviriyi, açıklaması ya da akışı olmayan örneği ve kütüphanede olmayan API adını bildirir. `check`, derlenen demo'nun metinlerini derleyicinin yazdığı anahtarlarla bir kez daha karşılaştırır.
*   **Maestro:** `Demo/Maestro`, `./pantrix maestro` ile.

## 11. Araçlar ve Belgeler

*   **Tek komut:** `./pantrix check`: biçim, lint, açık içerik, derlemeler, testler, genel API ve eşitlik. Android'deki `./gradlew build`'in karşılığı.
*   **Biçim:** Xcode'la gelen `swift-format`.
*   **Lint:** kütüphanenin kendi kuralları, `Tools/`'ta `swift-syntax` ile: `tagKey`'in yeri, etiketsiz kontrol, Pantrix'in sarmalayıcısı yerine çıplak `Text`, elle yazılmış ölçü ve renk, sağa ya da sola bağlı yerleşim. Uygulamalar için olanlar 13.5'te ayrıca sunulur.
*   **Genel API:** sembol grafiğinden yazılan bir döküm depoda durur; istenmeyen bir değişiklik `check`'i düşürür.
*   **Kapsama ve boyut:** `./pantrix measure`: testlerin geçtiği satırlar ve her modülün sürüm derlemesinin boyutu. Xcode'un kendi raporu, testlere bağlanan bir paketi saymıyor; sayı derleyicinin profilinden okunur. Alt sınır ve bütçe sahibinin kararıyla.
*   **Belgeler:** Swift'in belge yorumları Xcode'da okunur. Rehberler Türkçe ve İngilizce, bugünkü düzenle. Ayrı bir DocC sitesi kurulmaz.
*   **Kodlama asistanları:** projenin kendi `pantrix-ui-ios.json`'u, `llms.txt`'i ve becerisi. MCP sunucusu `ai/mcp`'de, protokolün resmî Swift SDK'sıyla (sahibinin kararı, 2026-12-25).
*   **Web sitesi:** en son, sahibinin kararıyla: kurulumun SwiftUI sekmesi ve yol haritası.

## 12. Dağıtım

*   Swift Package Manager bir paketi Git deposundan ve sürüm etiketinden çözer. GitHub Packages'ın Swift için bir kaydı yok (GitHub'ın belgeleri, 2026-12-22'de okundu).
*   **Paket, projenin kendi deposudur (sahibi, 2026-12-22).** Öteki iki kütüphanenin tersine ayrı bir paket deposu yoktur: depo açık kaynaktır, bir sürüm onun bir etiketidir (`1.0.0`).
*   Uygulama tek satır yazar; hesap ya da anahtar gerekmez:

```swift
.package(url: "https://github.com/develappsancho/pantrix-ui-ios", from: "1.0.0")
```

*   **Açık kaynak olmasının getirdikleri:**
    *   kökteki belgeler (README, LICENSE, CONTRIBUTING, SECURITY, CODE_OF_CONDUCT) iskeletle birlikte gelir;
    *   açıldığı gün bütün geçmişi görünür: ilk commit'ten başlayarak hiçbir dosyada bu Mac'in yolu, kişisel bilgi ya da anahtar bulunmaz, `check` bunu arar;
    *   özel kalan bugünkü kütüphanenin yalnızca API listesi, token'ları ve sözcükleri buraya geçer; onlar yayımlanan kaynaklarda zaten görünüyor.
*   **Deponun boyu önemlidir:** paketi alan her uygulama depoyu geçmişiyle indirir. Görüntüler nokta başına bir pikselle kaydedilir (bugünkü 254 iOS görüntüsü 6,6 MB) ve gereksiz yere yeniden kaydedilmez; demo'nun paketleri ve derleme çıktıları depoya girmez.
*   `main`'e zorla gönderim yok, sürüm etiketleri yerinden oynamaz: paketi alanların kilidi etikete bağlıdır.
*   Deponun ne zaman açılacağı sahibinindir; ilk etiket 13.8'de gelir.
*   Yayımlanmadan denemek için uygulama paketi yerel klasöründen ekler; mavenLocal'in karşılığı budur.

## 13. Sürümler

*   Kendi numaraları vardır. İlk yayını 1.0.0'dır ve bugünkü kütüphanenin 1.0.0'ından sonra çıkar, Android kütüphanesi gibi.
*   Yayından önce izlenen commit bugünkü kütüphanenin 1.0.0'ına ilerletilir.
*   Her sürüm hangi sürümü izlediğini `README.md`'deki eşleme tablosunda söyler.

**Başlangıç noktası neden bugünkü baş:** kırıcı API paketinin 14 maddesi de `f1f08390`'da bitti; 1.0.0'a kalanlar hata ve düzeltmelerdir. 0.4.0'dan başlamak, silinmiş bir API'yi yazıp sonra kaldırmak olurdu.

**Değişiklikleri izlemenin bedeli:** Android'de 0.2.1'den 0.4.0'a geçiş, bütün bileşenler yazılmışken, 619 dosyalık bir teslimdi. Burada kod da çevrilmediği için aynı fark daha pahalıdır. Bu yüzden 1.0.0 yaklaşırken, yani bugünkü kütüphanede bir API değişikliği beklenirken, yeni bir aşamaya başlamadan önce o değişikliğin bitmesi beklenir.

## 14. Adımlar

| # | Adım | İçindekiler | Bittiğini gösteren | Büyüklük |
| :--- | :--- | :--- | :--- | :--- |
| 13.1 | Kurgu | Bu belge ve sahibinin cevapları | Tamamlandı (2026-12-22) | Küçük |
| 13.2 | İskelet | Paket, boş üç modül, demo projesi, `Tools/`: `check`, eşitlik, lint, API dökümü; kök belgeler | Tamamlandı (2026-12-22): `check` geçiyor; eşitlik 0 yazılmış, 31 bilinen fark, 3.831 yazılacak sayıyor | Orta |
| 13.3 | Temel | `PantrixFoundation`'ın tamamı ve `PantrixTesting` | Tamamlandı (2026-12-22): temelin API'si eşit, token ve sözcük testleri geçiyor; iPhone, iPad ve katlanan iPhone simülatörlerinde bakıldı | Büyük |
| 13.4 | Bileşenler | Altı aşama, aşağıda | Her aşamada: API eşit, testler, açık ve koyu görüntüler, önizlemeler, simülatörde deneme | Çok büyük |
| 13.5 | Bütünün turu | iPad ve katlanan iPhone, uzun liste ve grafiklerin hızı, XCUITest'ler, uygulamalar için lint | Tamamlandı (2026-12-24): simülatörde ölçülen hızlar, iPad mini'de ve iPhone Duo'da bir tur; telefondaki tur sahibiyle | Orta |
| 13.6 | Demo | Sayfalar, kabuk, analitik örneği, Maestro akışları | Tamamlandı (2026-12-25): 127 sayfa ve API'leri iki dilde çizilir, 127 sayfanın akışı geçti | Büyük |
| 13.7 | Belgeler | Rehberler, `ai/`, MCP | Tamamlandı (2026-12-25): 25 rehber iki dilde, belgeler kaynaktan, MCP sunucusu resmî Swift SDK'sıyla | Orta |
| 13.8 | Yayın | İzlenen commit 1.0.0'a, sürümün etiketi, yayın betiği; sonra site | Boş bir uygulama paketi adresinden alır ve çalışır | Orta |

**13.2'de yazılanlar (2026-12-22):**

*   **Paket:** üç modül, bağımlılıksız; iOS 18, Swift 6, varsayılan olarak ana aktör. Gizlilik bildirimi `PantrixFoundation`'ın kaynaklarında.
*   **Demo'nun projesi:** demo (`com.pantrixui.ios.demo`, iki dilde tek bir ekran), testlerin içinde koştuğu boş uygulama ve testler. Klasörler eşzamanlı: yeni bir dosya projeye satır istemez.
*   **Test düzeneği:** bir görünümü ekranda gösterir, erişilebilirlik ağacını okur, etiketinden bulur ve basar. Simülatörün anahtarını iş bitince eski hâline döndürür.
*   **Eşitlik:** `./pantrix parity follow` izlenen commit'i git ile okur. 3.208 Kotlin bildirimi okundu; okuyucu, üç modülün ABI dökümüyle sayıca tutmazsa durur. Üç dilin sözcükleri ve token'lar da `Parity/`'dedir.
*   **Lint:** on dört kural, `swift-syntax` ile. Nedeni yazılmamış ya da hiçbir şeye izin vermeyen bir istisna da bulgudur.
*   **Açık içerik:** bir makinenin yolu, kişisel adres, imza takımı ve anahtar aranır.
*   **Genel API:** döküm, kütüphanenin sürüm derlemesi sırasında yazılan sembol grafiklerinden çıkar.
*   Denetimlerin yakaladığı, geçici bir hatalı bileşen ve düşen bir testle görüldü: biçim, lint, derleyici uyarısı, test, genel API ve eşitlik, her biri kendi bulgusunu verdi. Araçların 41 testi geçiyor.

**13.3'te yazılanlar (2026-12-22):**

*   **`PantrixFoundation`, bütünüyle:** tema ve preset, token'lar, stillerin düzeneği, üç dil, tarih ve saat, uyarlanabilir pencere ve katlanma, 47 simge, erişilebilirlik, kısayollar, analitik, test etiketleri, tanılama ve sistemin hizmetleri.
*   **`PantrixTesting`:** test teması, kaydeden analitik ve titreşim, testin kendi panosu, saati, dosya seçicisi, kaydedicisi ve paylaşma sayfası; etiketle bulan koşul XCUITest içindir.
*   **Eşitlik:** temelin ve `testing`'in 27 paketinden 26'sı `Parity/complete.txt`'de: eksik bir bildirim artık denetimi düşürür. Kalan `foundation.adaptive`'de yalnızca `OverlayWindow` eksik; o, açılan pencerelerin katmanıyla birlikte 13.4'ün 3. aşamasına kaldı. Bilinen her fark nedeniyle `Parity/known-differences.txt`'de.
*   **Testler:** token'lar, tipografi, eğriler ve sözcükler `Parity/`'deki dosyalarla değer değer karşılaştırılır. Tarih, sayı, dil, etiket ve dosya testlerinin beklentileri öteki kütüphanenin testlerinden elle alındı. `Tests/Support/Ink.swift` bir görünümün çizdiğine piksel piksel bakar.
*   **Aktör:** pakette varsayılan aktör yok. Ekrana çizen ve iOS'la konuşan `@MainActor`'dır; token'lar, stiller, sözcükler ve tarihler her aktörün taşıyabildiği değerlerdir.
*   **Pencere** UIKit'ten okunur: SwiftUI bir uygulamaya kendi penceresinin boyunu ve dikey bar'ı söylemiyor. Doğru boy ilk kareden önce gelir; ekran bir an yanlış düzende görünmez.
*   **Demo** tek sayfada temeli gösterir: tema seçimi, pencere, renkler, yazı, simgeler, gölgeler, sözcükler ve hizmetler.
*   **Araçlar:** `./pantrix measure` kapsamayı ve boyutu söyler; `api --update` artık derlenmeyecek çağrıları adıyla yazar; `./pantrix format` uzun yorumları da yeniden böler.

**13.4, 1. aşamada yazılanlar (2026-12-23):**

*   **27 bileşen:** düğme, ikon düğmesi, düğme grubu, bağlantı; onay kutusu (üç durumlusu da), radyo düğmesi ve grubu, anahtar, segment; çip (seçim çipi de), rozet ve rozetli kutu, avatar, ikon, resim, metin, kendini sığdıran metin, ayırıcı, tuş, dönen halka, ilerleme halkası, iskelet, dosya bırakma alanı ve dosya satırı, `PantrixSurface`; formlar (`PantrixFormState`, `PantrixFormField`, `PantrixRule`).
*   **Eşitlik:** `elements`'in 23 paketi ve `container.surface` `Parity/complete.txt`'de. Bilerek farklı olanlar: kaydırma çubuğunu iOS çizer; bağlantı her zaman altı çizilidir, çünkü iOS dokunmayla kullanılır; ilerleme halkasının dışa aktarması grafiklerle gelir.
*   **Görüntüler:** 25 sahne, açık ve koyu 50 görüntü, `Screenshots/`'ta, nokta başına bir pikselle. `./pantrix screenshots` her birini kendi kaydının ve, kopyası yandaysa, Compose Multiplatform kütüphanesinin iOS görüntüsünün üstüne koyar. Tuşların sahnesi yalnız kendi kaydıyla karşılaştırılır: iOS'ta Windows tuşları yok.
*   **Pay (7. bölümün açık sayısı):** genişlik aynı; yükseklikte en çok 6 nokta; o kadar kaymış olanlar sayılmadan, farklı çizilen piksel en çok binde 5. Ölçülen: 24 sahnenin 17'sinin boyu noktası noktasına aynı, en büyük boy farkı 6 nokta (radyo grubu, metinlerin yüksekliği yukarı yuvarlandığı için); piksel farkı, kendini sığdıran metin dışında (binde 4,7), binde 1'in altında.
*   **Görüntülerin yakaladıkları:** bir metnin ilk satırının üstünde ve son satırının altında satır aralığının payı kalmıyor, temel buna göre düzeltildi; temalı bir görünümün resmini `ImageRenderer` ile çıkaran bir uygulama arkasında bir uyarı işareti görüyordu, artık görmüyor.
*   **Basış:** SwiftUI'ın `ButtonStyle`'ı basışı, imleci ve odağı söyler; bileşenin çizimi ondan çıkar (`Common/Press.swift`). Odak halkası görünümün dışında çizilir ve yer kaplamaz.
*   **Kapsamanın alt sınırı** her modül için %88 (sahibi, 2026-12-23); `check` tutar. Aşamanın sonunda temel %90,4, bileşenler %94,5; önizlemeler sayılmaz.
*   **Demo'da** bileşenler denenebilen tek bir sayfada; kendi sayfaları 13.6'da.

**13.4, 2. aşamada yazılanlar (2026-12-23):**

*   **8 bileşen:** düz ve dolgulu metin alanı, şifre alanı, çok satırlı alan ve kendini sığdıran alan. Hepsi tek bir parçadan (`Inputs/Common/FieldCore.swift`) kurulur: kutu, etiket, yardım, sayaç, düğmeler ve formla bağı.
*   **Eşitlik:** `inputs`'un dokuz paketi de `Parity/complete.txt`'de. Kotlin'in değer alan ve durum alan iki kurucusunun yerinde Swift'te bir tane var: `text: $email`, isteyen `selection:` de verir. Bilerek farklı olanlar: şifrenin noktalarını ve kaydırma çubuğunu iOS çizer; bir alanı köşesinden sürükleyerek uzatmak web'in ve masaüstünündür.
*   **Maske:** bir alana ne yazılacağını ve yazılanın nasıl gösterileceğini uygulama söyler (`PantrixInputTransformation`, `PantrixOutputTransformation`). Hesabı görünümden ayrı bir tiptedir (`FieldEdit`): imleç aradaki işaretleri atlar, sınırı aşan bir yapıştırma bütünüyle geri çevrilir. 4. aşamanın tarih alanları da bunu kullanır.
*   **Simülatörde bulunan ve düzeltilenler:** çok hızlı gelen harfler (barkod okuyucu, otomasyon) biçimlenen alanda kayboluyordu, artık düzeltme bir sonraki harften önce, UIKit'in kendi alanında yapılıyor; klavye alanın kutusunun altını örtüyordu, alan artık bütünüyle görünüyor; bağlı bir klavyenin Enter'ı çok satırlı alandan çıkıyordu, bu alanlar SwiftUI'ın `TextEditor`'üne geçti ve orada Enter yeni satır.
*   **Temelde düzeltilen:** değişken yazı tipiyle yapılan ölçümler hep normal kalınlıktaydı; kendini sığdıran alanın son harfleri bu yüzden kesiliyordu.
*   **İzlenen commit** `f282d57f`'ye taşındı. İçeri alınan tek fark: Arapçada eksi işareti, çevresindeki yazı ters yönde de olsa rakamların önünde kalır (`minusSign`).
*   **Görüntüler:** 10 sahne, açık ve koyu 20 görüntü. Sistemin alanları ancak bir pencerede çizildiği için pencereden alınır; iOS şifreyi ekranın resminden çıkardığı için de ekranın değil katmanların resmidir. Onu da payın içinde; kendini sığdıran çok satırlı alanın payı binde 10, çünkü iki satırı başka bir sözcükte kırılıyor.
*   **Boyut bütçesi** (sahibi, 2026-12-23): temel 1.200, bileşenler 1.600 KB kod; `check` tutar, bileşenlerinki her aşamanın sonunda yeniden konur.
*   **Temanın değerleri tek bir yerde:** bütçe, metin alanları 2.086 KB'a çıkınca bunu gösterdi. Her bileşen temanın yüzlerce değerini kendi içinde taşıyor ve her çizimde kopyalıyordu. Artık hepsi aynı yeri gösteriyor: bileşenler alanlarla birlikte 1.314 KB. Aynı değerlere çıkan bir tema aynı tema sayılır ve onu okuyan görünümler boşuna yeniden çizilmez.

**13.4, 3. aşamada yazılanlar (2026-12-23):**

*   **32 bileşen:** 16 kapsayıcı (`Surface` 1. aşamadaydı): akordeon, uyarı, kart ve iskeleti, boş durum, durum çubuğu, sekmeler, araç çubuğu, üst bar, iki bölme, masada katlanan düzen, liste ve ayrıntı, yan bölme, sayfa (uzun listelisi de), iskelet, tanıtım iskeleti; 5 gezinme: alt bar, ray, yan menü ve onun rayı, sayfa yolu; 11 açılan pencere: dialog, modal, sayfa, popover, menü, ipucu, snackbar, seçim, çoklu seçim, komut paleti, tanılama penceresi.
*   **Açılan pencerelerin katmanı çözüldü:** her biri, uygulamanın kendi `UIWindow`'una konan ayrı bir görünümde çizilir (`WindowLayer`). Ayrı bir `UIWindow` açılmadı. Simülatörde denendi: sistemin açık bir sayfasının üstünde bir popover ve bir dialog doğru yerde; sonradan açılan bir sistem sayfası ve paylaşma penceresi onların üstünde; iç içe iki katman, klavye ve döndürme de doğru. Tema ve ortam katmana olduğu gibi geçer.
*   **Yeri olmayan pencere bir değiştiricidir:** `.pantrixDialog`, `.pantrixModal`, `.pantrixSheet`, `.pantrixCommandPalette`, SwiftUI'ın `.sheet`'i gibi. Bir düğmenin yanında duranlar (popover, menü, ipucu) görünümdür ve düğmeyi yuva olarak alır. `visible` ile `onDismissRequest` tek bir `Binding` oldu.
*   **Çubukların yeri güvenli alandır:** Kotlin'in `padding` ve `insets` parametreleri yok. `PantrixScaffold`'un içindeki bir `ScrollView` çubukların arkasından kayar; klavye alt çubuğun üstüne gelir. Kapalı katlanan iPhone'da gezinme ve üst bar'ın düğmeleri sistemin dikey sütununa geçer.
*   **Eşitlik:** üç grubun 33 paketi ve `foundation.adaptive` `Parity/complete.txt`'de; `OverlayWindow` da yazıldı, temelin bütün paketleri tamam. İzlenen commit `4950ae30`; `f282d57f`'den beri kütüphanenin kodunda değişen bir şey yok.
*   **Görüntüler:** 38 sahne, 76 görüntü. İkisi henüz yalnız kendi kaydıyla karşılaştırılır: durum çubuğunun sahnesinde `PantrixTag`, modal'ınkinde `PantrixListItem` var, ikisi de 5. aşamada. Karşılaştırmaya bir ölçü daha eklendi: birinde bir şey olup ötekinde boş kalan kareler. Bir dialog'un eksik metni piksel payının içinde kalıyordu.
*   **Görüntülerin yakaladıkları:** liste ve ayrıntının ayrıntı bölmesi kesiliyordu, bölmenin sayfası içeriğini doldurmuyordu, üst bar'ın büyük başlığı satırın üstüne biniyordu, ikonsuz uyarı 3 nokta alçaktı.
*   **Cihazda yakalanan:** bir alana yazılırken kapanan palet ya da dialog klavyeyi açık bırakıyordu; katman artık giderken klavyeyi de indiriyor.
*   **Testlerin yakaladıkları:** içi boş kalabilen bir yuva üst bar'ı düşürüyordu; etiketli bir kart içindekilerin etiketini eziyordu; kapalı bir gezinme öğesi ekran okuyucuya kapalı demiyordu.
*   **iPad ve iPhone Duo'da yakalananlar:** iPad döndürülünce sayfanın durumu (seçim, açık ekran, yazılan metin) siliniyordu: `maxContentWidth`, liste ve ayrıntı, yan bölme ve büyük başlıklı sayfa, pencere genişleyince içeriklerini başka bir dala koyuyordu ve SwiftUI onları yeni sayıyordu. Artık hepsi aynı görünüm; `ResizeTests` tutar. Kapalı iPhone Duo'da çubuklar sistemin saatinden 18 nokta solda duruyordu, artık onunla aynı hizada.
*   **Denendi (iOS 27.3 simülatörleri):** iPhone 18 Pro'da bütün bileşenler, açık ve koyu temada, Türkçe, İngilizce ve Arapça; iPhone Duo'da kapalı, açık ve yarı açık; iPad Pro 11"'te dik ve yatay. Öteki pencereler `PantrixWindowFrame` ile.
*   **Denenmedi:** iPad'de bölünmüş ekran, masada duran iPhone Duo; bağlı bir klavyenin ok tuşları ve Esc'i; imlecin üstüne gelişi; VoiceOver'ın kendisiyle dinlemek. 13.5'te.
*   **Boyut:** bileşenler 3.640 KB kod; bir bileşene ortalama 60 KB düşüyor. Sahibi aşamanın başında 2.600 KB demişti; tahmin düşüktü. Metin alanlarının ortak parçası tek yerde tutularak ve her görünümün okuduğu beş ortam değeri birleştirilerek 200 KB kazanıldı. Bütün bileşenlerin stillerini aynı yolla tutmak denendi: 68 dosyaya dokunup 180 KB daha kazandırıyordu, geri alındı.
*   **Bir uygulamaya gelen:** dört bileşen kullanan boş bir uygulama 1,1 MB'tan 5,2 MB'a, hepsini kullanan demo 5,6 MB'a çıkıyor; sıkıştırılmış 0,5'ten 2,3 ve 2,4 MB'a. Bağlayıcı kullanılmayanı neredeyse hiç atmıyor: Swift, protokole uyan her tipi tutar. Yani bütçe, kütüphaneyi alan her uygulamanın ödediğidir.
*   **Kapsama:** temel %89,6, bileşenler %90,6.

**13.4, 4. aşamada yazılanlar (2026-12-23):**

*   **7 bileşen:** `PantrixDatePicker` (tek gün ve aralık), `PantrixTimePicker`, tarih ve saat alanlarının çizgili ve dolgulu dördü, `PantrixElasticDatePicker`.
*   **Alanlar yazılarak dolar:** kişi yalnızca rakamları yazar, ayraçları alan koyar; sıra dilin sırasıdır. Rakamlar yalnızca alanın değeriyle aynı şeyi söyledikleri sürece geçerlidir (`PickerTyping`): dışarıdan konan bir değer onların yerine yazılır, sınırın dışında kalan bir gün ise metin olarak kalır, değeri boş olur ve alan hatasını söyler.
*   **Takvim ve saat sütunları tek bir odaktır:** bağlı klavyede ok tuşları gün gün, Page Up ve Page Down ay ay, Home ve End haftanın başına ve sonuna gezer. Her gün ayrı bir odak olsaydı takvimden çıkmak kırk iki basış sürerdi.
*   **Elastic seçici tek bir nesneyi paylaşır** (`ElasticModel`): alan, hızlı menü ve iki ucun paneli onu gösterir. Panelleri basışı geçiren popover'lardır; bir uçtan ötekine tek basışla geçilir.
*   **Kütüphanenin değişiklikleri izlendi:** izlenen commit `4950ae30`'dan `6d145020`'ye geçti. Gelenler: `PantrixOpacity`; preset'lerde evet/hayır ve milisaniye; 12 simge; yerel saatle yazılmış tarih matematiği; `PantrixNavigationLabels` (`showLabels`'ın yerine); rayın altı ve hedeflerin yeri; sekmelerin iki yuvası; üst bar'ın büyük başlığının yazısı; dialog, sayfa ve popover'ın içerik rengi; `passesPresses`; tuşların işaretleri sistemin yazı tipiyle; tanılama düğmesi katlanan iPhone'un dikey sütununun dışında.
*   **Swift'in kendi yolu:** `PantrixText` bağlantılarının altını kendisi çizer, `pantrixTextLinkStyles` bu yüzden yok. Gezinme çubuğunda ok tuşlarıyla gezmeyi iOS'un Tam Klavye Erişimi yapar. Hızlı menünün parçaları bir değerin üyeleridir: `menu.commonlyUsed`, `menu.panel("…") { … }`.
*   **Eşitlik:** `date`'in sekiz paketi ve `foundation.token.opacity` `Parity/complete.txt`'de. Yazılacak yalnızca `data` ve `chart` kaldı.
*   **Görüntüler:** 7 yeni sahne, 14 görüntü; hepsi ilk çizimde Compose Multiplatform kütüphanesininkiyle payın içinde. Tuşlar ile komut paletinin görüntüsü `⇧` için yeniden kaydedildi.
*   **Yakalananlar:** sade bir metin alanı uygulamanın kendi düzeltme ve büyük harf ayarını eziyordu (2. aşamadan). Arapça bir formda rakam ya da Latin harf taşıyan bir alanın metni soldan başlıyordu (2. aşamadan): sistemin alanı yazının yönünü izler, artık ekranınkini izliyor (iOS 26'dan başlayarak). Art arda basılan iki ok takvimde bir gün ilerletiyordu.
*   **Denendi (iOS 27.3 simülatörleri):** iPhone 18 Pro'da Türkçe, İngilizce ve Arapça, açık ve koyu temada: takvim, saat, alanlara yazmak, popover, sayfa ve dialog, hızlı menü, iki uç, kendiliğinden yenileme; iPad mini'de popover'lar. Bağlı klavyenin okları, Page Down ve Enter simülatörden gönderildi.
*   **Denenmedi:** iPhone Duo'da takvim; VoiceOver'ın kendisiyle dinlemek; imlecin üstüne gelişi.
*   **Aşamadan sonra (2026-12-23):** iki bulgu Compose Multiplatform kütüphanesiyle birlikte düzeltildi (`PANTRIX_FINDINGS.md`): saat seçici, seçim yokken seçilebilen ilk değerden açılır; Elastic seçicinin sayı kutuları dilin rakamlarıyla yazar. Bunu denerken metin alanlarının bir hatası çıktı: değeri görünümün çizildiği andaki kopyasından okuyan bir uygulamada (`Binding { ad } set: { … }`) hızlı yazılan harf geri alınıyordu. Alan artık yazılanı, uygulama yeniden çizilene kadar elinde tutar.
*   **Boyut:** bileşenler 4.524 KB kod; sahibi aşamanın başında 4.200 KB demişti. Aşama 400–500 KB sanılıyordu, 884 KB geldi: Elastic seçici 290, dört alan 113, takvim 105, saat seçici 63 KB; gerisi tiplerin tanımları ve ortak parçalar. İzlenen değişiklikler 33 KB. Elastic seçicinin parçaları tek bir nesneyi paylaşınca 170 KB azaldı. Sahibi bütçeyi 4.600 KB'a çıkardı (2026-12-23).
*   **Kapsama:** temel %89,9, bileşenler %91,2. 376 test.

**13.4, 5. aşamada yazılanlar (2026-12-24):**

*   **14 bileşen:** `PantrixTag`, `PantrixListItem`, `PantrixPagination` ile `PantrixPageSize` ve `PantrixPageJump`, `PantrixCarousel`, `PantrixTreeView`, `PantrixLazyTreeView`, `PantrixCodeBlock`, `PantrixJsonView`, `PantrixDiffView`, `PantrixCodeEditor`, `PantrixDataTable`, `PantrixGraph`.
*   **Eşitleme önce yapıldı:** rayın sayı rozeti rayda kalır, ekran okuyucuya söylenen adlar dilin kendi işaretiyle birleşir, izlenen commit `v1.0.0`'dır ve orada kalır. Görüntüler o commit'in görüntüleriyle karşılaştırılır (`ParityStore.takePictures`), o deponun çalışma ağacıyla değil.
*   **Yana kayan her şey tek bir sayıyla yerleşir** (`SidewaysScroll`): kodun satırları, tablonun başlığı ve bütün satırları. Bir `ScrollView` değildir, çünkü hepsi kaymaz: satır numaraları ve sabitlenen sütunlar yerinde durur. Parmağı UIKit'in tanıyıcısı okur, fırlatılınca iOS'un kendi listeleri gibi yavaşlar.
*   **Kod düzenleyici UIKit'in metin görünümüdür** (`CodeTextView`), arkasında bir tuval ve üstünde satır numaralarıyla. Doğru olan durumdur (`PantrixCodeEditorState`): yazılan, yazıldığı anda onun bir değişikliği olur; geri alma onundur. Renklendirme iki kare arasında, azar azar ilerler. Tuş sırası klavyenin üstündedir (`inputAccessoryView`), editörün altında değil: iOS'un yolu.
*   **Uzun olan yalnızca görüneni yapar:** 300'den çok satırı olan kod, belge ve karşılaştırma, 100'den çok satırı olan tablo, ve ağaçların tembel olanı. Yükseklik verilmezse pencereden uzun olmazlar.
*   **Swift'in kendi yolu:** değer ile geri çağrısı tek bir bağlamadır (`sort: $sort`, `selected: $chosen`, `expanded: $open`); tek yönlü seçim iki parametredir (`selectedPath`, `onSelect`). Yerler `NSRange` gibi UTF-16 sayılır. Dosya düzeyindeki işlevler tiplerin üyesidir: `PantrixCodeLine.lines(of:)`, `PantrixDiffLine.lines(from:to:)`, `PantrixJsonView.paths(of:)`. Tablonun satır alan yuvaları için bir `PantrixSlotBuilder` var.
*   **Grafikler ayrı bir ürün olur** (sahibi, 2026-12-23): `PantrixCharts`, 6. aşamada.
*   **Hız** (simülatörde, geliştirme derlemesiyle): 10.000 satırlık bir tablo 0,9, 100.000 satırlık bir ağaç 0,4 saniyede açılıyor; 10.000 satırlık kod bloğu, 10.000 öğeli belge ve 10.000 satırlık düzenleyici üçü birlikte 0,5 saniyede. Testler 5 saniyelik bir sınırla tutar.
*   **Eşitlik:** `data`'nın on iki paketi `Parity/complete.txt`'de. Yazılacak yalnızca `chart` kaldı: 514 bildirim.
*   **Görüntüler:** 15 yeni sahne, 30 görüntü. Üçünde pay ayrıca yazıldı: iOS uzun bir satırı başka yerden böler (kod bloğu, JSON), düzenleyicinin işaretli satırı orada tek renk değil. Slayt sahnesi yalnızca kendi kaydıyla karşılaştırılır, çünkü oradaki görüntü kesik. Durum çubuğu ile modal artık oradakilerle de karşılaştırılıyor.
*   **Compose Multiplatform kütüphanesinde görülenler** `PANTRIX_FINDINGS.md`'de: slayt sahnesinin yarım görüntüsü, düzenleyicinin işaretli satırı.
*   **Yakalananlar:** durum çubuğu ve araç çubuğu, iki grubun arasında iki aralık istediği için bir şeyi bir aralık erken menüye kaldırıyordu (3. aşamadan; etiketli sahne artık karşılaştırılınca görüldü). Eğik bir yazı UIKit'in çizdiği yerlerde (alanlar, düzenleyici) dik duruyordu, çünkü yazı tipinin eğik dosyası yok; SwiftUI onu kendisi eğer, artık UIKit'te de eğiliyor. Ray simgesinin uzun sayısı rayın dışına taşıyordu. İki parmak isteyen bir graf farenin sürüklemesini de almıyordu. Arapça'da ağacın ve grafın açık oku yukarıya bakıyor, tablonun sıralama oku ters duruyor, dönen halka ters yöne dönüyordu: SwiftUI, sağdan okunan ekranda döndürme açısını kendisi çevirir; işaretler artık `turned(by:)` ile her dilde aynı yöne döner.
*   **Denendi (iOS 27.3 simülatörleri):** iPhone 17e'de bütün bölümler, açık temada Türkçe, koyu temada İngilizce ve Arapça: tabloyu yana kaydırmak, sıralamak ve seçmek; belgede arama ve bir değere gitmek; düzenleyicide yazmak, tuş sırası, geri alma, bulma ve değiştirme çubuğu; grafı iki parmakla kaydırmak, büyütmek ve sığdırmak. iPad mini'de aynı sayfa Türkçe: tablo ve sayfa numaraları bütün, karşılaştırma yan yana.
*   **Denenmedi:** VoiceOver'ın kendisiyle dinlemek; farenin sürüklemesi ve imlecin üstüne gelişi; bağlı klavyenin düzenleyicideki kısayolları; iPhone Duo'da veri sayfası; bir cihazda hız. `OPEN_ITEMS.md`'de.
*   **Boyut:** bileşenler 6.752 KB kod, bütçe 4.600 KB; aşama 2.228 KB getirdi. En büyükleri tablo 425, düzenleyici 378, graf 284 KB. Ağırlık dağınık: tek bir parça 10 KB'ı bulmuyor. Beş bileşenin görünüş değerlerini birer nesnede tutmak 124 KB kazandırdı. Sahibi bütçeyi 7.000 KB'a çıkardı (2026-12-24); grafikler ayrı bir ürün olduğu için içinde değil.
*   **Bir uygulamaya gelen:** bütün bileşenleri kullanan demo'nun sürüm derlemesi, hata ayıklama adları çıkarılınca 9,7 MB, sıkıştırılınca 4,0 MB.
*   **Kapsama:** temel %90,0, bileşenler %91,3. 453 test.

**13.4, 6. aşamada yazılanlar (2026-12-24):**

*   **20 bileşen, yeni ürün `PantrixCharts`:** `PantrixChart`, `PantrixLineChart`, `PantrixAreaChart`, `PantrixBarChart`, `PantrixRangeChart`, `PantrixWaterfallChart`, `PantrixCandlestickChart`, `PantrixScatterChart`, `PantrixPieChart`, `PantrixRadarChart`, `PantrixPolarChart`, `PantrixTreemap`, `PantrixHeatmap`, `PantrixFunnelChart`, `PantrixSankeyChart`, `PantrixGanttChart`, `PantrixGauge`, `PantrixMeterGroup`, `PantrixSparkline`, `PantrixStatusTracker`. İlerleme halkasının dışa aktarımı da onun: `PantrixProgressCircle(…).exporting(_:)`.
*   **Bir grafik, çizdiklerinin listesidir** (`Sheet`): dolgu, çizgi, yazı, kesik ve çerçeve. Ekran (`Canvas`), PNG ve PDF onu aynı çiziciyle, SVG kendi yazıcısıyla çizer; dört çıktı bu yüzden tek resimdir. Yazılar CoreText ile bir kez dizilir ve saklanır.
*   **İki iskelet:** eksenli grafiklerin motoru (`ChartParts`, `PlotGeometry`, `PlotView`) ve parça parça işaretlenenlerinki (`Marks`, `MarksChart`). Dilimler, kollar, karolar, noktalar ve bloklar ikinciden geçer: parmak, imleç, tuşlar, ekran okuyucunun durakları, ipucu, yakınlaştırma ve dışa aktarma bir kez yazıldı.
*   **Yatay grafik dikeyin çevrilmişidir** (`PlotTurn`): aynı yerleşim bir çerçevede yapılır, ekrana döndürülerek konur.
*   **Swift'in kendi yolu:** `description` → `accessibilityLabel`, saydamlıklar `…Opacity`, anlar `Date`, saat farkı saniye, `zoom(to: 0.2...0.6)`, işaretler `.line(y: 250)` ve `.band(y1:y2:)`. Radar, kutup ve dağılım serileri satırlarını kurulurken okur: her satır tipi aynı listeye girer. `PantrixSparkline`'ın ölçüsü `size`'dır, çünkü bir SwiftUI görünümü kendisine çerçeve verilip verilmediğini bilmez.
*   **Eşitlik:** `chart`'ın 22 paketi `Parity/complete.txt`'de; yazılacak bildirim kalmadı (3.867 yazılı, 519 bilinen fark).
*   **Görüntüler:** 32 yeni sahne, 64 görüntü. 30'u oradakilerle karşılaştırılır ve paysız geçer. Huninin duran sütunlarının sahnesi yalnızca burada; ölçüm çubuğununki kendi kaydıyla karşılaştırılır, çünkü açıklaması orada `alignment`'ına uymuyor (`PANTRIX_FINDINGS.md`).
*   **Yakalanan:** Arapçada grafiğin içine çizilen bir işaret ya da parantez sayının yanlış yanında duruyordu; çizilen yazı artık dilin yönünü taşır, SVG'de de.
*   **Denendi (iOS 27.3 simülatörleri):** iPhone 17e'de demo'nun bütün Grafikler sayfası, açık temada Türkçe, koyu temada İngilizce ve sağdan sola Arapça: bir aya basmak, 40.000 noktalı bir çizgiye iki parmakla yaklaşmak, gezgini sürüklemek, PDF'ini almak. iPad mini'de aynı sayfa Türkçe ve açık temada, baştan akışlara kadar.
*   **Denenmedi:** VoiceOver'ın kendisiyle dinlemek; bağlı klavye, fare ve dokunma yüzeyi; iPhone Duo; bir cihazda hız. `OPEN_ITEMS.md`'de.
*   **Boyut ve kapsama:** `PantrixCharts` 1.964 KB kod, %90,1 kapsama; bileşenler 6.761 KB, %91,3; temel 1.046 KB, %90,0. 516 test.

**13.5'te yapılanlar (2026-12-24):**

*   **Uygulamalar için lint, `pantrix-lint`:** `Tools/`'ta kendi komutu; kütüphaneyi alan bir uygulama onu Swift Package Manager'ın indirdiği kopyadan koşturur ve `swift-syntax` uygulamaya hiç geçmez. Kuralları Compose Multiplatform kütüphanesinin uygulamalara verdiği üçünün karşılığı: `UntaggedControl`, `ImageWithoutDescription`, `FixedSide`. Swift'te `tagKey`'siz bir denetim hiç etiket taşımadığı için ilki burada daha önemlidir. Demo, `check`'te üçüyle de denetlenir. Bir test, `tagKey` alan her bileşenin kuralın listelerinde olmasını tutar.
*   **Lint artık hızlı:** ağaç bir kez geziliyor ve dosyalar birlikte okunuyor; yüklü bir makinede iki dakikayı geçen iş 8 saniye.
*   **Dışarıdan basan testler:** `UITests`, kendi küçük uygulamasında (`Demo/PantrixStage`), `./pantrix uitest` ile. Gerçek parmak, imleç, tekerlek, fareyle sürükleme, kısayollar; ve iOS 27'nin sürücüsüyle VoiceOver'ın kendisinin söyledikleri. `check`'e girmez, birkaç dakika sürer ve imleç bir iPad ister.
*   **Test aracının sınırı:** oturumu her tuştan önce cihazın klavyesini çıkarıyor, iOS da o zaman odağı yalnızca metin alanlarına veriyor; Esc'i ise hiç iletmiyor. Bu yüzden takvimde, grafikte ve ağaçta oklar klavyesi bağlı bir simülatörde elle denendi, Esc'in yerine `⌘.` sınandı.
*   **Hız** (iPhone 17e simülatörü, sürüm derlemesi, ana iş parçacığının işlemci süresi; `./pantrix speed`): karelerin %95'i 10.000 satırlık tabloda 9,6, 100.000 noktalı grafikte 7,7, resimli ve etiketli 5.000 satırlık listede 7,4, 10.000 satırlık düzenleyicide 4,8, 101.000 satırlık ağaçta 4,2 ms içinde. Açılışları 0,17 ile 0,45 saniye arası. 120 hertzlik bir ekranda bir karenin 8,3, 60 hertzlikte 16,7 ms'si vardır.
*   **Bulunan ve düzeltilenler:**
    *   Yanında çentik ya da katlanan iPhone'un sütunu olan bir ekranda tablo pencere kadar genişliyor, bütün sayfayı da genişletiyordu. `RoomTests` her veri bileşeni için tutar.
    *   Küçültülen bir iPad penceresinde geri düğmesi iPadOS'un pencere düğmelerinin altında kalıyordu. Üst çubuk, yan menü, ray, giriş iskeletinin çubuğu, sayfa ve komut paleti artık o köşeden kaçar.
    *   Komut paletinde ve aranan seçim listesinde hızlı yazılan harfin ardından basılan Enter, harften önce işaretli olan satırı çalıştırabiliyordu.
    *   Tarih ve saat alanlarında `⌥↓` seçiciyi açmıyordu; tuşla açılan seçici kapanınca odak alana dönmüyordu.
    *   100.000 noktalı bir grafiğe yakından bakmak kare başına 45–60 ms alıyordu: yer adlarının en genişi ve eksenler her karede baştan aranıyordu, artık bir kez.
    *   VoiceOver grafiğin adını noktalarından sonra, grafın düğmelerini iki kartın arasında okuyordu; sekmelerin sekme olduğunu söylemiyordu.
*   **Gezildi (iOS 27.3 simülatörleri):** iPhone Duo kapalı, açık ve masada duran hâlde; iPad mini tam ekran ve küçültülen pencerede; demo'nun bütün sayfaları, Türkçe.
*   **Denenmedi:** gerçek bir cihaz; iOS'un Tam Klavye Erişimi; sağdan sola bir dilde iPhone Duo'nun sütunu ve iPad'in pencere düğmeleri; iki uygulama arasında dosya sürüklemek. `OPEN_ITEMS.md`'de.
*   **Boyut ve kapsama:** bileşenler 6.769 KB kod, %91,3; grafikler 1.966 KB, %90,2; temel 1.046 KB, %90,0. 523 test, ayrıca dışarıdan basan 26 test ve araçların 70 testi.

13.6, asıl demo, altı parçada gelir; her parça çalışan bir demo ve bir commit'tir:

| Parça | İçerik | Sayfa |
| :--- | :--- | ---: |
| 1 (tamamlandı, 2026-12-24) | Kabuk ve Temeller | 10 |
| 2 (tamamlandı, 2026-12-24) | Öğeler | 16 |
| 3 (tamamlandı, 2026-12-24) | Form, Tarih ve Saat | 23 |
| 4 (tamamlandı, 2026-12-25) | Kapsayıcılar, Gezinme, Katmanlar | 25 |
| 5 (tamamlandı, 2026-12-25) | Veri, Grafikler | 32 |
| 6 (tamamlandı, 2026-12-25) | Platform ve servisler, Uyarlanabilir; analitik örneği | 21 |

1\. parçanın sonucu:

*   **Kabuk:** genel bakış, katalog ve arama, ayarlar, komut paleti (`⌘K`), sayfa düzeni, örnek kartı, API sekmesi, bağlantılar. Telefonda sayfa sayfa açılır ve kenardan kaydırılarak dönülür; geniş pencerede yan menü durur. Bütünü kütüphanenin kendi bileşenleriyle kuruldu.
*   **Temeller:** 10 sayfa, 53 örnek, iki dilde. Web'e özgü olanlar çıkarıldı; Swift'te karşılığı başka olanlar yeniden yazıldı: temanın "yerelleri" yerine ortamdaki tema, yazı tipinin yüklenmesini beklemek yerine dosyalarından kurulması, platforma göre stil yerine bölümün stili.
*   **Uygulamanın kendi ikonu:** `PantrixVector(_:lines:fills:)`, bir SVG'nin yol diliyle.
*   **Demo'nun kütüphanede bulup düzelttirdiği dört hata:** iskeletin içindeki `NavigationStack` çubukların yerini bilmiyordu; bir kartın içinde satıra ucu ucuna sığmayan yazı kesiliyordu; katlanan iPhone'un kapağında yığına açılan sayfanın geri düğmesi görünmüyor, `clearFocusOnTap()` verilmişse sütunun hiçbir düğmesi çalışmıyordu. Her birinin testi var.
*   **Gezildi (iOS 27.3 simülatörleri):** iPhone 17e, iPad mini (dik, yatay, küçük pencere), iPhone Duo (kapalı ve açık); Türkçe, İngilizce, koyu tema, sağdan sola. Bütün Maestro akışları iPhone 17e'de.
*   **Boyut ve kapsama:** bileşenler 6.789 KB kod, %91,3; grafikler 1.966 KB, %90,2; temel 1.050 KB, %90,4. 539 test, dışarıdan basan 27 test, 15 Maestro akışı ve araçların 74 testi.
*   **Eski sayfalar** "Yazılmakta olanlar" adıyla duruyor; her biri kendi bileşenleri yazıldıkça gider.

2\. parçanın sonucu:

*   **Öğeler:** 16 sayfa, 136 örnek, iki dilde; sıra, sözler, etiketler ve akışlar ölçününkiler.
*   **Gelmeyen üç örnek:** bir metnin içine konan bileşen (`inlineContent` yok; SwiftUI'da bir `Text`'in içine `Image` konur), yalnızca imleçle altı çizilen bağlantı, kısayolların Windows'taki yazılışı.
*   **Başka anlatılanlar:** resim her zaman yeri kadardır, kendi boyutu yoktur; `contentMode` iki seçenektir; tek renkli bir çizim içerik renginde çizilir. Compose'un logosunun yerinde demo'nun kendi manzarası durur.
*   **Demo'nun kütüphanede bulup düzelttirdikleri:** yana kayan bir satırda çipin adı kesiliyordu; rengi verilmeyen bir sistem simgesi `PantrixImage`'da görünmüyordu; `minLines` istenenden alçak yer ayırıyordu; bir rozetin sayısı iki kez okunuyordu; tek başına duran dışa aktarma düğmesi bir parmaktan dar basılıyordu. Her birinin testi var.
*   **Açık kalan:** seçim bileşenlerinin salt okunur hâli ve içeriğinden geniş çip (`OPEN_ITEMS.md`).
*   **Gezildi (iOS 27.3 simülatörleri):** iPhone 17e'de 16 sayfanın hepsi, sekizi Türkçe, sekizi İngilizce; iPhone Duo'nun kapağında dördü, koyu temada. Akışların 16'sı iPhone 17e ile iPad mini arasında bölünerek koşturuldu.
*   **Boyut ve kapsama:** bileşenler 6.795 KB kod, %91,3; grafikler 1.966 KB, %90,2; temel 1.050 KB, %90,4. 544 test, araçların 74 testi.

2\. ve 3. parçanın arasında, sahibinin kararıyla (2026-12-24):

*   **Kenardan kaydırıp geri dönmek:** `NavigationStack`'in içinde `onBack` verilen bir `PantrixPageScaffold` kendiliğinden yapar. Kaydırma yığınındır, `onBack`'e sormaz; kaydedilmemiş bir form gibi önce soran sayfa `swipeBackDisabled(_:)` ile kapatır (SwiftUI'ın sheet'ler için olan `interactiveDismissDisabled(_:)`'ının karşılığı). Geri düğmesi olmayan sayfa kaydırılmaz.
*   **Demo'nun simgesi:** iOS simgesinin çerçevesi içinde Pantrix'in P'si; açık, koyu ve renklendirilmiş hâlleriyle.
*   **API sekmesinin Türkçesi** altı parça bittikten sonra, ayrı bir iş: tamamlandı, 2026-12-25.

3\. parçanın sonucu:

*   **Form, Tarih ve Saat:** 23 sayfa, 213 örnek, iki dilde. Eski "Öğeler", "Alanlar" ve "Tarihler" sayfaları kalktı.
*   **Seçim bileşenlerinin salt okunur hâli:** `readOnly: Bool = false`; onay kutusunda (üç durumlusunda da), anahtarda, radyo düğmesinde, süzgeç ve seçim çipinde. Ölçüdeki `onCheckedChange = null`'ın karşılığı.
*   **Gelmeyen üç örnek:** bir şifrenin noktalarını seçmek (iOS çizer) ve metin kutularının fareyle büyütülen tutamacı (masaüstü ve web).
*   **Demo'nun kütüphanede bulup düzelttirdikleri:** etikete basmak alanı odaklamıyordu; ön ve son ek okunmuyordu; satır sayısı sınırsız bir alan verilen yükseklikten taşıyordu; yalnız seçiciden doldurulan bir alan VoiceOver'a bir düğme olduğunu söylemiyordu; uzun bir metinle açılan alan sayacını kendiliğinden söylüyordu; geçersiz bir form seçim listesini hatasının üstüne açıyordu; dar bir kutuda seçimin notu kesilebiliyordu; sheet'te açılan listenin adı yoktu. Testleri var.
*   **Açık kalan:** yüksekliği verilen kendini küçülten alan (`OPEN_ITEMS.md`).
*   **Gezildi (iOS 27.3 simülatörleri):** iPhone 17e'de 23 sayfanın hepsi, on ikisi Türkçe, on biri İngilizce, açık temada. 23 akış iPhone 17e, iPad mini ve iPhone Duo'nun kapağı arasında bölünerek koşturuldu.
*   **Testler:** sahibinin kararıyla (2026-12-24) her geliştirmede yalnız ona dokunan testler koşar; bütün denetim bu parçada koşturulmadı.

4\. parçanın sonucu:

*   **Kapsayıcılar, Gezinme, Katmanlar:** 25 sayfa, 216 örnek, iki dilde. Eski "Kapsayıcılar" ve "Katmanlar" sayfaları kalktı; pencereye göre düzen değiştiren iskeletler 6. parçaya kadar "Ekranlar"da durur.
*   **Gelmeyen örnek:** pencerenin başlığı; iOS göstermez.
*   **Demo'nun kütüphanede bulup düzelttirdikleri:**
    *   Yazılırken üstte açılan bir pencere kapanınca klavye alana dönüyor; bir alanın kendi seçicisinde ve seçim listesinde dönmüyor, seçileni örterdi.
    *   Yarı açık bir sheet, kendi kayan bir listeyle de yukarı çekilince açılıyor.
    *   Büyük başlıklı bir çubuğun başlığını VoiceOver açıkken de duyuyor; önce hiç duymuyordu.
    *   Uyarının başlığı ile mesajı tek öğe olarak okunuyor, kaçış hareketi onu kapatıyor, başlığı değişince de duyuruluyor. Kendiliğinden çıkan duyurular söyleneni kesmiyor.
    *   Bir snackbar'ı üstünde duran parmak da tutuyor; bir dialog'daki ipucunu Escape dialog'dan önce kapatıyor.
    *   Bir sayfanın içindeki üst çubuk, katlanan iPhone'un kapağında düğmelerini sistemin sütununa vermiyor.
    *   Durum çubuğunun "…" düğmesi 44 puntoda basılıyor; "99+" yazan bir rozetin sayısı iki kez okunmuyor.
*   **Demo'da:** bir örneğin pencere boyu değişince içine yazılan yerinde kalıyor (gerçek pencereye geçince örnek baştan başlar). Xcode'un binden fazla boş metin yazdığı katalog düz bir tabloya çevrildi.
*   **Gezildi (iOS 27.3 simülatörleri):** iPhone 17e'de 25 sayfanın hepsi, on üçü Türkçe, on ikisi İngilizce, açık temada. 25 akış iPhone 17e, iPad mini ve iPhone Duo'nun kapağı arasında paylaşıldı. Yarı açık sheet'i açan parmak, tuşlar ve VoiceOver iPad mini'de altı testle denendi.
*   **Denenmedi:** demo'nun bu sayfaları koyu temada ve sağdan sola. Bir sayfanın içindeki üst çubuğun iPhone Duo'nun kapağındaki düzeltilmiş hâline 6. parçada bakıldı, düğmeler yerinde.
*   **Testler:** değişen bileşenlerin dokuz sınıfı (113 test) ve sekiz bileşenin resimleri; bütün denetim koşturulmadı.

5\. parçanın sonucu:

*   **Veri, Grafikler:** 32 sayfa, 265 örnek, iki dilde. Eski "Veri" ve "Grafikler" sayfaları kalktı. Ölçünün örneklerinden hiçbiri dışarıda kalmadı.
*   **Demo'nun kütüphanede bulup düzelttirdikleri:**
    *   Veri tablosunda kapalı bir satırın oku da basılmıyordu; artık açılıyor. Yüklenirken çizilen satırlar verilen yükseklikten taşmıyor, adsız bir başlık (düğmelerin kolonu) VoiceOver'a okunmuyor.
    *   Dar ekranda, kayıt listesine dönen tabloda seçili hücrenin çerçevesi üstteki satırın yazısına binmiyor.
    *   JSON ve fark görünümü bir satıra gidince yalnız kendisi kayıyor; önce içinde durduğu sayfayı da kaydırıyordu. Tembel ağaç, dalı o anda açılan bir satıra da tam gidiyor; önce yarı yolda kalıyordu.
    *   Ağaç satırlarının otomasyon etiketi ölçününkiyle aynı yazılıyor: `Node_app/src/App.kt` değil `Node_app_src_app_kt`.
    *   Bir grafiğin gezgin şeridine değen parmak yukarı aşağı gidince sayfa kayıyor; önce şerit her hareketi kendine alıyordu.
    *   Bir grafikte ekran okuyucu her serinin değerine basabiliyor; önce yalnız ilkine basabiliyordu.
    *   Grafta Control ya da Command basılıyken tekerlek yakınlaştırıyor.
    *   Kısa sayfalama satırı, sayfa değişince nerede olunduğunu söylüyor; kapatılmışken renkleri okunabilirlik denetimine takılmıyor.
    *   Belgede yanlış yazılan birkaç şey: grafiğin dosyasını kimin sakladığı, çizgilerin neye göre inceltildiği, düzenleyicinin etiketleri.
*   **Demo'da:** bir grafiğin ürettiği dosyayı gösteren parça ortak (`ExportedFile`).
*   **Gezildi (iOS 27.3 simülatörleri):** iPhone 17e'de 32 sayfanın hepsi, on altısı Türkçe, on altısı İngilizce, açık temada. 32 akış iPhone 17e, iPad mini ve iPhone 18 Pro Max arasında paylaşıldı.
*   **Denenmedi:** sayfaların koyu teması ve sağdan sola düzeni; imleç ve klavyeyle gezilmesi; grafta tuşla tekerlek (kuralını bir test tutar).
*   **Testler:** değişen bileşenlerin altı sınıfı ve resimleri; bütün denetim koşturulmadı.

6\. parçanın sonucu:

*   **Platform ve servisler, Uyarlanabilir:** 21 sayfa, 103 örnek, iki dilde. Eski sayfaların sonuncuları da kalktı: demo'nun 127 sayfası da kendi örnekleriyle.
*   **Gelmeyen örnekler:** web'e, masaüstüne, Android'e ve Compose'a özgü olanlar: tarayıcıdan alınan kısayol, başka sistemlerin tuşları, sayfanın platforma ve girişe göre değişmesi, kendi `Portal`'ı, kaydırma çubukları.
*   **Analitik örneği:** `Samples/PantrixAnalytics`, kendi Xcode projesiyle: Pantrix'in olaylarını bir analitik ürününe bağlayan tek ekranlık bir uygulama. Hangi olayın hangi adla, ne zaman ve hangi izinle gideceği tek sınıfta; 28 testi var. Bağımlılığı yalnız bu kütüphane.
*   **Kütüphanede düzelenler:**
    *   Olayların değerleri öteki kütüphaneninkiyle aynı yazılıyor (`Solid`, `Danger`, `Indeterminate`); iki uygulamayı birden dinleyen bir ürün aynı şeyi iki adla görmüyor.
    *   Destek panelinin ana içeriğe bıraktığı en dar yer 360 punto (320 yazılmıştı).
    *   Durum çubuğunda dar basılan bir düğme, tanılamada çubuğun değil kendi adıyla bildiriliyor.
    *   `minTouchTarget` belgesinde yapmadığı bir denetimi vaat etmiyor.
*   **Denetim:** uygulamaların uyduğu lint kuralları örnek uygulamaya da uygulanıyor.
*   **Gezildi (iOS 27.3 simülatörleri):** iPhone 17e'de 21 sayfanın hepsi, onu Türkçe, on biri İngilizce, açık temada. 21 akış iPhone 17e, iPad mini ve iPhone 18 Pro Max arasında paylaşıldı. iPhone Duo'da yarı açıkken pencere sınıfları, masa düzeni ve kat yerindeki popover, kapalıyken 4. parçadan kalan üst çubuklar elle denendi.
*   **Denenmedi:** sayfaların koyu teması ve sağdan sola düzeni; Duo masaya konmuşken (kat yeri yatay); klavyeyle ve imleçle gezilmesi; örnek uygulama iPad'de.
*   **Testler:** değişen bileşenlerin yedi sınıfı (96 test), örnek uygulamanın 28, araçların 74 testi; bütün denetim koşturulmadı.

API sekmesinin Türkçesinin sonucu:

*   **5.092 metin:** sayfaların listelediği 612 bildirimin söylediği her şey, kütüphanenin kaynağından okunan İngilizcesiyle birlikte. Türkçesi `tr.lproj/api.<Sayfa>.md`'de durur: `> ` ile başlayan satırda İngilizcesi, altında Türkçesi. Bir metin birden çok yerde söyleniyorsa bir kez yazılır.
*   **Denetim:** `ApiTurkishTests` (13.7'de `ai/` paketine geçti), Türkçesi olmayan ya da artık söylenmeyen bir metin kalınca düşer; kütüphanenin bir belge yorumunu değiştiren, Türkçesini de değiştirir.
*   **Demo'da:** API sekmesi `name` ve `body` adlı üyeleri hiç göstermiyordu; bir dilimin adı ve yazı ölçeğinin gövde metni artık görünüyor.
*   **Kütüphanenin belgesinde:** çevirirken yanlış ya da belirsiz çıkan 40 kadar cümle düzeldi: iki panelli iskeletin kaç panel gösterdiği, grafın geri oku, bir düğmenin bildirdiği eylemin adı (`click`), reddedilen değerler.
*   **Bakılan:** iPhone 17e'de "Button" sayfasının API'si, iki dilde. Öteki sayfaların metinleri ekranda tek tek okunmadı.

13.7'nin sonucu:

*   **25 rehber**, `docs/guides`, İngilizce ve Türkçe: testler, erişilebilirlik ağacı, önizlemeler, tanılama, lint, kodlama
    asistanları, uyarlanabilir düzenler (üç rehber), listenin bittiği yer, sistemin çubukları, tipografi, dil, metnin sırası,
    tarih, sayılar, sayı alanları, klavyeyi kapatmak, kısayollar, üstte açılanlar, pano, dosyalar, paylaşmak, grafiği dışa
    aktarmak, analitik. Ölçünün Material 3, web ve imleç rehberleri burada yok: konuları iOS'ta yok ya da başka rehberde.
*   **Asistan belgeleri**, `ai/`: bağımlılığı olmayan bir Swift paketi kütüphaneyi yanında durduğu kaynaktan yazar. Bir uygulama
    onu elindeki kopyadan çalıştırır, belgeler de hep kullandığı sürümü anlatır. `llms.txt`, 127 sayfa, dört modülün API'si,
    rehberler, veri olarak kütüphane (`pantrix-ui-ios.json`, şemasıyla) ve beceri (`SKILL.md`, on başvuru); çoğu Türkçe de.
    Demo'nun okuyucusuyla aynı kodu kullanır (`Demo/PantrixDemo/Reading`): demo'da görünenle belgede yazan ayrılamaz.
*   **Denetim:** `./pantrix docs` rehberlerin iki dilini birbirine karşı, içlerindeki her `Pantrix…` adını, üyeyi ve çağrının
    argümanlarını kütüphaneye karşı okur; demo'nun derlenen 986 örneğinde hiçbir şey bulmadığı bir testle sabit. Rehberlerin
    kodu yazılırken bir kez de gerçekten derlendi. `ai/Tests` her açık adın belgesiyle ve Türkçesiyle orada olduğunu tutar;
    böylece Türkçesi olmayan 486 metin daha bulundu ve yazıldı.
*   **Yazarken bulunan ve düzeltilenler:** `İ` harfli bir anahtarın etiketine birleşen bir nokta giriyordu; `.pantrixStyles`'ın
    içindeki bir tema o bölümün stillerini kaybediyordu; `colors: .dark` verilen temanın durum çubuğu cihazınki gibi
    kalıyordu; paylaşım penceresi iki kez cevap verince uygulama kapanabiliyordu; snackbar'ın süresi olaylarda küçük harfle
    yazılıyordu.
*   **Bulunan ve bekleyenler** `docs/OPEN_ITEMS.md`'de, 2026-12-25 tarihiyle.
*   **Denenmeyen:** rehberlerin iOS'un kendi davranışını anlattığı yerler Apple'ın belgelerine dayanıyor; hangileri olduğunu her
    rehber kendi sonunda söylüyor. Beceri 2026-12-25'te denendi: kütüphaneyi hiç
    görmemiş bir asistan yalnız belgelerden iki ekran ve testlerini yazdı (713 satır). Hepsi ilk seferde derlendi, 11 testin 10'u
    geçti; düşen, beceride metnin forma ulaşmasını beklemeyen bir örnekten kopyalanmıştı ve örnek düzeltildi.

13.7'nin MCP sunucusu (2026-12-25):

*   **Sahibinin kararı:** resmî Swift SDK'sı, `modelcontextprotocol/swift-sdk` 1.0.0; ölçünün sunucusu da Kotlin'in resmî SDK'sıyla
    yazılmış. SDK yalnız `ai/mcp`'nin bağımlılığıdır: kendi paketidir, ne bir uygulama ne de `ai/`'nin belgeleri onu görür.
*   **Ne sunar:** ölçünün on iki aracı aynı adlarla, üç istemi ve belgelerin kendisi kaynak olarak. Cevaplar `Documents`'ın
    yazdığı metinlerdir; ikinci bir metin yoktur. Arama iki dili birden okur, SwiftUI'daki adları ve yanlış yazılan bir adı da bilir.
*   **Ayrı düşen:** yalnız standart girdi ve çıktı üzerinden çalışır. Ölçüdeki HTTP sunucusu bir site içindir; site gelince
    bakılır. Araçların çıktı şeması ilan edilmez, veri yine de cevabın yanında gelir.
*   **Nasıl tutulur:** `ServerTests` ona, SDK'nın kendi istemcisiyle, bir asistan gibi sorar; `./pantrix check` de koşar.

13.8, 1.0.0'ın hazırlığı (2026-12-25):

*   **Bir sürüm bir etikettir:** yüklenen bir şey yok. `./pantrix release` üç şey yapar: `prepare` numarayı dosyalara yazar ve sırası
    yanlış, bir çağrıyı bozan ya da yamada ekleme yapan bir sürümü geri çevirir; `try` paketi GitHub'dan alan boş bir uygulama kurup
    açar; `notes` sürüm notunu günlükten çıkarır. Git'e hiçbiri yazmaz.
*   **Ölçütü tuttu:** boş bir uygulama paketi adresinden, `7d83bec` commit'iyle aldı, yayın ayarlarıyla derlendi ve iPhone 17e
    simülatöründe açıldı; yazı tipi ve sözcükler de geldi. Etiketle bir kez daha denenir.
*   **1.x'in sözü** `CONTRIBUTING.md`'de: kaynak uyumluluğu, etiketlerin biçimi; bir `enum` yeni bir değer alabilir.
*   **Kalan:** tam denetim, commit, etiket, GitHub'daki sürüm; sonra site.

Açık maddelerin kapanması (2026-12-25), 13.7'nin rehberlerinden sonra:

*   **Kapananlar:** 2026-12-25'te açık duran maddelerden üçü dışında hepsi; her birinin neyle kapandığı ve hangi testin tuttuğu
    `docs/OPEN_ITEMS.md`'de. Düzeltilenlerin çoğu bir klavyesi olan iPad ve VoiceOver için: katmanların kısayolları ve kapanınca
    okuyucunun döndüğü yer, oklarla gezilen çubuklar ve satırlar, üste açılan panelin tuşları, tuşlarla kayan tablo, kod ve
    karşılaştırma. Bir kısmı "olduğu gibi kalır" diye, nedeniyle kapandı: iOS'un kendi davranışı ya da SwiftUI'ın sınırı.
*   **Açık kalanlar:** sahibinin telefonunda bir tur; yakından bakılan grafta yumuşayan yazı, SwiftUI'da temiz bir yolu bulunamadı;
    GitHub'ın özel açık bildirimi depo açılınca kapandı.
*   **Genel API'ye eklenenler:** `PantrixTheme(breakpoints:)`, `PantrixTextStyle.font(for:)`, `PantrixDataTableStyle.fillsHeight` ve
    `PantrixStrings.Words`'ün `expand` ile `collapse`'ı.
*   **Denenmeyen:** Tam Klavye Erişimi, gerçek bir klavyeyle; en dar iPad penceresinde üst çubuk; değişen çubuklar katlanan
    iPhone'un kapağında.

13.4'ün aşamaları:

| Aşama | Gruplar | Bileşen | En zoru |
| :--- | :--- | ---: | :--- |
| 1 (tamamlandı, 2026-12-23) | `common`, `PantrixSurface`, `elements` | 27 | Basış, odak halkası, görüntülerin payı |
| 2 (tamamlandı, 2026-12-23) | `inputs` | 8 | Maske, seçim, form |
| 3 (tamamlandı, 2026-12-23) | `container`, `navigation`, `overlay` | 32 | Açılan pencerelerin katmanı |
| 4 (tamamlandı, 2026-12-23) | `date` | 7 | Maskeli tarih ve saat, takvimin klavyesi |
| 5 (tamamlandı, 2026-12-24) | `data` | 14 | Tablo, kod editörü, uzun ağaç |
| 6 (tamamlandı, 2026-12-24) | `chart`, ayrı ürün: `PantrixCharts` | 20 | Yakınlaştırma, dışa aktarma |

*   Her aşama bir teslimdir, tek bir commit mesajıyla.

**1.0.0'a göre plan (2026-12-23):** Compose Multiplatform kütüphanesinin 1.0.0'ı çıktı (`v1.0.0`, commit `3a3cef7b`) ve bu kütüphane ona göre tamamlanır.

*   **Ölçü:** etiket okunur, o deponun çalışma ağacı değil; orada artık 1.1.0 yazılıyor. API, izlenen `6d145020`'den beri değişmedi: iki commit var, tek kod değişikliği saat seçici ile sayı kutuları, ikisi de burada yapıldı.
*   **Biten gruplar karşılaştırıldı:** 1.0.0'ın değişiklik günlüğündeki satırlar tek tek arandı. Eksik olan: yan menünün rayında çok uzun bir sayı rozeti rayın kenarından taşıyor. Küçük bir fark: ekran okuyucuya söylenen birkaç ad Arapçada Latin virgülüyle birleşiyor. Karşılığı iOS'ta başka olan: araç çubuğunda ve gezinmede ok tuşları (Tam Klavye Erişimi). Android, web ve masaüstü satırlarının burada karşılığı yok.
*   **Eşitleme, 5. aşamanın ilk işi:** iki fark kapanır, izlenen commit `v1.0.0` olur, görüntüler o deponun çalışma ağacıyla değil izlenen commit'in görüntüleriyle karşılaştırılır.
*   **5. aşama (`data`), 1.0.0'ın getirdikleriyle:** grafın iki parmakla kaydırılması ve kartlarının yakınlaştırma düğmelerinin üstünde kalmaması; iki ağaçta `trailing` ve `rowAction`'ın `style`'dan önceki yeri; kopyalama düğmelerinin ipucu ve ikinci kopyanın söylenmesi; listeye dönen tablonun sıralama adlarının altındaki kaydırma çubuğu ve kaydın bütün değerlerinin okunması; kod renklerinde `annotation`; editörde imlecin satırının bütünüyle görünmesi; hızlı basılan ok tuşları.
*   **6. aşama (`chart`), 1.0.0'ın adlarıyla:** `stacking`, `orientation`, `sizes` (`BubbleSizes`), `SankeyAlign.Start` ve `End`, `RadialGrid`, `ChartColorScale`, `ChartColorBand`, `ChartDecimationAlgorithm`; her grafikte tek parametre sırası; `ChartDataLabels`'ın `priority`'si; ok tuşlarının gittiği yerin söylenmesi; on binlerce noktanın hızı; değer etiketlerinin, ipucunun ve adların çakışma kuralları.
*   **13.5:** yukarıdaki ölçüyle bütün bileşenler bir kez daha gezilir; uygulamalar için lint, `onSelect` verilip `tagKey` verilmeyen grafiği de bildirir.
*   **13.7:** rehberler ve MCP 1.0.0'ın belgelerini ölçü alır. Tamamlandı (2026-12-25), sonucu aşağıda.
*   **13.8:** bu kütüphanenin 1.0.0'ı öteki 1.0.0'ı izler. 1.1.0'ın getirdikleri sonraki sürümle gelir. Yayın sahibinin açık sözüyle yapılır.

**1.1.0'a göre eşitleme (2026-12-30):** Compose Multiplatform kütüphanesinin 1.1.0'ı çıktı (`v1.1.0`, commit `af43e98b`); izlenen commit odur ve bu kütüphanenin 1.1.0'ı onu izler.

*   **Eklenenler:** satırın kendisi anahtar ya da onay kutusu ve açıklamasının önünde bir işaret (`PantrixListItem`); tabloda satır grupları; Sankey'de değerler ve akışın rengi; kısmen dolu bloklar ve işaretli aralık (`PantrixStatusTracker`); yığının parçaları arasında boşluk; `besideFrom`, `headerDivider`, `pantrixBarUpright`; paylaşım sayfasına dosya; yazılan karakterle kısayol; `keyPress` ve `spaceKey`.
*   **Karakterle kısayol iOS'ta başka duyulur:** SwiftUI bir basışta tuşu ve tutulanları söyler, ne yazdıklarını değil. Pencereye takılan bir hareket tanıyıcı yazılan karakteri dinler (`TypedCharacters`; klavyenin tuşlarını `allowedPressTypes`'ta istemesi gerekir), kısayolu ise denetleyicilere verilen tuş komutları çalıştırır: UIKit onlara, tuşu bir alan ya da bir görünüm almadıysa gelir. Komut `allowsAutomaticLocalization` olmadan verilir: açıkken iOS işareti İngilizce klavyedeki yerinden arar, Türkçe klavyede "!" ve "@" çalışmaz. Üstte bir katman ya da sistemin bir sayfası varsa sayfanınki çalışmaz.
*   **Paylaşılan dosyanın kopyası:** orada sayfa kapanınca silinir. Burada bir uygulamanın aldığı kopya bir gün kalır: iOS'ta bir uygulama onu sayfa kapandıktan sonra da okuyabilir.
*   **Yolda bulunanlar:** ilk sayfasından başlamayan dar bir `PantrixCarousel` iki sayfa arasında duruyordu; tembel yığın çizmediği sayfaların genişliğini tahmin eder, karusel artık yerini kaydırmadan değil sayfalarından okur. Görüntü karşılaştırması, `./pantrix` öteki kütüphaneyi yanlış klasörde aradığı için eski sürümün resimleriyle yapılıyordu; yerini doğru bulur ve başka bir commit'in resimlerini hiç ölçü almaz.
*   **Burada zaten doğru olanlar:** yarım tarih, devre dışı metin alanı, iki panelin kendi genişliği, düz açılan katlanan telefonda liste ile ayrıntı, bir grafiğin her serisinin ekran okuyucuyla basılması, işaretli kod satırının tek rengi, `PantrixMeterGroup`'un lejantı, dar takvimin okları, dilin kendi ayracı. Çoğunu bu kütüphane bulmuştu.
*   Android'de bileşenler Kotlin'den Kotlin'e yazılmıştı; burada dil, yerleşim ve test araçları da değişiyor. Bu yüzden her adım Android'deki karşılığından büyüktür.
*   3. aşama en geniş ve en belirsiz olandı: açılan pencerelerin çözümüyle başladı.

## 15. Riskler

*   **Hareket ve tuş testleri** Android'deki kadar sık olmayacak (9. bölüm). Karşılığı, hesabı görünümden ayırmak ve cihaz turlarıdır.
*   **Açılan pencereler** sistemin sayfalarıyla birlikte denendi (6. bölüm); iOS'un bir sürümü sayfalarını başka bir pencereye taşırsa katman yeniden bakılır.
*   **Hız:** tablo, ağaç ve uzun kod 5. aşamada simülatörde ölçüldü (14. bölüm). 13.5'te sürüm derlemesiyle, 13.8'de bir iPhone 13 mini'de ölçüldü: karelerin %95'i en çok 15,1 ms içinde, ekranının bir karesi 16,7 ms.
*   **Her yıl yeni iOS:** SwiftUI'ın davranışı sürümle değişir; görüntülerin kaydı tek bir simülatöre bağlı kalır ve Xcode yükseltmesinde yenilenir.
*   **iOS 18'de denemek:** bu Mac'te yalnızca iOS 27.3 simülatörü var. Xcode 27.3 iOS 18'inkini indirmiyor. Sahibi daha eski bir simülatör istemedi (2026-12-23): en düşük sürüm derlenerek tutulur.
*   **Testteki özel anahtar** bir iOS sürümünde çalışmayabilir; o zaman o testler XCUITest'e geçer.

## 16. Açık Kalanlar

Kurgunun açık sorusu kalmadı. Sonraya kalanlar:

*   Bu belgenin yeni projedeki kopyasında klasör yolu ve özel depoya giden bağlantılar bulunmaz, çünkü o depo açık olacak.
*   Sonraki adımlarda sorulacaklar: bileşenlerin boyut bütçesi (her aşamanın sonunda), MCP sunucusunun biçimi (13.7), deponun açılacağı gün.
