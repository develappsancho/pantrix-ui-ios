# Pantrix UI iOS

English: [README.md](./README.md)

[![Sürüm](https://img.shields.io/github/v/release/develappsancho/pantrix-ui-ios?label=s%C3%BCr%C3%BCm)](https://github.com/develappsancho/pantrix-ui-ios/releases/latest)
![iOS 18+](https://img.shields.io/badge/iOS-18%2B-blue)
![Swift 6](https://img.shields.io/badge/Swift-6-orange)

Yalnızca iOS için Pantrix UI: Swift ve SwiftUI ile yazılan, altında Apple'ın çatılarından başka bir şey olmayan bir tasarım
sistemi. Bileşenler, parametreleri, token'lar, preset'ler, sözcükler ve otomasyon etiketleri Pantrix UI'ın Compose
Multiplatform kütüphanesininkilerdir; bu kütüphane iOS için, SwiftUI'ın kendi görünümleri gibi yazılır.

Hangi kütüphanenin alınacağı projeye bağlıdır:

| Proje | Kütüphane |
| :--- | :--- |
| Compose Multiplatform | Pantrix UI, `com.pantrixui:…` |
| Yalnızca Android, Jetpack Compose ile | Pantrix UI Android, `com.pantrixui.android:…` |
| Yalnızca iOS, SwiftUI ile | Pantrix UI iOS, bu paket |

108 bileşeni var: 88'i `PantrixComponents`'te, düğmeler, formlar, metin alanları, kapsayıcılar ve iskeletler, gezinme, bir
ekranın üstünde açılanlar, tarihler ve veri; 20'si, grafikler, ayrı bir ürün olan `PantrixCharts`'ta. 1.x içinde bir sürümle
derlenen bir uygulama sonraki her sürümle derlenir: neyin söz verildiğini [CONTRIBUTING.tr.md](./CONTRIBUTING.tr.md#uyumluluk)
söyler. Her sürümün ne getirdiği [değişiklik günlüğünde](./CHANGELOG.tr.md), kütüphanenin neden böyle olduğu
[kurguda](./docs/SWIFTUI_LIBRARY.md).

## Başlarken

Bir uygulama paketi doğrudan bu depodan alır, Xcode 27.3 ya da üstüyle:

```swift
dependencies: [
    .package(url: "https://github.com/develappsancho/pantrix-ui-ios", from: "1.1.0")
]
```

Xcode'da: **File → Add Package Dependencies…**, aynı adresle.

## Modüller

| Modül | Ne tutar |
| :--- | :--- |
| `PantrixFoundation` | Tema, preset'ler ve token'lar, erişilebilirlik, uyarlanabilir pencere, diller, platformun hizmetleri |
| `PantrixComponents` | Bileşenler |
| `PantrixCharts` | Grafikler, grafik çizen bir uygulama için |
| `PantrixTesting` | Bir uygulamanın testleri için yardımcılar |

Kütüphane iOS 18 ve üstünde, iPhone'da, iPad'de ve katlanan iPhone'da çalışır.

## Rehberler

Bir uygulamanın bir bölümünün kütüphaneyle nasıl yapıldığı, sorundan teste kadar:

| Konu | Rehberler |
| :--- | :--- |
| Testler ve araçlar | [Bir ekranı test etmek](./docs/guides/testing.tr.md), [Erişilebilirlik ağacı](./docs/guides/accessibility-tree.tr.md), [Önizlemeler](./docs/guides/previews.tr.md), [Tanılama](./docs/guides/diagnostics.tr.md), [Lint](./docs/guides/lint.tr.md), [Kodlama asistanları](./docs/guides/ai.tr.md) |
| Pencere | [Uyarlanabilir düzenler](./docs/guides/adaptive.tr.md), [Uyarlanabilir kurallar](./docs/guides/adaptive-rules.tr.md), [Bütün ekranlar için tarifler](./docs/guides/adaptive-usage.tr.md), [Listenin bittiği yer](./docs/guides/scroll-padding.tr.md), [Sistemin çubukları](./docs/guides/system-bars.tr.md) |
| Yazı ve dil | [Tipografi](./docs/guides/typography.tr.md), [Diller ve sözcükler](./docs/guides/language.tr.md), [Metnin sırası](./docs/guides/text-order.tr.md), [Tarih ve saat](./docs/guides/date-time.tr.md), [Sayılar ve tutarlar](./docs/guides/number-format.tr.md) |
| Giriş ve açılanlar | [Sayı alanları](./docs/guides/number-keyboard.tr.md), [Klavyeyi kapatmak](./docs/guides/keyboard-dismissal.tr.md), [Klavye kısayolları](./docs/guides/keyboard-shortcuts.tr.md), [Bir ekranın üstünde açılanlar](./docs/guides/modal.tr.md) |
| Sistemin hizmetleri | [Pano](./docs/guides/clipboard.tr.md), [Dosyalar](./docs/guides/files.tr.md), [Paylaşmak](./docs/guides/sharing.tr.md), [Bir grafiği dışa aktarmak](./docs/guides/chart-export.tr.md), [Analitik](./docs/guides/analytics.tr.md) |

## Kodlama asistanları

Paket kendini kodlama asistanları için, aldığınız sürümün kaynağından yazar: bir dizin, her bileşen için derlenen
örnekleriyle bir sayfa, API, rehberler ve kütüphanenin kurallarını tutan bir beceri. Bir asistana nasıl verildiklerini
[rehberi](./docs/guides/ai.tr.md) anlatır. Beceriyi bir projeye koymak için:

```bash
swift run --package-path .build/checkouts/pantrix-ui-ios/ai pantrix-documents skill .claude/skills
```

[`ai/mcp`](./ai/mcp/README.md) klasöründeki MCP sunucusu, asistanın sorularını aynı belgelerden cevaplar. Claude Code
için:

```bash
swift build -c release --package-path .build/checkouts/pantrix-ui-ios/ai/mcp
claude mcp add pantrix-ui-ios -- "$PWD/.build/checkouts/pantrix-ui-ios/ai/mcp/.build/release/pantrix-mcp"
```

## Derlemek ve denetlemek

Xcode 27.3 ya da üstü. Bir değişikliğin geçmesi gereken her şeyi tek bir komut koşturur:

```bash
./pantrix check
```

| Ne | Komut |
| :--- | :--- |
| Her şey: biçim, lint, açık içerik, belgeler, derlemeler, testler, genel API, eşitlik | `./pantrix check` |
| Derleme istemeyenler: biçim, lint, açık içerik, belgeler | `./pantrix check --read-only` |
| Testler, ya da onların bir takımı | `./pantrix test`, `./pantrix test HostedViewTests` |
| Her bileşenin görüntüsü, saklananla karşılaştırılarak, ve değişenleri saklamak | `./pantrix screenshots`, `./pantrix screenshots --record` |
| Kütüphaneye dışarıdan basmak: parmak, imleç, tuşlar ve VoiceOver'ın söyledikleri | `./pantrix uitest --device "iPad mini (A20 Pro)"` |
| En büyük ekranların ana iş parçacığına maliyeti, bir uygulamanın yayımlandığı derlemeyle | `./pantrix speed` |
| Dosyaları swift-format'ın yazdığı gibi yazmak | `./pantrix format` |
| Genel API, ve istenen bir değişiklik için dökümlerini yeniden yazmak | `./pantrix api`, `./pantrix api --update` |
| Testlerin geçtiği satırlar ve her modülün boyutu | `./pantrix measure` |
| Compose Multiplatform kütüphanesiyle eşitlik | `./pantrix parity` |
| Rehberler ve kökteki dosyalar: iki dilleri, bağlantıları, içlerindeki kütüphane adları | `./pantrix docs` |
| Kodlama asistanları için kütüphane, `ai/generated`'a | `./pantrix ai` |
| Bir sürüm: dosyalardaki numarası, paketi GitHub'dan alan boş bir uygulama, notları | `./pantrix release prepare 1.1.0`, `./pantrix release try 1.1.0`, `./pantrix release notes 1.1.0` |
| Araçların, asistan belgelerinin ve sunucusunun kendi testleri | `swift test --package-path Tools`, `swift test --package-path ai`, `swift test --package-path ai/mcp` |

Testler bir iPhone 18 Pro Max simülatöründe koşar; `--device "iPhone 17"` bir başkasını alır.

## Kendi uygulamanız için kurallar

`pantrix-lint`, bir uygulamanın kaynaklarında derleyicinin geçirdiği üç hatayı arar:

| Kural | Ne bulur | Ağırlığı |
| :--- | :--- | :--- |
| `UntaggedControl` | `tagKey`'i olmayan bir denetim: onu başkasından ne bir test ayırır ne de analitik. Bir grafik, liste satırı ya da kart, basılınca ne yapacağı verilince sayılır | Uyarı |
| `ImageWithoutDescription` | Ne gösterdiğini söylemeyen bir `PantrixImage`: bir `accessibilityLabel`, ya da süsse `nil` | Uyarı |
| `FixedSide` | Dille birlikte dönmeyen bir yan: `leftAnchor`, `.left`'e yaslanan bir metin, `chevron.left` simgesi | Hata |

`Tools/`'ta kendi başına bir pakettir; uygulamanıza ondan hiçbir şey geçmez. Swift Package Manager'ın zaten indirdiği
kopyadan koşturulur, bir pakette `.build/checkouts/pantrix-ui-ios`:

```bash
swift run -c release --package-path .build/checkouts/pantrix-ui-ios/Tools pantrix-lint Sources
```

`--strict` her bulguyu hata yapar, `--help` gerisini sayar. Bir bulgu, satırında nedeniyle birlikte geçilir:

```swift
label.textAlignment = .left  // lint:allow FixedSide: Kod her dilde soldan yazılır.
```

## Demo'yu çalıştırmak

`Demo/PantrixDemo.xcodeproj` açılır ve `PantrixDemo` şeması bir simülatörde koşturulur. Bir cihaz için takımınızı git'in
görmediği `Demo/Config/Local.xcconfig`'e yazın:

```
DEVELOPMENT_TEAM = <takımınızın kimliği>
```

[`Samples/PantrixAnalytics`](./Samples/PantrixAnalytics), kendi projesi olan küçük bir uygulama: kütüphanenin olaylarını bir
analitik ürününe bağlıyor ve bunun gerektirdiği her kararı sınıyor.

## Sürümler

Kütüphanenin kendi numaraları vardır. Her sürüm, Compose Multiplatform kütüphanesinin hangi sürümünün API'sini izlediğini
söyler.

| pantrix-ui-ios | Pantrix UI (Compose Multiplatform) |
| :--- | :--- |
| 1.1.0 | 1.1.0 |
| 1.0.2 | 1.0.0 |
| 1.0.1 | 1.0.0 |
| 1.0.0 | 1.0.0 |

## Katkı

[CONTRIBUTING.tr.md](./CONTRIBUTING.tr.md) bir değişikliğin nasıl geldiğini ve neyi taşıdığını,
[SECURITY.tr.md](./SECURITY.tr.md) bir açığın nasıl bildirileceğini, [davranış kuralları](./CODE_OF_CONDUCT.tr.md) da
birbirimize nasıl davrandığımızı söyler.

## Lisans

[Apache License 2.0](./LICENSE).
