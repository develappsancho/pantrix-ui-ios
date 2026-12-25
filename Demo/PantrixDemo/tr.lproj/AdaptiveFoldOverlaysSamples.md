Katmanlar katlanan bir iPhone'da: dialog, sheet, popover, menü, komut paleti ve snackbar kat yerinin bir yarısında kalır, hiçbiri kat yerinin üstüne düşmez.

Kurallar katmanların ortak kodundadır; bileşenlere bunun için bir parametre gerekmez. Kat yeri pencereyi ikiye ayırdığı sürece geçerlidir, katlanan bir iPhone yarı açık tutulurken olduğu gibi; düz açılmış olanı tek parça bir ekrandır.

- **Dialog.** Açıldığı yarının, yani son basılan yerin yarısının ortasındadır. Henüz hiçbir yere basılmadıysa kitapta yazının başladığı yarıda, masada alt yarıdadır: eller orada.
- **Sheet'ler.** Masada alttan sheet alt yarıyı alır, tam ekran sheet alt yarının tamamını. Kitapta alttan sheet açıldığı yarıda, o yarının genişliğindedir; sondaki yan sheet tam son yarıdır: kat yerinin şeridinden pencerenin kenarına.
- **Bağlı katmanlar.** Popover, menü, tooltip ve select'in listesi bağlandığı denetimin yarısında kalır. Oraya sığmayan popover ya da menü önce öbür yana geçer, sonra kayar, en son küçülüp kaydırılır.
- **Komut paleti.** Kitapta dialog gibi açıldığı yarıdadır; masada üst yarıdadır, yüksekliği o yarıyla sınırlı.
- **Snackbar.** Kitapta snackbar bir yarıda kalır: son köşedeki son yarıda, ötekiler başlangıç yarısında. Bir snackbar 600 punto genişliğinde olabilir: köşede de kat yerini aşardı.
- **Çerçevede açılan katmanlar.** Bu sayfadaki "Kitap" ve "Masa" kartın içinde çizilen bir pencere çerçevesidir (`PantrixWindowFrame`): içinde açılan katman çerçeveyi kendi penceresi sayar. Scrim çerçeveyi örter, sheet çerçevenin kenarından gelir, kat yeri çerçevenin kat yeridir; küçültülmüş bir çerçevede katman da küçülür.
- **Örten menteşe.** Bir kat yeri altındaki ekran şeridini örtüyorsa `keepClearOfFolds()` görünümü o şeritten uzak tutar: görünüm kat yerinin geniş yanında durur, öbür yanı boş kalır.
- **Kendi katmanın.** Ortamdaki `pantrixOverlayWindow` bir katmana penceresini, kat yerlerini ve nereden açıldığını söyler: kendi katmanını gösteren bir uygulama onu aynı kurallara göre yerleştirir.

## AdaptiveFoldOverlaysDialog: Açıldığı yarıda dialog
İki köşede birer düğme aynı dialog'u açar. "Kitap"ta soldaki düğme dialog'u sol yarıda, sağdaki sağ yarıda açar; "Masa"da üstteki üst yarıda, alttaki alt yarıda. Düz bir pencerede dialog her zaman ortadadır.

"Kitap"ta ve "Masa"da örnek pencere kadar uzundur: kat yeri içinden geçer ve dialog pencerenin bir yarısında açılır.

## AdaptiveFoldOverlaysAnchored: Kat yerinin yanında popover ve menü
Kat yerinin hemen önündeki bir düğmenin popover'ı düğmenin sonrasına açılmak ister (`side: .end`); "Kitap"ta orası kat yerinin öbür yanı olduğu için düğmenin öncesine açılır. Kat yerinin hemen üstündeki bir düğmenin menüsü altına açılmak ister; "Masa"da altı kat yerinin öbür yanı olduğu için üstüne açılır.

## AdaptiveFoldOverlaysSheets: Kat yerinde sheet'ler
Üç düğme üç sheet açar. "Masa"da alttan sheet de tam ekran sheet de kat yerinin altında kalır; yan sheet de. "Kitap"ta alttan sheet'ler düğmelerin yarısında, o yarının genişliğinde açılır; yan sheet tam sağ yarıdır.

## AdaptiveFoldOverlaysPalette: Komut paleti ve snackbar
Komut paleti "Masa"da kat yerinin üstünde açılır, yüksekliği üst yarıyla sınırlıdır: liste uzunsa kayar. "Kaydet" bir snackbar gösterir; snackbar burada alt kenarın ortasındadır (`placement: .bottomCenter`) ve "Kitap"ta sol yarının ortasına geçer.

## AdaptiveFoldOverlaysOwn: Kat yerinde kendi katmanın
Kendi katmanını gösteren bir uygulama, Pantrix'in katmanlarının yerleştiği bilgiyi ortamdaki `pantrixOverlayWindow`'dan alır: katmanın penceresi (burada kartın çerçevesi), kat yerleri ve nereden açıldığı. İki köşedeki düğmelerden birine bas: ortadaki yazı son basılanın kat yerinin hangi yanında olduğunu, kendi katmanının hangi yarıda açılacağını söyler. "Kitap"ta sol ve sağ, "Masa"da üst ve alt; düz bir pencerede kat yeri yoktur.

`openedFrom()` ile kat yerlerinin yerleri aynı koordinatlardadır: uygulamanın penceresinin, yani SwiftUI'ın `global` uzayının. İkisi doğrudan karşılaştırılır.

## AdaptiveFoldOverlaysKeepClear: İki ekranın arasındaki menteşede keepClearOfFolds
Yan yana iki ekrana yayılan bir pencere: ekranların arasında, altındakini örten bir menteşe. Sipariş kartı pencerenin genişliğinin üçte ikisidir ve menteşenin üstünden geçer. `keepClearOfFolds()` açıkken kart sol ekranda kalır, menteşenin öbür yanı boştur; kapalıyken yazının bir kısmı menteşenin altında kalır.
