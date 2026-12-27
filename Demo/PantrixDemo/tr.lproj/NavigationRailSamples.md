Uygulamanın üst düzey hedefleri, geniş bir pencerenin başlangıç kenarında, alt alta: navigation bar'ın iPad'deki ve açık duran katlanır iPhone'daki yeri. Ray, bar'ın hedeflerini ve renklerini alır: dar pencerede bar'ı, geniş pencerede rayı gösteren bir ekran ikisine de aynı listeyi verir.

Burada raylar sayfanın içinde, boyu belli ve kenarlı bir çerçevede durur. Gerçek bir ekranda ray `PantrixScaffold`'un gezinmesidir: pencerenin boyu kadardır, dolgusu sistemin çubuklarının arkasına uzanır.

- **Bar ile aynı hedefler.** `items` bir `PantrixNavigationItem` listesidir: ikon, etiket, rozet, seçiliyken başka ikon ve basılamayan hedef bar'daki gibidir. Bir ray üç ile yedi hedef taşır.
- **Durum ekranındır.** `selected` bulunulan hedefin anahtarına bir bağdır, ray basılanınkini oraya yazar; bulunulan hedefe yeniden basmak anahtarını bir kez daha yazar. nil olabilen bir bağda nil varken hiçbir hedef işaretlenmez.
- **Başlık.** `header` hedeflerin üstünde, rayın ortasında durur: menüyü açan bir düğme ya da ekranın ana işi.
- **Alt yuva.** `footer` rayın dibinde durur: uygulamanın bir hedefi olmayan şey, ayarları ya da oturum açan kişi.
- **Hiza.** `alignment` hedeflerin, başlıkla alt yuvanın arasındaki yerin üstünde mi, ortasında mı, altında mı duracağını söyler.
- **Etiketler.** `labels: .selected` yalnızca bulunulan hedefin adını yazar, `.never` hiçbirininkini.
- **Klavye.** Tam Klavye Erişimi'nde her hedef ayrı bir duraktır. Odak hedeften hedefe geçer ve bir şey seçmez; seçen boşluk tuşudur.
- **Kayan hedefler.** Hedefler raydan uzunsa kendi içinde kayar; başlık ve alt yuva yerinde kalır.
- **Boy.** Ray kendisine verilen yerin boyu kadardır ve o yerin bir sonu olmalıdır: bir scaffold'un vardır, kayan bir sayfanın içinde raya boyu belli bir çerçeve gerekir.
- **Hap ya da yalnızca renk.** Bulunulan hedef ikonunun arkasındaki hapla işaretlenir; `PantrixNavigationRailStyle`'ın `indicator`'ı `PantrixNavigationIndicator.none` ise yalnızca rengiyle. `indicatorHoldsLabel` ile hap ikonu ve etiketi birlikte sarar.
- **Boyut.** 80 punto genişliğinde, bitiş kenarında ince bir çizgi; hedefler 56 punto yüksekliğinde ve 4 punto arayla. Ölçüleri `style`, etiketin yazısını `labelStyle` değiştirir.
- **Renkler.** `PantrixNavigationColors` bar'ınkiyle aynı tiptir: iki bileşeni de tek bir renk kümesi boyar.
- **Güvenli alan.** Başlık, hedefler ve alt yuva güvenli alanın içinde kalır, dolgu onun arkasına uzanır: durum çubuğu ya da ana ekran çizgisi için raya verilecek bir şey yoktur.
- **VoiceOver ve sağdan sola.** Ray bir sekme çubuğudur; içindeki bir hedef adıyla, rozetinin söylediğiyle ve seçili olup olmadığıyla okunur. Sağdan sola okunan dillerde scaffold rayı sağ kenara koyar ve çizgisi solunda kalır.

## NavigationRailThreeDestinations: Üç hedef
En yalın hâli: hedeflerin listesi (`items`) ve bulunulan hedefin anahtarına bir bağ (`selected`); ray basılan hedefin anahtarını oraya yazar. Hedefler üstten başlayarak alt alta durur; her biri ray kadar geniştir, ikonun yanına basmak da hedefe basmaktır.

Ray, çerçevenin boyu kadardır, 240 punto: boyu olmayan bir yerde, kayan bir sayfanın içinde, ona bir boy vermek gerekir.

## NavigationRailHeader: Menü düğmesinin altında üç hedef
`header` hedeflerin üstünde, rayın ortasında durur: burada menüyü açan bir düğme. Basınca yandaki alan sayar.

Hedefler bir posta uygulamasınındır. "Gelen"deki rozet okunmamışları sayar: hedef açılınca sayı sıfırlanır ve rozet kalkar. VoiceOver rozeti hedefin adından sonra okur: "Gelen, 3 okunmamış".

