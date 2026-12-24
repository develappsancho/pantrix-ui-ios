Bir planın görevlerini gösteren grafik: her görev bir satırda, başladığı andan bittiği ana uzanan bir çubuk. Neyin ne zaman yürüdüğünü, nelerin üst üste geldiğini ve her görevin ne kadarının bittiğini gösterir.

- **Görevler.** Grafik görevlerini (`PantrixGanttTask`) satırlarının sırasıyla alır; her görevin bir anahtarı, bir adı, başladığı ve bittiği an vardır; iki an da birer `Date`'tir.
- **Zaman.** Zaman, ilk görevin başından son görevin sonuna, grafik boyunca uzanır. Ekseni yuvarlak anlara işaretlenir (gün, hafta, ay), yeri olduğu kadarına, ve her işarette satırların içinden bir çizgi geçer. Anlar ekranın saatiyle okunur (`pantrixClock`, başkası verilmezse cihazınki) ve temanın diliyle yazılır; `time` (`PantrixChartTime`) başka söylemedikçe.
- **İlerleme.** `progress` veren görevin çubuğunun o kadarı tam renkte, gerisi soluk çizilir.
- **Kilometre taşı.** Başladığı anda biten görev bir andır ve bir baklava olarak çizilir.
- **Bugün.** `today` verilirse ve grafiğin zamanının içindeyse, o anda çubukların üstünden bir çizgi geçer ve satırların üstündeki kendi satırına "Bugün" yazılır. Bunu söyleyecek kendi saati yoktur: grafiğin okunduğu anı çağıran verir.
- **Gruplar.** `group` veren görevler grubun kendi satırının altında toplanır: grubun çubuğu ilk görevinin başından son görevinin sonuna uzanır, uçları aşağı sivrilir; görevlerin adları grubunkinden biraz içeride durur. Grubun adı görevlerin tooltip'inde başlık olur ve VoiceOver da onu söyler.
- **Satırlar.** Aynı `row`'u veren görevler bir satırı paylaşır, zamanda yan yana, ve satır o adla anılır: bir kişinin işleri kendi satırında. Zamanları çakışan görevler satırın içinde alt alta durur ve satır her biri için bir satır boyu uzar. Parmak ya da imleç satırın içinde üstünde durduğu göreve gider; görevler satırı aralarındaki yarı yoldan paylaşır.
- **Döngü.** Birbirinin ardından gelen görevler bir halka kuramaz: kendisinin ardından gelen bir görevin ardından gelen görev reddedilir.
- **Bağımlılıklar.** `after`, görevin ardından geldiği görevlerin anahtarlarıdır: her birinin bittiği yerden bu görevin başladığı yere dik açıyla dönen bir ok çizilir; görev erken başlıyorsa ok alttan ya da üstten dolanır. Grafikte olmayan bir anahtar ya da görevin kendisi reddedilir.
- **Hafta sonları.** `weekends: true` cumartesileri ve pazarları grafiğin saatine göre soluk boyar; bir gün iki puntodan darsa boyamaz.
- **Adlar.** Görev adları satırların başında bir kolonda durur, grafiğin beşte ikisinden geniş olmayan; sığmayan ad üç noktayla kısaltılır. `names: false` kolonu kaldırır.
- **Gösterilen görev.** Parmağın ya da imlecin satırında durduğu görevin çubuğu halkalanır ve tooltip adını, başladığı ve bittiği anı, söylenmişse ne kadarının bittiğini yazar. Göreve ikinci dokunuş onu bırakır. Bağlı bir klavyede yukarı ve aşağı oklar görevden göreve geçer.
- **Boyut.** Yükseklik verilmezse grafik satırlarının gerektirdiği kadar yüksektir: grup başlıkları da içinde, satır başına otuz iki punto; altlarında zamanın işaretleri için bir satır, "Bugün" yazılıyorsa üstlerinde bir satır daha.
- **VoiceOver.** Önce grafiğin `accessibilityLabel`'ı, bugün çizgisi varsa "Bugün" ve günü, sonra görevlerin sırasıyla her görev: grubu ve satırı varsa onlar, adı, başı, sonu ve ilerlemesi.
- **Dışa aktarma.** `export` grafiğin üstüne bir düğme koyar: grafik ekrandaki hâliyle, gösterilen görev ve tooltip'i olmadan, PNG, SVG ya da PDF dosyası olarak üretilir ve uygulamaya verilir.
- **Yakınlaşma.** `zoom` ile zamanın bir kısmı grafiğin genişliğinde gösterilir: birbirinden ayrılan iki parmak, artı ve eksi tuşları, düğmeler ve Command ya da Control ile tekerlek yakınlaşır; grafik boyunca birlikte giden iki parmak, imleçle sürükleme ve düğmeler zamanda ilerletir.
- **Otomasyon.** Grafik `Gantt_<tagKey>`, bir görev `Gantt_<tagKey>.Task_<numara>` olarak etiketlenir. Bir göreve basış, görevin anahtarıyla bir `select` olayı olarak bildirilir.

