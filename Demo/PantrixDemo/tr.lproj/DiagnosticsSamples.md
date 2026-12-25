Yalnızca çalışan bir ekranın gösterebildiği kusurlar: tanılaması açık bir tema onları arar ve bulduğunu bir alıcıya verir. Pantrix derlemenin türünü bilmez; uygulama tanılamayı kendi hata ayıklama derlemesinde açar. Bu uygulamada tanılama açıktır, "Ayarlar"dan kapatılır.

- **Alıcı.** `PantrixTheme(diagnostics:)`: `.off`, varsayılan, hiçbir şey aramaz; `.log` sistemin günlüğüne, `com.pantrixui` alt sistemi altında yazar; `PantrixFindings` testler ve inspector için toplar. İçteki bir tema kendi alıcısını alabilir; `theme.diagnostics` o noktadaki alıcıdır.
- **Yedi denetim.** `PantrixCheck`: iki görünümde aynı etiket, okunmayan renkler, sıkışan dokunma hedefi, boş bir ad, dili için sözleri olmayan bir tema, gölgede kalan bir kısayol ve bağları döngüye giren bir grafik.
- **Bulgu.** `PantrixFinding`: denetimi, bileşeni, etiketi, bölümü, İngilizce iletisi ve ölçtüğü değerler.
- **Ne zaman.** Bir bulgu sürdüğü sürece bir kez bildirilir. Sıkışan bir hedef yarım saniye, boş bir ad ve yinelenen bir etiket bir buçuk saniye sürmelidir: bir sayfa geçişi iki sayfayı aynı etiketlerle birlikte gösterir.
- **Kendi bileşenin.** `checkName(_:name:)`, `checkContrast(_:pairs:)` (`PantrixContrastPair`, `PantrixContrastNeed`), `checkGraphCycles(_:cycles:)` ve çizdiğinin dışından basılan bir kontrol için `checkTouchTarget(min:beyond:)` bir bileşeni denetimlere katar; `contrastRatio(of:on:)` iki rengin WCAG oranıdır.

## DiagnosticsLowContrast: Okunmayan renkler
Bir markanın soluk rengi, üstüne beyaz yazılmış: düğmenin sözleri zor okunur. Örneğin kendi teması bulduğunu kendi alıcısında toplar ve altında yazar: oranı ve gereken oranı. İki renk bulgunun `values`'undadır.

## DiagnosticsMissingName: Boş bir ad
Bir kaynaktan boş gelen bir ad: ikon düğmesinin VoiceOver'a söyleyecek bir şeyi yok. Pantrix'in adı alan her bileşeni, adı boşsa bunu söyler.

## DiagnosticsSmallTouchTarget: Sıkışan dokunma hedefi
Öğeleri birbirine çok yakın, 4 punto arayla konmuş bir durum çubuğu. Düğmeleri 24 punto yüksekliğinde çizilir ve çizdiklerinin dışından da basılır, yanlara doğru yalnızca aradaki boşluğun ortasına kadar: bu ikisi, bir parmağa gereken 44 puntodan azında basılır. Yerleşimin bulduğu, yarım saniye sürünce bildirilir: açılan bir ekran içindekini bir an sıkıştırır.

Tek başına duran bir düğme ya da onay kutusu böyle sıkışmaz: daha alçak bir çerçevede de 44 puntosunu korur ve çerçevenin dışına taşar.

## DiagnosticsDuplicateTag: Aynı etiket iki görünümde
Aynı anahtarla iki düğme: ikisinin etiketi de `Button_save`, bir test hangisini bulduğunu bilemez. Her birine kendi anahtarı ya da kendi bölümü (`PantrixTestScope`) verilir.

## DiagnosticsNoStrings: Dili için sözleri olmayan tema
Almanca bir tema: Pantrix'in Almanca sözleri yok, bileşenler İngilizce konuşur. Uygulama o dilin sözlerini `PantrixTheme(strings:)` ile verince bulgu kalkar.

## DiagnosticsShadowedShortcut: Gölgede kalan kısayol
Bir ekranın kökü ve içindeki bir alan aynı kısayolu, ⌘F'yi dinliyor: tuşlara basılınca dıştaki çalışır, içteki hiç çalışmaz.

## DiagnosticsGraphCycle: Döngüye giren bağlar
Bir işin adımları; sonuncusundan ilkine dönen bağ bir döngüyü kapatır. Grafik o bağı geriye çizer ve onu bir bulgu olarak bildirir: grafiğin döngüsüz olması amaçlanmış olabilir. Altındaki satır, aynı adımların uygulamanın kendi çizimidir: döngüsünü `checkGraphCycles` ile kendisi söyler.

## DiagnosticsPressReach: Çizdiğinin dışından basılan
Uygulamanın kendi sık satırı: renk örnekleri 24 punto, çizdiklerinin dışından da basılır, ama aralarında yalnızca 4 punto var. Her biri basıldığı alanı `checkTouchTarget` ile söyler: yanlara en çok 2 punto taşar, bu yüzden dokunma hedefinden dardır ve bir bulgu olur.

## DiagnosticsOwnComponent: Kendi bileşeninin denetimi
Uygulamanın kendi bileşeni de denetimlere katılır: `Swatch` adını `checkName` ile, yazısıyla zemininin çiftini `checkContrast` ile söyler. Altındaki satır iki rengin oranını `contrastRatio` ile yazar.

## DiagnosticsLog: Günlüğe ve bir teste
Bir test ya da günlük için: `PantrixFindings(then: .log)` bulguları hem toplar hem günlüğe yazar. `theme.diagnostics` temanın o noktadaki alıcısıdır; bir bulgunun alanları tek tek okunur. Bir test, denetimleri PantrixTesting'in `settled()`'ıyla bekler: `#expect(await findings.settled().isEmpty)`.
