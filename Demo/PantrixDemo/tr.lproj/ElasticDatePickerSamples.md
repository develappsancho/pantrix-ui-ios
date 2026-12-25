Saatle birlikte kayabilen bir zaman aralığı: bir pano onunla süzülür, "son 15 dakika" bir sonraki yenilemede yine son 15 dakikadır. Elastic UI'ın `EuiSuperDatePicker`'ı, Pantrix üzerinde yeniden.

- **Alan.** Başta hızlı menünün takvimi, ortada aralığın adı ("Son 15 dakika", "Bugün"), yanında Yenile. Ada basınca iki uç görünür (başlangıç → bitiş) ve başlangıcın paneli açılır. Adı olmayan bir aralık doğrudan iki uçla görünür.
- **Hızlı menü.** Bir birimin son ya da sonraki miktarı, aralığı kendi uzunluğu kadar kaydıran ‹ ve ›, `commonlyUsed`'ın adıyla sunduğu aralıklar (varsayılan Elastic UI'ın sekizi) ve `recentlyUsed`'ın tuttukları. Buradaki seçim hemen verilir.
- **Bir uç.** Üç sekme: Mutlak (takvim, yarım saatlik saatler ve yazılabilen an), Göreli (miktar, birim, düştüğü an, birime yuvarlama), Şimdi. Mutlak'a ya da Göreli'ye geçmek ucu o sekmenin gösterdiğine çevirir. Anın alanının sonundaki Uygula düzenlemeyi alıp paneli kapatır; Şimdi'nin düğmesi ucu şimdi yapar ve aynısını yapar.
- **Bekleyen düzenleme.** Alan başarı renginde boyanır, sonunda bir işaret çıkar ve yandaki düğme Güncelle der. Başlangıçtan önceki bir son alanı tehlike renginde boyar ve Güncelle hiçbir şey almaz. `updateButton: .none` ile her düzenleme hemen verilir.
- **Tek basış.** Bir popover açıkken öteki uca, Güncelle'ye ya da sayfanın başka bir yerine basmak hem onu kapatır hem basılanı yapar, Elastic UI'daki gibi. Açık ucun düğmesine basmak panelini kapatır.
- **Popover, sheet ya da dialog.** `presentation` her panelin neyde açılacağını söyler. Varsayılan dar bir pencerede sheet, daha genişte popover'dır. Panellerin üstünde başlık yoktur.
- **Sıkı paneller.** Elastic UI'ınkiler gibi: bir ucun paneli takvimi ve yanındaki saatler kadar geniş, hızlı menü 400 punto; içlerindeki alanlar, sekmeler ve düğmeler bir formunkinden 8 punto alçak.
- **Otomatik yenileme.** `autoRefresh` ve `onAutoRefreshChange`: hızlı menüde "Yenileme aralığı", alanın sonunda ne sıklıkla olduğu; `minAutoRefresh` en kısası. Her tur `onRefresh`'i bekler, hata verirse yenileme durur.
- **Zaman penceresi.** `timeWindowButtons`: ‹ ve › aralığı uzunluğu kadar kaydırır, uzaklaştırma ve istenirse yakınlaştırma onu `zoomFactor` kadar genişletip daraltır.
- **Alanın düzeni.** `layout`: aralık, yalnız hızlı menünün düğmesi ya da yalnız otomatik yenileme.
- **Hızlı menünün parçaları.** `customQuickPanels` kendi panelleri, `quickMenu` menünün kendi sırası.
- **Saat dilimi ve kapalı yazısı.** `utcOffset` anların farkı, `timeZoneName` panellerdeki adı; `disabledText` seçim almayan bir seçicinin yazısı.
- **VoiceOver.** Her uç adı ve sözüyle bir düğmedir ("Başlangıç tarihi, ~ 15 dakika önce"); bekleyen bir düzenleme kibarca duyurulur.
- **Zaman.** Uçlar `PantrixTimePoint`'tir; `PantrixTimeRange.resolve()` onları şimdiye göre iki an yapar, `toDateMath()` Elasticsearch'ün tarih matematiğiyle yazar.

