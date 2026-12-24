Okunmak için dizilmiş bir JSON metni: her satırda bir değer, her düzey kendisini tutandan içeride, her tür değer kendi renginde. Nesneler ve diziler ilk satırlarının arkasına katlanır. Bir sunucunun yanıtı, bir ayar belgesi, uzun bir dışa aktarım böyle okunur.

Açık bir belgenin gösterdiği belgenin kendisidir: adlar ve metin değerleri tırnaklarıyla, parantezler ve virgüller yerinde, bir biçimlendiricinin yazdığı gibi. Bir sayı metinde yazıldığı gibi, son basamağına kadar gösterilir. Katlanmış bir nesne ya da dizi tek satırdır: parantezlerinin arasında bir üç nokta, ardından içinde kaç şey olduğu.

Neyin açık olduğunu görünüm kendisi tutar: başta `expandedDepth`'in söylediği kadarı açıktır, sonra okuyucunun katladığı ve açtığı öyle kalır, altındaki metin değişse de. Belgeyi kendi düğmesiyle açan ya da neyin açık olduğunu bir yerde saklayan ekran bu durumu kendisi tutar: `expanded` alan biçimle.

- **Katlama.** Katlanan satır bir düğmedir ve başında bir ok durur: satır açıkken aşağıyı, katlanmışken ileriyi gösterir. Basmak satırı katlar ve açar; satırların seçildiği görünümde basmak seçer, ok katlar.
- **Kılavuz çizgileri.** Açık her nesneden ve diziden, okunun altından, içindekilerin sonuna kadar ince bir çizgi iner: girintinin dar olduğu yerde bir düzeyi ötekinden ayırır. Kalınlığı `PantrixJsonViewStyle.guideWidth`, rengi `PantrixJsonViewColors.guide`'dır; kalınlık sıfır verilirse çizilmez.
- **Klavye.** Bağlı bir klavye için belge tek bir duraktır: odak en son durduğu satıra gelir ve oradan oklarla gezilir. Aşağı ve yukarı oklar bir değerin başladığı satırları sırayla gezer, Home ve End ilk ve son satıra gider. Sağ ok katlanmış satırı açar, açık satırda içindeki ilk şeye girer; sol ok açık satırı katlar, başka her satırda o satırı tutan değeri açan satıra çıkar. Return ve boşluk satırı katlar ve açar.
- **İlk açılış.** `expandedDepth` başta kaç düzeyin açık olduğunu söyler: `1` metnin kendi değerini açar ve içindekileri katlanmış bırakır, `2` onları da açar. Verilmezse her düzey açıktır. Başka bir derinlik vermek görünümü oradan yeniden başlatır.
- **Ekranın durumu.** `expanded` alan biçimde açık nesnelerin ve dizilerin yolları ekranın durumudur: bir satıra basılınca açık olması gereken yeni küme bağa yazılır, görünüm kendiliğinden bir şey değiştirmez.
- **Yollar.** Bir yol bir JSON Pointer'dır (RFC 6901): metnin kendi değeri boş metindir, `user` üyesi `/user`, onun `tags`'inin ilki `/user/tags/0`. `PantrixJsonView.paths(of:depth:)` bir belgeyi istenen derinliğe kadar açan yolları verir.
- **Seçim.** `onSelect` verilen görünümde bir değerin başladığı satır seçilir, ağacın satırı gibi: satıra basmak onu seçer, katlanan satırın başındaki oka ya da biraz ötesine basmak katlar ve açar. Klavyede Return odaktaki satırı seçer, boşluk katlar. `selectedPath`'in satırı baştan sona dolgusuyla, üstünde okunan tek renkle çizilir, VoiceOver seçili olduğunu duyar ve tuşlar belgeye henüz gelmemişse ondan başlar. Görünüm kendiliğinden bir şey seçmez: seçilen yol `onSelect` ile bildirilir. Dolgu `PantrixJsonViewColors.selectedContainer`, yazı `selectedContent`'tir.
- **Bir satıra kaydırma.** Görünümü `PantrixJsonViewState` kaydırır: `scrollToPath(_:)` bir değerin satırını en kısa yoldan ekrana getirir; yukarıdaki satır görünümün üstüne, aşağıdaki altına gelir, ekrandaki yerinde kalır. Katlanmış bir değerin içindeki satırın yolunu önce açar: neyin açık olduğunu kendisi tutan görünüm kendisi açar, `expanded` alan görünüm yolu bağından ister. Başka biçimlerin ya da uygulamanın kendi kurduğu düğümlerin ağacı `PantrixLazyTreeView`'dür.
- **Arama.** `search` aradığını adlarda ve değerlerde, büyük küçük harfe bakmadan işaretler; içinde aranandan bir şey olan katlanmış bir değer bütünüyle işaretlenir. Görünüm, kaydığı yerde, bulduklarının ilkini ekrana getirir. Neyin açık olduğunu kendisi tutan görünüm, içinde aranandan bir şey olan değerleri de açar; okuyucunun katladığı katlı kalır. `expanded` alan biçimde açmak ekranın işidir: açılacak yolları `PantrixJsonView.paths(of:holding:language:)` verir. İşaretin dolgusu `PantrixJsonViewColors.match`'tir.
- **Satır numaraları.** `lineNumbers` her satırın başına numarasını yazar: belge bütünüyle açıkken taşıdığı numarayı. Katlanmış bir değer açıldığı satırın numarasını korur ve ardındaki satır, katlanan satırların biteceği yerden sürer. Numaralar satırla birlikte kopyalanmaz ve VoiceOver onları atlar.
- **Genişlik.** Görünüm kendisine verilen genişliği doldurur; sığmayan satır kendi altında sürer. Bir satır, ne kadar derinde olursa olsun, görünümün genişliğinin yarısından fazla içeri girmez.
- **Bölünmeyen satırlar.** `softWrap: false` her değeri tek satırda tutar: görünüm genişliğini korur ve belge yana kayar. Bölünmeyen bir satır yarı genişlikte tutulmaz, girintisinin tamamı kadar içeridedir.
- **Yükseklik.** `.frame(height:)` ile yükseklik verilen görünümde belge o yüksekliğin içinde kayar. 300 satırı geçen bir belgenin yalnızca ekrandaki satırları kurulur: binlerce satırlık bir belge böyle gösterilir. Yükseklik verilmeyen görünüm, kayan bir sayfada, belgenin tamamı açıkken 300 satırı geçmiyorsa gösterdiği satırlar kadar yüksektir; daha uzun bir belgede pencereden yüksek olmaz ve onun içinde kayar.
- **Kaydırma çubukları.** Belge kayarken görünüm, iOS'un kendi listeleri gibi ince çubuklar gösterir: yan kenarında, yana kayan belgede alt kenarında da. Çubuk belgenin ne kadarının ekranda olduğunu ve neresinde durulduğunu söyler.
- **Kopyalama ve seçme.** Görünümün sağ üst köşesindeki düğme belgenin tamamını, açık bir görünümün yazdığı gibi kopyalar: her satırda bir değer, her düzeyde iki boşluk, ekranda ne katlanmış olursa olsun. Kopyalayınca iki saniye bir onay işareti gösterir ve bunu VoiceOver'a da söyler; `onCopy` belgenin panoya ulaşıp ulaşmadığını bildirir. Basılmayan bir satırın üstünde tutulan parmak sistemin kendi menüsünü açar, menü o satırın bütününü kopyalar. `copyable: false` düğmeyi, `selectable: false` bu menüyü kaldırır.
- **Yazı yönü.** Belge her dilde soldan sağa yazılır, kod gibi.
- **JSON olmayan metin.** Olduğu gibi gösterilir; üstündeki satır okumanın nerede durduğunu, satır ve sütunla, temanın dilinde söyler.
- **Renk.** Temanın kendi zeminlerinde her tür değerin, temanın rollerinden, kendi rengi vardır: bir sayı, rakamlardan oluşan bir metin değerinden tırnaklarına bakılmadan ayırt edilir. Temanın bir rol renginin üstünde belgenin tamamı orada okunan tek renkle yazılır. `PantrixJsonViewColors` ile verilen renk kullanılır, verilmeyen temanınki kalır.
- **Boyut.** Bir satırın yazısının üstünde ve altında 4 punto vardır ve satır temanın kod yazısıyla 28 punto olur; Dynamic Type onu uzatır. Bir düzey 12 punto içeridedir. Köşeler kartınkilerdir. Her birini `PantrixJsonViewStyle` değiştirir.
- **VoiceOver.** Katlanan satır bir düğmedir ve genişletilmiş mi, daraltılmış mı olduğunu söyler. Adını, katlanmışsa içinde kaç şey olduğunu ve kaçıncı düzeyde olduğunu söyler, son ikisini temanın sözleriyle: "items, Öğe sayısı: 2, Düzey 2". Metnin kendi değerinin adı yoktur: açıkken yalnızca "Düzey 1" der. Öteki satırlar yazıldıkları gibi okunur; açık bir değeri kapatan satır atlanır.
- **Otomasyon.** `tagKey` ile görünüm `JsonView_<tagKey>`, bir satırı `JsonView_<tagKey>.Row_<path>` olur: yol yazıldığı gibidir (`Row_/user/tags/0`), metnin kendi değeri `Row_root`'tur. JSON olmayan metnin üstündeki satır `JsonView_<tagKey>.Note_fault`, kopyalama düğmesi `JsonView_<tagKey>.Button_copy` olur. Bir basış, satırın düzeyiyle, `expand` ya da `collapse` olarak; bir seçim, satırın düzeyiyle, `select` olarak; bir kopyalama, panoya ulaşıp ulaşmadığıyla, `copy` olarak bildirilir. Belgeden hiçbir şey bildirilmez.

