Bir liste ve listede açılan öğenin ayrıntısı: yer varsa yan yana, yoksa biri ötekinin yerinde. Gelen kutusu, ayarlar, kişiler, dosyalar: listesi ve ayrıntısı olan her ekranın düzeni.

`PantrixListDetailScaffold` kaç panel göstereceğini kendi yerine bakarak seçer, pencereye değil. Dar bir yerde önce liste görünür; bir öğe açılınca ayrıntı listenin yerini alır, sondan kayarak gelir. Baştaki kenardan kaydırmak ve VoiceOver'ın kapatma hareketi listeye döndürür. Geniş bir yerde ikisi yan yana durur; çok geniş bir yerde ayrıntının yanında üçüncü bir panel açılabilir.

Ne açık olduğunu `PantrixListDetailState` tutar, ekran da onu `@State`'te: cihaz döndürülünce ve pencerenin boyutu değişince kaybolmaz. Liste bir öğeyi `select(_:)` ile açar, ayrıntı `back()` ile kapanır. Bırakıldığı yerde açılacak bir uygulama anahtarı kendisi saklar ve `initialSelectedKey` ile geri verir.

- **Kaç panel.** `compact` ve `medium` bir yerde bir panel, `expanded`'dan itibaren iki, `large`'dan itibaren ekstra panel verilmişse üç. Kitap gibi tutulan katlanan bir iPhone'da her genişlikte iki: liste ve ayrıntı kat yerinde buluşur. Düz açılanda da, ikisine en az genişlikleri kalıyorsa, iki.
- **Tek panelde geri.** Ayrıntı açıkken onun baştaki kenarından kaydırmak, Escape ve VoiceOver'ın kapatma hareketi `back()`'i çağırır. Ayrıntı parmakla birlikte kayar; erken bırakılırsa yerine döner. Geri düğmesi ayrıntının kendisinindir.
- **İki panelde geri uygulamanındır.** Liste yanda dururken scaffold geriye dokunmaz; ekranın kendi geri davranışı çalışır.
- **Boş ayrıntı.** İki panelde açık bir öğe yokken ayrıntının yerinde `emptyDetail` durur.
- **Panellere söylenen.** Her panele bir `PantrixListDetailScope` verilir: `isSinglePane` tek panelde geri düğmesini, `isExtraInSheet` ekstra panelin başlığını göstermeyi seçtirir; `paneCount` kaç panele yer olduğunu söyler.
- **Ekstra panel.** `extra` verilmişse `showExtra()` onu açar: üç panele yer varsa ayrıntının yanında, yoksa scaffold'un kendi yerinde, ayrıntının üstüne sondan kayarak gelen bir sheet'te, başlığı `extraTitle`. Yer değişince açık kalır, ama birinden ötekine geçerken yeniden kurulur: hatırlaması gereken ekranla birlikte tutulur.
- **Klavye birlikte gider.** Yazılan bir alan, üstüne bir panel ya da sheet gelince klavyeyi bırakır, o gidince geri alır.
- **Her panel bir pencere.** Listenin, ayrıntının, yanlarında ya da sheet'te duran ekstra panelin içindekiler o panelin ölçüsünü pencere olarak okur: ortamdaki `\.pantrixWindow`, sınıfları ve temanın `layout(for:)`'u panele göre cevap verir. Duruş pencerenin kalır.
- **Panellerin adı.** `listTitle`, `detailTitle` ve `extraTitle` VoiceOver'ın panellere verdiği adlardır.
- **Listenin genişliği.** `resizable: true` panellerin arasına bir tutamaç koyar: sürüklenir, klavyenin odağı ondayken ok tuşlarıyla kaydırılır, VoiceOver değerini değiştirebilir. Genişlik durumun `listWidth`'inde kalır.
- **Durum korunur.** Yer değişip bir panelden ikiye geçilince liste ve açık ayrıntı aynı görünümler olarak kalır: kaydırma yeri, yazılan metin kaybolmaz.
- **Hareketi Azalt.** Sistem daha az hareket istiyorsa ayrıntı kaymadan açılır ve kapanır.
- **Okuma yönü.** Sağdan sola düzende liste sağdadır; ayrıntı soldan kayarak gelir.

## AdaptiveListDetailInbox: Gelen kutusu
En sık kullanılan biçim: bir ileti listesi ve açılan ileti. Liste bir iletiyi `inbox.select(_:)` ile açar; ayrıntıya açılan iletinin anahtarı verilir.

Karttaki pencere seçicisinden "Dar"ı seç ve bir iletiye bas: ileti listenin yerini alır. Üstündeki geri düğmesi, iletinin baştaki kenarından kaydırmak ve VoiceOver'ın kapatma hareketi listeye döndürür. Geri düğmesi yalnızca tek panelde durur: ayrıntı onu `isSinglePane`'e bakarak gösterir. `listTitle` ile `detailTitle` VoiceOver'ın panellere verdiği adlardır: "Gelen kutusu" ve açılan iletinin konusu.

