Henüz gelmemiş içeriğin yerini tutan soluk bir blok: yüklenen bir paragrafın satırları, bir avatarın dairesi, bir resmin dikdörtgeni. Gelecek içeriğin şeklini ve yerini önceden gösterir; üstünden geçen daha soluk bir bant, bir şeyin yüklendiğini söyler.

İki bileşendir: `PantrixSkeleton` tek bir blok, `PantrixSkeletonText` bir paragrafın satırları. Bir kartın tamamının yer tutucusu ayrı bir bileşendir: `PantrixCardSkeleton`.

- **Boyutu çağıran verir.** `PantrixSkeleton`'ın kendi boyutu yoktur: `.frame` ile, yerini tuttuğu içeriğin boyutunda verilir.
- **Şekil.** `shape` bloğun köşeleridir. Varsayılanı temanın en küçük yuvarlağıdır (`shapes.xs`); bir avatarın yerinde `shapes.full` bir daire çizer.
- **Satırlar.** `PantrixSkeletonText` `lines` kadar satır çizer. Son satır ötekilerden kısadır: blok bir paragraf gibi okunur. `lineHeight` satırların yüksekliğidir.
- **Bant.** Bloğun üstünden daha soluk bir bant geçer, bir uçtan ötekine gidip gelir. Sistem hareketin azaltılmasını istediğinde bant yoktur ve blok yalnızca kendi rengindedir.
- **Renkler.** `PantrixSkeletonColors` iki renktir: bloğun kendi rengi (`base`) ve üstünden geçen bant (`highlight`). Verilmeyen renk temanın rolünde kalır: `disabledContent` ve `divider`.
- **Dolgunun üstünde.** İskelet çevresindeki içerik rengine bakmaz: temanın zemini olmayan bir dolguda renklerini çağıran verir.
- **Ekran okuyucu.** Her iskelet `accessibilityLabel`'ını söyler; varsayılanı temanın dilindeki "Yükleniyor"dur. `PantrixSkeletonText` bütün satırları için bir kez söyler.
- **Bir kez duyurmak.** Birkaç iskeletten oluşan bir yer tutucuda yüklendiğini onları saran öğe bir kez söyler: `.accessibilityElement(children: .ignore)` parçaları susturur, `accessibilityLabel`'ı bütünü adlandırır.

## SkeletonParagraph: Bir paragrafın yerinde
En yalın hâli: yüklenen bir paragrafın yerini tutan üç satır. `lines` satır sayısıdır; son satır ötekilerden kısadır, böylece blok bir paragraf gibi okunur.

Üstünden geçen bant bir şeyin yüklendiğini söyler; sistem hareketi azalt dediğinde bant yoktur. VoiceOver üç satır için bir kez "Yükleniyor" der.

## SkeletonOwnColors: Kendi renginde
`colors` iskelete temanın değil, verilen renkleri verir. İki renk vardır: `base` bloğun kendi rengi, `highlight` üstünden geçen bant. Burada ikisi de uygulamanın kendi morunun soluk birer hâli: zemin ne olursa olsun görünür. Sistem hareketi azalt dediğinde bant yoktur ve yalnızca `base` görünür.

Yalnızca verilen renk değişir; verilmeyen temanın rolünde kalır.

## SkeletonShapes: Tek bir blok ve şekli
`PantrixSkeleton` tek bir bloktur ve kendi boyutu yoktur: boyutunu `.frame` verir, yerini tuttuğu içeriğinki kadar. `shape` bloğun köşeleridir.

Sırayla: bir avatarın dairesi (`shapes.full`), bir resmin dikdörtgeni (`shapes.md`), bir düğmenin hapı ve şekil verilmeyen bir satır. Varsayılan şekil temanın en küçük yuvarlağıdır: `shapes.xs`.

## SkeletonLineHeight: Satır yüksekliği
`lineHeight` her satırın yüksekliğidir; varsayılanı `theme.spacing.md`, 12 punto. Yerini tuttuğu yazının boyuna göre seçilir: üstte küçük bir yazı için 8 punto, ortada varsayılan, altta bir başlık için 20. Satırların arasındaki boşluk değişmez.

## SkeletonAnnouncedOnce: Bir kez duyurulan satır
Bir avatar ve iki satır: bir liste satırının iskeleti. İki parçanın ikisi de "Yükleniyor" deseydi VoiceOver aynı satır için iki kez söylerdi.

`.accessibilityElement(children: .ignore)` satırı tek bir öğe yapar ve parçalarını susturur. Yüklendiğini satırın tamamı bir kez söyler, temanın kendi metniyle: `theme.strings.loading`.

## SkeletonOnAFill: Bir dolgunun üstünde
İskelet çevresindeki içerik rengine bakmaz: temanın zemini olmayan bir dolguda renklerini çağıran verir. Buradaki yüzey `info` rolünün `container`'ında.

`base` o yüzeyde yazılan rengin (`onContainer`) soluk bir hâli, `highlight` yüzeyin kendi rengi: bant, satırların içinden geçen bir açıklık gibi görünür.

## SkeletonUntilContentArrives: İçerik gelene kadar
İskelet, yerini tuttuğu içeriğe benzer: avatarın yerinde aynı boyda bir daire, iki satır yazının yerinde iki satır. Düğmeye bas: içerik gelir ve iskeletin yerini alır. İkisinden hangisinin çizileceğine çağıran karar verir.

Yüklenirken daire VoiceOver'dan gizlidir; "Yükleniyor"u yanındaki satırlar bir kez söyler. Satırların etiketi (`tagKey`) bir testin beklediğidir: `SkeletonText_profile` gidince içerik gelmiştir.
