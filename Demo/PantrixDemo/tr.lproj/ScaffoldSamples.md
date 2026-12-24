Bir ekranın düzeni: içeriğin çevresinde bir üst bar, bir alt bar ve bir yan bar, içeriğin üstünde uygulamanın snackbar'ları. Bar'lar, durum çubuğu ve ana ekran göstergesi gibi, içeriğin güvenli alanına girer: kayan içerik altlarından geçer, kaymayan içerik aralarında durur.

Verilen yeri doldurur, çoğunlukla pencereyi: kaydırılan bir kapsayıcının ona verecek yüksekliği yoktur. Bu sayfadaki örnekler bu yüzden yüksekliği verilmiş bir çerçevededir. Uygulamanın kendi kabuğu da gerçek bir kullanımdır: gezinmesi dar pencerede bir alt bar, geniş pencerede bir yan menüdür.

- **Üç bar.** `topBar`, `bottomBar` ve `sideBar`. Yan bar scaffold'un tam yüksekliğinde, başlangıç kenarında durur, sağdan sola düzende sağda; üst ve alt bar kalan genişliğe yayılır.
- **İçeriğin yeri.** İçerik bar'ların altına kadar uzanır ve bar'ların ondan aldığı yer güvenli alandır: bir `ScrollView` ya da `List` üst bar'ın altında başlar, ikisinin de altından kayar ve alt bar'ın üstünde biter. Elle hiçbir boşluk verilmez. Scaffold'un içindeki bir `NavigationStack`'in sayfalarına da bu yer verilir.
- **Pencerenin güvenli alanı.** Scaffold onu kendisi okur. Bir bar'ın dolgusu durum çubuğunun, ana ekran göstergesinin ya da kenarında ne varsa onun arkasına uzanır, içindekiler güvenli alanda kalır.
- **Klavye.** Klavye alt bar'ın üstüne gelir ve içerik ikisinden hangisi yüksekse orada biter. Metin alanı olan bir ekran bunun için bir şey eklemez.
- **Odak.** Bir bar'ın altından kayan listede odağı alan öğe güvenli alanın içine getirilir ve bar'lar o alana girer: odak bar'ların arasında kalır.
- **Uyarlanabilir gezinme.** `navigation` alan ikinci kurucu, gezinmeyi scaffold'un kendi genişliğine göre taşır: 600 puntodan darken alt kenarda, o genişlikten itibaren başlangıç kenarında. Eşik `PantrixScaffoldStyle` ile değişir.
- **Masadaki katlanır cihaz.** Yarı açık ve katı yatay duran bir cihazda gezinme, genişlik ne olursa olsun altta kalır.
- **Sistemin dikey bar'ı.** iPhone Duo'nun dış ekranında sistem, bir kenar boyunca dik duran bar'lar için bir sütun ayırır; tepesinde durum çubuğu durur. O sütuna uzanan scaffold gezinmeyi sütunun dibine koyar (`PantrixScaffoldNavigationPlacement.verticalBar`): orada dik duran bir `PantrixNavigationBar` çizilir. İçindeki bir `PantrixTopBar` da geri düğmesini ve eylemlerini sütunun tepesine, durum çubuğunun altına verir; başlığı yerinde kalır. Bunu yalnızca dik duran ve katı olmayan bir pencerede yapar: iç ekranda ve yatayda sütunda durum çubuğu yalnız kalır, gezinme ve düğmeler her zamanki yerindedir. İç içe iki scaffold'dan sütunu dıştaki tutar.
- **Snackbar'lar.** `snackbars` verilen scaffold onları içeriğin üstünde, bar'ların arasında gösterir ve içindeki her şeye ortamdaki `pantrixSnackbars` ile verir.
- **Renk.** `containerColor` her şeyin arkasına, durum çubuğunun ve ana ekran göstergesinin de arkasına çizilir. Temanın zeminlerinde scaffold içerik rengi vermez; bir rolün dolgusunda o dolguyla eşleşen rengi verir.
- **Sıra.** VoiceOver yan bar'dan üst bar'a, dikey bar'daki düğmelere, içeriğe, alt bar'a ve snackbar'lara doğru gezer. Bar'lar ve snackbar'lar içeriğin üstüne çizilir.