## GanttChartPlain: Bir sürümün planı
Bir sürümün planı: dört görev ve iki kilometre taşı. Biten görevler tam renkte, sürenlerin bitmiş kısmı tam renkte ve kalanı soluk. Dikey çizgi bugünü gösterir (`today`): solunda kalan geçmiştir.

Bir satıra dokun ya da imleci üstünde tut: çubuk halkalanır ve tooltip görevin başını, sonunu ve ilerlemesini yazar. Günler UTC'nin günleri olduğu için grafik de UTC'ye göre okunuyor (`PantrixChartTime`'ın `offset`'i).

## GanttChartOwnColors: Kendi renklerin ve adsız satırlar
Her görev kendi rengini taşıyabilir (`PantrixGanttTask`'ın `color`'ı): burada tasarım işleri bir renkte, yazılım işleri öbüründe, kilometre taşları üçüncüsünde. Anahtarı çevir: adların kolonu kalkar (`names: false`) ve çubuklar bütün genişliği alır; adlar tooltip'te ve VoiceOver'da kalır.

## GanttChartHours: Bir günün saatleri
Bir günün saatleri: bir yayın gününün adımları. Anlar aynı günün içinde olduğu için eksen saatlere işaretlenir ve tooltip başı ve sonu saatiyle yazar. Dar bir ekranda ikinci görevin adı kolonuna sığmaz ve üç noktayla kısalır; tooltip adı tam yazar.

## GanttChartPress: Bir göreve basmak
Bir basış görevi alır: anahtarı `series`'inde, adı `name`'inde, kaç gün sürdüğü `value`'sunda, grafiğin yazdığı metin `text`'indedir. Bir satıra bas: alttaki satır basılanı yazar.

## GanttChartGroups: Gruplar ve bağımlılıklar
Görevler ekiplerinin gruplarında (`group`): her grubun kendi satırı ve görevlerini baştan sona özetleyen çubuğu var. Oklar hangi görevin hangisinin ardından geldiğini gösterir (`after`): Geliştirme, Tasarım bitince başlar. Test, Geliştirme bitmeden başladığı için onun oku alttan dolanıyor.

## GanttChartRows: Kişilerin satırları ve hafta sonları
Kişilerin satırları (`row`): her kişinin görevleri kendi satırında, yan yana. Ada'nın acil düzeltmesi profille aynı günlere düştüğü için satırında onun altında durur. Hafta sonları soluk (`weekends`). Bir satırdaki görevlere sırayla dokun ya da imleci satırda gezdir: üstünde durduğun görev gösterilir.

## GanttChartExported: Dışa aktarma
`export: PantrixChartExport(…)` grafiğin üstüne bir dışa aktarma düğmesi koyar: bas ve türü seç (PNG, SVG ya da PDF). Grafik dosyayı üretir ve `onExport`'a verir; altta adı ve boyu, PNG ise resmi görünür, "Dosyayı kaydet" onu sistemin kendi penceresiyle verir.

Dosyada satırlar, çubuklar, zamanın işaretleri ve bugünün çizgisi ile adı durur.

## GanttChartZoomed: Zamanda yakınlaşma
`zoom: PantrixChartZoom()` zamana yakından bakmayı sağlar: birbirinden ayrılan iki parmak, grafiğin üstündeki düğmeler, klavyede artı ve eksi, ve Command ya da Control ile tekerlek zamanın bir kısmını grafiğin genişliğinde gösterir. Grafik boyunca birlikte giden iki parmak, imleçle sürükleme ve düğmeler zamanda ilerletir; oklarla gidilen görev görünüre gelir.

Görünen kısmın dışı zamanın iki ucunda kesilir, adlar yerinde kalır. Kısım durumdadır (`window`): bu grafik planın ilk yarısını göstererek açılır, sıfır tuşu ya da son düğme hepsini yeniden gösterir.
