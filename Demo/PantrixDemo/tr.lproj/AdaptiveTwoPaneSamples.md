İki paneli bir arada yan yana ya da alt alta dizen `PantrixTwoPane`, ve bir düzenin kaç panel göstereceğini, katlanan bir iPhone'un kat yerinin nerede olduğunu söyleyen yardımcılar.

Geniş bir pencerede yan yana duran çoğu zaman iki şeydir: bir liste ve seçileni, bir belge ve özellikleri, bir video ve kontrolleri. `PantrixTwoPane` ikisini aynı yere dizer: birinciye söylenen payı ya da genişliği verir, aralarına düzenin sütun arasını koyar. Katlanan bir iPhone'da kat yeri yeri ikiye ayırıyorsa paneller tam orada buluşur: biri kat yerinin bir yanında, öteki öbür yanında; hiçbir şey kat yerinin üstüne düşmez.

- **Yan yana ya da alt alta.** `orientation: .sideBySide` birinci paneli başa, ikinciyi sona koyar; `.stacked` birinciyi üste, ikinciyi alta.
- **Pay ya da sabit boyut.** `firstSize: .fraction(0.4)` birinciye yerin %40'ını, `.fixed(320)` 320 punto verir; ikinci geri kalanı alır. Aradaki boşluk `gap`'tir, verilmezse `theme.layout(for: window)`'un sütun arası.
- **Sürüklenen ayırıcı.** Bir bağ verilince, `firstSize: $size`, aradaki boşlukta bir tutamak durur: parmak, işaretçi ve klavye birinci paneli onunla büyütür ve küçültür. Boyut bağa hangi türdeyse o türle yazılır, pay pay olarak. Tutamağın çubuğu `PantrixPaneHandleColors` ile kendi renklerini alır.
- **Kenarlara taşan şerit.** Parmak tutamağı 44 puntoluk bir şeritten tutar. Aradaki boşluk daha darsa şerit panellerin kenarına taşar ve orada tutamağı yalnızca onun yönündeki bir sürükleme oynatır: basış da kaydırma da panelindir.
- **Her panel bir pencere.** Bir panelin içindekiler o panelin boyutunu pencere olarak okur: ortamdaki `\.pantrixWindow`. Duruş pencereninki olarak kalır; bir kitabın yarısında `paneCount()` bu yüzden yine iki der.
- **Kat yerinde buluşur.** Kitap gibi tutulan bir iPhone'da dikey kat yeri yan yana iki paneli, masaya konunca yatay kat yeri alt alta iki paneli ayırır. O zaman pay da boşluk da geçmez: bölünme kat yerindedir, aradaki boşluk sistemin kat yerinin çevresinde boş istediği şerittir, `PantrixWindowFold.clearance`: kat yerinin iki yanında 20 punto.
- **Okuma yönü.** Sağdan sola okunan bir dilde yan yana iki panelin birincisi sağdadır. Kat yeri ekranda olduğu yerde kalır; birinci panel onun baş tarafındadır.
- **Kaç panel.** `window.paneCount()` pencerenin kaç panele yer verdiğini söyler: `compact` ve `medium` bir, `expanded`'dan itibaren iki, üçüncüsü olan bir düzen için `large`'dan itibaren üç, `paneCount(maxPanes: 3)`. Kitap gibi tutulan bir iPhone'da her genişlikte en az ikidir. `PantrixTwoPane` hep ikisini çizer; birini ne zaman göstereceğine düzen karar verir.
- **Kendi düzenin.** `PantrixFoldsReader { folds in … }` içeriğini kesen kat yerlerini içeriğin kendi köşesinden ölçülmüş olarak verir: kat yerine göre dizilen kendi düzenini yazan onu bunlarla çizer.
- **Önizleme ve test.** `PantrixWindowFrame` bir kutuyu kendi başına bir pencere yapar: içindekilere verilen pencereyi söyler, kat yerini o kutunun köşesinden ölçer. Bu sayfadaki kartların "Kitap" ve "Masa" pencereleri böyle çizilir.
- **Nereden okunur.** Kat yeri iOS 27.1'den itibaren sistemden okunur. Daha eski bir iOS'ta ve katlanmayan bir cihazda pencere düzdür; paneller payla bölünür.

## AdaptiveTwoPaneInbox: Liste ve açılan, yan yana
Bir gelen kutusu ve açılan ileti, yan yana: liste 300 punto, ileti geri kalanı. Bir iletiye bas: yanındaki panel onu gösterir.

Karttaki pencere seçicisinden "Kitap"ı seç: kat yeri ortadadır ve paneller tam orada ayrılır. Liste artık 300 punto değil, kat yerine kadardır; aradaki boşluk kat yerinin iki yanındaki 20'şer puntoluk şerittir. Örneğin üstündeki soluk şerit ve çizgi kat yerinin yeridir. Öteki pencerelerde liste 300 puntodur ve aralarında düzenin sütun arası durur. "Dar"da iletiye yer kalmaz: bir sonraki örnek orada tek panel gösterir.

## AdaptiveTwoPaneCount: Bir panel ya da iki: paneCount
Kaç panel gösterileceğini pencere söyler: `window.paneCount()`. İki panele yer varsa liste ve ileti yan yana durur. Yoksa biri görünür: önce liste, bir iletiye basınca ileti, "Gelen kutusu" düğmesiyle yine liste.