## JsonViewResponse: Bir yanıt
En yalın hâli: bir JSON metni, bir de otomasyon anahtarı. Görünüm metni okunacak biçimde dizer: her satırda bir değer, her düzey kendisini tutandan içeride. Adlar ve metin değerleri tırnaklarıyla, parantezler ve virgüller yerinde durur: açık bir belgenin gösterdiği belgenin kendisidir. Sayılar metinde yazıldığı gibidir, `249.90` son sıfırını korur.

Her tür değer kendi rengindedir: metin değerleri, sayılar, `true`, `false` ve `null`. Nesnelerin ve dizilerin ilk satırı bir düğmedir: `"items"` satırına bas, dizi tek satıra katlanır ve içinde kaç şey olduğunu yazar. Yeniden bas, açılır.

## JsonViewDepth: İlk açılışta ne kadarı açık
`expandedDepth` belgenin başta kaç düzeyinin açık olduğunu söyler. `1` metnin kendi değerini açar ve içindeki her şeyi katlanmış bırakır; `2` onları da açar; verilmezse her düzey açıktır.

Neyin açık olduğunu görünüm kendisi tutar: bir satıra basıp katladığın ya da açtığın öyle kalır. Başka bir derinlik verilince görünüm oradan yeniden başlar: `"customer"` satırına bas, sonra başka bir derinlik seç.

