Bir listeden birden çok seçim: bir sayfanın daraltıldığı projeler, bir dükkânın açık olduğu günler. Bir select'in kutusu ve listesidir; farkı satırlarındadır: her seçenek bir onay kutusudur, basmak işaretler ya da işareti kaldırır ve liste bir sonraki seçim için açık kalır. Dışına basmak, Escape ve kutunun kaydırılıp görünmez olması listeyi kapatır.

Seçim bileşenin değil uygulamanındır: `selected` bağı işaretlilerin kümesini tutar ve bir satıra basmak yeni kümenin tamamını oraya yazar.

- **Kutudaki yazı.** Kutu, işaretlilerin etiketlerini seçeneklerin sırasıyla ve aralarında virgülle gösterir; sığmayanı tek satırda keser. Hiçbiri işaretli değilken `placeholder` görünür.
- **Özet.** `valueText` verilirse kutu, bir şey işaretliyken etiketlerin yerine onu yazar: bir sayı ya da hepsi için tek bir söz.
- **Arama.** `searchable` listeye, seçenekleri etiketine göre daraltan bir arama alanı koyar. Alana yazılırken oklar eşleşen satırlar arasında gezer, Return okların durduğu satırı işaretler ya da işaretini kaldırır.
- **Seçenekler.** Seçenekler select'in `PantrixSelectOption`'ıdır: bir değer, bir etiket, istenirse bir ikon. `enabled: false` olan seçenek listede kalır ve okunur, ama işaretlenemez.
- **Klavye.** Select'inkidir: bağlı bir klavyede oklar satırlar arasında gezer ve sondan başa döner, Home ve End ilk ve son satıra gider. Return ve boşluk işaretler ya da işareti kaldırır.
- **Form.** `field` alan `PantrixMultiSelect` seçimlerini, hatasını ve otomasyon anahtarını formun alanından alır: alanın değeri işaretlilerin kümesidir.
- **Hata ve devre dışı.** `error` ve `.disabled(true)` select'teki gibidir: hata kutunun kenarını, etiketini ve alttaki metni `danger` rolüne çevirir; devre dışı kutu odak almaz ve liste açılmaz.
- **Renkler ve stil.** Select'in stilini ve renklerini paylaşır: `PantrixSelectStyle` ve `PantrixSelectColors`, kutusu için `PantrixTextFieldStyle` ve `PantrixTextFieldColors`. Select'lerini yeniden biçimlendiren bir ürün bunları da biçimlendirmiş olur. Onay kutuları temanın renginde kalır.
- **Otomasyon.** `tagKey` kutuyu `MultiSelect_<tagKey>`, listesini `MultiSelectList_<tagKey>`, arama alanını `MultiSelectSearch_<tagKey>` diye etiketler. Seçenekler kutunun içinde adlandırılır: `MultiSelect_projects.MultiSelectOption_compose`.

## MultiSelectProjects: Projeler
Bir listeyi projelere göre daraltan süzgeç. Her satır bir onay kutusudur: basmak işaretler ya da kaldırır ve liste açık kalır. Kutu, işaretlilerin etiketlerini seçeneklerin sırasıyla gösterir; hiçbiri işaretli değilken yer tutucuyu. Burada hiçbiri işaretli değilken bütün projeler gösterilir, kutu da bunu yer tutucusuyla söyler.

Etiketi yoktur; adını VoiceOver'a `accessibilityLabel` söyler. Kartın "Son olay" satırı her basıştan sonra kaçının işaretli olduğunu yazar; öteki örneklerin çoğunda da aynı satır vardır.

## MultiSelectSummary: Özet metni
`valueText` verilince kutu, bir şey işaretliyken etiketlerin yerine onu yazar: burada "5 gün". Çok seçenek işaretlenince kutu taşmaz.

Hiçbiri işaretli değilken yine yer tutucu görünür: bütün günlerin işaretini kaldır, kutu "Kapalı" yazar.

## MultiSelectSearchable: Aranabilir
`searchable: true` listeye bir arama alanı koyar: yazdıkça seçenekler daralır. Alana yazılırken oklar eşleşen satırlar arasında gezer, Return okların durduğu satırı işaretler ya da işaretini kaldırır; liste açık, arama yerinde kalır.

Aramada görünmeyen seçenekler işaretini korur: birkaç dil işaretle, sonra başka bir şey ara. Kutudaki etiketler ve kartın "Son olay" satırındaki sayı değişmez.

## MultiSelectPartlyDisabled: Kısmi devre dışı
`PantrixSelectOption(enabled: false)` tek bir seçeneği kapatır: seçenek listede kalır ve okunur, ama basılmaz ve ok tuşları onu atlar. Onay kutusu da devre dışı renklerle çizilir.

## MultiSelectInAForm: Form alanı
`field` alan `PantrixMultiSelect` bir formun alanına bağlıdır: alanın değeri işaretlilerin kümesidir, hatası yardım metninin yerini alır, adı otomasyon anahtarıdır (`MultiSelect_roles`). En az birinin işaretlenmesini `.satisfies` kuralı ister.

Hiçbirini işaretlemeden "Davet et"e bas: kutu hatalı olur, yardım metninin yerinde kuralın mesajı durur. Bir rol işaretle ve işaretini kaldır: son işaret kalkınca hata hemen geri gelir, çünkü bir satıra her basış alanı denetler.

## MultiSelectErrorAndDisabled: Hata ve devre dışı
`error: true` ve `.disabled(true)` select'teki gibidir. Hatalı kutunun kenarı, etiketi ve alttaki metni temanın `danger` rolündedir ve VoiceOver metni kutunun adıyla birlikte okur. Devre dışı kutu devre dışı renklerle çizilir, odak almaz ve listesi açılmaz; neyin işaretli olduğunu yine gösterir.

## MultiSelectOwnColors: Kendi renkleri
`colors` bir `PantrixSelectColors` alır ve listenin zeminini, yazısını ve kenarını değiştirir; `fieldColors` bir `PantrixTextFieldColors` alır ve kutunun odaklı kenarını değiştirir. Burada liste uygulamanın kendi morunun yumuşak dolgusundadır.

Onay kutuları temanın renginde kalır. Seçili satırın dolgusu (`selectedContainer`) burada kullanılmaz: çok seçimli listede seçim onay kutusuyla gösterilir, satır doldurulmaz.

## MultiSelectOwnStyle: Stil
Stil de select'inkidir: `style` listenin (`PantrixSelectStyle`), `fieldStyle` kutunun (`PantrixTextFieldStyle`) geometrisidir. Burada listenin satırları 56 puntodur (`itemHeight`), liste en çok 240 punto olur ve sığmayan seçenekler içinde kayar (`maxHeight`). Kutunun köşeleri tam yuvarlaktır: `PantrixTextFieldStyle(shape: .full)`.

Yalnızca verilen alanlar değişir; gerisi temanın stilinden gelir.
