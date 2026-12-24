Her yerde iki değerin arasında kalanı gösteren grafik: bir günün en düşük ve en yüksek sıcaklığı, bir fiyatın gördüğü en az ve en çok, bir vardiyanın başladığı ve bittiği saat.

Tek bir `PantrixRangeSeries` taşıyan bir `PantrixChart`'ın kısa yazılışıdır. Eksenler, tooltip, durum, klavye ve VoiceOver "Chart" sayfasında anlatıldığı gibidir.

- **Bant ya da çubuk.** `kind: .area` aralığı yerden yere giden bir bant olarak çizer: iki çizgi ve aralarında serinin renginden bir ton. `kind: .bar` her yere, alt değerden üst değere giden bir çubuk koyar; çubuğun iki ucu da yuvarlaktır, çünkü hiçbir şeyin üstünde durmaz.
- **Bandın görünüşü.** `lines: false` iki çizgiyi çizmez, bant yalnız tonuyla kalır; `dash` çizgileri kesik ya da noktalı çizer, `marker` her noktaya bir işaret koyar, `fillOpacity` aradaki tonun serinin renginden ne kadar aldığını söyler (verilmezse altıda biri kadar). Çubuk bunların hiçbirini okumaz.
- **Sıfır.** Aralığın hiçbir yeri sıfırın üstünde durmaz: değer ekseni, eksen söylemedikçe sıfırdan başlamaz ve aralığın değerlerinin çevresinde kurulur. Okunan, iki değerin birbirinden ne kadar uzak olduğu ve nerede durduklarıdır.
- **Eksik değer.** Alt ya da üst değeri olmayan satırın ikisi de yoktur: bant ondan önce biter, sonra yeniden başlar. Tek başına kalan yer, alt değerinden üst değerine bir çizgidir.
- **Tooltip ve VoiceOver.** İki değer aralarında bir çizgiyle yazılır: "9 – 17". Bir basış, noktanın `value`'sunda üst değeri, `from`'unda alt değeri alır.
- **Değer etiketleri.** `labels` iki değeri aralığın iki ucuna yazar: üsttekini üstüne, alttakini altına.
- **Yatay.** `orientation: .horizontal` yerleri grafiğin yanından aşağı dizer, aralıklar boyunca uzanır: bir çizelgedeki vardiyalar gibi. Değerler grafiğin altına yazılır.
- **Başka serilerle.** Bandın üstünde bir çizgi (sınırlarının içinde bir tahmin) ya da tek grafikte iki aralık isteyen grafik bir `PantrixChart`'tır: aralık için bir `PantrixRangeSeries`, çizgi için bir `PantrixLineSeries` alır.
- **Otomasyon.** Grafik, olduğu `PantrixChart` gibi etiketlenir: `Chart_<tagKey>`. Tek serisinin anahtarı `range`'dir.

## RangeChartPlain: Günün en düşüğü ve en yükseği
En yalın hâli: satırlar, satırın yerini veren `x`, alt değer (`low`), üst değer (`high`) ve aralığın adı. Bandın iki çizgisi yumuşak gidiyor (`curve`).

İmleci bir günün üstüne getir ya da güne dokun: bandın iki ucu işaretlenir ve tooltip iki değeri birlikte yazar. Eksen sıfırdan başlamıyor: bir aralığın hiçbir yeri sıfırın üstünde durmaz.

## RangeChartKinds: Bant ya da çubuk
Aynı aralık iki türlü çizilir. Anahtarı çevir: bant, her güne alt değerden üst değere giden bir çubuk olur (`kind: .bar`). Çubuğun iki ucu da yuvarlaktır ve her günün, grafiğin genişliğinden bir bandı vardır.

Bant, yerden yere süren bir şeye uyar: gün gün değişen sıcaklık. Çubuk, her yerde ayrı ayrı okunan aralıklara.

## RangeChartLabels: Değerler iki ucunda
Vardiyaların başladığı ve bittiği saat, her ekip için bir çubuk. İki değer çubuğun iki ucuna yazılır (`labels`): bitiş üstüne, başlangıç altına. Saatler eksende ve etikette aynı biçimde yazılıyor (`format`). Eksen günün altışar saatinde işaretli (`values`): yuvarlak adımlar onu beşer saatte işaretlerdi.

Çizgi öğle arasını gösteriyor (`marks`): hangi vardiyanın onu içine aldığı okunur.

## RangeChartHorizontal: Yatay vardiyalar
Aynı vardiyalar yatay (`orientation: .horizontal`): ekipler grafiğin yanından aşağı dizilir, her vardiya başladığı saatten bittiği saate soldan sağa uzanır, bir çizelgedeki gibi. Saatler grafiğin altına yazılır; öğle arası çizgisi grafiği yukarıdan aşağı keser.

## RangeChartLook: Kesik çizgiler ve işaretler
Bandın görünüşü serinin kendisinden: iki çizgisi kesik (`dash`), her noktasında bir işaret (`marker`), aradaki ton her zamankinden koyu (`fillOpacity`). Anahtarı kapat (`lines: false`): çizgiler gider, bant tonu ve işaretleriyle kalır.

## RangeChartWithLine: Tahmin ve sınırları
Bandın üstünde bir çizgi isteyen grafik bir `PantrixChart`'tır: tahminin güvenilen sınırları bir `PantrixRangeSeries`, tahminin kendisi ondan sonra verilen bir `PantrixLineSeries`. Sonra verilen seri öncekinin üstüne çizilir.

Tooltip iki seriyi birlikte yazar: sınırları bir aralık, tahmini tek bir değer olarak. Lejantta aralık bir yama, tahmin kesik bir çizgidir.

## RangeChartPress: Bir aralığa basmak
Bir basış, aralığın iki değerini de alır: noktanın `value`'su üst değer, `from`'u alt değerdir; `text` ikisini grafiğin yazdığı gibi taşır. Bir güne bas: kartın "Son olay" satırı o günün aralığını ve genişliğini yazar.

## RangeChartMissing: Eksik değerler
Değeri olmayan günler: çarşamba ve cumartesi ölçülmemiş. Bant, değeri olmayan günden önce biter ve sonra yeniden başlar; iki yanında komşusu olmayan gün, alt değerinden üst değerine giden bir çizgidir.
