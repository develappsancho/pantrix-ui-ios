Uygulamanın üst düzey hedefleri, ekranın alt kenarında: üç ile beş hedef, biri uygulamanın o an bulunduğu yer. Telefonun ve dar pencerenin gezinmesidir. Bu uygulamanın kendi gezinmesi de 600 puntodan dar bir pencerede bir `PantrixNavigationBar`'dır.

Burada bar'lar sayfanın içinde, kenarlı bir çerçevede durur. Gerçek bir ekranda bar `PantrixScaffold`'un gezinmesidir: scaffold onu alta koyar ve dolgusu ana ekran çizgisinin arkasına uzanır.

- **Durum ekranındır.** Bar'a bulunulan hedefin anahtarına bir bağ verilir (`selected`); basılan hedefin anahtarını oraya yazar. Bulunulan hedefe yeniden basmak anahtarını bir kez daha yazar: uygulama o hedefi genellikle başına döndürür. nil olabilen bir bağda nil varken hiçbir hedef işaretlenmez.
- **Hap ya da yalnızca renk.** Bulunulan hedef ikonunun arkasındaki bir hapla işaretlenir; `PantrixNavigationBarStyle`'ın `indicator`'ı `PantrixNavigationIndicator.none` ise yalnızca rengiyle.
- **Rozet.** `PantrixItemBadge` hedefin ikonuna bir sayı ya da bir nokta koyar. Rozetin üstü ikonun üstüyle aynı hizadadır: bar'ın dışına taşmaz. Sayı bir rozetinki gibi sınırlanır: "99+".
- **Seçiliyken başka ikon.** `PantrixNavigationItem(selectedIcon:)` uygulama o hedefteyken `icon`'un yerine çizilir.
- **Basılamayan hedef.** `enabled: false` hedefi temanın devre dışı yazı rengiyle çizer; hedef basış almaz.
- **Boyut.** 64 punto yüksekliğinde, üstünde ince bir çizgi; 56×28 puntoluk hap, 20 puntoluk ikon ve `footnote` ile yazılan etiket. Ölçüleri `style`, etiketin yazısını `labelStyle` değiştirir.
- **Renkler.** `PantrixNavigationColors` dolguyu, üstündeki yazıyı, hapı, hapın üstündeki ikonu ve hap yokken işaretleyen rengi ayrı ayrı alır. `PantrixNavigationRail` aynı renkleri ve aynı hedef listesini alır.
- **Güvenli alan.** Hedefler güvenli alanın içinde kalır, dolgu onun arkasına uzanır: ana ekran çizgisi için bar'a verilecek bir şey yoktur.
- **Dik duran bar.** `orientation: .vertical` hedefleri alt alta, bar'ın dolgusundan bir kapsülde dizer: iPhone Duo'nun dış ekranında sistemin dikey bar'ındaki sekmeler gibi. `PantrixScaffold` orada, o sütunda ona bir yer tutar.
- **Etiketler.** `labels` hangi hedefin adını yazdığını söyler: yatay bar'da hepsi (`.always`), dik bar'da hiçbiri (`.never`). `.selected` yalnızca bulunulan hedefin adını yazar; ötekiler ikonlarıyla durur, hiçbir hedefin yeri değişmez.
- **Etiketsiz hedef.** Adını VoiceOver söyler; işaretçi üstünde beklerken ve uzun basınca da bir tooltip'te görünür: yatay bar'da hedefin üstünde, dik bar'da başında.
- **Klavye.** Tam Klavye Erişimi'nde her hedef ayrı bir duraktır. Odak hedeften hedefe geçer ve bir şey seçmez; seçen boşluk tuşudur.
- **VoiceOver.** Bar bir sekme çubuğudur; içindeki bir hedef adıyla, rozetinin söylediğiyle ve seçili olup olmadığıyla okunur: "Gelen kutusu, 3 okunmamış".
- **Otomasyon.** `tagKey` verilen bar'ın hedefleri onun içinde adlandırılır: `NavigationBar_main.Item_inbox`.

## NavigationBarThreeDestinations: Üç hedef
En yalın hâli: hedeflerin listesi (`items`) ve bulunulan hedefin anahtarına bir bağ (`selected`); bar basılan hedefin anahtarını oraya yazar. Bar kendisi bir şey saklamaz; nerede olunduğunu ekran tutar. Hedefler bar'ın genişliğini paylaşır.

Bir hedefe bas, sonra aynı hedefe yeniden bas: anahtarı bir kez daha yazılır ve buradaki bağ bunu sayar. Sayıyı üstteki satır gösterir; gerçek bir uygulama o hedefi başına döndürür.

## NavigationBarBadge: Üç hedef, birinde sayı
Posta uygulamasının üç hedefi. "Gelen kutusu"ndaki rozet okunmamışları sayar: `PantrixItemBadge(accessibilityLabel:count:)`. Hedef açılınca sayı sıfırlanır ve rozet kalkar: sayacak bir şey kalmadığında `badge` nil verilir. "Yıldızlı"nın `selectedIcon`'u vardır: seçiliyken yıldızın yerine o çizilir. Bir uygulama oraya ikonun dolu hâlini verir: burada `.starFilled`.

Rozetin `accessibilityLabel`'ı zorunludur ve hedefin adından sonra okunur: "Gelen kutusu, 3 okunmamış". Tek başına bir sayı neyi saydığını söylemez; nil vermek, adın bunu zaten söylediği yerde verilen bir karardır.

