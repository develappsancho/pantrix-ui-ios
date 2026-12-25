Temanın yazı ölçeği: `theme.typography`. Dokuz stil, büyükten küçüğe. Bir metin boyutunu punto ile değil işiyle ister: sayfanın başlığı `display`'dir, bir kartın başlığı `title`, bir düğmenin etiketi `label`. O işin hangi boyutta ve ağırlıkta yazıldığını tema söyler.

Bu sayfadaki ölçüler elle yazılmadı. Her örneğin üstündeki satır stilin adını ve ölçülerini temadaki `PantrixTextStyle`'dan okur: `boyut / satır yüksekliği · ağırlık · harf aralığı`. Yazı ölçeği ya da yazı tipi değişince burası da kendiliğinden değişir.

- **Dokuz stil.** Başlıklar için `display`, `headline` ve `title`; metin için `callout`, `body`, `label`, `footnote` ve `caption`; kimlik taşıyan metin için `code`.
- **Stili verilmeyen yazı `label`'dır.** `PantrixText`, `PantrixLink` ve `PantrixAutoText` kendilerine `style` verilmediğinde temel yazıyla, ortamın `pantrixTextStyle`'ıyla yazılır. Tema onu `label`'la başlatır: bir kontrolün etiketinin stili. Bir kartın, dialog'un ve popover'ın içinde temel yazı `body`'dir. Bir bölüm kendi temel yazısını `pantrixTextStyle(_:)` ile verir. SwiftUI'ın `Text`'i de onun içinde o stille yazılır.
- **Rolüyle anılan stil.** `PantrixTypeRole` ölçeğin bir rolüdür; `theme.typography[.body]` onun stilidir. Bir bileşenin stili yazı tipi tutmadan rolü söyler: metin alanları `PantrixTextFieldStyle.textRole` ile yazar, o da `body`'dir.
- **Ölçek ve yazı tipi ayrıdır.** `PantrixTypography(family:)` ölçeği korur ve yazı tipini değiştirir: bir markanın ailesi verilir, boyutlar ve ağırlıklar aynı kalır.
- **Üç aile.** `family` metnin, `headingFamily` `display`, `headline` ve `title`'ın, `codeFamily` `code`'un ailesidir. Verilmeyen başlık ailesi metninkidir; verilmeyen kod ailesi sistemin eş aralıklısıdır, `.monospaced`.
- **Pantrix'in kendi yazı tipi.** `PantrixTypography.standard` ölçeği kütüphanenin kendi kaynaklarından Plus Jakarta Sans ile verir. Uygulamanın temasına tipografi verilmezse o kullanılır.
- **Ağırlıklar.** Kütüphanenin yazı tipi tek bir değişken fonttur: ağırlık ekseni 200'den 800'e uzanır.
- **Bir uygulamanın yazı tipi.** `PantrixTypeface` bir yazı tipini font dosyalarıyla söyler; her dosya, ağırlığıyla bir `PantrixFont`'tur. `PantrixTypography(typeface:)` ölçeği o yazı tipiyle verir; `codeTypeface` kodu kendi yazı tipiyle yazdırır. Dosyalar uygulamanın `Info.plist`'inde bir satır istemez.
- **Bir bölümün yazı tipi.** `PantrixTheme(typography:)` içindeki her bileşene o tipografiyi verir: uygulamanın tamamına ya da yalnızca bir bölümüne.
- **Stil görünüştür, rol değil.** Başlık stiliyle yazılan metin VoiceOver için başlık olmaz: onu `PantrixText`'in `role` parametresi söyler, `.heading(level:)`.
- **Sistemin yazı boyutu.** Ölçeğin boyutları, satır yükseklikleri ve harf aralıkları Dynamic Type ile büyür: sistemin yazı boyutu büyütüldüğünde yazı da onunla büyür.

## TypographyHeadings: Başlıklar
Ölçeğin üç başlık stili. `display` sayfanın başlığıdır, çoğunlukla ekranda bir tane olur. `headline` bir bölümün başlığıdır. `title` bir kartın, bir panelin ya da bir dialog'un başlığıdır.

Her örneğin üstündeki satır stilin adını ve ölçülerini temadan okur. Üçü, ölçek kurulurken verilen başlık ailesiyle yazılır (`headingFamily`).

## TypographyTextStyles: Metin stilleri
Metnin beş stili, büyükten küçüğe, her biri kullanılacağı yerde göreceği türden bir metinle. `callout` öne çıkan gövdedir: bir giriş paragrafı, boş bir ekranın açıklaması. `body` gövde metnidir: bir paragraf, bir açıklama, bir alana yazılan. `label` bir kontrolün etiketidir: düğme, sekme, form alanının adı. `footnote` yardım metnidir: bir formun yardım metni, bir hatanın açıklaması. `caption` üst veridir: bir zaman, bir sayaç, bir tablo hücresinin ayrıntısı.

Gövde örneğinde Türkçe harflerin hepsi var ve paragraf birden çok satır sürer: satır yüksekliği orada görünür.

## TypographyCode: Kod ve eş aralıklı aile
`code` kimlik taşıyan metnin stilidir: bir sipariş numarası, bir olay adı, bir kod parçası. Eş aralıklı bir aileyle yazılır.