## ElasticDatePickerDashboard: Son kullanılanlarla bir pano
Bir panonun son 15 dakikası. Seçilen aralıklar hızlı menünün "Son kullanılanlar"ında birikir; Yenile bir yüklemeyi bir saniye sürdürür ve düğme bu sürede döner. Altında aralığın şimdi düştüğü iki an ve son yenilemenin saati.

## ElasticDatePickerUpdateButtons: Güncelle düğmesi: sözlü, yalnız simge, düğmesiz
Yandaki düğmenin üç hâli. Sözlü düğme bir düzenleme beklerken Güncelle der; yalnız simge aynı işi daha az yerle yapar; düğmesiz seçicide bir uçtaki her düzenleme hemen verilir. Bir ucu değiştirip farkı gör.

Seçicinin 400 puntodan az yeri varsa, dik tutulan bir iPhone'daki gibi, sözlü düğme de yalnız simgesine iner.

## DatePickerPresentations: Popover, sheet ya da dialog
Panellerin neyde açılacağı: `presentation: .popover` ile parçanın yanında bir popover, `.sheet` ile ekranın alt kenarından gelen bir sheet, `.dialog` ile pencerenin ortasında, panel kadar geniş bir dialog. Varsayılan `.adaptive`: dar bir pencerede sheet, daha genişte popover; karttaki pencere seçicisinden "Dar" ile "Geniş" arasında geç. Hiçbirinin üstünde başlık yoktur. Hızlı menü, başlangıç ve bitiş üçü de seçilen biçimde açılır.

## ElasticDatePickerOwnRanges: Hızlı menünün kendi aralıkları
Hızlı menünün aralıkları uygulamanındır: burada Elastic UI'ın sekizi yerine son 15 dakikadan son bir yıla yedi aralık. "Son kullanılanlar"ı açıp kapatmak listeyi gösterir ya da gizler; adı olan bir aralık alanda adıyla durur.

## ElasticDatePickerSizes: Genişlik ve boy
Seçici verilen genişliği stilin `maxWidth`'ine kadar doldurur (varsayılan 560 punto, Elastic UI'ın "restricted"ı). `maxWidth: .infinity` tam genişlik verir; dar bir yerde yandaki sözlü düğme yalnız simgesine iner; `height` ile alan sıkışık olur. `fillsWidth: false` alanı gösterdiği kadar geniş yapar: hızlı menünün düğmesi ve aralığın adı kadar; bir süzgeç çubuğunun öteki haplarının arasında durur ve adıyla büyüyüp küçülür.

## ElasticDatePickerStates: Yükleniyor ve kapalı
Bir yükleme ve seçim almayan bir seçici. Yüklenirken yandaki düğme döner ve basılmaz; kapalı bir seçici soluk çizilir ve hiçbir panel açmaz.

## ElasticDatePickerBounds: Seçilebilen günler
Takvim yalnızca bu ayın günlerini sunar (`minDate` ve `maxDate`): bir ucun Mutlak sekmesinde ayın dışındaki günler soluk ve seçilemez. Göreli bir uç sınırlardan etkilenmez.

## ElasticDatePickerClock: Saat düzeni, haftanın başı ve birimler
Anların yazılışı ve okunuşu: 12 ya da 24 saat (`is24Hour`), haftanın ilk günü (`firstDayOfWeek`, `/w` yuvarlamasını da belirler) ve göreli bir ucun en iyi okunan birime konup konmaması (`roundRelativeUnits`: 90 dakika "~ 2 saat önce" ya da "90 dakika önce"). Dil temanındır: burada demoda seçilen dil.

