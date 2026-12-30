Pano, düz metin için. `PantrixClipboard` bir metni oraya koyar, varıp varmadığını söyler ve panodaki metni okur. Yanında sistemin paylaşım sayfası durur: bir metni başka bir uygulamaya verir.

- **Kopyalamak.** `@Environment(\.pantrixClipboard)` panoyu verir; `copyText(_:)` metni koyar ve vardıysa `true` döner.
- **Okumak.** `readText()` panodaki düz metni verir, yoksa `nil`. iOS, bir uygulama başka bir uygulamanın kopyaladığını okumadan önce sorar.
- **Yapıştırmayı duymak.** `View.onPaste` odak görünümde ya da içindeyken `⌘V`'yi duyar. Odaktaki bir metin alanı yapıştırmayı kendisi alır.
- **Panonun huyu.** `PantrixClipboardTraits` panonun nasıl olduğunu söyler: yazılabilir mi (`writable`), okunabilir mi (`readable`), sistem kopyalananı kendisi gösteriyor mu (`announcedBySystem`). Cihazınki yazılır ve okunur, iOS kopyalananı göstermez.
- **Bir testte.** `.environment(\.pantrixClipboard, …)` bir ekrana ve bileşenlerine başka bir pano verir: bir test ya da önizleme kendininkini verir.
- **Başka bir uygulamaya göndermek.** `@Environment(\.pantrixShareSheet)` bir temanın içinde sistemin paylaşım sayfasını verir. `nil` olduğu yerde ekran onun yerine kopyalamayı önerir. `share(_:title:)` sonucu bir `PantrixShareResult` olarak söyler; başlık, sayfanın uygulamaların üstünde gösterdiği ve bir e-postanın konusudur. `.environment(\.pantrixShareSheet, …)` bir test ya da önizlemeye başka bir sayfa verir, ya da hiçbirini.
- **Bir dosya göndermek.** `share(files:text:title:)` resimleri ve dosyaları (`PantrixFile`) yanlarında bir metinle verir. `takesFiles` sayfanın dosya alıp almadığını söyler: sisteminki alır.

## ClipboardCopyText: Bir metni kopyalamak
Bir metni kopyalamak. Düğme IBAN'ı panoya koyar ve sonucu kartın "Son olay" satırına yazar. Sistem kopyalananı kendisi gösteriyorsa uygulama bir şey söylemez: başarıyı ikinci kez duyurmak gürültüdür. iOS göstermez, bu yüzden uygulama söyler. Üstteki satır bu cihazın panosunu anlatır (`traits`).

## ClipboardPaste: Panodan yapıştırmak
Panodan yapıştırmak. Düğme panodaki metni okur (`readText()`): üstteki örnekte kopyalanan IBAN'ı bulur. Başka bir uygulamanın kopyaladığını iOS ancak izin verilince teslim eder.

Alttaki kart bir yapıştırmayı duyar (`View.onPaste`): bağlı bir klavyeyle karta bas, sonra `⌘V`'ye. İkisi de okuduğunu kartın "Son olay" satırına yazar.

## ClipboardNotWritable: Yazılamayan bir pano
Yazılamayan bir pano: kod bloğuna `.environment(\.pantrixClipboard, …)` ile hiçbir şey almayan bir pano verildi. Bloğun kopyalama düğmesine bas: onay işareti göstermez, çünkü bir şey kopyalanmadı; `onCopy` bunu uygulamaya söyler, o da kartın "Son olay" satırına yazar.

## ClipboardShare: Başka bir uygulamaya göndermek
Başka bir uygulamaya göndermek: düğme bağlantıyı sistemin paylaşım sayfasına verir, sonucu kartın "Son olay" satırına yazar: gönderildi ya da sayfa kapatıldı. Anahtarı aç: içteki bölüme `.environment(\.pantrixShareSheet, nil)` ile hiçbir paylaşım sayfası verilmez ve düğme orada bağlantıyı kopyalar.

## ClipboardShareFile: Bir dosya göndermek
Bir dosyayı yanında bir metinle göndermek: uygulamanın kendi yaptığı küçük bir tablo, bir `PantrixFile` olarak. Paylaşım sayfası olmayan ya da dosya almayan (`takesFiles`) bir yerde düğme dosyayı kaydeder (`pantrixFileSaver`).
