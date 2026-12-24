Bir listeden tek bir seçim: bir ülke, bir para birimi, bir plan. Kutusu bir metin alanının kutusudur: etiketi üstünde, yardım ya da hata metni altında, sonunda bir ok. Kutuya basınca liste kutunun altında, kutuyla aynı genişlikte açılır.

Seçim bileşenin değil uygulamanındır: kutu, `selected` bağında ne varsa onu gösterir. Bir seçeneğe basmak o seçeneğin değerini bağa yazar ve listeyi kapatır; dışına basmak, Escape ve kutunun kaydırılıp görünmez olması yalnızca kapatır.

Okunacak kadar kısa ya da aranmaya değer bir liste içindir. Hepsi birden görünmesi gereken iki üç seçenek için radyo grubu ya da segment düğmesi, işler için menü, birden çok değer için `PantrixMultiSelect` kullanılır.

- **Bir alanın kutusu.** `label`, `placeholder`, `supportingText` ve `error` bir metin alanındaki gibidir. Liste açıkken kutu odaklı bir alan gibi çizilir.
- **Seçili satır.** Seçili seçenek, satırının dolgusu ve sonundaki onay işaretiyle belli olur: yalnızca bir renkle değil. Liste, seçili satır görünür hâlde açılır.
- **Listenin yeri.** Liste kutunun altında açılır ve orada kalır: altındaki yere sığmıyorsa o yer kadar kısalır ve içinde kayar. Altında üç satırına yer yoksa kutunun üstünde açılır. Açıldıktan sonra, klavye gelip yeri daraltsa da, bir satırına yer oldukça açıldığı yanda kalır.
- **Arama.** `searchable` listeye, seçenekleri etiketine göre daraltan bir arama alanı koyar; liste kalan satırlar kadar kısalır.
- **Seçenekler.** Bir `PantrixSelectOption` bir değer, bir etiket ve istenirse bir ikon taşır. `enabled: false` olan seçenek listede kalır ve okunur, ama seçilemez.
- **Gruplar ve not.** Seçeneğin `group`'u seçenekleri gruplarının adı altında, listede kaç tane kaldığıyla birlikte toplar; grubun başı bir başlık olarak okunur ve ok tuşları onu atlar. `footer` listenin altına sessiz renkte bir not koyar.
- **Klavye.** Bağlı bir klavyede oklar seçili satırdan başlayarak satırlar arasında gezer ve sondan başa döner, Home ve End ilk ve son satıra gider, Return ve boşluk seçer. Escape listeyi kapatır.
- **Form.** `field` alan `PantrixSelect` seçimini, hatasını ve otomasyon anahtarını formun alanından alır.
- **Renkler ve stil.** Listenin renkleri `colors` (`PantrixSelectColors`), kutunun renkleri `fieldColors` (`PantrixTextFieldColors`) ile; listenin stili `style` (`PantrixSelectStyle`), kutunun stili `fieldStyle` (`PantrixTextFieldStyle`) ile verilir.
- **VoiceOver.** Kutu, etiketiyle adlandırılan bir düğmedir: seçilen onun değeri, yardım metni ipucudur. Etiketi olmayan bir select'in adını `accessibilityLabel` verir.
- **Otomasyon.** `tagKey` kutuyu `Select_<tagKey>`, listesini `SelectList_<tagKey>`, arama alanını `SelectSearch_<tagKey>` diye etiketler. Seçenekler kutunun içinde adlandırılır: `Select_country.SelectOption_tr`.

## SelectOneChoice: Tek seçim
En yalın hâli: seçenekler ve `selected` bağı. Kutu seçileni, hiçbir şey seçili değilken `placeholder`'ı gösterir; `label` kutunun üstünde, `supportingText` altındadır. Buradaki bağ bir `Country?`'nindir ve nil hiçbir şeyin seçili olmamasıdır; hiç nil olmayan bir değerin bağı da verilebilir.

Kutuya bas: liste altında, kutuyla aynı genişlikte açılır ve kutu odaklı bir alan gibi çizilir. Bir seçeneğe basmak seçer ve kapatır; dışına basmak ve Escape yalnızca kapatır. Kartın "Son olay" satırı en son neyin seçildiğini yazar; öteki örneklerin çoğunda da aynı satır vardır.

## SelectSearchable: Aranabilir
`searchable: true` listeye bir arama alanı koyar: yazdıkça seçenekler, etiketinde yazılanı taşıyanlara daralır ve liste kalan satırlar kadar kısalır. `searchPlaceholder` alanın boşken gösterdiği yazıdır.