"Kısa", "Geniş" ya da "Kitap"ı seç: liste ve ileti yan yana durur, açık bir ileti yokken listenin yanında `emptyDetail` görünür. Bir iletiyi açıp "Dar" ile "Geniş" arasında geç: açılan ileti de listenin kaydırma yeri de kalır.

## AdaptiveListDetailSettings: Ayarlar: iki panelde ilk bölüm açık
Ayarlar ekranı: listede bölümler, yanında seçilen bölümün ayarları. İki panelde boş bir ayrıntı yerine ilk bölüm açık durur; tek panelde ise önce bölümlerin listesi görünür.

Bunun için `emptyDetail` bir şey çizmez, ilk bölümü açar: `Color.clear.onAppear { settings.select(…) }`. Boş ayrıntı yalnızca iki panelde gösterildiği için bu tek panelde hiç çalışmaz.

Ayarların değerleri ayrıntıda değil, örnekte tutulur: `values`. Her bölüm açıldığında yeniden kurulur; değerleri ayrıntının kendi `@State`'inde tutulsaydı başka bir bölüme geçip dönünce kaybolurdu. "Dar"da bir anahtarı değiştir, geri dön, bölümü yeniden aç: değer yerindedir.

## AdaptiveListDetailContacts: Kişiler ve yanlarında geçmişleri
Bir kişinin yanında üçüncü bir panel: geçmişi. Ayrıntıdaki "Geçmiş" düğmesi `contacts.showExtra()` ile onu açar.

"Geniş"i seç: üç panele yer vardır ve geçmiş ayrıntının yanında, sonda durur; başlığı ve kapatma düğmesi kendi içindedir. "Kısa"yı seç: iki panele yer vardır, geçmiş scaffold'un içinde, ayrıntının üstüne sondan kayarak gelen bir sheet'te görünür. Sheet'in başlığı `extraTitle`'dır ve kapatma düğmesi sheet'indir; panel kendi başlığını bu yüzden `isExtraInSheet`'e bakarak göstermez. Scrim'e basmak, kapatma düğmesi, Escape, scaffold'un baştaki kenarından kaydırmak ve sheet'i kenarına doğru sürüklemek onu kapatır. "Dar"da da sheet'te açılır.

Sheet açıkken "Geniş"e geç: geçmiş ayrıntının yanına geçer ve açık kalır. Panel orada yeniden kurulur: bir yerden ötekine hatırlaması gereken ne varsa, `contacts` gibi, ekranla birlikte tutulur.

Bir kişiden ötekine geçince geçmiş o kişinin olur; listeye dönülünce, `back()`, geçmiş de kapanır.

## AdaptiveListDetailFiles: Dosyalar: listenin genişliği sürüklenir
Listenin genişliği kullanıcının elinde: `resizable: true` panellerin arasına bir tutamaç koyar. Parmakla ya da imleçle sürükle; bir klavye bağlıyken ve Tam Klavye Erişimi açıkken Tab ile tutamaca gel, ok tuşları 16 puntoluk adımlarla, Home ve End en dar ve en geniş hâline götürür. VoiceOver tutamacı "Liste genişliği" diye okur ve değerini değiştirebilir.

Genişlik `files.listWidth`'te durur; ayrıntıdaki satır onu yazar, "Varsayılana dön" nil ile stilin genişliğine döndürür. Stil burada liste için 280 punto ve en az 200 punto ister: `PantrixListDetailScaffoldStyle(listWidth: 280, minListWidth: 200)`. Liste, ayrıntıya en az 320 punto bırakacak kadar genişleyebilir.

Tutamaç yalnızca iki panelde durur: "Kısa" ya da "Geniş"i seç.

## AdaptiveListDetailFold: Katlanan iPhone'da: kat yerinde buluşur
Katlanan bir iPhone'da liste ve ayrıntı kat yerinde buluşur. Her panel okuduğu pencerenin ölçüsünü ve sınıfını yazar; üstündeki satır ona söyleneni gösterir. Panel kendi penceresidir: "Kitap"ta pencere `expanded`'dır ama 456 puntoluk iki panelin her biri `compact` okur.

"Kitap"ı seç: 951 puntoluk pencere zaten iki panellik genişliktedir, ama liste 360 punto değil, kat yerine kadardır. Aradaki boşluk kat yerinin iki yanındaki 20'şer puntoluk şerittir; hiçbir şey kat yerinin üstüne düşmez. Daha dar bir ekran da kitap gibi tutulunca iki panel alır. Tutamaç yoktur: panelleri kat yeri yerleştirir.

"Masa"yı seç: kat yeri yataydır ve yan yana iki paneli ayırmaz. 669 puntoluk pencere `medium`'dur: tek panel.
