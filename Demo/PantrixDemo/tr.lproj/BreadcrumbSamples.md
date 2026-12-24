Ekrandaki sayfanın üstündeki sayfaların izi: her biri oraya dönen bir bağlantı, sonuncusu ekrandaki sayfanın kendisi. Bir klasör yolunda, bir belgenin bölümlerinde ya da bir katalogda okuyana nerede olduğunu ve bir üste nasıl çıkacağını söyler. Bu sayfanın başındaki satır da bir `PantrixBreadcrumb`'dır.

İz tek satırdır ve alt satıra geçmez. Satıra sığmadığında kendiliğinden katlanır: ilk sayfadan sonrakiler, gerektiği kadarı, bir düğmenin arkasına geçer ve düğme onları bir menüde açar.

- **Bağlantılar ve ekrandaki sayfa.** Üstteki sayfalar altı çizili birer bağlantıdır; birine basılınca `onSelect`'e anahtarı verilir. Son sayfa ekrandaki sayfadır: yazıdır, basılmaz ve anahtarı hiç verilmez.
- **Kendiliğinden katlanır.** Satır dar geldiğinde iz ilk sayfasını ve son sayfalarını tutar, aradakiler üç noktalı düğmenin açtığı menüye geçer. İlk ve son sayfa düğmenin yanına da sığmıyorsa uzun adlar aynı genişliğe kesilir, kısa ad olduğu gibi kalır.
- **En çok kaç sayfa.** `maxItems` verilirse satır, yeri olsa da o kadardan çok sayfa göstermez. En az iki olmalıdır: iz ilk ve son sayfasını her zaman gösterir.
- **İkonlar.** `PantrixBreadcrumbItem(icon:)` sayfanın adından önce durur; `iconOnly` ile adının yerine geçer ve sayfa, adını VoiceOver'a söyleyen bir bağlantı olur.
- **Yazı ve ölçüler.** `textStyle` adların yazı stilidir, verilmezse temanın `label` stili. `PantrixBreadcrumbStyle` adlarla işaretlerin arasını, işaretin ve ikonun boyunu verir. `minHeight` satırı bir parmağa gereken 44 puntodan alçak kurar. `separator` işaretin ne olduğunu seçer: bir ok başı ya da bir yolun yazıldığı gibi eğik çizgi.
- **Renkler.** `PantrixBreadcrumbColors` bağlantıları, ekrandaki sayfayı ve işaretleri ayrı ayrı boyar. Bir dolgunun üstünde renk verilmeyen izin tamamı, dolgunun üstüne yazılan renktedir.
- **VoiceOver.** Satır "Gezinti yolu" adlı bir gruptur, son sayfa "Geçerli sayfa" değeriyle okunur, aradaki işaretler okunmaz.
- **Sağdan sola.** Sağdan sola okunan dillerde iz sağdan başlar ve ok başları döner; eğik çizgi her dilde aynıdır.
- **Otomasyon.** `tagKey` verilen izin sayfaları ve katlanmış sayfaların düğmesi onun içinde adlandırılır: `Breadcrumb_docs.Item_components`, `Breadcrumb_docs.More_pages`.

## BreadcrumbFolders: Klasörlerde gezinme
En yalın hâli: izin sayfaları (`items`) ve birine basılınca ne olacağı (`onSelect`, onlardan sonraki closure). Hangi sayfada olunduğu ekranın durumudur; iz onu tutmaz, yalnızca basılan sayfanın anahtarını verir.

Üstteki bir klasöre bas: oraya çıkılır ve iz o klasörde biter. "Alt klasöre in" yolu yeniden uzatır. Son sayfa basılmaz: orası zaten bulunulan yerdir.

## BreadcrumbMaxItems: En çok üç sayfa gösteren bir satır
`maxItems: 3`: satır, yeri olsa da üçten çok sayfa göstermez. İlk sayfa ve son ikisi kalır; aradakiler üç noktalı düğmenin arkasındadır.

Düğmeye bas: katlanan klasörler izdeki sırayla bir menüde açılır. Menüden seçilen klasör de satırda basılan gibi `onSelect`'e verilir ve oraya çıkılır. Yol üç sayfaya inince düğme kalkar.

## BreadcrumbIcons: İkonlar: adın önünde ya da adın yerine
`icon` sayfanın adından önce durur ve adın rengindedir. İkon ile ad tek bir bağlantıdır: ikona basmak ada basmaktır, klavye için ikinci bir durak ve VoiceOver için ikinci bir şey değildir.