## ScaffoldTopBar: Üst bar ve içeriğin yeri
Bir üst bar ve altında kayan bir liste. İçerik scaffold'un tamamını doldurur, bar'ın altını da; bar içeriğin güvenli alanına girer: ilk satır bar'ın altında başlar ve liste kaydıkça bar'ın altından geçer. Bunun için hiçbir şey yazılmaz. Liste başından ayrılınca bar alt kenarına bir çizgi çeker (`scrolled`).

Scaffold sayfanın içinde olduğu için yüksekliği verildi; bir ekranda yazılmaz.

## ScaffoldBottomBar: Alt bar
`bottomBar` içeriğin altında, kalan genişliğe yayılır: burada üç hedefli bir `PantrixNavigationBar`. Hangi hedefte olunduğu ekranın durumudur; bar'a onun bağı verilir ve bar basılanı oraya yazar.

İçerik iki bar'dan da güvenli alanıyla kaçınır: üstte üst bar'ın, altta alt bar'ın yüksekliği kadardır. Ortadaki satır, içerikteki bir `GeometryReader`'ın okuduğu değerleri yazar.

## ScaffoldFocusBetweenTheBars: Bar'ın altından kayan listede odak
İçerik bar'ların altından kayarken klavyeyle odaklanan öğe bar'ın arkasında kalmaz. `ScrollView` odağı alan öğeyi güvenli alanının içine getirir ve bar'lar o alana girer: bar'lardan ne liste söz eder ne de satırları.

İlk satırın üstündeki ve son satırın altındaki boşluk bir odak halkasının yeridir (`theme.platform.focusRingReach`); o olmasa halka bar'ın altına uzanırdı.

Bir klavye bağlıyken ve Tam Klavye Erişimi açıkken Tab'a basarak aşağı, Shift ile Tab'a basarak yukarı gez: her düğme halkasıyla birlikte iki bar'ın arasında görünür.

## ScaffoldSideBar: Yan bar
`sideBar` scaffold'un tam yüksekliğinde, başlangıç kenarında durur: burada bir `PantrixNavigationRail`. Üst bar onun yanında kalan genişliğe yayılır, üstüne uzanmaz. Sağdan sola düzende yan bar sağdadır.

VoiceOver önce yan bar'a, sonra üst bar'a, sonra içeriğe gelir.

## ScaffoldAdaptiveNavigation: Genişlikle yer değiştiren gezinme
`navigation` alan `PantrixScaffold` gezinmenin yerini kendisi seçer ve gezinmeye söyler (`placement`): 600 puntodan darken alt kenarda, o genişlikten itibaren başlangıç kenarında. Gezinme aynı hedefleri altta bir navigation bar, başlangıç kenarında bir ray olarak çizer.

Genişlik pencerenin değil scaffold'un kendi genişliğidir: bir kutudaki scaffold kutunun genişliğine bakar. Kutu 600 puntodan darsa gezinme altta, değilse başlangıç kenarındadır. "Dar"ı seç: kutu 360 punto olur ve gezinme alta iner. Dar bir pencerede kutu iki seçimde de 600 puntoya ulaşmaz ve gezinme altta kalır.

Gezinme yer değiştirirken içerik aynı görünüm olarak kalır ve durumunu korur: sayaca bas, sonra genişliği değiştir; sayı yerindedir.

## ScaffoldOwnThreshold: Gezinmenin taşındığı genişlik
Gezinmenin başlangıç kenarına geçtiği genişlik scaffold'un stilindedir: `PantrixScaffoldStyle.sideNavigationMinWidth`, tema başkasını vermedikçe 600 punto. Bu scaffold'a `style` ile 280 verildi: kutu 280 punto ya da daha genişse gezinme başlangıç kenarındadır, 600'den dar bir pencerede de.

