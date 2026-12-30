Klavye kısayolları: bir tuş ve onunla basılı tutulanlar, `⌘S`'deki gibi. iPad'in klavyesinde ya da iPhone'a bağlı bir klavyede basılırlar.

- **Kısayol.** `PantrixShortcut("s", command: true)` tuşu ve basılı tutulanları söyler; `written()` onu iOS'un yazdığı gibi verir (`⌥⇧⌘K`), `keys()` tuş tuş.
- **Dinlemek.** `View.onShortcut(_:title:enabled:onTrigger:)` görünüm ekrandayken, odak nerede olursa olsun kısayolu dinler: bir ekranın kısayolları bir alana basılmadan da duyulur. Bir ekranda aynı kısayolu taşıyan iki görünümden dıştaki çalışır, ötekini temanın tanılaması bildirir.
- **Bir karakter.** `PantrixShortcut(character: "?")` bir tuşu değil, yazılan karakteri duyar: "?" İngilizce klavyede Shift ve /, Türkçe klavyede Shift ve *'dır. Hiçbir şeyin yazmadığı yerde çalışır: bir alana yazılan "?" alanındır.
- **Sistemin listesinde.** iOS, Command tuşunu basılı tutana kısayolları listeler; `title` bir kısayolun oradaki adıdır.
- **Yalnızca bir görünümde.** Yalnızca odaktaki görünümün karşılayacağı bir tuş SwiftUI'ın `onKeyPress`'iyle duyulur: `isPressed(by:)` bir basışın, başka bir tuş tutulmadan, o kısayol olup olmadığını söyler.

## ShortcutsOnAScreen: Bir ekranın kısayolu
İki kısayol: kutu `onShortcut` ile kaydetme kısayolunu ve yazılan "?" karakterini dinler. Birine bas: sayı artar ya da yardım açılıp kapanır, önce bir yere basmak gerekmez. Alana yazarken kaydetme yine duyulur, "?" ise alana yazılır. iPhone'da bir klavye bağlıysa çalışırlar. Command tuşunu basılı tut: iOS ilkini, verilen `title` ile, "Notu kaydet" diye listeler.