## JsonViewLongDocument: Yüksekliği verilen uzun bir belge
Birkaç yüz satırlık bir belge, 280 punto yüksekliğinde bir yerde. Yükseklik görünüme `.frame(height:)` ile verildi: belge o yüksekliğin içinde kayar ve yalnızca ekrandaki satırlar kurulur. Binlerce satırlık bir belge de böyle gösterilir.

Yükseklik verilmeseydi görünüm, bu sayfa gibi kayan bir sayfada, 300 satırı geçen bu belgeyle pencerenin yüksekliğini alır ve onun içinde kayardı. 300 satırı geçmeyen bir belgeyle gösterdiği satırlar kadar yüksek olurdu: yüksekliği verilmeyen öteki örneklerde öyledir. Metin yalnızca değiştiğinde yeniden okunur; burada bir kez kurulur ve bir `@State`'te tutulur.

## JsonViewSearch: Arama
`search` aradığını adlarda ve değerlerde bulur, büyük küçük harfe bakmadan, ve üç şey yapar: bulduğunu işaretler, onu tutan değerleri açar ve görünümün kaydığı yerde bulduklarının ilkini ekrana getirir.

Belge kırk sekiz siparişlik bir dizidir, 240 punto yüksekliğinde bir yerde, ve yalnızca ilk düzeyi açıktır: her sipariş tek satıra katlanmış durur. Alana `returned` yaz: iade edilen dört sipariş açılır, sözcük dördünde de işaretlenir ve görünüm ilkine, on ikinci siparişe kayar. Alanı boşalt: işaretler kalkar ve aramanın açtığı siparişler yeniden katlanır.

## JsonViewLineNumbers: Satır numaraları ve bölünmeyen satırlar
`lineNumbers` her satırın başına numarasını yazar: belge bütünüyle açıkken taşıdığı numarayı. `"request"` satırına bas: katlanan değer açıldığı satırın numarasını, 4'ü, korur ve ardındaki satır 9'dan sürer.

`"signature"` değeri karta sığmayacak kadar uzundur. Başta satır kendi altında sürer ve tek bir numara taşır. Anahtarı kapat: `softWrap: false` her değeri tek satırda tutar, görünüm genişliğini korur ve belge yana kayar.

## JsonViewCopy: Kopyalama ve seçme
Görünümün sağ üst köşesindeki düğme belgenin tamamını kopyalar: ekranda katlanmış olanı da, açık bir görünümün yazdığı gibi, her satırda bir değer ve her düzeyde iki boşlukla. Kopyalayınca düğme iki saniye bir onay işareti gösterir.

