Açıldığı ekrana ait kısa bir iş için uygulamanın üstüne açılan panel: nasıl sıralanacağını seçmek, bir iki alan doldurmak, bir listeden seçmek, basılan şeyin ayrıntılarına bakmak. Alt kenardan açılır ve sürüklenir, ya da pencerenin bir yanından yan sheet olarak açılır. İkisi de modaldır: arkasındaki hiçbir şeye basılamaz, VoiceOver içinden çıkmaz.

`pantrixSheet`, sheet'in açıldığı görünümün bir değiştiricisidir. Sheet, `visible` bağı true olduğu sürece görünür. Scrim'e basmak, Escape, VoiceOver'ın kapatma hareketi, kenarına doğru sürüklemek ve yan sheet'in kapatma düğmesi bağı false yapar; içerikte sheet'i bitiren bir denetim bunu kendisi yapar.

- **Alt kenarda.** Varsayılan kenar `.bottom`'dır: sheet pencere kadar geniştir, stilin `maxWidth`'ine kadar, ve içeriği kadar yüksektir. Sürüklenir: aşağı sürüklemek kapatır.
- **Yan sheet.** `edge: .end` ile sheet son kenarda durur, sağdan sola yazılan dilde solda: pencerenin yüksekliği boyunca uzanır, stilin `sideWidth`'i kadar geniştir ve bir kapatma düğmesi vardır. Kenara doğru sürüklemek kapatır. `.start` aynı sheet'i baş kenardan açar: dar bir pencerede uygulamanın menüsü.
- **Kenardan kenara içerik.** İçerik sheet'in genişliğine yayılır: bir listenin satırları kenarlara uzanır, bir form kendi yan boşluğunu verir. Sheet'e sığmayan içerik başlığın altında kayar.
- **Yarım açık.** `halfOpen` ile içeriği pencerenin yarısından uzun olan sheet önce yarım açılır, üstü pencerenin ortasında. Yukarı sürüklemek ya da içindeki bir alan için klavyenin açılması tam açar; yarım açıkken aşağı sürüklemek kapatır.
- **Tam ekran.** `fullScreen` ile tam açık sheet, içeriği kısa da olsa pencerenin durum çubuğunun altında kalan yeri kadar yüksektir. `coverStatusBar` onu durum çubuğunun altına da uzatır.
- **Kendi kayan liste.** Uzun bir liste bir `List`'te ya da bir `ScrollView`'daki `LazyVStack`'te, `scrollContent: false` ile durur. `overscrollMovesSheet: false` listenin yalnızca kaymasını sağlar: başına gelen liste sheet'i aşağı çekmez, tutamak ve başlık yine sürükler.
- **Kapatılamayan sheet.** `dismissible: false` ile sürüklemek, scrim ve Escape onu kapatmaz; yan sheet'in kapatma düğmesi, yarım açılmayan sheet'in tutamağı da yoktur. Çıkış içerikteki bir denetimdir.
- **Kapanırken ağaçta kalır.** Kapalı bir sheet hiçbir şey çizmez: onu taşıyan görünüm, `visible` false iken de ağaçta durur ve sheet temanın hareketiyle çıkar. O görünüm sheet açıkken ağaçtan çıkarılırsa sheet hareketsiz, bir anda gider.
- **Klavye ve VoiceOver.** Sheet açılınca içindeki hiçbir alan odağı kendiliğinden almaz, altında yazılan alan da klavyesini kapatır. VoiceOver sheet'in içine geçer; `title` sheet'in adı ve içindekilerin başlığıdır. Yarım açılan sheet'in tutamağı VoiceOver için bir düğmedir: sheet'i tam açar ve geri getirir.
- **Renk ve stil.** `colors` (`PantrixSheetColors`) zemini, başlığı, tutamağı, kapatma ikonunu ve scrim'i değiştirir; `style` (`PantrixSheetStyle`) uygulamaya bakan köşeleri, genişlikleri, scrim'e bırakılan payı, gölgeyi, tutamağı, başlığın ne kadar içeride durduğunu (`horizontalPadding`) ve çarpının içinde durduğu düğmeyi (`closeButtonShape`). Kütüphanenin kendi sheet'inin köşeleri büyük yuvarlaktır, gölgesi yoktur ve çarpısı tek başına durur.

## SheetSorting: Sıralama
En yalın hâli: bir başlık ve içerik. Bir seçim işin tamamıdır: seçilince sheet kapanır, ayrıca bir "Tamam" düğmesi aranmaz.

Aşağı sürüklemek, scrim'e basmak, Escape ve VoiceOver'ın kapatma hareketi sheet'i bağına false yazarak kapatır, burada bunu `onDismiss` duyar; bir seçim ise örneğin kendi `isOpen = false` satırıyla kapatır. Kartın "Son olay" satırı en son ne olduğunu söyler.

## SheetWithForm: Form
Bir alan ve bir düğme. İçerik sheet'in kenarlarına kadar uzandığı için formun yan boşluğu kendisindendir: `.padding(.horizontal, …)`. "Kaydet" not boşken kapalıdır.

Sheet açılınca odak alana geçmez. Alana basınca sheet'in içindekiler klavyenin üstünde kalır.

## SheetOverTheKeyboard: Klavye açıkken
Sayfadaki bir alana yazılırken açılan sheet. Klavyeyi sheet alır: ekran klavyesi sheet açılınca kapanır ve alan durgun, imleçsiz çizilir. Alana yazılan olduğu gibi durur.

