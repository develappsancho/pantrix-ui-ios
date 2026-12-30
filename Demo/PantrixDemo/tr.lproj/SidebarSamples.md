Bir uygulamanın yanındaki hedefler sütunu: gruplar, içinde hedefleri olan bölümler ve yer daraldığında indiği ikon rayı. Geniş bir pencerenin gezinmesidir: bu uygulamanın en az 600 punto genişliğinde bir penceredeki yan menüsü de bir `PantrixSidebar`'dır.

Sidebar bulunduğu yerin boyu kadardır. Gerçek bir ekranda `PantrixScaffold`'un `sideBar`'ı ya da `navigation`'ıdır: pencere boyundadır ve satırları güvenli alanın içinde kalır. Burada kayan bir sayfanın içinde durduğu için her örnek boyu belli bir kutudadır; yanındaki alan açık olan hedefi yazar.

- **İki düzey.** Satırlar gruplar hâlinde verilir (`PantrixSidebarGroup`) ve gruplar arasına bir çizgi çekilir; `title`'ı olan bir grubun adı satırlarının üstünde yazar. `children`'ı olan satır bir bölümdür, hedef değildir: basılınca yerinde açılır ya da kapanır. Daha derini yoktur: bir çocuğun çocukları çizilmez.
- **Durum uygulamanındır.** Bulunulan hedef (`selected`) ve açık bölümler (`expanded`) uygulamanın durumuna birer bağdır; bir satıra basmak yalnızca isteneni oraya yazar. Kendi durumunu tutan bir sidebar, bir bağlantının ya da geri düğmesinin açtığı sayfadan habersiz kalırdı.
- **Tek bölüm açık.** `singleExpanded` ile, ki varsayılandır, bir bölümü açmak açık olanı kapatır: altı bölümlü bir sidebar altı satır boyunda kalır. false verilince birden çok bölüm açık kalabilir.
- **İkon rayı.** `collapsed` sidebar'ı ikonlardan bir raya indirir: bir hedefin adını ikonu taşır ve bir tooltip gösterir. Bir bölüm içindekileri rayın yanında açar (`flyout`): bir kartta ya da sayfayı yana iten bir sütunda. İkonu olmayan bir üst düzey satır rayda adının baş harfiyle durur.
- **Kendiliğinden daralır.** `adaptive` ile, ki varsayılandır, sidebar sütununun yanında sayfaya 840 punto kalmayan bir pencerede, `PantrixScaffold`'da ya da panelde kendiliğinden raya iner.
- **Başlık, sabit hedefler, alt bilgi.** `header` satırların üstünde, `footerItems` ve `footer` altında durur; hiçbiri kaymaz. Başlığın ve alt bilginin kapanışlarına `collapsed` verilir: sidebar'ın ray olup olmadığı.
- **Nerede olunduğu.** Bulunulan hedef üç yolla belli olur: dolgusu, daha kalın yazısı ve VoiceOver için seçili durumu. Onu tutan bölümün adı da kalın yazılır; rayda o bölüm dolguyu ve kenardaki çubuğu taşır.
- **Boy ve kaydırma.** Satırlar başlıkla sabit hedeflerin arasında kalan yeri alır ve sığmadığında kendi içinde kayar. Bir satır bir parmağa gereken 44 puntodan alçak olmaz ve Dynamic Type ile birlikte uzar.
- **Renkler ve stil.** `PantrixSidebarColors` dolguyu, yazıyı, seçili satırı, çizgileri ve raydaki çubuğu boyar; `PantrixSidebarStyle` genişliği, satırları ve köşeleri verir. Bir stil başkasını söylemedikçe sütun 248 punto genişliğindedir. `textStyle` satırların, `titleTextStyle` grup başlıklarının yazısını verir; bulunulan hedef verilen yazıdan bir kademe kalındır.
- **VoiceOver ve klavye.** Bir bölüm açık olup olmadığını söyler; kapalı bir bölümün satırları ekranda hiç yoktur. Rayın açtığı kart da sütun da Escape ile ve VoiceOver'ın iki parmakla çizilen Z hareketiyle kapanır. Tam Klavye Erişimi'nde yukarı ve aşağı ok satırdan satıra, Home ve End ilk ve son satıra gider, hiçbiri seçmez; klavyeyle açılan sütun odağı alır, kapanırken bölümüne geri verir.

## SidebarGroupsAndSections: Gruplar ve bölümler
En yalın hâli: gruplar hâlinde satırlar (`groups`), bulunulan hedefin anahtarına bir bağ (`selected`) ve açık bölümlerin anahtarlarına bir bağ (`expanded`). Sidebar ikisini de kendisi saklamaz; burada ikisi de örneğin `@State`'indedir.