## ScaffoldVerticalBar: Sistemin dikey bar'ında
iPhone Duo'nun dış ekranında, iOS 27.1'den itibaren, sistem bir kenar boyunca dik duran bar'lar için bir sütun ayırır: tepesinde durum çubuğu, altında uygulamanın bar'ları. "Kapak"ı seç: soluk şerit durum çubuğunun yeridir. Scaffold o sütuna uzandığı için gezinmeyi sütunun dibine koyar ve ona `.verticalBar` der; burada dik duran bir `PantrixNavigationBar` çizilir. İçerikteki `PantrixTopBar` geri düğmesini ve iki eylemini sütunun tepesine, durum çubuğunun altına verir, başlığı yerinde kalır. Uygulamanın kendi kabuğu da Duo'nun dış ekranında böyle durur.

Dik bar'da hedefler yalnızca ikonlarıyladır, UIKit'in o sütundaki sekmeleri gibi: bir ikona uzun bas ya da imleci üstünde beklet, adı bir tooltip'te görünür. "Etiketler"i aç: adları ikonların altında da yazar (`labels`). Öteki pencerelerde sütun yoktur: gezinme genişliğe göre altta ya da başlangıç kenarındadır, düğmeler üst bar'dadır. Duo'nun iç ekranında ve yatayda sistem sütunu yine ayırır, ama scaffold onu durum çubuğuna bırakır; gezinme ve düğmeler sütunun dışında kalır.

Scaffold'un yüksekliği dış ekranınki kadardır, 678 punto; sütundaki yer pencereye göre ölçülür ve scaffold pencerenin tepesinden başlar.

## ScaffoldSnackbars: Snackbar'lar
`snackbars` verilen scaffold onları içeriğin üstünde ve güvenli alanının içinde gösterir: bar'ların arasında. Aynı durumu içindeki her şeye ortamdaki `pantrixSnackbars` ile verir; bir ekran snackbar göstermek için durumu parametreyle almaz. Buradaki düğme scaffold'un içinde ayrı bir görünümdür ve durumu oradan okur.

"Arşivle"ye bas: snackbar uygulamanın penceresinde değil, bu kutudaki scaffold'un içinde belirir. `PantrixSnackbarStyle`'ın `placement`'ı başka bir yere koymadıkça üstte, ortadadır. `snackbars` verilmeyen scaffold çevresindeki düzenin `pantrixSnackbars`'ını korur: öteki örneklerdeki kutular uygulamanınkini görür.

## ScaffoldInsets: Pencerenin güvenli alanı
Bir pencerede güvenli alan için hiçbir şey yazılmaz: scaffold durum çubuğunun ve ana ekran göstergesinin yerini kendisi okur. Bu kutuda ikisi de olmadığı için `.safeAreaPadding` ile iki pay elle verildi: üstte 28, altta 20 punto; yerlerinde birer yazı duruyor.

Üst bar'ın ve alt bar'ın dolgusu kenarındaki payın arkasına uzanır, başlık ve hedefler payın dışında kalır. İçeriğin güvenli alanı da buna göre büyür: ortadaki satırdaki değerler bar'ın yüksekliği ile payın toplamıdır.

## ScaffoldColors: Zemin ve içerik rengi
`containerColor` scaffold'un zeminidir; varsayılanı temanın `background`'udur. Temanın zeminlerinde scaffold içerik rengi vermez: her bileşen kendi varsayılanıyla çizilir. Üstteki scaffold bir rolün dolgusuyla boyandı ve içindeki yazıya o dolguyla eşleşen rengi kendisi verdi.

Alttakinin rengi temada yok, uygulamanın kendi moru: üstünde ne okunacağını tema bilemez, `contentColor` ile verilir.
