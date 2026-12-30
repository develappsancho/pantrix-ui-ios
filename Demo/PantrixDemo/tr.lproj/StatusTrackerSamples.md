Bir dizi adım, bir sıra blok olarak: her blok, o adımda olanın renginde. Bir hizmetin ayakta olduğu günler, geçen derlemeler: kötü olanların nerede olduğu bir bakışta görülür, hangileri olduğu gösterilince okunur.

Her `PantrixStatusBlock` bir ad ve bir renktir. Bloklar satırın başından yan yana dizilir ve her biri genişlikten eşit pay alır. Rengi verilmeyen blok grafiğin kılavuz renginde çizilir: hakkında bir şey bilinmeyen adım.

- **Gösterilen blok.** Dokunulan ya da imlecin altındaki bloğun adı, renginin yanında, sıranın altına yazılır; ötekiler soluk çizilir. Parmakla, gösterilen bloğa yeniden dokunmak onu bırakır.
- **Alttaki satır.** `caption: false` ile ad yazılmaz. Satırın yeri, bir blok gösterilse de gösterilmese de tutulur: sıra yerinden oynamaz.
- **Yarısı dolu.** `PantrixStatusBlock`'un `fraction`'ı bloğun ne kadarının kendi renginde olduğudur, altından yukarı; kalanı kılavuz rengindedir. Ne kadar olduğunu adı da söyler: VoiceOver yalnızca onu duyar.
- **İşaretli aralık.** `highlighted` bir aralığın bloklarının altına çizgi çizer: ekranda gösterilen günler gibi. Gösterilen bloktan bağımsızdır; VoiceOver o blokların seçili olduğunu söyler.
- **Klavye.** Bağlı bir klavye için sıra tek duraktır: oklar bloktan bloğa gider ve uçlarda durur, Home ve End ilk ve son bloğa gider, Escape bırakır, Return ve boşluk gösterilen bloğa basar.
- **Basmak.** `onSelect`, basılan bloğun sıfırdan sayılan yerini verir.
- **Durum.** Gösterilen blok `PantrixChartState`'te, `x`'i bloğun yeri olan bir seçim olarak durur.
- **Ekran okuyucu.** VoiceOver sıranın `accessibilityLabel`'ını, ardından her bloğu adıyla duyar. İki yüzden çok bloğu olan sıra yalnızca adıyla anlatılır.
- **Yön.** Sağdan sola okunan dilde ilk blok sağda durur ve oklar gösterdikleri yöne gider.
- **Dışa aktarma.** `export` sıranın üstüne bir düğme koyar: sıra ekrandaki hâliyle, gösterilen blok olmadan, PNG, SVG ya da PDF dosyası olarak üretilir ve uygulamaya verilir.
- **Otomasyon.** `StatusTracker_<tagKey>`; sıra `.Blocks`, bloklar `.Block_<sıra>`, alttaki satır `.Caption`.

## StatusTrackerPlain: Bir hizmetin günleri
Bir hizmetin son otuz günü: yeşil günlerde ayakta, sarı günlerde yavaş, kırmızı günde kesik; gri günün kaydı yok.

Bir bloğa dokun ya da imleci üstüne getir: günün adı sıranın altına yazılır ve öteki günler solar. Klavyede oklar günden güne gider.

## StatusTrackerPressed: Bir bloğa basmak
`onSelect`, basılan bloğun yerini verir: bir güne bas ya da klavyeyle bir güne gidip Return'e bas, örneğin altındaki satır basılanı yazar. Burada sıranın altındaki ad satırı kapalı (`caption: false`).

## StatusTrackerPartlyFull: Yarısı dolu günler ve gösterilen hafta
Gelecek iki haftanın doluluğu: her blok, o gün ne kadar doluysa o kadar yeşildir (`fraction`), boş günler kılavuz renginde. Alttaki çizgi gösterilen haftadır (`highlighted`): düğmelerle haftayı değiştir, çizgi onunla gider.

## StatusTrackerOwnLook: Kendi ölçülerin
Bir sıranın kendi ölçüleri: bloklar daha yüksek (`trackerHeight`), araları daha açık (`barGap`) ve köşeleri keskin (`barRadius`). Verilmeyen alan temanınki kalır.

## StatusTrackerExported: Dışa aktarma
`export: PantrixChartExport(…)` sıranın üstüne bir dışa aktarma düğmesi koyar: bas ve türü seç (PNG, SVG ya da PDF). Sıra dosyayı üretir ve `onExport`'a verir; altta adı ve boyu, PNG ise resmi görünür, "Dosyayı kaydet" onu sistemin kendi penceresiyle verir.

Dosyada blokların sırası durur; altındaki, gösterilen bloğun adını yazan satır dosyada yoktur.