## NavigationBarPill: Hap ile: beş hedef, biri basılamaz
Beş hedef: bir bar'ın taşıdığı en çok hedef. Bulunulan hedef ikonunun arkasındaki hapla işaretlenir (`.pill`): hazır stil budur, burada açıkça yazıldı. Basış ve odak halkası da hapın yerinde çizilir, hedefin tamamında değil.

"Klasörler"deki rozet bir noktadır (`count` verilmedi); "Profil"deki 128, yazılan en büyük sayıyı aşar ve "99+" olur. "Takvim" basılamaz: `enabled: false`.

## NavigationBarTint: Yalnızca renk ile
Aynı bar, `PantrixNavigationIndicator.none` ile: hap çizilmez, bulunulan hedefin ikonu ve etiketi temanın `primary` rengindedir, ötekiler ikincil yazı renginde. iOS'un kendi sekme çubuğu iOS 18'e kadar hedefini böyle işaretliyordu; hazır stil bunu seçmez, isteyen stil verir.

Ad, tipiyle birlikte yazılır: bir stilin alanları boş bırakılabilir ve oradaki yalın bir `.none` Swift'in nil'idir, hiçbir şeyi değiştirmez.

## NavigationBarStyles: Stil: başka ölçüler ve etiket yazısı
`style` bar'ın ölçülerini değiştirir, `labelStyle` etiketlerin yazı stilini. Hazır bar 64 punto yüksekliğindedir. Bir stil, hapı daha büyük ve daha yüksek bir bar da isteyebilir, iOS'un kendi sekme çubuğunun iOS 18'e kadar olduğu kadar alçak bir bar da: 49 punto, hapsız.

Üstteki bar 80 punto, hapı 64×32 punto, ikonu 24 punto. Alttaki 49 punto, hapsız, etiketleri `caption` ile yazılı ve ikonla etiketin arası daha dar (`labelGap: 2`). Yalnızca verilen alanlar değişir. Bir hedef hiçbir zaman bir parmağa gereken 44 puntodan alçak olmaz.

## NavigationBarRoleColors: Bulunulan hedef bir rolün renginde
Yalnızca bulunulan hedefin rengi değişti, gerisi temanın. `selectedContainer` hapı boyar; temanın bir rolünün rengi verildiğinde üstündeki ikonun rengi de o rolden gelir, `selectedContent` ayrıca verilmedikçe. `selectedTint` hap çizilmeyen stilde hedefi işaretleyen renktir.

İkisinin de kendi yeri vardır: biri verilince ötekinin çizildiği yerde bir şey değişmez. Aynı `colors` haplı ve hapsız iki bar'a verildi.

## NavigationBarOwnColors: Kendi renkleriyle
Temada olmayan bir renkte bar: uygulamanın kendi moru. Tema bu dolgunun üstünde neyin okunduğunu bilemez; dolguyla (`container`) birlikte üstündeki renk de (`content`) verilir. Öteki hedefler o renkle yazılır, basılamayan hedef onun bir payıyla, üstteki çizgi de ondan çıkar.

Hap ve üstündeki ikon ayrıca verildi (`selectedContainer`, `selectedContent`). Hap çizmeyen bir stilde bunlar kullanılmaz: bulunulan hedef bar'ın yazı rengindedir, ötekiler onun bir payında.

## NavigationBarInsets: Ana ekran çizgisinin arkasında
Bar hedeflerini güvenli alanın içinde tutar, dolgusu ise sistemin alt kenarda aldığı yerin arkasına uzanır. Gerçek bir ekranda bar `PantrixScaffold`'un `navigation`'ı ya da `bottomBar`'ıdır ve ana ekran çizgisi dolgusunun üstünde durur. Bu uygulamanın kendi bar'ı da böyle durur.

Burada scaffold yok: onun yerine `.safeAreaPadding(.bottom, 24)` 24 punto yer alır, içindeki çizgi de ana ekran çizgisinin yerini tutar. Hedefler çizginin üstünde kalır, bar'ın dolgusu altına kadar iner.

## NavigationBarUpright: Dik duran bar
Bar dik durur: hedefler alt alta, bar'ın dolgusundan bir kapsülde ve kapsülün çevresinde ince bir çizgiyle. iPhone Duo'nun dış ekranında sistem böyle bar'lar için bir sütun ayırır; `PantrixScaffold` gezinmeyi o sütuna koyar ve ona `PantrixScaffoldNavigationPlacement.verticalBar` der ("Scaffold" sayfasında bir örneği var).

İlki yalnızca ikonlarıyladır, UIKit'in o sütundaki sekmeleri gibi: işaretçiyle bir hedefin üstünde bekle ya da uzun bas, adı başındaki tooltip'te görünür; VoiceOver da adını söyler. İkincisi `labels: .always` ile adlarını da yazar ve en uzun adı kadar geniştir. İkisi aynı durumu paylaşır: birinde bir hedefe basınca öteki de o hedefi işaretler.

## NavigationBarSelectedLabel: Yalnızca bulunulan hedefin adı
`labels: .selected` yalnızca bulunulan hedefin adını yazar: ikonu yukarı çıkar, adı altında belirir. Ötekiler ikonlarıyla durur; hiçbir hedef büyüyüp küçülmez. Adı yazılmayan hedefin üstünde işaretçiyle bekle ya da uzun bas: adı bir tooltip'te görünür, VoiceOver da onu söyler.

Bulunulan hedefin ikonu doludur: `selectedIcon`'a kütüphanenin dolu ikonları verildi, `.homeFilled` gibi.
