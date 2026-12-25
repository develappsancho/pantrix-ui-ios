Yan yana duran slaytlar, biri ekranda: öne çıkanlar, bir resim galerisi, adım adım bir tanıtım. Kaydırmak slaydı çevirir; altındaki noktalar nerede olunduğunu söyler.

Hangi slaydın ekranda olduğu ekranın durumudur: carousel'e slaydın sırasının bağı verilir (`currentPage`), kaydırma nerede bittiğini oraya yazar. Düğmeler, noktalar ve ok tuşları kendiliğinden bir şey çevirmez; istenen slaydı yazar.

- **Göstergeler.** Altında noktalar, bir sayaç ("2 / 4") ya da hiçbiri: `PantrixCarouselStyle.indicator`. Ondan çok slaydı olan bir carousel'de noktaların yerinde sayaç durur.
- **Önceki ve sonraki düğmeleri.** Fareli ya da dokunma yüzeyli bir iPad'de imleç carousel'in üstündeyken, bir de klavyenin odağı slaytlarda ya da düğmelerin kendisindeyken görünür; parmak için kaydırmak yeter. `PantrixCarouselStyle.controls` onları her zaman gösterir ya da hiç göstermez.
- **Komşu slaytlar.** `peek` ile iki yandaki slaytların kenarı görünür: bir kaydırmayla gelecek olan şimdiden bellidir.
- **Dönen slaytlar.** `loop` ile sondan sonra ilki gelir.
- **Kendiliğinden ilerleme.** `autoAdvanceMillis` ile carousel kendiliğinden ilerler; okuyucu bir slaydı tutarken, imleç üstündeyken ve klavyenin odağı içindeyken bekler. Noktaların yanındaki düğme onu durdurur ve yeniden başlatır. Hareketin azaltıldığı temada kendiliğinden ilerlemez.
- **Slaydın üstünde.** `PantrixCarouselPlacement.overlaid` düğmeleri ve noktaları slaydın üstüne, kendi dolgusuna koyar: bir galeride yer kaplamazlar.
- **Yükseklik.** Yükseklik verilen carousel'in slaytları noktalardan kalan yeri doldurur. Verilmeyen, ekrandaki slaydın yüksekliğindedir ve bir slayttan ötekine geçerken sıçramadan değişir.
- **Klavye.** Slaytlar tek bir duraktır: ok tuşları çevirir, Home ve End başa ve sona götürür. Bir slaydın içindeki metin alanı kendi oklarını korur.
- **Dokunma.** Noktalar parmak için tek bir hedeftir: sol yarısı bir geri, sağ yarısı bir ileri götürür; sağdan sola düzende yarılar yer değiştirir. Bir imleç, gideceği slaydın noktasına basar.
- **VoiceOver.** Nerede olunduğunu her değişimde söyler: "Slayt 2 / 4". Kendiliğinden ilerleyen carousel her geçişte araya girmez.

## CarouselFeatured: Öne çıkanlar: noktalarla
En yalın hâli: dört slayt ve altında noktalar. Slaydın sırası ekranın durumudur: carousel onun bağını `currentPage` ile alır ve kaydırma bittiğinde yenisini oraya yazar. Altındaki satır aynı durumu okur.

Yükseklik carousel'e verildi (`.frame(height: 180)`): slaytlar, noktalardan kalan yeri doldurur. Bir iPad'de imleç carousel'in üstündeyken noktaların iki yanında önceki ve sonraki düğmeleri de görünür; parmak için kaydırmak yeter.

## CarouselOffers: Komşuları görünen kartlar, sayaçla ve düğmelerle
`peek: 24` ile slaytların iki yanında komşuları görünür: bir kaydırmayla gelecek olan şimdiden bellidir. `indicator: .count` noktaların yerine bir sayaç yazar; `controls: .always` düğmeleri telefonda da gösterir.

## CarouselIntroduction: Kendi düğmesiyle ilerleyen tanıtım
Kaydırılmayan bir tanıtım: `swipeEnabled: false`, gösterge ve düğmeler de kapalı. Parmak üstünde bir şey çevirmez; adımlar "Devam" ile ilerler. Hangi adımda olunduğu ekranın kendi durumudur; düğme onu bir artırır, carousel oraya döner.

Gösterge tam yazıldı, `PantrixCarouselIndicator.none`: orada yalın bir `.none` Swift'in nil'idir ve göstergeyi temaya bırakır.

## CarouselOnAFill: Bir dolgunun üstünde
Temanın zemini olmayan bir dolgunun üstünde carousel. Renk verilmedi: dolgu, üstüne ne renkle yazıldığını söyler. Ekrandaki slaydın noktası ve düğmeler o renkte, öteki noktalar onun bir payındadır.

## CarouselGallery: Kendiliğinden dönen galeri
Resim galerisi gibi: `loop` ile slaytlar döner, `autoAdvanceMillis` ile altı saniyede bir kendiliğinden ilerler. `placement: .overlaid` düğmeleri ve noktaları slaydın üstüne, carousel'in kendi dolgusuna koyar (açık temada koyu, koyu temada açık); yer kaplamazlar.

Noktaların yanındaki düğme dönmeyi durdurur ve yeniden başlatır. Bir slaydı tutarken, imleç üstündeyken ve klavyenin odağı içindeyken carousel kendiliğinden bekler.

## CarouselNotes: Farklı yükseklikte slaytlar
Slaytların yüksekliği birbirinden farklı ve carousel'e yükseklik verilmemiş. Carousel ekrandaki slaydın yüksekliğindedir; bir slayttan ötekine geçerken yüksekliği de onunla birlikte, sıçramadan değişir. Altındaki satır bunu gösterir: slaytla birlikte aşağı ve yukarı kayar.

## CarouselOwnColors: Kendi renkleriyle
Kendi renkleriyle: `PantrixCarouselColors` noktaları, noktaların izini, düğmeleri ve slaydın üstündeyken arkalarındaki dolguyu boyar. Burada noktalar markanın değil başarının rengindedir; verilmeyen her renk temanınkidir.