"Kalite" ve "Sürümler" birer bölümdür: basılınca yerinde açılır, biri açılınca öteki kapanır. "Çökmeler"i seç ve "Kalite"yi kapat: bölümün adı kalın kalır, kapalıyken de nerede olunduğu belli olur. "Arşiv" ve "Faturalar" basılamaz.

`adaptive: false` verildi: sidebar burada bir kutunun içinde durur ve varsayılan hâliyle bir telefonda raya inerdi; bunu "Kendiliğinden daralır" örneği gösterir. Kutunun boyu 480 punto: sidebar bulunduğu yerin boyu kadardır.

## SidebarManySections: Birden çok bölüm açık kalabilir
`singleExpanded: false`: bir bölümü açmak ötekini kapatmaz. "Sürümler"i aç: "Kalite" de açık kalır.

Sidebar, satırları kutusuna sığmadığında onları kendi içinde kaydırır: iki bölüm birden açılınca 480 puntoluk bu kutuda böyle olur.

## SidebarTitledGroups: Adı olan gruplar
Bir grubun adı satırlarının üstünde durur: `PantrixSidebarGroup(items:title:)`. Ad küçük, büyük harflerle ve sessiz renkte yazılır, VoiceOver onu bir başlık olarak duyar: bir belgelemenin "Başlarken" ve "Rehberler" bölümleri gibi. Adı olmayan bir grup yalnızca bir çizgiyle ayrılır.

Rayda adlara yer yoktur: "Raya çevir"e bas, gruplar yine bir çizgiyle ayrılır.

## SidebarDisabledRows: Basılamayan satırlar
`enabled: false` satırı temanın devre dışı yazı rengiyle yazar; satır basış almaz. "Faturalar" basılamayan bir hedeftir.

"Raporlar" basılamayan bir bölümdür: açılıp kapanmaz, `expanded` ne diyorsa öyle kalır; burada açık. İçindeki hedeflerin her biri kendi `enabled`'ına bakar: "Haftalık" basılır, "Aylık" basılmaz.

## SidebarHeaderAndFooter: Başlık, sabit hedefler ve alt bilgi
`header` satırların üstünde durur ve kaymaz: uygulamanın işareti, bir çalışma alanı seçici. `footerItems` satırların altına sabitlenen hedeflerdir: ayarlar, yardım. Bölüm olamazlar: çocuğu olan biri reddedilir. `footer` en altta durur: bir hesap, bir plan. Her biri bir çizgiyle ayrılır; aradaki satırlar kalan yeri alır.

Başlık ve alt bilgi çağıranındır. İçlerindeki yazı, kendi rengini söylemedikçe, sidebar'ın yazı rengindedir. İkisinin kapanışına da `collapsed` verilir ve sidebar'ın hangi hâlde olduğu ondan öğrenilir: burada sütunda ad, rayda yalnızca baş harfler. Rayı bir sonraki örnek gösterir.

## SidebarRail: İkon rayı: bölüm yanında bir kart açar
`collapsed` sidebar'ı ikonlardan bir raya indirir. Bir hedefin adını ikonu taşır: üzerinde bekleyen bir işaretçi ya da uzun basış adını bir tooltip'te gösterir. Bir bölüme basmak içindekileri rayın yanında açar; varsayılan olan `.popup` ile bu bir karttır. Dışına basılana ya da Escape'e kadar kalır, içinden bir hedef seçilince kapanır. İşaretçisi olan bir iPad'de kart, işaretçi bölümün ya da kartın üstünde durdukça basmadan da açıktır.

Bir satırın `detail`'i ("87 açık") yalnızca rayın açtığında, yer olan yerde yazılır; bölümünki ("3 uyarı") kartın başında, adının yanındadır. Sütunda yazılmaz: sütun gidilecek yerlerin listesidir, yanından aşağı inen rakamlar veri gibi okunurdu.

"Sütuna çevir" aynı sidebar'ı sütuna çevirir: genişliği temanın hareketiyle değişir ve yanındaki sayfa onunla birlikte kayar. Başlık ve alt bilgi rayda yalnızca bir iki harf çizer.

## SidebarPanel: İkon rayı: bölüm yanında bir sütun açar
`flyout: .panel` ile bölümün hedefleri rayın yanında, kendi sütununda açılır: sütunun genişliğinde ve rayın boyunda. Sidebar o kadar genişler; sayfa örtülmez, yana itilir.

"Kalite"ye bas. Bölüme yeniden basmak, bir hedef seçmek ve Escape sütunu kapatır; başka bir bölüme basmak onunkini gösterir.

