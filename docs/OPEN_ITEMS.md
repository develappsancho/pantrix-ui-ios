# 📌 Açık Maddeler

Bu belge, geliştirme sırasında göze çarpan ama o an dokunulmayan maddeleri tutar: bir hata, bir risk, bir tutarsızlık,
yarım kalan ya da doğrulanamayan bir şey.

*   **Nasıl tutulur:** göze çarpan her madde, fark edildiği anda başlığının altına girer: nerede olduğu, ne olduğu ve
    önerilen düzeltme. Kapanan madde silinmez: işaretlenir ve ne zaman, neyle kapandığı yanına yazılır.
*   **İşaretler:** `[ ]` açık, `[x]` tamamlandı.

## 1. Yapı ve Araçlar

*   [ ] **En düşük sürüm, iOS 18, yalnızca derleniyor, denenmiyor (2026-12-22).**
    *   Nerede: `Package.swift`, `Demo/Config/Demo.xcconfig`.
    *   Ne: geliştirme makinesinde yalnızca iOS 27.3 simülatörü var. Derleyici iOS 18'de olmayan bir API'yi yakalar, ama iOS
        18'in farklı davranışını yakalamaz.
    *   Öneri: iOS 18 simülatörü indirilir ve 13.3'ten başlayarak her aşamanın sonunda testler onda da koşar
        (`./pantrix test --device <kimlik>`). Sahibinin kararı.
*   [ ] **Kapsama ve paket boyutu ölçülmüyor (2026-12-22).** Ölçülecek kod yok. İki komut 13.3'te, ilk kodla gelir; alt sınır
    ve bütçe o zaman ölçülen sayılarla sahibine sorulur.
*   [ ] **`api --update`, sırayla verilen çağrıları kıran bir değişikliği durdurmuyor (2026-12-22).**
    *   Nerede: `Tools/Sources/PantrixTools/API/PublicAPI.swift`.
    *   Ne: öteki iki kütüphanede yeni bir parametre `tagKey`'in hemen önüne girmemişse döküm güncellenmez. Burada lint'in
        `TagKeyPlace`'i yalnızca `tagKey`'in yerini tutuyor; araya giren bir parametreyi görmez. Swift'te etiketli bir çağrı
        sırayı da korumak zorunda olduğundan bu bir çağrıyı kırar.
    *   Öneri: 13.3'te, ilk genel API'yle: yeni dökümün her `init`'i eskisinin etiketlerini aynı sırayla içermeli.
*   [ ] **Testlerin erişilebilirlik anahtarı Apple'ın açmadığı bir işlev (2026-12-22).**
    *   Nerede: `Tests/Support/HostedView.swift`, `_AXSSetAutomationEnabled`.
    *   Ne: SwiftUI ağacı ancak bir ekran okuyucu ya da otomasyon aracı isterse kuruyor. Anahtar yalnızca test kodunda, iş
        bitince eski hâline dönüyor. iOS'un bir sürümü onu kaldırırsa testler `Missing.automation` ile düşer.
    *   Öneri: düşerse bileşen testleri XCUITest'e geçer; o yavaştır ama Apple'ın açık yoludur.

## 2. Eşitlik

*   [ ] **Ekran görüntüleri kaydedilmiyor ve karşılaştırılmıyor (2026-12-22).** İlk sahneler bileşenlerle, 13.4'ün 1.
    aşamasında gelir; kayıt, piksel karşılaştırması ve bugünkü iOS görüntüleriyle ölçü karşılaştırması onlarla yazılır.
*   [ ] **Token'ları ve sözcükleri karşılaştıran testler yok (2026-12-22).** Karşılaştırılacak veri `Parity/tokens.json` ve
    `Parity/words.json`'da duruyor; testler 13.3'te Swift değerleriyle birlikte yazılır.
*   [ ] **`PantrixTimeWords`'ün sözcükleri `words.json`'da yok (2026-12-22).**
    *   Nerede: `Tools/Sources/PantrixTools/Parity/KotlinWords.swift`.
    *   Ne: okuyucu `PantrixStrings.kt`'yi okuyor; `timeWords` alanının değeri başka bir sınıfın paketi, `parity follow` onu
        "not words" diye söylüyor.
    *   Öneri: 13.3'te, dil paketleri yazılırken `PantrixTimeWords.kt` de okunur.
*   [ ] **Test yardımcılarının üç alıcısının Swift'teki karşılığı belli değil (2026-12-22).**
    *   Nerede: `Parity/mapping.txt`.
    *   Ne: Kotlin'in `testing` modülündeki 10 uzantı `SemanticsNodeInteraction`, `SemanticsNodeInteractionsProvider` ve
        `ComposeUiTest` üstünde. SwiftUI'da böyle tipler yok; denetim onları şimdilik `Pantrix…` önekli tiplerde bekliyor.
    *   Öneri: `PantrixTesting`'in tipleri 13.3'te kurgulanınca üç `receiver` satırı.

## 3. Demo

*   [ ] **Demo'nun simgesi yok (2026-12-22).** Simge kümesi boş; uygulama ana ekranda boş bir simgeyle duruyor. Öteki iki
    demo'dan ayrılan bir simge 13.6'da, sahibinin seçimiyle.

## 4. Depo

*   [ ] **GitHub'ın özel açık bildirimi, depo açılınca elle açılacak (2026-12-22).** `SECURITY.md` onu asıl kanal diye
    anlatıyor; ayar deponun Settings → Security bölümünde ve kendiliğinden açık gelmiyor.
