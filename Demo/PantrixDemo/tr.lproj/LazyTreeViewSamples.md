Kendi alanında kayan, binlerce satırlık bir hiyerarşi: bir belgenin değerleri, bir projenin dosyaları, binlerce başlıklı bir taslak. Yalnızca görünen satırlar kurulur; yüz bin açık satırlı bir ağaç ekranın gösterdiği kadarını kurar. Kaydıran bir sayfada duran birkaç düzine satırlık ağaç `PantrixTreeView`'dür.

- **Kardeşi.** Satırları `PantrixTreeView`'ünkilerle aynıdır: açık dallar ve seçili satırlar ekranın durumudur (`expanded`, `selected`), seçim, onay kutuları, açınca yükleme (`loading`), süzme (`filter`) ve kılavuz çizgileri (`guides`) orada nasılsa burada da öyledir.
- **Kaydırma.** Satırları `PantrixTreeViewState` kaydırır. `scrollToKey(_:)` görünen bir satırı en kısa yoldan görünüme getirir: aşağıdaki satır alta, yukarıdaki üste gelir, görünendeki yerinde kalır. Kapalı bir dalın içindeki satır, dalı açılıp ağaç onu gösterince getirilir: dal açılır ve satır aynı anda istenir.
- **Bir satırın taşıdıkları.** `PantrixTreeNode(styledLabel:)` etiketi kendi biçimleriyle çizer, bir belgenin sözdizimi renkleri gibi; metni `label`'ınkiyle aynıdır, süzmenin bulduğu harfler onun üstüne işaretlenir. `PantrixTreeViewStyle(labelRole:)` etiketleri başka bir yazıyla, kodunkiyle yazar. Ağacın `trailing`'i her satırın sonuna, düğümün kendi yazısından sonra bir şey çizer: bir etiket, bir değerin türü. Satırla birlikte okunur, kendi basışı yoktur.
- **Bir satırın eylemi.** `rowAction` satırın sonuna bir düğme koyar, bir `PantrixTreeRowAction`: ona basmak satırı seçmez. Bağlı bir klavyede onu `⇧↩` çalıştırır, VoiceOver satırın eylemleri arasında bulur.
- **Klavye.** Bağlı bir klavye için ağaç tek duraktır: tuşların en son durduğu satır, o yoksa seçili satır ya da ilk satır. Oklar, Home, End, harfler ve `*` kardeşindeki gibi gezer, ağaç vardıkları satıra kayar.
- **Hareket.** Açılan ve kapanan dalların satırları temanın hareketiyle gelip gider, altlarındaki satırlar onunla kayar. İki binden çok satır gösteren bir ağaçta hemen yerlerindedirler.
- **Boyut.** Ağaç verilen genişlik kadar geniştir. Verilen alana kadar açık satırları kadar uzundur, satırları onun içinde kayar. Kaydıran bir sütunda kendi boyu verilir, `.frame(height:)`.
- **Bir kaynaktan.** Bir liste olarak verilemeyecek kadar büyük bir ağaç `source` alır: bir `PantrixTreeSource` her açık dalın kaç çocuğu olduğunu ve sıradaki çocuğunu verir, ağaç yalnızca görünen satırların düğümünü ister. Süzme ve onay kutuları bütün düğümleri okuyacağı için bu biçimde yoktur.
- **Otomasyon.** `tagKey` ile ağaç `LazyTreeView_<tagKey>`, bir satırı `LazyTreeView_<tagKey>.Node_<key>` olur; orada düğümün kendi `tagKey`'i, yoksa anahtarı durur: etiket onu küçük harf ve rakamla yazar. Basışlar düğümün anahtarıyla `LazyTreeView` olayı olarak bildirilir.

## LazyTreeViewOrders: On bin satırlık bir belge
Yüz siparişin her birinde yüz kalem: on bin satırdan fazlası, yalnızca görünenleri kurulur. "Seçiliye git" seçili kalemi görünüme getirir. "Sipariş 73, kalem 42" o siparişin dalını açar, kalemi seçer ve onu aynı anda ister: ağaç onu gösterince oraya kayar.

## LazyTreeViewDocument: Kod yazısında anahtarlar, sonda türleri
Bir kişinin JSON belgesi: anahtarlar temanın birincil renginde (`styledLabel`), etiketler kodun yazısında (`PantrixTreeViewStyle(labelRole: .code)`), her değerin türü satırın sonunda bir etiketle (`trailing`).

Bir bağlantı olan değerin satırının bir eylemi var (`rowAction`): sondaki düğme bağlantıyı açar ve satırı seçmez. Bağlı bir klavyede odaktaki satırda `⇧↩`, VoiceOver'da satırın eylemleri aynı işi görür. Örnek bağlantıyı açmaz, açılacak adresi altına yazar.

## LazyTreeViewFiltered: On bin satırda süzme
On bin satırda süzme: alana yazılan, adlarda aranır; bulunan kalemler ve durdukları siparişler görünür, bulunan harfler işaretlenir. "kalem 42" yazınca yüz siparişin her birinden bir kalem kalır.

## LazyTreeViewSource: Bir kaynaktan yüz bin kayıt
Bir kaynaktan yüz bin kayıt (`source`, `PantrixTreeSource`): ağaç her açık dalın kaç çocuğu olduğunu ve sıradaki çocuğunu kaynaktan ister, düğümü yalnızca satırı görünmek üzereyken kurar; kaydırılıp geçilen satırlar hiç kurulmaz. "Kayıt 50000'e git" o kaydın yerini kaynağın anahtardan söylediği sıradan bulur (`index(of:under:)`).

"Arşiv"in çocukları henüz yüklenmedi: düğümü kaç tane olacağını söyler (`PantrixTreeNode(childCount:)`) ve VoiceOver kapalı satırda bunu duyar. Açınca okunun yerinde bir yükleme göstergesi döner.