## SidebarAdaptive: Kendiliğinden daralır: dar pencerede ray, geniş pencerede sütun
`adaptive`, ki varsayılanı true'dur, sidebar'ı sütunu sayfayı sıkıştıracağı yerde kendiliğinden raya indirir: pencerenin genişliğinden sütunun 248 puntosu çıkınca geriye 840 punto kalmıyorsa. 840, altında bir sayfada iki bölmeye yer olmayan genişliktir. Yani 1088 puntodan dar bir pencerede ray, daha genişinde sütun görünür.

Seçici, sidebar'ın durduğu pencerenin genişliğini değiştirir: 1200 puntoluk pencerede sütun, 700 puntoluk pencerede ray görünür. Bir `PantrixScaffold`'un ya da kütüphanenin bir panelinin içinde sidebar onun yerine bakar. Uygulamanın kendi kutusu ona bir şey söylemez; burada `PantrixWindowFrame` kutunun onun penceresi olduğunu söyler. Kutu sayfaya sığmadığında yana kayar.

Uygulamanın kendi yan menüsü de `adaptive` bir `PantrixSidebar`'dır: bir iPad'de pencereyi daralt, raya iner; 600 puntonun altında yerini alt kenardaki bar alır.

Öteki örneklerin çoğunda `adaptive: false` verildi: biçimi yalnızca `collapsed` belirler. Bir çekmecenin içindeki sidebar için de doğrusu budur: çekmece sayfayı örter, sıkıştırmaz.

## SidebarRoleColors: Seçili satır bir rolün renginde
Yalnızca seçili satırın dolgusu verildi: `selectedContainer`. Temanın bir rolünün rengi olduğu için üstünde neyin okunduğunu tema bilir: `selectedContent` verilmeden rolün eşlenik rengi gelir. Verilmeyen her renk temanınki kalır.

## SidebarOwnColors: Kendi renkleriyle
Uygulamanın kendi rengiyle dolu bir sidebar. Tema bu rengi tanımaz ve üstünde neyin okunduğunu bilemez: dolguyla (`container`) birlikte yazının (`content`), seçili satırın dolgusunun ve yazısının rengi de verilir.

Çizgiler verilmedi: dolgunun üstünde yazının renginden bir pay olarak çizilirler. Basılamayan satırlar da o rengin bir payıyla yazılır. Bir rayın açtığı kart ve sütun da aynı renklerle çizilir.

## SidebarStyles: Stil: genişlik, satırlar ve köşeler
`style` sidebar'ın geometrisini değiştirir; yalnızca verilen alanlar değişir, gerisi hazır stilden gelir. Burada sütun 216 punto genişliğinde, satırlar 52 punto, bölümün içindeki satırlar 48 punto yüksekliğinde ve satırın dolgusunun köşeleri tam yuvarlak.

Hazır stilde sütun 248 punto genişliğinde, satırlar 44 punto yüksekliğindedir. Bir satır, stil ne derse desin, bir parmağa gereken 44 puntodan alçak olmaz. Renkler stilin parçası değildir: onları tema ve `PantrixSidebarColors` verir.

Başlığın altındaki çizgi de stilindir: `headerDivider: false` onu kaldırır, sabitlenen satırların ve alttaki alanın çizgileri kalır.

## SidebarOwnText: Kendi yazısıyla
Satırlar temanın `body` yazısıyla, yarı kalın (`textStyle`), grup başlıkları `footnote` ile, çok kalın (`titleTextStyle`). Bulunulan hedef verilen yazıdan bir kademe kalın yazılır; yazıların rengi satırındır.

## SidebarInsets: Durum çubuğunun arkasında
Sidebar başlığını ve satırlarını güvenli alanın içinde tutar, dolgusu ise sistemin pencerenin kenarlarında aldığı yerin arkasına uzanır. Gerçek bir ekranda sidebar `PantrixScaffold`'un `sideBar`'ı ya da `navigation`'ıdır ve durum çubuğu dolgusunun üstünde durur. Uygulamanın kendi yan menüsü de böyle durur.

Burada scaffold yok: onun yerine `.safeAreaPadding(.top, 24)` 24 punto yer alır, içindeki şerit de durum çubuğunun yerini tutar. Sidebar'ın dolgusu şeridin arkasında sürer, başlığı şeridin altında başlar.

## SidebarBadges: Satırın sayısı
Bir satırın sayısı (`PantrixSidebarItem(badge:)`, bir `PantrixItemBadge`): sütunda satırın sonunda, rayda ikonunun köşesinde. VoiceOver onu satırla birlikte, `accessibilityLabel`'ıyla duyar. Bu sidebar `adaptive` bırakıldı: bir telefonda ray, geniş bir pencerede sütundur.