Sheet kapanınca imleç ve klavye alana geri gelir, yazmak sürer.

Önce alana yaz, sonra düğmeye bas.

## SheetHalfOpenList: Yarım açık liste
Yarım açık başlayan uzun bir liste: başı çoğu zaman yeter. `halfOpen` ile sheet pencerenin ortasına kadar açılır; yukarı sürüklemek tam açar. `fullScreen` tam açık hâlini pencerenin durum çubuğunun altında kalan yeri kadar yüksek yapar.

Liste kendi kayar: bir `ScrollView`'daki `LazyVStack`'tir ve `scrollContent: false` sheet'in kendi kaydırma alanını kapatır. `overscrollMovesSheet: false` ile başına gelen liste sheet'i aşağı çekmez; tutamak ve başlık yine sürükler.

## SheetFullScreen: Tam ekran
Kendi başına bir ekran gibi: `fullScreen` ile tam açık sheet, içeriği kısa da olsa pencerenin durum çubuğunun altında kalan yeri kadar yüksektir. `coverStatusBar` ile durum çubuğunun altına da girer ve pencerenin tamamı kadar yüksek olur: üst köşeleri orada düzleşir, tutamağı ve başlığı çubuğun altında kalır.

Alana yazdıkça dosyalar süzülür; liste kısalsa da sheet'in yüksekliği değişmez. Arama her açılışta boş başlar.

## SheetRequiredChoice: Seçmek zorunlu
`dismissible: false`: tutamak çizilmez; sürüklemek, scrim ve Escape bir şey yapmaz, `visible`'ı içerikten başkası false yapmaz. Çıkış içindeki düğmelerdir; bu yüzden her çıkış için bir düğme bulunur. Yalnızca sheet'i içeriğindeki bir denetimin kapatması gereken yerde kullanılır.

## SheetSideDetails: Yan sheet
`edge: .end`: sheet pencerenin son kenarından gelir, soldan sağa yazılan dilde sağdan, ve pencere kadar yüksektir. Basılan şeyin ayrıntıları içindir: liste yerinde kalır, ayrıntı yandan gelir.

Kapatma düğmesi, scrim, Escape, VoiceOver'ın kapatma hareketi ve kenara doğru sürüklemek kapatır. Yan sheet yarım açılmaz ve tam ekran olmaz: o parametreler yalnızca alt kenardaki sheet içindir.

## SheetSideForm: Yan sheet'te form
Geniş pencerede bir formun yeri: sayfa arkada görünür kalır. Telefonda sheet, yanında sayfanın yalnızca bir şeridini bırakır. "Kaydet" ad boşken kapalıdır.

## SheetStartMenu: Baş kenardan menü
`edge: .start`: sheet pencerenin baş kenarından gelir, soldan sağa yazılan dilde soldan. Dar bir penceredeki uygulamanın menüsüdür: geniş pencerede yanda duran gezinme, telefonda bir düğmeyle açılır ve bir hedef seçilince kapanır.

Yan sheet'in ters yönüdür: pencerenin yüksekliği boyunca uzanır, kapatma düğmesi vardır, baş kenara doğru sürüklemek kapatır.

## SheetOwnColors: Kendi renkleri
`colors` ile verilen renkler değişir, verilmeyen temanın kalır: burada zemin, başlık ve tutamak uygulamanın kendi morunda, scrim temanın.

Bu mor temanın hiçbir rolünde yok; bu yüzden üstünde okunan rengi de çağıran verir: burada başlığınki verildi ve `colors`'a `content` verilmediği için içerikteki yazı da onu alır. Zemin temanın bir rol rengi olsaydı başlık, tutamak ve kapatma ikonu o rolle eşlenen rengi kendiliğinden alırdı.

## SheetOwnStyle: Kendi stili
`style` yalnızca bu sheet'in geometrisini değiştirir: uygulamaya bakan köşeler temanın en küçük yuvarlaklığında (`.extraSmall`), sheet en fazla 420 punto genişliğinde, tutamak 56'ya 6 punto. Pencere 420 puntodan genişse sheet alt kenarın ortasında durur. Verilmeyen alanlar temanın stilinden gelir.

İkinci sheet yandan gelir. Başlığı ve çarpısı 24 punto içeride durur (`horizontalPadding`), çarpı orta boy köşeli kendi düğmesinin içindedir (`closeButtonShape`): temanın ikon düğmesi kadar büyük, çevresinde temanın `border`'ı. `PantrixSheetColors`'ın `closeContainer`'ı ve `closeBorder`'ı ona başka renkler verir. Sheet'in içindekiler kendi boşluğunu getirir, burada o da 24 punto.

## SheetInTheOtherTheme: Başka temadaki bir bölümde
Sayfanın tersi renkte bir bölüm ve içinden açılan bir sheet. Bölüm ikinci bir temadır (`PantrixTheme(darkTheme:)`); sheet'i taşıyan görünüm o temanın içinde olduğu için sheet de onun renklerindedir: bölüm koyuysa o da koyudur.

## SheetAdaptiveEdge: Pencereye göre kenar
`edge: .adaptive`: dar bir pencerede alttan tam ekran bir sheet, daha genişte yan sheet. Bir formun ya da basılanın ayrıntısının yeri: telefonda ekranı doldurur, iPad'de içeriğin yanında durur. "Dar" ile "Geniş" arasında geç; açıkken pencere değişirse sheet kenarını korur.
