İçeriği başlığının altında açılıp kapanan bölümler: uzun bir sayfa böylece parça parça okunur.

Hangi bölümlerin açık olduğu ekranın durumudur: accordion'a açık bölümlerin anahtarlarının bağı verilir (`expanded`), bir başlığa basılınca yeni kümeyi ona yazar. Kendisi bir şey saklamaz. Böylece ekran bir bağlantının gösterdiği bölümü açabilir ya da kendi düğmesiyle hepsini kapatabilir.

- **Üç varyant.** `variant` bölümlerin nasıl ayrıldığını söyler: `.plain` aralarına bir çizgi koyar, `.bordered` hepsini tek bir kenarla sarar, `.separated` her bölümü kendi kartı yapar.
- **Tek ya da çok bölüm.** İstenildiği kadar bölüm aynı anda açık kalır; `singleExpanded` ile birini açmak açık olanı kapatır.
- **Başlığın parçaları.** Bir `PantrixAccordionSection`'ın başlığında `title`, altında `subtitle`, önünde `icon`, sonunda `trailing` durur. `trailing` başlığın düğmesinin parçasıdır ve onunla birlikte okunur: bir sayı, bir rozet; kendi başına bir denetim oraya konmaz.
- **Anahtarlar.** Her bölümün `key`'i her dilde aynıdır ve bir accordion'da iki bölüm aynı anahtarı taşımaz.
- **Kapalı bölüm oluşturulmaz.** Bir bölümün içeriği yalnızca bölüm açıkken vardır; içindeki bir `@State` bölüm yeniden açıldığında baştan başlar. Kalması gereken, ekranın durumunda tutulur.
- **Devre dışı.** Accordion'a verilen `.disabled(true)` bütün başlıkları, bir bölümün kendi `enabled: false`'u yalnızca onu basılamaz yapar; bölüm açık ya da kapalı, olduğu gibi kalır.
- **Ekran okuyucu.** Başlık bir düğmedir ve bölümünün adını taşıyan bir başlıktır; VoiceOver onunla birlikte bölümün genişletilmiş mi, daraltılmış mı olduğunu duyar. Ok bunun resmidir, okunmaz.
- **Boyut.** Başlık bir liste satırıdır, en az 44 punto yüksekliğindedir; uzun bir başlıkla ve Dynamic Type ile uzar. Köşeler kartınkilerdir.
- **Renk.** `PantrixAccordionColors` dolguyu, yazının rengini ve çizgileri verir. Dolgusu olmayan varyantlar arkasındakinin üstünde durur: bir dolgunun üstünde, o dolgunun içindekilere verdiği renkle yazılır.
- **Otomasyon.** `tagKey` ile accordion `Accordion_<tagKey>`, bir başlığı `Accordion_<tagKey>.Header_<key>`, açtığı içerik `Accordion_<tagKey>.Content_<key>` olur. Bir basış, bölümün anahtarıyla `expand` ya da `collapse` olarak bildirilir.

## AccordionQuestions: Sık sorulan sorular: aralarında çizgi
En yalın hâli, soru ve cevaplar. Açık bölümlerin anahtarları ekranın `@State`'idir; accordion onların bağını `expanded` ile alır, bir başlığa basılınca yeni kümeyi ona yazar. İstenildiği kadar bölüm aynı anda açık kalır.

Varyant verilmedi: `.plain`, bölümlerin arasında bir çizgi ve çevrelerinde hiçbir şey. Satıra sığmayan uzun başlık alt satıra iner ve başlık onunla uzar. Son bölümün `enabled`'ı false: basılamaz, devre dışı yazının rengiyle yazılır ve kapalı kalır.

## AccordionOrders: Tek kenarın içinde, başlığın sonunda bir sayı
`.bordered` bölümleri tek bir kenarın içine alır; aralarında yine bir çizgi vardır.

Başlığın önündeki `icon` başlığın rengiyle çizilir ve VoiceOver onu atlar. Başlığın sonundaki sayı `trailing` ile verildi: başlık ile ok arasında durur, başlığın düğmesinin parçasıdır ve VoiceOver onu başlıkla birlikte okur. Burada küçük yazıyla yazıldı ve ona renk verilmedi.

## AccordionSettings: Her bölüm bir kart, aynı anda yalnızca biri açık
`.separated` her bölümü kendi kartı yapar, aralarında bir boşlukla. `singleExpanded` ile aynı anda yalnızca bir bölüm açık kalır: birini açmak açık olanı kapatır. İki açık bölümün gerisini ekranın dışına ittiği sayfalar içindir.

`subtitle` başlığın altındaki ikinci satırdır ve bölümün özetini söyler: anahtarları değiştir, "Bildirimler"in alt satırı "Açık" ile "Kapalı" arasında değişir.

## AccordionRemembers: Kapanan bölüm yazılanı saklar
Kapalı bir bölümün içeriği hiç oluşturulmaz: bölüm kapanınca alan ekrandan kalkar ve içindeki bir görünümün kendi `@State`'inde tuttuğu gider. Metin kalır, çünkü alanın değildir: açık bölümlerin kümesinin yanında, ekranın durumudur ve alana onun bağı verildi.

"Teslimat notu" bölümüne bir şey yaz, bölümü kapat ve yeniden aç: yazdığın yerindedir.

## AccordionControlled: Dışarıdan açıp kapamak
Açık bölümler ekranın durumu olduğu için accordion'ın dışından da değişir. Üstteki iki düğme başlıklara basmaz, yalnızca kümeyi değiştirir: biri bütün anahtarları koyar, öteki kümeyi boşaltır. Accordion yeni kümeyi çizer.

## AccordionDisabled: Tümü devre dışı
`.disabled(true)` bütün başlıkları basılamaz yapar ve her bölümü olduğu gibi tutar: açık olan açık, kapalı olan kapalı kalır. Başlıklar devre dışı yazının rengiyle yazılır. SwiftUI açık bir bölümün içindeki denetimleri de onlarla birlikte devre dışı bırakır; bir bölümün kendi `enabled: false`'u yalnızca o bölümün başlığını durdurur.

## AccordionOwnColors: Kendi renkleriyle
`colors` accordion'a temanın değil, verilen renkleri verir: burada temada olmayan bir renkte kartlar. Dolgu `container` ile verilir; başlıklar ve içerik `content` rengini alır, çizgi ayrıca `divider` ile verilir. Verilmeyen renk temanınki kalır.

## AccordionOnAFill: Bir dolgunun üstünde
`.plain` ve `.bordered` varyantların kendi dolgusu yoktur: arkalarındakinin üstünde dururlar. Burada accordion bir rolün dolgusuyla boyanmış bir yüzeyin içinde ve renk verilmedi: başlıklar, alt satır ve ok o dolgunun içindekilere verdiği renkle yazılır, çizgiler de o rengin bir payıyla çizilir. Temanın çizgisi bu dolguda okunmazdı.

## AccordionOwnStyle: Kendi stiliyle
`style` accordion'ın geometrisini değiştirir; yalnızca verilen alanlar değişir, gerisi temanın stilinden gelir. Burada başlığın en az yüksekliği 64, kartların arası 16 punto verildi; köşeler markanın şekil ölçeğinden bir basamak değil, sabit 20 punto: `.fixed(.rounded(20))`.