Arama alanı dokunulmasını bekler: liste açılırken klavye onu örtmez. Alana yazılırken oklar eşleşen satırlar arasında bir işareti gezdirir, Return işaretli satırı seçer. Bir şey yazılır yazılmaz işaret ilk eşleşendedir. Klavye açılınca liste kutunun altında kalır: ona yer kalsın diye sayfa yukarı kayar, bu yetmezse liste kısalır.

## SelectGroups: Gruplar ve not
Bir adımın olayı: özel olaylar ve ekranlar, her biri kendi grubunda (seçeneğin `group`'u). Bir grubun seçenekleri art arda verilir ve grubun adının altında durur; başlığın sonunda listede o gruptan kaç seçenek olduğu yazar, arama daralttıkça o da azalır. Başlık bir başlık olarak okunur, ok tuşları onu atlar ve aramada bakılmaz.

`footer` listenin altına, aramadan bağımsız, sessiz renkte bir not koyar: burada listenin neyi tuttuğu. Grup başlıkları stilin yazısıyla, kalın yazılır (`PantrixSelectStyle(groupRole:groupWeight:)`).

## SelectMarksAndStates: İşaret, not ve durumlar
Bir davetin rolü. Her seçeneğin önünde kendi işareti (seçeneğin `leading`'i), burada rolün renginde bir nokta, adının altında da ne yapabileceği (`supportingText`) durur. Kutu seçilenin işaretini gösterir; `trailing` onun ardına sessiz bir not koyar.

Kutu dar, altındaki liste ondan geniştir (`PantrixSelectStyle(minListWidth:)`): rollerin altındaki satırlar sığar. İşaret adın satırında durur.

Aramada hiçbir şey kalmazsa `empty` aranan sözcükle kendi sözlerini yazar. "Yükleniyor" açıkken (`loading`) listenin sonunda yer tutucu satırlar durur. Dar pencerede, dik tutulan bir iPhone'da olduğu gibi, liste bir sayfa olarak açılır (`presentation: .adaptive`) ve başlığı alanın etiketi değil `sheetTitle` olur.

## SelectPartlyDisabled: Kısmi devre dışı
`PantrixSelectOption(enabled: false)` tek bir seçeneği kapatır. Seçenek listede kalır ve okunur, ama devre dışı renkle yazılır, basılmaz ve ok tuşları onu atlar: seçilemeyen şey de orada olduğu bilinsin diye listeden çıkarılmaz.

## SelectWithIcons: Simgeli seçenekler
`PantrixSelectOption(icon:)` seçeneğin başına bir ikon koyar: ikon etiketin rengindedir ve VoiceOver onu atlar. Seçili satır dolgusuyla ve sonundaki onay işaretiyle belli olur. Kutu, seçilenin ikonunu etiketinin önünde gösterir.

## SelectWorkspaceSwitcher: Çalışma alanı seçici
Bu bir `PantrixSelect` değil. `PantrixSelect`'in kutusu, içinde tek bir satırla, bir metin alanınınkidir ve listesinde yalnızca seçenekler durur; uygulamanın kendi tetikleyicisi ve satırların altında bir eylem satırı gerektiğinde seçici `PantrixPopover` ile kurulur ve bunlar popover'ın içeriği olarak yazılır: `PantrixTextField`, `PantrixAvatar` ve `PantrixDivider` ile.

Tetikleyici bir avatar, ad ve plan satırıdır. Açılan panelde bir arama alanı, bir başlık, avatarlı ve alt metinli satırlar, seçili satırın sonunda onay işareti ve en altta yeni bir çalışma alanı açan satır vardır. Bir satıra basmak onu seçer ve paneli kapatır; arama, panel her açıldığında boş başlar.

## SelectInAForm: Form alanı
`field` alan `PantrixSelect` bir formun alanına bağlıdır: alanın değeri seçimdir, hatası yardım metninin yerini alır, adı otomasyon anahtarıdır (`Select_plan`). Yapılması zorunlu bir seçim, nil ile başlayan bir alan ve `.required` kuralı ile kurulur.

Bir şey seçmeden "Gönder"e bas: yardım metninin yerine kuralın mesajı gelir ve select görünür yere getirilir. Seçim alanı değiştirir ve hemen denetlenir: bir plan seçilince mesaj kalkar. "Sıfırla" formu başa döndürür.

## SelectErrorAndDisabled: Hata ve devre dışı
`error: true` kutunun kenarını, etiketini ve alttaki metni temanın `danger` rolüne çevirir; VoiceOver alttaki metni select'in adıyla birlikte okur. `.disabled(true)` kutuyu devre dışı renklerle çizer: kutu odak almaz ve liste açılmaz.

İkisi de bir metin alanının o hâllerindeki gibi çizilir. Devre dışı select neyin seçili olduğunu yine gösterir.

## SelectLongList: Uzun liste
Seçenekler listenin en çok yüksekliğini aşınca liste içinde kayar. Liste, seçili satır ortasına yakın görünecek biçimde açılır: burada altmış yılın otuz altıncısı seçilidir ve liste oraya kaymış olarak gelir.

Liste açılırken hiçbir satır odağı göstermez; ilk ok tuşu seçili satırdan devam eder.

## SelectWidths: Genişlik
Genişlik verilmeyen select, bir metin alanı gibi, bulunduğu yer kadar geniştir: ilk kutu böyledir. Bir satırda yan yana duran ikisi satırı paylaşır: ortadaki kutular. Öteki örneklerde `.frame(maxWidth: 360)` select'in bir iPad'de bundan geniş olmasını önler.

Alttaki kutuya `.fixedSize(horizontal: true, vertical: false)` verildi: select'e ne kadar geniş olacağı sorulur ve select seçeneklerinin gerektirdiğini söyler. Kutu en uzun seçeneği kadar geniştir, daha fazla değil; hangisi seçilirse seçilsin aynı kalır. Bir araç çubuğundaki ya da bir tablonun ayağındaki select böyle kurulur: `PantrixPageSize`'ın select'i de budur. Başka bir para birimi seç: kutu yerinde durur.

Liste her zaman kutusu kadardır. Kutuya sığmayan etiket tek satırda kesilir; seçenekleri kadar geniş olan kutuda hiçbir seçenek kesilmez, listedeki satırında da.

## SelectWithoutALabel: Etiketsiz
Bir araç çubuğundaki ya da bir listenin başındaki select'in etiketi olmaz. Adını VoiceOver'a `accessibilityLabel` söyler; açılan listenin adı da odur.

Etiket verilmediğinde kutunun üstünde yer ayrılmaz: select yalnızca kutusu kadar yer tutar. Buradaki, üstteki örnekte olduğu gibi, seçeneklerinin gerektirdiğinden geniş değildir.

## SelectOwnColors: Kendi renkleri
`colors` listenin, `fieldColors` kutunun renkleridir; ikisi de yalnızca verilen alanları değiştirir, verilmeyen temanın kalır. Burada seçili satırın dolgusu ve yazısı (`PantrixSelectColors`) ile kutunun odaklı kenarı (`PantrixTextFieldColors`) uygulamanın kendi rengindedir.

Listeyi aç: kutunun kenarı uygulamanın morundadır, seçili satır da o morun yumuşak dolgusunda. Devre dışı bir select, renk verilse de temanın devre dışı renkleriyle çizilir.

## SelectOwnStyle: Stil
`style` listenin, `fieldStyle` kutunun geometrisidir. Burada listenin satırları 56 puntodur (`itemHeight`), liste en çok 180 punto olur ve sığmayan seçenekler içinde kayar (`maxHeight`), kutuyla arasında 12 punto boşluk vardır (`gap`). Kutunun köşeleri tam yuvarlaktır: `PantrixTextFieldStyle(shape: .full)`.

Yalnızca verilen alanlar değişir; gerisi temanın stilinden gelir. Liste, `minListWidth` daha fazlasını istemedikçe kutusu kadar geniştir ve bir satır bir parmağın istediği 44 puntodan kısa olmaz.

## SelectInADialog: Dialog içinde
Bir dialog'un içindeki select: liste dialog'un üstünde açılır. Listenin dışına basmak yalnızca listeyi kapatır, dialog açık kalır; dialog'un dışına bir sonraki basış dialog'u kapatır.

"Adresi düzenle"ye bas, listeyi aç ve dialog'un yanına iki kez bas: önce liste, sonra dialog kapanır. Buradaki select aranabilirdir.

## SelectAdaptive: Dar pencerede sheet
`presentation: .adaptive`: dar bir pencerede liste alttan bir sheet'tir, başlığı alanın etiketi, satırları sheet kadar geniş; daha geniş pencerede kutunun altında. "Dar"ı seç ve alana bas. Varsayılan, `.popover`, her pencerede kutunun altıdır; `PantrixMultiSelect` de aynı parametreyi alır.

## SelectInTheOtherTheme: Başka temadaki bir bölümde
Liste, çağrıldığı temanın renklerindedir. Buradaki bölüm sayfanın tersi renkte ikinci bir temadır (`PantrixTheme(darkTheme:)`): sayfa açıksa koyu, koyuysa açık. Select o temanın içinde çağrıldığı için kutusu da açılan listesi de onun renklerindedir.

Tema bir zemin çizmez: bölümün zemini, temanın içindeki `PantrixSurface`'tir. Bu, sayfanın son örneğidir: altında yer kalmayınca liste kutunun üstünde açılır.
