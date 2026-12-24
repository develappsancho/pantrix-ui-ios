# Pantrix UI iOS

English: [README.md](./README.md)

Yalnızca iOS için Pantrix UI: Swift ve SwiftUI ile yazılan, altında Apple'ın çatılarından başka bir şey olmayan bir tasarım
sistemi. Bileşenler, parametreleri, token'lar, preset'ler, sözcükler ve otomasyon etiketleri Pantrix UI'ın Compose
Multiplatform kütüphanesininkilerdir; bu kütüphane iOS için, SwiftUI'ın kendi görünümleri gibi yazılır.

Hangi kütüphanenin alınacağı projeye bağlıdır:

| Proje | Kütüphane |
| :--- | :--- |
| Compose Multiplatform | Pantrix UI, `com.pantrixui:…` |
| Yalnızca Android, Jetpack Compose ile | Pantrix UI Android, `com.pantrixui.android:…` |
| Yalnızca iOS, SwiftUI ile | Pantrix UI iOS, bu paket |

**Durum:** yazılıyor, henüz bir sürümü yok. `PantrixFoundation` ve `PantrixTesting` yazıldı: tema, token'lar,
sözcükler, uyarlanabilir pencere ve hizmetler. 108 bileşenin 88'i de yazıldı: düğmeler, seçimler, formlar, çipler,
rozetler, avatarlar, metinler, ilerleme, dosyalar, metin alanları, kapsayıcılar ve iskeletler, gezinme, bir ekranın
üstünde açılanlar, tarihler ve saatler, ve veri: listeler, ağaçlar, tablolar, kod ve graflar. Grafikler en son, kendi
ürünü olarak gelir. Bütün plan
[kurguda](./docs/SWIFTUI_LIBRARY.md).

## Başlarken

İlk sürüm, 1.0.0, çıkınca bir uygulama paketi doğrudan bu depodan alır:

```swift
dependencies: [
    .package(url: "https://github.com/develappsancho/pantrix-ui-ios", from: "1.0.0")
]
```

Xcode'da: **File → Add Package Dependencies…**, aynı adresle.

## Modüller

| Modül | Ne tutar |
| :--- | :--- |
| `PantrixFoundation` | Tema, preset'ler ve token'lar, erişilebilirlik, uyarlanabilir pencere, diller, platformun hizmetleri |
| `PantrixComponents` | Bileşenler |
| `PantrixTesting` | Bir uygulamanın testleri için yardımcılar |

Kütüphane iOS 18 ve üstünde, iPhone'da, iPad'de ve katlanan iPhone'da çalışır.

## Derlemek ve denetlemek

Xcode 27.3 ya da üstü. Bir değişikliğin geçmesi gereken her şeyi tek bir komut koşturur:

```bash
./pantrix check
```

| Ne | Komut |
| :--- | :--- |
| Her şey: biçim, lint, açık içerik, derlemeler, testler, genel API, eşitlik | `./pantrix check` |
| Derleme istemeyenler: biçim, lint, açık içerik | `./pantrix check --read-only` |
| Testler, ya da onların bir takımı | `./pantrix test`, `./pantrix test HostedViewTests` |
| Her bileşenin görüntüsü, saklananla karşılaştırılarak, ve değişenleri saklamak | `./pantrix screenshots`, `./pantrix screenshots --record` |
| Dosyaları swift-format'ın yazdığı gibi yazmak | `./pantrix format` |
| Genel API, ve istenen bir değişiklik için dökümlerini yeniden yazmak | `./pantrix api`, `./pantrix api --update` |
| Testlerin geçtiği satırlar ve her modülün boyutu | `./pantrix measure` |
| Compose Multiplatform kütüphanesiyle eşitlik | `./pantrix parity` |
| Araçların kendi testleri | `swift test --package-path Tools` |

Testler bir iPhone 18 Pro Max simülatöründe koşar; `--device "iPhone 17"` bir başkasını alır.

## Demo'yu çalıştırmak

`Demo/PantrixDemo.xcodeproj` açılır ve `PantrixDemo` şeması bir simülatörde koşturulur. Bir cihaz için takımınızı git'in
görmediği `Demo/Config/Local.xcconfig`'e yazın:

```
DEVELOPMENT_TEAM = <takımınızın kimliği>
```

## Sürümler

Kütüphanenin kendi numaraları vardır. Her sürüm, Compose Multiplatform kütüphanesinin hangi sürümünün API'sini izlediğini
söyler.

| pantrix-ui-ios | Pantrix UI (Compose Multiplatform) |
| :--- | :--- |
| 1.0.0 (yazılıyor) | 1.0.0 (bugün izlenen commit `Parity/pin.json`'da) |

## Katkı

[CONTRIBUTING.tr.md](./CONTRIBUTING.tr.md) bir değişikliğin nasıl geldiğini ve neyi taşıdığını,
[SECURITY.tr.md](./SECURITY.tr.md) bir açığın nasıl bildirileceğini, [davranış kuralları](./CODE_OF_CONDUCT.tr.md) da
birbirimize nasıl davrandığımızı söyler.

## Lisans

[Apache License 2.0](./LICENSE).
