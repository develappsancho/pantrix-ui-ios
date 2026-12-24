Bir kez verilen satırlardan bir alan grafiği: satırlardan okunan her değer için bir çizgi ve çizgiyle sıfırın arasını dolduran bir alan. Yüksekliğiyle okunan miktarlar içindir: bir gelir, bir trafik, bir stok.

Serilerinin hepsi dolgulu çizgi olan ve hepsi aynı satırlardan okunan bir `PantrixChart`'ın kısa yazılışıdır. Eksenler, lejant, tooltip, durum, klavye ve VoiceOver "Chart" sayfasında anlatıldığı gibidir.

- **Dolgu.** `fill` çizginin altını neyin doldurduğunu söyler: `.gradient` serinin renginin çizgiden sıfıra doğru solmasıdır, `.solid` rengin düz bir tonu.
- **Sıfır.** Alan grafiğinin değer ekseni sıfırdan başlar: bir alanın yüksekliği miktar olarak okunur ve sıfırın üstünden kesilen bir alan olduğundan azını gösterir. Eksen `PantrixChartAxis(startFromZero: false)` ile başka türlü söyleyebilir. Sıfırın altına inen değerlerde alan sıfır çizgisinden aşağı dolar.
- **Üst üste alanlar.** Her alan bir öncekinin üstüne ve hepsi sıfırdan çizilir: sonraki seri, daha büyük olduğu yerde öncekini örter. Solan dolgu alttakini gösterir; büyük seriyi önce ver.
- **Yığılı alanlar.** `stacking: .normal` ile her alan bir öncekinin üstünde durur ve en üstteki çizgi toplamdır: bir bütünün parçaları böyle gösterilir. Tooltip her serinin kendi değerini, ardından da toplamı yazar. `stacking: .percent` ile her yerin toplamı yüzde yüz sayılır ve alanlar payları gösterir.
- **Çizgi.** `curve`, `missing` ve bir serinin `dash`'i ile `marker`'ı çizgi grafiğindeki gibidir.
- **Otomasyon.** Grafik, olduğu `PantrixChart` gibi etiketlenir: `Chart_<tagKey>`.

## AreaChartPlain: Tek bir miktar
Tek bir miktar, aylar boyunca: çizgi yumuşak geçiyor ve altı, rengi sıfıra doğru solarak doluyor. Değer ekseni kendiliğinden sıfırdan başlar; değerleri birimiyle yazılıyor (`format`).

Tek serili grafiğin lejantı yoktur: çizginin ne olduğu grafiğin çevresindeki yazıya aittir.

## AreaChartFills: İki miktar, iki dolgu
İki miktar, büyüğü önce verilerek. `.gradient` ile her alan çizgisinden sıfıra doğru solar ve alttaki alan üsttekinin içinden görünür; `.solid` ile dolgu düz bir tondur. Anahtarı çevir, ikisini karşılaştır.

## AreaChartBelowZero: Sıfırın altına inen değerler
Sıfırın iki yanında değerler: bir ayın kârı ya da zararı. Alan her zaman sıfıra doğru dolar: kârda aşağı, zararda yukarı. Sıfırda bir çizgi çizilir ve solan dolgu onun iki yanında da sıfırdan uzaklaştıkça güçlenir.

## AreaChartStepped: Basamaklı bir alan
Değişene kadar yerinde duran bir değer: bir deponun stoku. `.stepAfter` her değeri bir sonrakine kadar düz taşır ve dolgu basamakların altını doldurur.

## AreaChartStacked: Yığılı alanlar
Bir bütünün parçaları: üç kaynaktan gelen ziyaret, üst üste (`stacking`). Her alan altındakinin çizgisinden başlar ve en üstteki çizgi toplam ziyarettir. Dolgu düz bir ton: yığında hangi alanın nerede bittiği böyle okunur. Tooltip kaynakların ardından ayın toplamını yazar.

Anahtarı çevir: her ay yüzde yüz sayılır (`stacking: .percent`). Alanlar artık kaynakların payıdır, eksen yüzde yazar; tooltip her değerin yanına payını ekler.

Lejanttaki bir ada bas: kaynak çıkar ve üstündekiler onun yerine iner.
