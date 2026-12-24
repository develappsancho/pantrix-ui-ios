Çip küçük bir eylemdir, açılıp kapanan bir süzgeçtir, ya da kullanıcının eklediği ve geri çıkarabildiği bir öğedir: bir alıcı, bir etiket, uygulanmış bir süzgeç.

İki tür `PantrixChip` vardır. `action` alan bir iş yapar, almayan yalnızca bir değeri gösterir; bir çıkarma düğmesi taşıyabilir. `selected` bağını alan bir süzgeçtir: açıktır ya da kapalıdır. `PantrixChoiceChip` ise birinin seçildiği bir sıranın çipidir.

- **Eylem.** `action` verilen çip bir düğmedir ve adı etiketidir. `leadingIcon` etiketin önüne bir ikon koyar.
- **Süzgeç.** Açık süzgeç dolgulu çizilir ve ikonun yerinde bir onay işareti taşır: açık olduğunu yalnızca renk söylemez. VoiceOver seçili ya da değil bir düğme duyar. Çip kendisi bir şey saklamaz: `selected` ne diyorsa odur.
- **Süzgecin kendi yuvaları.** Süzgeç etiketinin önüne `leading`, ardına `trailing` ile ne konursa onu gösterir: bir türün renginde bir nokta, o türden kaç tane olduğu. Önündeki, açık da kapalı da, onay işaretinin yerinde durur: hangi tür olduğunu o, açık olduğunu dolgu söyler. İkisindeki yazı da ikonun renginde çizilir; çip tek bir hedef kalır ve VoiceOver yuvalarda yazanı etiketle birlikte duyar.
- **Tek seçim.** `PantrixChoiceChip` bir sıradan birini seçtirir: seçileni dolgulu çizilir, onay işareti taşımaz ve VoiceOver onu seçili olan diye duyar. Etiketin önüne bir ikon ya da `leading` ile kendi renginde bir işaret, ardına `trailing` ile bir sayı alır; `PantrixChipColors(selectedBorder:)` seçilene bir kenar verir.
- **Çıkarma düğmesi.** `onRemove` çipin sonuna bir çarpı koyar: kendi başına bir hedeftir ve VoiceOver onu etiketle birlikte okur, "Ayşe Yılmaz öğesini kaldır". Çip kendini kaldırmaz; bunu `onRemove` yapar.
- **Yalnızca gösteren çip.** Ne `action` ne `selected` verilen çip bir değeri gösterir; `readOnly: true` verilen süzgeç ya da seçim çipi yalnızca seçileni gösterir: basış ve odak almazlar, ama VoiceOver'a adlarını yine söylerler.
- **Uzun etiket.** Yerine sığmayan etiket üç noktayla biter; ikon ve çarpı bütün kalır.
- **Devre dışı.** `.disabled(true)` çipi ve çarpısını basılamaz yapar; çip temanın devre dışı renkleriyle çizilir.
- **Renkler ve stil.** `colors` yalnızca verdiği renkleri, `style` yalnızca verdiği ölçüleri değiştirir.
- **Boyut.** Çip 32 punto yüksekliğinde bir haptır ve çevresinde bir parmağa gereken kadar yer ayrılır. Sık bir satırda `PantrixChipStyle(reservesTouchTarget: false)` o yerden vazgeçer; çipin hemen dışına gelen basış yine onu bulur.
- **Otomasyon.** `tagKey` verilen çip `Chip_<tagKey>`, çarpısı `ChipRemove_<tagKey>` etiketini taşır. Bir basış `Chip` olayı olarak bildirilir ve olay etiketin metnini hiçbir zaman taşımaz.

## ChipActions: Eylem çipi
İlk biçim: `action` alan çip basılınca bir iş yapan bir düğmedir ve adı etiketidir. En az yazılan hâli ilk çiptir: bir etiket ve bir `action`. İkincisinde `leadingIcon` etiketin önünde durur. Üçüncüsü `.disabled(true)` ile devre dışıdır: soluk çizilir ve basış almaz.

Bir çipe bas: altındaki satır en son hangisine basıldığını söyler.

## ChipFilters: Seçilebilir çip: süzgeçler
İkinci biçim: `selected` bağını alan çip açılıp kapanan bir süzgeçtir. Çip kendisi bir şey saklamaz: bir basış, kullanıcının istediği değeri bağa yazar, açık süzgeçlerin anahtarlarını burada ekranın durumu saklar.

Açık olan dolgulu çizilir ve başında bir onay işareti taşır; açık olduğu yalnızca renkten anlaşılmaz. Simgesi olan süzgeçte, "Favoriler"de, işaret simgenin yerini alır ve çipin genişliği değişmez. Süzgeçler yana kayan bir satırdadır; altındaki satır kaçının açık olduğunu söyler.