İlk izde ilk sayfa `iconOnly` ile yalnızca ikonuyla gösterilir: adını VoiceOver'a söyleyen bir bağlantıdır. İkonu olmayan sayfa, `iconOnly` ne derse desin adıyla yazılır.

İkinci izde yalnızca ikonuyla gösterilen iki sayfa katlanmış durumda. Üç noktalı düğmeye bas: menü her sayfanın ikonunun yanına adını da yazar.

## BreadcrumbFoldsByItself: Satıra sığmayan yol kendiliğinden katlanır
`maxItems` verilmedi: iz, kendisine kalan genişliğe göre katlanır. Önce ilk sayfadan sonrakiler, gerektiği kadarı, düğmenin arkasına geçer; iz başladığı ilk sayfayı ve bulunduğu son sayfaları tutar. İlk ve son sayfa düğmenin yanına da sığmıyorsa uzun adlar aynı genişliğe kesilir, kısa ad olduğu gibi kalır.

Aynı yol üç genişlikte: ilki örneğin genişliğinde, ötekiler en çok 480 ve 240 punto genişliğindeki çerçevelerde. 480 puntoluk bir çerçevede aradaki sayfa düğmenin arkasındadır; dar çerçevede son sayfanın adı da kesilir. Dik tutulan bir iPhone'da bir karta 480 punto düşmez: yan çevir ya da bir iPad'de bak.

## BreadcrumbOnAFill: Bir dolgunun üstünde
Temanın zemini olmayan bir dolgunun üstünde iz. Renk verilmedi: dolgu, üstüne ne renkle yazıldığını söyler ve izin tamamı, bağlantılar, ekrandaki sayfa ve işaretler, o renkle yazılır. Temanın bağlantı ve yazı renkleri temanın kendi zeminleri içindir; burada bağlantı, ekrandaki sayfadan altındaki çizgiyle ayrılır.

## BreadcrumbTextStyleAndSizes: Yazı stili ve ölçüler
`textStyle` adların yazı stilidir: verilmeyen iz temanın `label` stiliyle yazılır. `style` ise ölçüleri verir: `itemGap` bir adla yanındaki işaretin ve bir ikonla adının arası, `separatorSize` işaretin ve katlanmış sayfaların düğmesinin, `iconSize` sayfanın kendi ikonunun boyu. Yalnızca verilen alanlar değişir.

Ortadaki iz hiçbir şey verilmemiş hâlidir: 16 puntoluk işaretler ve ikonlar, adlardan 4 punto uzakta. Üstündeki küçük, altındaki büyük yazılmış aynı izdir. Üçünün satırı da en az bir parmağa gereken 44 punto kadar yüksektir.

## BreadcrumbOverATitle: Bir başlığın üstünde, alçak
Bir belge sayfasının başlığının üstündeki iz: bir satır yazı kadar alçak. `minHeight` satırın en az yüksekliğidir; verilmezse bir parmağa gereken 44 puntodur. Daha alçak bir satırda da bir sayfanın üstüne ya da altına dokunmak ona ulaşır: sayfa, düzende yer kaplamayan o 44 puntonun içinde basılır.

## BreadcrumbSlashes: Ok başları yerine eğik çizgiler
Stilde `separator: .slash`: sayfaların arasında ok başı yerine, bir yolun yazıldığı gibi eğik çizgi durur. Çizgi izin yazı stiliyle ve işaretlerin renginde yazılır, bir işaretin yerini (`separatorSize`) alır: iz, ok başlarıyla katlandığı yerde katlanır. VoiceOver onu da okumaz.

Üstteki iz varsayılan ok başlarıyla, alttaki aynı sayfalarla eğik çizgilerle yazılmış.

## BreadcrumbOwnColors: Kendi renkleri, küçük yazı ve küçük işaretlerle
`colors` bağlantıların (`link`), ekrandaki sayfanın (`current`) ve işaretlerin (`separator`) rengini ayrı ayrı alır; verilmeyen temanınki kalır. Burada bağlantılar ve işaretler temanın hiçbir rolünde olmayan, uygulamanın kendi morundadır; ekrandaki sayfa verilmedi ve temanın yazı renginde kaldı.

Yazı `footnote`, işaretler 12 punto ve adlardan 6 punto uzakta: renk, yazı stili ve ölçüler birbirinden bağımsız verilir.
