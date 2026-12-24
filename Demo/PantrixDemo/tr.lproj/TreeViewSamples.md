Dalları açılıp kapanan bir hiyerarşi: klasörler ve dosyalar, kategoriler, bir belgenin başlıkları.

Hangi dalların açık olduğu ekranın durumudur: ağaca açık dalların anahtarlarının bağı verilir (`expanded`), bir dal açılınca ya da kapanınca ağaç yeni kümeyi oraya yazar. Hangi satırların seçili olduğu da öyledir (`selected`). Ağaç kendiliğinden bir şey değiştirmez.

- **Düğümler.** Bir `PantrixTreeNode`'un `key`'i her dilde aynıdır ve bir ağaçta iki düğüm aynı anahtarı taşımaz. Satırda önce `icon`, sonra `label`, sonunda kısa bir yazı (`trailing`: bir sayı, bir dosyanın boyu) durur.
- **Seçim.** `PantrixTreeSelection.none` satıra basınca dalı açar ya da kapatır. `.single` basılan satırı seçer; `.checkbox` satırın onay kutusunu işaretler. Seçim varken satırın başındaki ok kendi basışıyla dalı açıp kapatır. Bir dalın onay kutusu altındaki işaretlenebilen her şeyi işaretler, hepsi işaretliyse temizler; altındakilerin yalnızca bir kısmı işaretli olan dal bir çizgi gösterir. `selected` işaretli bütün düğümleri tutar.
- **Devre dışı.** `enabled: false` olan düğüm seçilemez ve işaretlenemez, soluk yazılır; dalı yine açılıp kapanır.
- **Açınca yükleme.** `hasChildren: true` ve çocukları henüz boş olan düğümün oku çizilir; açılınca ekran çocuklarını yükler. Anahtarı `loading`'deyken okun yerinde dönen bir gösterge durur.
- **Süzme.** `filter` boşluktan fazlasını tutarken ağaç adında onu taşıyan satırları ve onların durduğu dalları gösterir; bulunan harfler işaretlenir, büyük küçük harf temanın diline göre karşılaştırılır (Türkçede İ ile i, I ile ı). Bu dallar süzme boyunca açıktır, okuyucu yine kapatabilir. Aranan şeyi taşıyan düğümün altındakilerin hepsi görünür. Hiçbir şey bulunmazsa ağaç satır göstermez; ne söyleneceği ekranın işidir.
- **Kılavuz çizgileri.** `guides` açık her dalın okundan altındakilerin boyunca soluk bir çizgi indirir.
- **Klavye.** Bağlı bir klavye için ağaç tek duraktır. Aşağı ve yukarı ok satırdan satıra, Home ve End ilk ve son satıra gider. Satır yönünde ok dalı açar, açık dalda ilk çocuğa gider; öteki ok açık dalı kapatır, başka bir satırda üstündeki dala gider. Bir harf o harfle başlayan sonraki satıra gider, `*` yanındaki bütün dalları açar. Return ve boşluk satıra basar.
- **VoiceOver.** Bir satır adını, sonundaki yazıyı, bir dalsa genişletilmiş olup olmadığını, kapalı bir dalın kaç çocuğu olduğunu ve kaçıncı düzeyde durduğunu temanın sözleriyle söyler. Basınca bir şey yapan satır bir düğmedir, seçilen ya da işaretlenen satır seçilidir; seçim varken dalı açıp kapatmak satırın eylemleri arasındadır.
- **Bir satırın taşıdıkları.** `PantrixTreeNode(styledLabel:)` etiketi kendi biçimleriyle çizer; `PantrixTreeViewStyle(labelRole:)` etiketleri başka bir yazıyla yazar; ağacın `trailing`'i her satırın sonuna bir şey çizer. Üçü de "Lazy Tree View" sayfasında gösterilir.
- **Boyut.** Ağaç verilen genişlik kadar geniş, açık satırları kadar uzundur ve kaydırmaz: kaydıran bir sayfada durur. Açık her satır kurulur; binlerce açık satırı olan bir ağaç `PantrixLazyTreeView`'dür, yalnızca görünen satırlarını kurar. Bir dalın çocukları temanın hareketiyle gelip gider.
- **Bir satırın boyu.** Satır iOS'un kendi liste satırıdır: 44 punto yüksektir ve bundan alçak olmaz, bir parmağa o kadarı gerekir; Dynamic Type onu uzatır. Her düzey 20 punto içeri girer.
- **Renk.** `PantrixTreeViewColors` dolguyu, yazıyı, seçili satırı, kılavuz çizgilerini ve bulunan harflerin zeminini verir. Dolgusu olmayan ağaç arkasındakinin üstünde durur ve bir dolgunun üstünde o dolgunun verdiği renkle yazılır.
- **Otomasyon.** `tagKey` ile ağaç `TreeView_<tagKey>`, bir satırı `TreeView_<tagKey>.Node_<key>` olur; düğümün anahtarı küçük harf ve rakamla yazılır. Basışlar düğümün anahtarıyla `expand`, `collapse`, `select`, `check` ve `uncheck` olarak bildirilir.