## ElasticDatePickerDateMath: Adresteki tarih matematiği
Aralık bir adreste tarih matematiği olarak durur: `from` ve `to` her seçimde yeniden yazılır. Alanlara bir uç yazılıp Uygula'ya basılınca aralık oradan okunur; okunamayan bir uç alanını hatalı çizer.

## ElasticDatePickerColorsExample: Kendi renkleri
Alanın kendi renkleri: zemin, kenar, sözler ve ikonlar, açık ucun kenarı, bekleyen düzenlemenin ve sırası bozuk uçların renkleri. Verilmeyen her renk temanınkidir. Bir ucu değiştirip bekleyen renge bak.

## ElasticDatePickerRefreshing: Otomatik yenileme
Pano kendini her on saniyede yeniler: alanın sonunda ne sıklıkla olduğu kısaca yazar, ona basmak hızlı menüyü açar. Menünün "Yenileme aralığı" bölümü onu açar, kapatır ve sıklığını değiştirir; beş saniyeden kısası alınmaz (`minAutoRefresh`). Her turda `onRefresh` çalışır ve bir sonraki tur onun bitmesini bekler.

## ElasticDatePickerRefreshOnly: Yalnız otomatik yenileme
Zaman verisi olmayan bir sayfa için yalnız otomatik yenileme (`layout: .autoRefreshOnly`): alan "Otomatik yenileme" ve ne sıklıkla ya da kapalı olduğunu söyler, basınca yalnız onu ayarlayan menü açılır. Sıklık burada dakikayla verildi (`unit: .minutes`): dakikada bir. `onRefresh` verilmediği için her tur aynı aralığı yeniden verir.

## ElasticDatePickerQuickSelectOnly: Yalnız hızlı seçim
Aralığın başka bir yerde gösterildiği bir sayfa için yalnız hızlı menünün düğmesi ve yanındaki düğme (`layout: .quickSelectOnly`). Seçilen aralık altta yazar.

## ElasticDatePickerTimeWindow: Zaman penceresi düğmeleri
Elastic UI'ın zaman penceresi düğmeleri, alanın yanında ya da dar bir alanın altında: ‹ ve › aralığı kendi uzunluğu kadar kaydırır, uzaklaştırma onu uzunluğunun `zoomFactor` kadarıyla genişletir, yakınlaştırma aynı kadar daraltır; yakınlaştırma istenmedikçe yoktur. Verdikleri aralık anlardan oluşur.

## ElasticDatePickerQuickPanels: Hızlı menünün kendi panelleri ve sırası
Hızlı menüde uygulamanın kendi paneli (`customQuickPanels`), varsayılan olarak son kullanılanlardan sonra. "Kendi sıram" menüyü `quickMenu` ile kurar: önce kayıtlı aralıklar, sonra hızlı seçim; adıyla sunulan aralıklar yok. Menünün parçaları `quickMenu`'ye verilen `PantrixElasticQuickMenu`'dedir; burada yazılan öteki sıra, Elastic UI'ınki, `quickMenu` verilmeyen bir seçicinin sırasıdır.

## ElasticDatePickerTimeZone: Saat dilimi
Anlar seçilen saat diliminin farkıyla okunur ve yazılır (`utcOffset`); uçların panelleri dilimi adıyla ve UTC'den farkıyla söyler (`timeZoneName`). Ad yalnızca söyler, bir şey değiştirmez.

## ElasticDatePickerDisabledText: Kapalı ve kendi yazısı
Seçim almayan bir seçici aralığı yerine kendi yazısını gösterebilir (`disabledText`), Elastic UI'ın `isDisabled.display`'i gibi: burada "Tüm zamanlar".

## ElasticDatePickerQueryBar: KQL deseni
Elastic UI'ın KQL deseni: bir arama alanının yanında seçici. Arama alanı odaktayken seçici hızlı menünün düğmesine küçülür (`layout: .quickSelectOnly`) ve yer sorguya kalır; odak gidince aralık geri gelir. Seçici gösterdiği kadar geniştir (`fillsWidth: false`), gerisini arama alanı alır.