Panel sayısı değişince liste başka bir yerde kurulur ve baştan başlar. Kaydırıldığı yer yine kaybolmaz: listenin en üstündeki satırı liste değil örnek tutar ve listenin `scrollPosition(id:anchor:)`'ına verir. Karttaki pencere seçicisinden "Dar"ı seç, listeyi kaydır, bir iletiyi aç, sonra "Geniş"i seç: açılan ileti de listenin yeri de kalır.

"Dar", "Orta" ve "Kapak" bir panel, "Kısa", "Geniş" ve "Kitap" iki panel yazar. "Kitap"ın 951 puntosu zaten `expanded`'dır; kitap gibi tutulan daha dar bir pencere de iki panel alır. "Masa"da kat yeri yataydır ve yan yana iki paneli ayırmaz: 669 puntoluk pencere `medium`'dur ve tek panel gösterir.

## AdaptiveTwoPaneTabletop: Masada: üstte video, altta kontroller
Masaya konan, katlanan bir iPhone için: üstte bakılan, altta kontroller. `orientation: .stacked` birinci paneli üste koyar; burada üstteki yerin %60'ını alır.

Karttaki pencere seçicisinden "Masa"yı seç: pencere 669 × 951 puntodur ve kat yeri ortasında yatay durur. Düzen masa duruşunda pencerenin bütün yüksekliğini alır, `window.byPosture(flat: 360, tabletop: window.size.height)`, ve paneller tam kat yerinde ayrılır: video üst yarıda, kontroller alt yarıda. Öteki pencerelerde düzen 360 punto yüksekliğindedir ve payla bölünür. "Kitap"ta kat yeri dikeydir, alt alta iki paneli ayırmaz: pay geçer.

## AdaptiveTwoPaneSizes: Pay, sabit boyut, yön ve okuma yönü
Panellerin ölçüsü ve yönü. Seçicilerle birincinin payını, panellerin yönünü ve okuma yönünü değiştir: her panel kendi boyutunu yazar.

- **Pay.** `.fraction(0.3)` birinciye, aradaki boşluk düşüldükten sonra kalan yerin %30'unu verir.
- **Sabit.** `.fixed(200)` birinciye 200 punto verir; yer bundan darsa birinci bütün yeri alır.
- **Alt alta.** `.stacked`'da pay ve sabit boyut yüksekliğe uygulanır.
- **Sağdan sola.** Yan yana iki panelde birinci sağa geçer; alt alta ikisi yerinde kalır. Uygulama okuma yönünü dilinden alır; burada `.environment(\.layoutDirection, .rightToLeft)` ile yalnızca bu iki panele verildi.

## AdaptiveTwoPaneHandle: Sürüklenen ayırıcı: üstte metin, altta ağaç
Metin üstte, ağaç altta, aralarında bir tutamak. Tutamağı sürükle ya da Tam Klavye Erişimi'nde ona Tab'la gelip yukarı ve aşağı oklarına bas: üstteki panel uzar ya da kısalır, her panel kendi boyutunu yazar. Home ve End üstteki paneli en kısa ve en uzun hâline götürür; hiçbir panel 120 puntodan kısa yapılmaz.

Tutamak bağla birlikte gelir, `firstSize: $size`. Pay oraya pay olarak yazılır ve paneller ancak o zaman yer değiştirir: boyutu tutan uygulamadır. VoiceOver tutamağı "Bölme boyutu" adıyla ve üstteki panelin yerdeki payıyla okur; üstünde yukarı ya da aşağı kaydırmak payı değiştirir. Bir kat yeri yeri ikiye ayırıyorsa tutamak yoktur: panelleri kat yeri dizer.

Çubuk burada `PantrixPaneHandleColors` ile kendi renklerindedir: dururken güçlü kenar çizgisinin, işaretçi üstüne gelince ve sürüklenirken birincil rengin. Verilmeyen renk, odaktaki gibi, temanınkidir.

## AdaptiveTwoPaneFoldsInNode: Kendi düzenin: PantrixFoldsReader
Kat yerine göre dizilen kendi düzenini yazmak için: `PantrixFoldsReader` içeriğine, onu kesen kat yerlerini punto olarak ve içeriğin kendi köşesinden ölçülmüş verir. İçerik yer değiştirdikçe, pencere değiştikçe ve iPhone katlandıkça içeriğe yeniden söylenir. İçeriği kesmeyen bir kat yeri aralarında yoktur.

Buradaki araç çubuğu düğmelerini ortaya dizer. Dikey bir kat yeri onu kesiyorsa düğmelerin yarısı kat yerinin önüne, yarısı arkasına geçer: hiçbir düğme kat yerine düşmez. Karttaki pencere seçicisinden "Kitap"ı seç: düğmeler kat yerinin iki yanına ayrılır ve alttaki satır boş bırakılan şeridin çubuktaki yerini yazar.

## AdaptiveTwoPaneWindowFrame: Önizlemede katlanan bir pencere
Bir önizlemede ya da bir testte katlanan bir pencere: `PantrixWindowFrame` bir kutuyu kendi başına pencere yapar. İçindekiler `@Environment(\.pantrixWindow)` ile ona verilen pencereyi okur, kat yerini de kutunun köşesinden ölçer. Burada 280 × 160 puntoluk, ortasında kitap gibi yarı açık bir kat yeri olan bir pencere kuruldu: içindeki iki panel tam kat yerinde ayrılır ve dar pencere kitap duruşunda iki panel yazar.

Kat yerinin yeri puntoyladır. `PantrixWindowFold`'un `bounds`'u kat yerinin kendisidir; burada kalınlığı olmayan bir çizgi. `clearance` dokunulanların boş bıraktığı şerittir; verilmezse `bounds`'tur. Bu pencerede şerit iki yanda 12 puntodur.