## TreeViewFiles: Klasörler ve dosyalar
Bir projenin klasörleri ve dosyaları, biri seçili. Satıra basmak onu seçer; klasörün önündeki ok onu açar ya da kapatır. Her dosyanın boyu satırın sonunda yazar. Açık klasörler ve seçilen dosya ekranın durumudur: her biri bir `@State`'te duran iki anahtar kümesi.

## TreeViewPermissions: Onay kutularıyla izinler
Onay kutularıyla izinler. Bir dalı işaretlemek altındaki her izni işaretler; altındakilerin bir kısmı işaretli olan dal bir çizgi gösterir. "Kullanıcıları sil" devre dışıdır: işaretlenemez, dalı onu değiştirmez, ve onun yüzünden Kullanıcılar dalı hiçbir zaman tam işaretli olmaz.

## TreeViewFiltered: Süzme ve kılavuz çizgileri
`filter` alana yazılanı adlarda arar: bulunan satırlar ve durdukları dallar görünür, bulunan harfler işaretlenir. Büyük küçük harf temanın diline göre karşılaştırılır: Türkçede "ı" yazınca "Işıklandırma" bulunur. Kılavuz çizgileri (`guides`) açık dalların altındakileri birbirine bağlar.

## TreeViewLazy: Açınca yüklenen dallar
Açınca yüklenen dallar. Klasörlerin çocukları baştan bilinmez (`hasChildren: true`, `children` boş); bir klasör açılınca ekran onu `loading`'e koyar ve çocuklarını yükler, bu sırada okun yerinde dönen bir gösterge durur. Burada yükleme yarım saniye bekleyerek taklit edilir.

## TreeViewOutline: Bir belgenin başlıkları
Seçimi olmayan bir ağaç, bir belgenin başlıkları: satıra basmak bölümü açar ya da kapatır. Bağlı bir klavyede oklar satırlarda gezer, bir harf o harfle başlayan başlığa gider, `*` yanındaki bütün bölümleri açar.

## TreeViewOnAFill: Bir dolgunun üstünde, kendi ölçüleriyle
Bir dolgunun üstünde ve kendi ölçüleriyle: ağacın dolgusu yoktur, birincil rolün yumuşak dolgusunun üstünde o dolgunun verdiği renkle yazılır. `PantrixTreeViewStyle` satırları ve girintiyi büyütür; 44 puntonun altında bir `rowHeight` satırları alçaltmazdı, çünkü bir parmağa o kadarı gerekir.

## TreeViewOwnColors: Kendi renkleriyle
Kendi renkleriyle: `PantrixTreeViewColors` ağacın zeminini, yazısını, seçili satırı, girinti çizgilerini ve süzmenin bulduğu yazıyı boyar. Burada seçili satır ve çizgiler markanın değil bilginin rengindedir.