## NavigationRailFooter: Ortada duran hedefler ve alt yuva
`footer` rayın dibinde durur: burada oturum açan kişi. `alignment` hedefleri aradaki yerin ortasına ya da altına koyar: bir iPad'i iki elle tutan birinin başparmağına yakın. Yukarıdaki düğmelerle yerlerini değiştir; başlık ve alt yuva yerinde kalır.

`labels: .selected` ile yalnızca bulunulan hedefin adı yazılır. Ötekinin üstünde işaretçiyle bekle ya da uzun bas: adı rayın yanındaki bir tooltip'te görünür.

## NavigationRailScrolls: Kısa bir rayda hedefler kayar
Yedi hedef, 220 puntoluk bir rayda: bir rayın taşıdığı en çok hedef, hepsini gösteremeyecek kadar kısa bir yerde. Hedefler kendi içinde kayar; başlıktaki düğme kaymaz, yerinde kalır. Rayı yukarı kaydır: "Hakkında"ya kadar iner.

"Yıldızlı"nın rozeti `compact: true` ile sayıyı temanın dilinde binlerle kısaltır: "18.4K", Türkçede "18,4 B". "Klasörler"deki rozet bir noktadır, "Profil"deki 128 "99+" olur, "Gelen"in rozeti `maxCount: 999` ile 142'yi tam yazar, "Takvim" basılamaz.

## NavigationRailTint: Yalnızca renk ile
`PantrixNavigationIndicator.none` ile hap çizilmez: bulunulan hedefin ikonu ve etiketi temanın `primary` rengindedir, ötekiler ikincil yazı renginde. Basış ve odak halkası yine hapın yerinde çizilir.

Çerçeve 440 punto: yedi hedef hazır ölçüleriyle sığar ve ray kaymaz.

## NavigationRailStyles: Stil: genişlik, aralıklar ve etiket yazısı
`style` rayın ölçülerini, `labelStyle` etiketlerin yazı stilini değiştirir; yalnızca verilen alanlar değişir. İlk ray hazır hâlidir: 80 punto genişliğinde, hedefleri 56 punto ve 4 punto arayla. İkincisi 96 punto genişliğinde, hedefleri 64 punto ve 12 punto arayla, üstten ve alttan 16 punto içeride; etiketleri `caption` ile yazılı.

İkinci rayın bitiş kenarında çizgi de yok: `divider: false`.

## NavigationRailRoundLabel: Hap etiketi de sarar
`indicatorHoldsLabel: true` hapı ikonun ve etiketin çevresine çizer, en az `indicatorWidth` ve `indicatorHeight` kadar: burada 72'ye 60 punto, temanın büyük köşeleriyle (`indicatorShape`). Daha çok yer isteyen bir etiket onu genişletir.

Etiket artık hapın üstündedir, bu yüzden oradaki ikonun rengindedir: `selectedContent`, verilmezse birincil rolün `onContainer`'ı.

## NavigationRailOnARole: Bir rolün dolgusunda, başlığıyla
`container` temanın bir rolünün rengi olduğunda üstünde neyin okunduğunu tema bilir: `content` verilmedi, hedefler rolün eşlenik rengiyle yazıldı. Basılamayan hedef o rengin bir payıyla yazılır, kenardaki çizgi de ondan çıkar.

Başlıktaki ikon ve yazı da renk söylemiyor: temanın kendi dolgusunda kendi varsayılan renklerinde olurlardı, burada rayın üstüne yazılan renktedirler.

## NavigationRailOwnColors: Kendi renkleriyle
Temada olmayan bir renkte ray: uygulamanın kendi moru. Dolgu (`container`) ve üstünde okunan renk (`content`) birlikte verilir; öteki hedefler, basılamayan hedef ve kenardaki çizgi o renkten çıkar. Hap ve üstündeki ikon da ayrıca verildi (`selectedContainer`, `selectedContent`).

Aynı `PantrixNavigationColors` bir `PantrixNavigationBar`'a da verilebilir: bar ile ray tek bir renk kümesiyle boyanır.

## NavigationRailInsets: Durum çubuğunun arkasında
Ray başlığını, hedeflerini ve alt yuvasını güvenli alanın içinde tutar, dolgusu ise sistemin üstte, altta ve başlangıç kenarında aldığı yerin arkasına uzanır. Gerçek bir ekranda ray `PantrixScaffold`'un `navigation`'ı ya da `sideBar`'ıdır ve durum çubuğu dolgusunun üstünde durur.

Burada scaffold yok: onun yerine `.safeAreaPadding(.top, 24)` 24 punto yer alır, içindeki şerit de durum çubuğunun yerini tutar. Rayın dolgusu şeridin arkasında sürer, menü düğmesi şeridin altında başlar.
