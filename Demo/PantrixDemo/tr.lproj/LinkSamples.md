Tek başına duran bağlantı: bir cümlenin içindeki bir sözcük değil, kendi başına bir yazı. Bir işi çalıştırır ya da bir web sayfasını açar: bir giriş formunun altındaki "Şifremi unuttum", bir sayfanın altındaki "Gizlilik politikası". Altı çizilidir ve temanın `primary` rengindedir.

- **İki başlatıcı.** Bir iş verilen bağlantı onu çalıştırır. `url` alan, adresi sisteme açtırır: tarayıcıda ya da o adresi karşılayan uygulamada. Kendi adreslerini açan bir uygulama SwiftUI'ın `openURL` eylemini verir.
- **Altı çizili.** Bağlantı yalnızca rengiyle ayrılmaz: iki rengi ayırt edemeyen biri onu altındaki çizgiden tanır. Çizgi her zaman oradadır.
- **Kendi rengi.** `color` yazıyı, alt çizgiyi ve imleç üstündeyken ya da basılıyken altında beliren tonu belirler. Verilmezse temanın `primary` rengidir, bir dolgunun üstünde de: orada okunan rengi çağıran verir.
- **Yazı stili.** `style` verilmezse temel yazıdır, stil verilmemiş bir `PantrixText`'te olduğu gibi: bir metnin yanındaki bağlantı o metinle aynı boydadır. Tema temel yazıyı `label` stiliyle başlatır.
- **Dokunma hedefi.** Yüksekliği bir parmağın istediği 44 puntodan az olmaz. Genişliği yazısı kadardır ve üstündeki metinle aynı hizada başlar.
- **Devre dışı.** SwiftUI'ın kendi `.disabled(true)`'su bağlantıyı temanın devre dışı yazı renginde çizer ve bağlantı basış almaz. Alt çizgisi kalır: izlenemeyen bir bağlantı olarak okunur, düz bir yazı olarak değil.
- **İmleç ve klavye.** İmleç üstündeyken ve basılıyken yazının altında bağlantının renginde soluk bir ton belirir. Bağlantı klavyenin odağındayken o ton odak halkasının rengindedir.
- **Analitik.** Her tıklama temanın `analytics`'ine `Link` bileşeninin `click` olayı olarak bildirilir. Olay bağlantının bir adres açıp açmadığını söyler, adresin kendisini hiçbir zaman.
- **Otomasyon.** `tagKey` test etiketini kurar: `tagKey: "forgot_password"` verilen bağlantının etiketi `Link_forgot_password`'dır.

## LinkRunsAnAction: Bir işi çalıştıran bağlantı
En yalın hâli: bir yazı ve basılınca çalışan bir iş. Bağlantı temanın `primary` renginde ve altı çizili yazılır. "Şifremi unuttum"a bas: uygulamanın snackbar'ı haber verir.

`tagKey` verildi: bu bağlantı otomasyonda `Link_forgot_password` etiketiyle bulunur.

## LinkOpensAnAddress: Bir adresi açan bağlantı
İkinci başlatıcı bir iş yerine `url` alır. Bağlantıya basılınca adresi sistem açar: tarayıcıda ya da o adresi karşılayan uygulamada. Görünüşü ve öteki parametreleri ilkiyle aynıdır.

## LinkOwnColor: Kendi renginde
`color` bağlantının kendi rengidir: yazısını, alt çizgisini ve imleç üstüne gelince ya da basılınca altında beliren tonu belirler. İlk bağlantının rengi temanın hiçbir rolünde olmayan, uygulamanın kendi moru; ikincisininki temanın `danger` rolü.

## LinkOnAFill: Bir dolgunun üstünde
Bağlantı çevresindeki içerik rengine bakmaz: renk verilmezse bir dolgunun üstünde de temanın `primary` rengindedir. Dolgu `primary`'nin kendisi olduğunda o renk okunmaz; orada okunan rengi `color` ile çağıran verir, burada rolün `onColor`'ını.

Yanındaki `PantrixText`'e renk verilmedi: dolgunun içerik rengini kendiliğinden alır.

## LinkTextStyle: Bir metnin yanında ve yazı stili
`style` verilmeyen bağlantı temel yazıdadır, stil verilmemiş bir `PantrixText` gibi; burada o, temanın `label` stilidir. Üst satırda ikisi yan yana, aynı boyda durur.

Alttaki bağlantıya `style: theme.typography.footnote` verildi: bir formun altındaki küçük bağlantı. Yazı küçülse de bağlantının yüksekliği bir parmağın istediği 44 puntodan az olmaz; genişliği yazısı kadardır ve üstündeki satırla aynı hizada başlar.

## LinkInsideASentence: Bir cümlenin içinde
Bir cümlenin içindeki bağlantı bir `PantrixLink` değil, metnin bir parçasıdır: `PantrixText` bir `AttributedString` alır ve bağlantılarına aynı görünüşü verir, temanın `primary` rengini ve alt çizgiyi. Buradaki cümle bağlantısıyla birlikte Markdown ile yazıldı: bir çeviri bağlantıyı kendi sözcüklerinin olduğu yere koyar.

Böyle bir bağlantıya basmak SwiftUI'ın `openURL`'ine gider. Ona buradaki gibi uygulamanın kendi eylemi verilince hiçbir şey açılmaz, uygulama istediğini yapar: alttaki satır basışları sayar.

## LinkTouchTarget: Dokunma hedefi
Bağlantının kapladığı alan burada boyandı. Yüksekliği en az bir parmağın istediği 44 punto, genişliği yazısı kadardır.

İkinci bağlantı `caption` stilinde: yazı küçülür, alanın yüksekliği aynı kalır.

## LinkDisabled: Devre dışı
SwiftUI'ın kendi `.disabled(true)`'su bağlantıyı temanın devre dışı yazı renginde çizer ve bağlantı basış almaz. Alt çizgisi kalır: çizgisiz kalsaydı düz bir yazı gibi okunurdu. "Kodu yeniden gönder"e bas: bağlantı beş saniye devre dışı kalır.

İkinci bağlantıya `color` da verildi. Devre dışı bir bağlantı, ne verilirse verilsin, temanın devre dışı rengindedir.

## LinkReportsItsClick: Tıklamanın bildirimi
Her tıklama temanın `analytics`'ine bir olay olarak bildirilir: bileşeni `Link`, eylemi `click`. Olayın `external` değeri bağlantının bir işi mi çalıştırdığını (`false`), bir adresi mi açtığını (`true`) söyler; adresin kendisi olayda yoktur.

Buradaki iki bağlantı, yalnızca `analytics` verilen bir temanın içinde: gelen son olay altlarında yazar. Birine bas.
