Dosyalar, bir bileşen olmadan: sistemin kendi dosya seçicisi, bir yere bırakılan dosyalar ve sistemin dosya kaydetme penceresi. `PantrixFileDrop` ilk ikisinin üstünde kurulur; kendi görünüşünü isteyen bir ekran onları doğrudan kullanır.

- **Seçici.** `@Environment(\.pantrixFilePicker)` bir temanın içinde sistemin seçicisini verir (`PantrixFilePicker`); `pick(_:)` onu açar ve seçilenleri verir, kapatılırsa hiçbir şey vermez. `PantrixFilePickRequest` neyin gösterileceğini (`accept`) ve birden çok dosyanın seçilip seçilemeyeceğini (`multiple`) söyler. Yalnızca resim istendiğinde fotoğraf seçicisi açılır.
- **Bırakmak.** `View.fileDropTarget(onOver:onFiles:)` bir görünüme, iPad'deki gibi yandaki bir uygulamadan bırakılan dosyaları alır. `onOver` bir şey üstünde sürüklenirken `true` söyler.
- **Kaydetmek.** `@Environment(\.pantrixFileSaver)` sistemin dosya kaydetme penceresini verir (`PantrixFileSaver`); `save(_:)` dosyayı kullanıcının Dosyalar'da seçtiği yere yazar ve ne olduğunu söyler (`PantrixFileSaveResult`).
- **Dosya.** `PantrixFile` adını, boyunu ve türünü taşır; içeriği `readBytes()` isteyince okunur.
- **Bir ekranın seçicisi.** `.environment(\.pantrixFilePicker, …)` sisteminkinin yerine başka bir seçici verir: bir önizleme ya da bir test, bir ekranın bütün seçicilerine aynı seçiciyi bir kerede verir. `\.pantrixFileSaver` kaydedici için aynısını yapar.

## FilesPick: Dosya seçtirmek
Sistemin kendi seçicisi: "PDF seç" yalnızca PDF'leri, birden çoğunu seçtirir (`PantrixFilePickRequest(accept: [.pdf], multiple: true)`). Seçilenler adlarıyla ve boylarıyla altta yazar; vazgeçilirse liste boş gelir.

## FilesDrop: Bir yere bırakılan dosyalar
Bir yere bırakılan dosyalar: kutu `fileDropTarget` taşır. iPad'de Dosyalar'ı bu uygulamanın yanında aç ve bir dosyayı kutunun üstüne sürükle: kutu üstündeyken renklenir, bırakınca dosyalar altta yazar. Yanında uygulama olmayan yerde, iPhone'daki gibi, seçici kullanılır.

## FilesGivenPicker: Örnek dosyalarla bir ekran
Bir ekranın seçicisini dışarıdan vermek: "Örnek dosyalar" açıkken ekran `.environment(\.pantrixFilePicker, …)` ile bir örnek seçici alır ve "Teklif seç" sistemin seçicisini açmadan iki örnek dosya verir; kapalıyken sistemin seçicisi açılır. Ekranın kendisi değişmez, seçicisini ortamdan okur: bir önizleme ya da test onu böyle sınar. `PantrixFileDrop` da, kendisine bir seçici verilmedikçe, seçicisini buradan alır.

## FilesSave: Dosya kaydettirmek
Uygulamanın yaptığı bir dosyayı kullanıcıya vermek: "Notu kaydet" sistemin dosya kaydetme penceresini açar, dosya kullanıcının Dosyalar'da seçtiği yere yazılır ve ne olduğu altta yazar: kaydedildi ya da vazgeçildi.

## FilesGivenSaver: Örnek kaydediciyle bir ekran
Bir ekranın kaydedicisini dışarıdan vermek: "Örnek kaydedici" açıkken ekran `.environment(\.pantrixFileSaver, …)` ile bir kaydedici alır ve "Raporu kaydet" pencere açmadan dosyayı alıp kaydedildi der; kapalıyken sistemin penceresi açılır. Bir önizleme ya da test, ekranı değiştirmeden böyle sınar.