## ChipDotFilters: Noktalı ve sayılı süzgeçler: kendi yuvaları
Bir olay listesinin tür süzgeçleri: her tür etiketinin önünde kendi renginde bir nokta (`leading`), ardında kaç olayı olduğu (`trailing`) ile durur. Süzgeçtir, tek seçim değil: birkaç tür birden açılır, açık olana yeniden basmak onu kapatır. Nokta açık çipte de onay işaretinin yerinde kalır; açık olduğunu dolgu söyler. Sayı etiketle birlikte okunur, nokta okunmaz.

Altındaki satır kaç türün açık olduğunu söyler.

## ChipChoices: Tek seçim
Bir sıradan birini seçtiren çipler: bir listenin durum süzgeci ya da bir sayfanın gün aralığı gibi. Seçilen dolgulu ve kenarlı çizilir, onay işareti taşımaz: birden çok onay işareti birden çok seçim varmış gibi söylerdi. VoiceOver her birini bir düğme, seçileni seçili olarak duyar. Seçili çipe yeniden basmak bir şey değiştirmez.

Her biri etiketin önüne kendi renginde bir nokta (`leading`), ardına kaç tane olduklarını (`trailing`) yazar. Altındaki satır hangisinin seçili olduğunu söyler.

## ChipRecipients: Çıkarılabilen çipler: alıcılar
`onRemove` çipin sonuna bir çarpı koyar. Çarpı kendi başına bir düğmedir: VoiceOver "Ayşe Yılmaz öğesini kaldır" der, yani bir satır çarpı birbirinden ayırt edilir. Çip kendini kaldırmaz; alıcıyı listeden çıkaran buradaki koddur.

Çipin kendisine basmak alıcıyı açar, çarpıya basmak açmaz. Alıcılar satıra sığmayınca alt satıra geçer. "Geri getir" hepsini geri koyar.

## ChipConditions: Önünde sessiz bir sözcük: süzgeç koşulları
Bir adımın süzgeçleri: her biri önünde sessiz bir sözcükle yazılan bir koşul, `koşul device_brand = Samsung`. Çıkarılabilen çipin `leading` yuvası ikonun yerine, ikondan büyük olabilen bir sözcük alır; `trailing` etiketin arkasına, çarpıdan önce bir sayı koyar. İkisi de ikonun sessiz rengini alır. VoiceOver sözcükleri etiketle birlikte okur, çarpıyı ayrıca.

## ChipValuesOnly: Yalnızca gösteren çipler
Basılamayan iki çip. "Yalnızca üyeler" bir süzgeçtir ve `readOnly: true` verildi: basış ve odak almaz, ama adını ve açık olduğunu VoiceOver'a yine söyler. `action` verilmeyen "Taslak" yalnızca bir değeri gösterir: VoiceOver için tek bir öğedir.

İkisi de devre dışı değildir: kendi renkleriyle çizilirler, yalnızca basılacak bir şeyleri yoktur.

## ChipLongLabelAndWideChip: Uzun etiket
Yerine sığmayan etiket üç noktayla biter. İkon ve çarpı yerlerini önce alır, etikete kalan verilir: uzun etiket kısalır, simgesiyle çarpısı bütün kalır. Bu çip basılamaz ama çıkarılabilir: `action` verilmeyen çip `onRemove` verilince çarpısını yine taşır.

## ChipDisabled: Devre dışı çipler
`.disabled(true)` çipi basılamaz yapar ve bunu VoiceOver'a da söyler. Devre dışı çip temanın devre dışı renkleriyle çizilir: açık bir süzgeç devre dışı dolguyu alır; dolgusu olmayan çip dolgusuz kalır ve etiketi soluklaşır. Çarpı da çiple birlikte basılamaz olur.

Son çipe `colors` verildi, ama o da ötekiler gibi çizildi: devre dışı bir çip, bir üründe her yerde aynı görünsün diye, kendi renklerini değil temanınkileri kullanır.

## ChipOwnColors: Kendi renkleri
Renkleri dışarıdan verilen iki çip. İlki dolgulu bir eylemdir: dolgusu, etiketi ve simgesi verildi, kenarı `Color.clear` ile kaldırıldı. İkincisi bir süzgeçtir ve yalnızca açıkken çizildiği renkler verildi: kapalıyken temanınkilerle çizilir. Süzgece basıp kapat ve farkı gör.

`PantrixChipColors` yalnızca verilen renkleri değiştirir; verilmeyeni temanın rolü belirler.

## ChipShapeAndStyle: Şekil ve stil
`style` yalnızca bu çipin geometrisini değiştirir; verilmeyen alanlar temanın stilinden gelir. İlk çip stilsizdir: kütüphanenin çipi bir haptır. İkincisinin köşeleri `.small` ile az yuvarlaktır. Üçüncüsününki `.full` ile tam yuvarlaktır; bu kütüphanenin de şeklidir, çipleri köşeli olan bir tema için verilir. Dördüncüsü 40 punto yüksekliğindedir ve etiketinin iki yanında 20 punto boşluk vardır. Sonuncusunun kenarı `borderDash` ile kesiklidir: bir şey eklemeyi öneren çip, eklediği kuralların ardındaki "+ Kural ekle" gibi, ötekilerden böyle ayrılır.