`onCopy` belgenin panoya ulaşıp ulaşmadığını bildirir: burada kartın "Son olay" satırına yazılır. VoiceOver kopyalandığını kendiliğinden duyar, bunu ona ekranın söylemesi gerekmez.

Üstteki görünümde katlanmayan bir satır tek başına da kopyalanır: parmağını üstünde tut, sistemin kendi menüsü o satırın bütününü kopyalar. Alttaki görünüm aynı belgedir: `copyable: false` düğmeyi kaldırır, `selectable: false` bu menüyü kapatır.

## JsonViewControlled: Ekranın kendi düğmeleriyle
`expanded` alan biçimde neyin açık olduğunu ekran tutar, bir accordion'ın bölümlerinde olduğu gibi: görünüme açık nesnelerin ve dizilerin yollarının bağı verilir, bir satıra basılınca görünüm açık olması gereken yeni kümeyi oraya yazar. Görünüm kendiliğinden hiçbir şeyi değiştirmez.

Durum `PantrixJsonView.paths(of:depth:)` ile, 1 derinliğinde kuruldu: yalnızca metnin kendi değeri açık. "Hepsini aç" belgenin bütün yollarını koyar, "Hepsini kapat" kümeyi boşaltır: açık hiçbir şey kalmaz ve belge tek satıra iner. Her değişiklik, kaç yolun açık olduğuyla birlikte, kartın "Son olay" satırına yazılır.

Bir yol bir JSON Pointer'dır: metnin kendi değeri boş metin, `notifications` üyesi `/notifications`, `shortcuts`'un ilki `/shortcuts/0`.

## JsonViewSearchControlled: Arama, ekranın kendi durumuyla
`expanded` alan biçimde arama yalnızca işaretler; bulduğunu açmak ekranın işidir. `PantrixJsonView.paths(of:holding:language:)` içinde aranandan bir şey olan değerlerin yollarını verir ve ekran onları kendi kümesine ekler.

Alana `ctrl` yaz: `shortcuts` dizisi ve içindeki iki nesne açılır, `Ctrl` ikisinde de işaretlenir. Arama sürerken bu satırlar katlanmaz: aramanın yolları kümeye her seferinde yeniden eklenir. Alanı boşalt: açık olan yine yalnızca ekranın kümesidir.

## JsonViewSelection: Seçilen satır ve ona kaydırma
Seçilen satır ve ona kaydırma: bir görünüm bir metnin yanında böyle yürür. Metnin imlecinin durduğu değer görünümün seçili satırıdır, görünümde seçilen satır da imlecin gideceği yer. Burada metnin yerini iki düğme tutar.

Belge kırk siparişlik bir dizidir, 240 punto yüksekliğinde bir yerde, ve yalnızca ilk düzeyi açıktır. `/36/status`'a bas: otuz yedinci sipariş açılır, görünüm en kısa yoldan onun `status` satırına kayar ve satır seçili olarak, baştan sona dolgusuyla çizilir. `/7/total`'a bas: yukarıdaki satır görünümün üstüne gelir. Bir satıra basmak onu seçer, satırın başındaki ok katlar ve açar; seçilen yol kartın "Son olay" satırına yazılır.

## JsonViewNotJson: JSON olmayan bir metin
Son üyesinden sonra bir virgül kalmış bir metin: JSON değildir. Görünüm okuyamadığı metni saklamaz, olduğu gibi, satır satır gösterir. Üstündeki satır, temanın dilinde, okumanın nerede durduğunu söyler: satır ve sütun, ikisi de birden sayılır.

Burada okuma dördüncü satırın ilk karakterinde durur: virgülden sonra bir ad beklenirken kapanış parantezi gelir.

## JsonViewInACard: Bir kartın içinde, kendi renkleriyle
Görünümün kendi dolgusu ve kenarı vardır: dolgu temanın `surface`'ı, kenar temanın `divider`'ıdır. İkisi de olan bir kartın içinde `colors` ikisini de saydam verir. Verilen renk kullanılır, verilmeyen temanınki kalır: adlar temanın `textPrimary`'si, parantezler ve virgüller `textSecondary`'sidir; metin değerleri `success`, sayılar `warning`, `true`, `false` ve `null` ise `primary` rolünün rengindedir.

`style` görünümün geometrisini değiştirir; yalnızca verilen alanlar değişir. Burada satırlar kartın iç boşluğunun bittiği yerden başlasın diye `horizontalPadding` sıfır verildi, her düzey de 24 punto içeride: `indent`.
