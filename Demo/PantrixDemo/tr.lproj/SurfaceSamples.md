Bir rengi bir şeklin içine boyayan ve içeriğini o şekle kırpan en yalın kapsayıcı; istenirse 1 puntoluk bir kenarı ve bir gölgesi olur. Bir panel, renkli bir bant, bir slaydın zemini.

Asıl işi içerik rengidir. Kütüphanenin kuralı şudur: bir dolgu, üstüne ne renkle yazıldığını söyler; temanın kendi zeminleri söylemez. Bir rolün dolgusuyla boyanan yüzeyin içindeki `PantrixText` ve `PantrixIcon`, o dolguda okunan rengi kendilerine söylenmeden alır.

- **Dolgu.** `color` yüzeyin rengidir; verilmezse temanın `surface`'ıdır.
- **Bir rolün dolgusunda.** Rolün `color`'ı üstünde içindekiler `onColor` ile, `container`'ı üstünde `onContainer` ile çizilir.
- **Zeminlerde.** Temanın `surface`'ı ve `background`'u üstünde yüzey içerik rengi vermez: her bileşen kendi varsayılanıyla çizilir, yazı `textPrimary`, ikon `onSurface` ile.
- **Temanın bilmediği renkte.** Hiçbir rolde olmayan bir dolguda da yüzey renk vermez; üstünde okunan renk `contentColor` ile verilir.
- **Dolgunun içindeki zemin.** Bir dolgunun üstünde duran zemin renkli yüzey yeniden bir zemindir: dolgunun içindekilere verdiği renk orada biter.
- **Şekil.** `shape` köşeleri belirler, varsayılanı temanın `md` şeklidir. İçerik o şekle kırpılır.
- **Kenar.** `border` bir renk aldığında yüzeyin çevresine 1 puntoluk bir çizgi çizilir.
- **Gölge.** `elevation` yüzeyin altına bir gölge koyar; varsayılanı sıfırdır.
- **İçerik bir yığındadır.** `content` bir `ZStack`'in içindedir: görünümler baştaki üst köşede üst üste durur; `alignment` verilen bir `frame` birini başka bir yere alır. Yüzeyin kendi iç boşluğu yoktur.

## SurfacePlain: En yalın hâli
En az yazılan hâli: içeriğiyle bir `PantrixSurface`. Rengi temanın `surface`'ı, şekli temanın `md` şeklidir; kenarı ve gölgesi yoktur. Yüzey içeriği kadar yer kaplar ve kendi iç boşluğu yoktur: boşluğu içindeki yazı verir.

## SurfaceOnARole: Bir rolün dolgusunda
`color` bir rolün dolgusu olduğunda yüzey, içindekilere o dolguyla eşleşen rengi verir: rolün `color`'ı üstünde `onColor`, `container`'ı üstünde `onContainer`. Satırlardaki ikona ve yazıya renk verilmedi; ikisi de yüzeyin verdiğini alır.

## SurfaceOnGrounds: Zeminlerde ve temanın bilmediği renkte
Temanın kendi zeminlerinde, `surface` ve `background`, yüzey içerik rengi vermez: her bileşen kendi varsayılanıyla çizilir, yazı `textPrimary`, ikon `onSurface` ile.

Hiçbir rolde olmayan bir dolguda da öyledir: tema o rengin üstünde ne okunduğunu bilemez. Üçüncü yüzey uygulamanın kendi moruyla boyandı ve içindekiler yine varsayılanlarıyla çizildi. Dördüncüsüne `contentColor` verildi: üstünde okunan rengi böyle bir dolguda çağıran söyler.

## SurfaceGroundOnAFill: Dolgunun içinde bir zemin
Bir dolgunun üstündeki zemin renkli yüzey yeniden bir zemindir. Dıştaki yüzey içindekilere `onColor` verir; içteki yüzey temanın `surface`'ıdır ve o rengi içeri taşımaz: içindeki yazı yeniden `textPrimary`, ikon `onSurface` ile çizilir. Dolgunun verdiği renk o zeminde okunmazdı.

## SurfaceReadContentColor: İçerik rengini okumak
İçerik rengi bir ortam değeridir, `\.pantrixContentColor`; kendi çizdiğin bir şey de onu okuyabilir. Buradaki nokta bir `Circle`'dır ve rengini oradan alır. Zeminlerde değer nil'dir: nokta orada kendi varsayılanını seçer.

## SurfaceShapes: Şekil ve kırpma
`shape` yüzeyin köşeleridir: temanın şekillerinden biri ya da kendi `PantrixShape`'in, `.rounded(20)` gibi. Kare yüzeyler temanın şekillerinden beşini gösterir; varsayılan `md`'dir.

İçerik yüzeyin şekline kırpılır. En alttaki yüzeyin içindeki bant kenardan kenara bir dikdörtgendir; köşelerini yüzeyin `xl` şekli kesti.

## SurfaceBorder: Kenar
`border` bir renk aldığında yüzeyin çevresine, şeklini izleyen 1 puntoluk bir çizgi çizilir; verilmezse kenar yoktur. Bir panelin kenarı çoğunlukla temanın `divider` rengidir. Kalınlık değişmez: yalnızca rengi verilir.

## SurfaceElevation: Gölge
`elevation` yüzeyin altına, şeklini izleyen bir gölge koyar. Burada temanın yükseklik ölçeğinin beş basamağı var: `theme.elevation`, 0'dan 8 puntoya. Gölge yüzeyin sınırlarının dışına çizilir: çevresinde ona yer gerekir.

## SurfaceBox: İçerik bir yığındadır
`content` bir `ZStack`'in içindedir: görünümler alt alta dizilmez, üst üste durur. Hiçbir şey verilmeyen baştaki üst köşede durur; yüzeyi dolduran bir `frame` onu `alignment`'ıyla başka bir yere koyar. Alt alta dizmek için içine bir `VStack` konur.
