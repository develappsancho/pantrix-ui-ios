İçeriği ayıran ince bir çizgi: bir listenin satırları arasında, bir kartın bölümleri arasında, bir araç çubuğunun grupları arasında. Yatay ya da dikey çizilir; yatay olanı üstünde bir etiket taşıyabilir, bir giriş ekranında iki yolun arasındaki "ya da" gibi.

Üç görünümdür: `PantrixHorizontalDivider`, `PantrixVerticalDivider` ve yönünü `orientation` ile alan `PantrixDivider`.

- **Yatay ve dikey.** Yatay çizgi bulunduğu yerin genişliğini, dikey çizgi yüksekliğini kaplar.
- **Etiket.** `label` yatay çizginin üstüne bir yazı koyar. `align` yazının yerini söyler: başta, ortada ya da sonda. Başa ya da sona yaslanan etiketin o yanında kısa bir çizgi kalır.
- **Kalınlık.** `thickness` çizginin kalınlığıdır; varsayılanı 1 punto.
- **Kesikli.** `dash` çizgiyi bir `PantrixDividerDash`'in kesiklerine ve boşluklarına böler, çizginin başından başlayarak.
- **Girinti.** `startIndent` yatay çizginin başında, dikey çizginin üstünde boşluk bırakır. Etiketli bir çizgide kullanılmaz.
- **Bulunduğu yerin rengi.** Renk verilmeyen çizgi temanın kendi zeminlerinde temanın `divider` rengindedir. Bir dolgunun üstünde, o rengin okunmayacağı yerde, orada yazılan rengin bir payıdır: bir rolün yüzeyinde, dolu bir kartta, kendi rengi olan bir menünün satırları arasında.
- **Kendi rengi.** `color` çizgiyi verilen renkte çizer. Etiketin rengini değiştirmez: etiket temanın zeminlerinde `textSecondary`, bir dolguda orada yazılan renktedir.
- **Ekran okuyucu.** Etiketsiz çizgi süstür ve VoiceOver'dan gizlenir. Etiketli çizginin etiketi okunur.
- **Sağdan sola.** `.start` ve yatay çizginin `startIndent`'i satırın başladığı yana göredir: sağdan sola bir arayüzde sağdadır.

## DividerBetweenRows: Satırların arasında
En yalın hâli: parametresiz bir `PantrixDivider`. Yataydır, bulunduğu yerin genişliğini kaplar, 1 punto kalınlığındadır ve temanın `divider` rengindedir. Süstür: VoiceOver yalnızca satırları okur.

## DividerWithALabel: Etiketli
`label` çizginin üstüne bir yazı koyar: çizgi yazının iki yanında sürer. Bir giriş ekranında iki yolun arasındaki "ya da" böyle yazılır.

Etiket temanın `label` stilinde ve ikincil yazı rengindedir. Etiketli çizgi süs değildir: VoiceOver etiketi okur.

## DividerLabelAlign: Etiketin yeri
`align` etiketin çizginin neresinde duracağını söyler; varsayılanı `.center`'dır. `.start` ve `.end` etiketi bir yana yaslar ama kenara yapıştırmaz: o yanda kısa bir çizgi kalır.

## DividerThickness: Kalınlık
`thickness` çizginin kalınlığıdır: sırayla 1 punto (varsayılan), iki katı ve dört katı. Etiketli çizgide yazının iki yanındaki çizgiler de o kalınlıktadır.

## DividerDashed: Kesikli
`dash` çizgiyi kesiklere böler: `PantrixDividerDash` bir kesiğin ve arkasındaki boşluğun uzunluğudur, boşluk verilmezse kesik kadar. Bir formun eylemlerini ya da bir listenin satırlarını ayıran kesikli çizgi böyle çizilir. Kesikler çizginin başından başlar; etiketli çizgide yazının iki yanı, dikey çizgide üstten aşağısı kesiklidir.

## DividerStartIndent: Girinti
`startIndent` çizginin başında boşluk bırakır: çizgi ikonun altından değil, yazının hizasından başlar. Burada ikon 24 punto, yazıyla arası 16; girinti ikisinin toplamıdır, 40.

Listenin sonundaki çizgi girintisizdir (`startIndent` verilmemiş): liste orada biter.

Etiketli bir çizgide `startIndent` kullanılmaz. Dikey çizgide boşluk çizginin üstünde kalır.

## DividerVertical: Dikey
`PantrixVerticalDivider` bulunduğu yerin yüksekliğini kaplar; bu yüzden yüksekliği belli bir yere konur. Üst satırda yüksekliği satır verir: `.fixedSize(horizontal: false, vertical: true)` satırı içindeki yazının boyuna indirir, çizgi de o kadar olur. Alt satırda yükseklik çizginin kendisine verildi: `theme.spacing.xl`, varsayılan yoğunlukta 24 punto.

Dikey çizgi etiket taşımaz ve VoiceOver'dan gizlidir.

## DividerByOrientation: Yönü parametreyle
`PantrixDivider` yönünü bir değer olarak alır: `.horizontal` bir `PantrixHorizontalDivider`, `.vertical` bir `PantrixVerticalDivider` çizer. Yön bir koşula bağlı olduğunda tek bir çağrı ikisini de karşılar.

Burada iki sütunun içindeki çizgiler yatay, sütunların arasındaki dikey. `label` ve `align` yalnızca yatay çizgide geçerlidir.

## DividerOwnColor: Kendi renginde
`color` çizgiyi verilen renkte çizer: üstteki temanın hiçbir rolünde olmayan, uygulamanın kendi morunda; alttaki temanın `danger` rolünde.

`color` yalnızca çizgiyi boyar. Alttaki çizginin etiketi yine temanın ikincil yazı rengindedir.

## DividerOnAFill: Bir dolgunun üstünde
Hiçbir çizgiye renk verilmedi. Temanın `divider` rengi temanın kendi zeminleri içindir; bir dolgunun üstünde çizgi, orada yazılan rengin bir payıdır (yüzde otuzu), etiket de o rengin kendisi.

Üstteki yüzey temanın `primary` renginde: çizgi rolün `onColor`'ından türer. Alttaki dolu bir kart (`variant: .filled`): çizgi kartın içerik renginden türer.

## DividerRightToLeft: Sağdan sola
`.start` ve `startIndent` satırın başladığı yana göredir, sola göre değil. Bu örnek yazı yönünü kendi içinde sağdan sola çevirir: etiket sağda durur, ikinci çizginin girintisi sağdan bırakılır.
