Kullanıcının uygulamaya dosya verdiği yer: basınca sistemin seçicisini açan, üstüne bırakılan dosyaları alan kesik kenarlı bir bölge. Seçmek ve okumak foundation'ın dosya API'siyledir: `PantrixFilePicker` ve `PantrixFile`.

- **Basmak.** Bölgeye basmak sistemin seçicisini açar: Dosyalar'ı, ya da yalnızca görsel alınıyorsa fotoğraf seçicisini. İkisi de izin istemez.
- **Bırakmak.** Dosyalar, iPad'deki gibi, yandaki bir uygulamadan bölgenin üstüne sürüklenip bırakılır. Sürüklerken bölge birincil rolün rengine döner ve "Eklemek için bırakın" der. Yazısı önce seçmeyi, altında bırakmayı söyler.
- **Eleme.** `accept` alınan türleri, `maxSize` en büyük boyutu, `multiple` birden fazla dosyayı belirler. Uymayan dosyalar nedenleriyle (tür, boyut, sayı) `onRejected`'a gider, gerisi `onFiles`'a; ne söyleneceği uygulamanındır.
- **Bölge durum tutmaz.** Alınan dosyaları uygulama tutar ve bölgenin altına `PantrixFileItem` satırları olarak dizer: ad (uzunsa ortası kısaltılır), dile göre boyut, kaldırma düğmesi, isteğe bağlı ilerleme ve hata.
- **Okumak.** `PantrixFile` adını, boyutunu ve türünü taşır; baytlarını `readBytes()` istendiğinde okur. Diskteki dosya da oradadır, `url`'dedir.
- **VoiceOver.** Bütün bölge tek bir düğmedir. Kaç dosya alındığı ve kaç dosyanın alınmadığı duyurulur; `error` ile yardım metni hata olarak okunur.
- **Boyut.** Bölge en az 140 punto, bir satır en az 56 punto yüksekliğindedir.

## FileDropAttachments: Ekler: türler, boyut ve satırlar
Bir formun ekleri: PDF ya da görsel, birden fazla, her biri en çok 10 MB. Alınan her dosya bir satır olur ve gönderiliyormuş gibi dolan bir çubuk alır; kaldırma düğmesi satırı siler. Alınmayanlar nedenleriyle yardım metninde yazılır.

## FileDropAvatar: Tek bir görsel ve ret nedeni
Tek bir görsel, en çok 2 MB: bir profil resmi. Fotoğraf seçicisi açılır. Seçilen resim okunur ve gösterilir; daha büyüğü ya da görsel olmayan bir dosya reddedilir ve nedeni bölgenin altında hata olarak yazılır.

## FileDropOwnWords: Kendi sözleri, renkleri ve devre dışı
Bölgenin kendi sözleri ve renkleri: üç satırını da çağıran yazar (ilk satırı, altındaki öteki yolu ve bir dosya üstündeyken söylediğini), dolgusu ve kenarı uygulamanın kendi rengidir. Verilmeyen bir söz temanın sözüdür. Anahtar kapalıyken bölge hiçbir şey almaz: basılmaz, üstüne bırakılan alınmaz, soluk çizilir.

## FileDropOwnStyle: Kendi stiliyle alçak bir alan ve sık satırlar
Kendi stiliyle: `PantrixFileDropStyle` bırakma alanının en az yüksekliğini, köşesini, kesik çizgisini, ikonunu ve içindeki boşluğu, `PantrixFileItemStyle` dosya satırının yüksekliğini ve ilerleme çizgisini verir. Verilmeyen her alan ön ayarındır.