Aile `PantrixTypography(family:)`'nin `codeFamily` parametresidir. Bir cümlenin içindeki tek bir kimlik için stilin tamamı değil yalnızca ailesi alınır: ikinci satırdaki numara cümlenin içinde, cümlenin kendi boyutunda, stilin bir `AttributedString` için verdiği fontla durur, `font(for:)`.

## TypographyNoStyle: Stili verilmeyen yazı
İlk yazıya stil verilmedi, ikincisine `label` verildi: ikisi aynı çizilir. `PantrixText` kendisine `style` verilmediğinde temanın `label` stiliyle yazılır; `PantrixLink` ve `PantrixAutoText` de öyle.

`label` bir kontrolün etiketinin stilidir. Bir paragraf, bir başlık ya da bir dipnot stilini açıkça ister: `style: theme.typography.body`.

## TypographyBaseOfAPart: Bir bölümün temel yazısı
Bir bölüm içindeki stili verilmeyen yazının stilini kendisi verir: `pantrixTextStyle(_:)`. Burada bir paragraf bölümü `body` ile yazıyor. İçindeki bir bölüm yalnız kalınlığı verir: verdiği çevresindekinin üstüne gelir, vermediği boyut ve satır yüksekliği olduğu gibi kalır. Stili açıkça verilen yazı yine kendi stilindedir.

Bir bölümün temel yazısını ortam söyler, `pantrixTextStyle`: son satır onu okur.

## TypographyWeights: Ağırlıklar
Bir stil yerinde değiştirilebilir: başka bir `weight` verilmiş kopyası stilin boyutunu ve satır yüksekliğini korur. Burada `body` stili yedi ağırlıkta.

Yazı tipi burada temadan alınmadı, `PantrixTypography.standard` ile kütüphanenin kendisinden alındı: o tek bir değişken fonttur ve ağırlık ekseni 200'den 800'e uzanır; buradaki yedi ağırlığın her biri o eksende bir noktadır. `thin` ve `black` eksenin dışındadır: en yakın ağırlıklarla, 200 ve 800 ile çizilirler.

## TypographyOwnFont: Kendi yazı tipin
Uygulamanın kendi yazı tipi: `PantrixTypography(typeface:)` Pantrix'in ölçeğini korur ve yazı tipini değiştirir. Burada Poppins'tir, uygulamanın kendi font dosyalarından; `PantrixTheme(typography:)` onu içindeki her bileşene verir.

Her örneğin üstündeki satır ölçülerin aynı kaldığını gösterir: boyut, satır yüksekliği, ağırlık ve harf aralığı ölçeğinkilerdir, değişen yalnızca harflerin kendisidir.

## TypographyHeadingFamily: Başlıklar başka bir ailede
Başlıklar ve metin ayrı ailelerde olabilir. `headingFamily` yalnızca `display`, `headline` ve `title`'ın ailesidir; gerisi `family` ile yazılır. Burada başlık Poppins, altındaki paragraf Plus Jakarta Sans.

`headingFamily` verilmezse başlıklar da `family` ile yazılır.

## TypographyOfTheApp: Uygulamanın üç tipografisi
Bu uygulamanın üç tipografisi var: kütüphanenin kendisi (`PantrixTypography.standard`), sistemin San Francisco'su (`PantrixTypography(family: .system)`) ve uygulamanın kendi dosyalarından Poppins. Üçü de aynı ölçektir. Burada her biri kendi temasının içinde, alt alta duruyor; "seçili" yazan, uygulamanın şu anki tipografisidir.

"Ayarlar"daki "Yazı tipi" seçimi ve üst bar'daki menü uygulamanın tamamını ötekine geçirir. Seçim bir state'tir: değiştiğinde tema yeniden kurulur ve her sayfa yeni yazı tipiyle çizilir.

## TypographyByRole: Rolüyle bir stil
Ölçeğin dokuz rolü, işleriyle: `PantrixTypeRole` bir yazının ne olduğunu söyler, `typography[role]` onun stilini verir. Bir bileşenin stili de yazısını böyle, bir rolle söyler: tema değişince stil değil, rolün stili değişir.

## TypographyFromFiles: Dosyalarından bir yazı tipi
Bir yazı tipi dosyalarından kurulur: her `PantrixFont` bir font dosyası ve onun ağırlığıdır, bir `PantrixTypeface` onların listesidir. Dosyalar bir yazı onlarla ilk yazıldığında okunur ve uygulamanın `Info.plist`'inde bir satır istemez.

Dosyaların hiçbirinde olmayan bir karakter, iOS'un her yerinde olduğu gibi, sistemin kendi yazı tipiyle çizilir: buradaki `⌘` Poppins'te yoktur.

## TypographyCodeTypeface: Kodun kendi yazı tipi
Kodun yazı tipi metninkinden ayrı verilir: `PantrixTypography(typeface:codeTypeface:)` ölçeği `typeface` ile, `code` stilini `codeTypeface` ile kurar. Verilmezse kod sistemin eş aralıklısıyla yazılır. Bir marka burada kendi eş aralıklı yazı tipini verir; bu demo yalnızca iki yazı tipi taşıdığı için kod Poppins'le yazıldı.
