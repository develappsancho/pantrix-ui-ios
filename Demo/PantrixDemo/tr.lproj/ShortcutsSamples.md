Klavye kısayolları: bir tuş ve onunla basılı tutulanlar, `⌘S`'deki gibi. iPad'in klavyesinde ya da iPhone'a bağlı bir klavyede basılırlar.

- **Kısayol.** `PantrixShortcut("s", command: true)` tuşu ve basılı tutulanları söyler; `written()` onu iOS'un yazdığı gibi verir (`⌥⇧⌘K`), `keys()` tuş tuş.
- **Dinlemek.** `View.onShortcut(_:title:enabled:onTrigger:)` görünüm ekrandayken, odak nerede olursa olsun kısayolu dinler: bir ekranın kısayolları bir alana basılmadan da duyulur. Bir ekranda aynı kısayolu taşıyan iki görünümden dıştaki çalışır, ötekini temanın tanılaması bildirir.
- **Sistemin listesinde.** iOS, Command tuşunu basılı tutana kısayolları listeler; `title` bir kısayolun oradaki adıdır.
- **Yalnızca bir görünümde.** Yalnızca odaktaki görünümün karşılayacağı bir tuş SwiftUI'ın `onKeyPress`'iyle duyulur: `isPressed(by:)` bir basışın, başka bir tuş tutulmadan, o kısayol olup olmadığını söyler.

## ShortcutsOnAScreen: Bir ekranın kısayolu
Bir kısayol: kutu `onShortcut` ile kaydetme kısayolunu dinler. `⌘S`'ye bas: sayı artar, önce bir yere basmak gerekmez. Alana yazarken de duyulur. iPhone'da bir klavye bağlıysa çalışır. Command tuşunu basılı tut: iOS kısayolu, verilen `title` ile, "Notu kaydet" diye listeler.
