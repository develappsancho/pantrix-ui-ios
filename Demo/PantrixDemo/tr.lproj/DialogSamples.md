Uygulamayı durdurup kullanıcıdan bir karar isteyen, ya da görmeden geçilmemesi gereken bir haberi veren pencere. Uygulamanın penceresinin ortasında, bir scrim'in üstünde durur ve modaldır: arkasındaki hiçbir şeye basılamaz, VoiceOver içinden çıkmaz.

`pantrixDialog`, dialog'un açıldığı görünümün bir değiştiricisidir. Dialog, `visible` bağı true olduğu sürece görünür. Scrim'e basmak, Escape ve VoiceOver'ın kapatma hareketi bağı false yapar; `actions`'taki bir düğme yalnızca kendi eylemini yapar, dialog'u bitiren düğme de `visible`'ı orada false yapar.

- **Başlık, mesaj, eylemler.** `title` kısa bir soru ya da cümledir, `message` altındaki açıklama. `actions` dialog'un sonuna yaslı düğmelerdir; yan yana sığmadıklarında alt satıra geçerler.
- **Güvenli seçenek önce.** "Vazgeç", "Sil"den önce yazılır: VoiceOver eylemleri yazıldıkları sırayla okur.
- **İkon.** `icon` başlığın üstünde durur ve başlığı ortalar. Süstür: VoiceOver onu okumaz.
- **Kendi içeriği.** `content` mesajın altına bir form alanı ya da bir seçenek listesi koyar. Dialog açılınca odak kendiliğinden bir alana geçmez: klavye istenmeden açılmaz.
- **Genişlik.** Başlık, mesaj ve eylemlerden oluşan dialog en geniş parçası kadar geniştir, stilin iki genişliği arasında: kısa bir soru dardır, uzun bir mesaj en geniş hâlinde alt satıra geçer. İçerik taşıyan dialog olabildiğince geniştir.
- **Uzun gövde.** Pencere kısaysa yalnızca mesaj ve içerik kayar; başlık ve eylemler yerinde kalır.
- **Kapatılamayan dialog.** `dismissible: false` ile scrim ve Escape bir şey yapmaz; çıkış yalnızca eylemlerdir.
- **Kapanırken ağaçta kalır.** Kapalı bir dialog hiçbir şey çizmez: onu taşıyan görünüm, `visible` false iken de ağaçta durur ve dialog temanın hareketiyle çıkar. O görünüm dialog açıkken ağaçtan çıkarılırsa dialog hareketsiz, bir anda gider.
- **Renk ve stil.** `colors` (`PantrixDialogColors`) zemini, başlığı, mesajı, ikonu ve scrim'i değiştirir; `style` (`PantrixDialogStyle`) köşeleri, genişlikleri, pencereyle arasındaki boşluğu, gölgeyi ve ikonun boyutunu. Kütüphanenin kendi dialog'unun köşeleri büyük yuvarlaktır ve gölgesi yoktur.
- **VoiceOver.** VoiceOver dialog açılınca içine geçer; başlık dialog'un adı ve içindekilerin başlığıdır. Kapatılabilen dialog'da scrim, içerikten sonra okunan tek bir "Kapat" düğmesidir.

## DialogConfirm: Onay
Geri alınamayan bir işin onayı: bir başlık, bir mesaj ve iki eylem. Scrim'e basmak, Escape ve VoiceOver'ın kapatma hareketi dialog'u bağına false yazarak kapatır, burada bunu `onDismiss` duyar; bir eylem ise kendi `isOpen = false` satırıyla kapatır. Kartın "Son olay" satırı en son hangisinin olduğunu söyler.

Güvenli seçenek önce gelir: "Vazgeç", `.destructive` "Sil"den önce yazılır ve VoiceOver onu ötekinden önce okur.

## DialogWithIcon: İkonlu
`icon` başlığın üstünde durur ve başlık ortalanır. İkon süstür: anlamı başlık taşır, VoiceOver ikonu okumaz.

Tek eylemli bir bildirim: araya girecek kadar önemli bir haber. Scrim'e basmak ve Escape onu da kapatır.

## DialogWithForm: Form
`content` mesajın altına çağıranın içeriğini koyar: burada dosyanın yeni adını alan bir alan. İçerik taşıyan dialog, kısa bir başlıkla bile olabildiğince geniştir: alan o yeri doldurur. "Kaydet" ad boşken kapalıdır.

Dialog açılınca odak alana geçmez: klavye kendiliğinden açılmaz. Alana basınca klavye açılır ve dialog kalan yerin ortasında durur.

## DialogRequiredChoice: Seçmek zorunlu
`dismissible: false`: scrim ve Escape bir şey yapmaz, `visible`'ı eylemlerden başkası false yapmaz. VoiceOver'a scrim'in "Kapat" düğmesi de sunulmaz.

Kullanıcı eylemlerden birini seçmek zorundadır; bu yüzden her çıkış için bir eylem bulunur: koşulları kabul etmeyen "Çıkış yap"a basar. Yalnızca bir seçimin yapılması gereken yerde kullanılır.

## DialogLongBody: Uzun içerik
Pencereye sığmayan bir gövde: kırk satırlık sürüm notları. Yalnızca gövde kayar; başlık ve eylem yerinde, görünür kalır. Mesaj da içerikle birlikte kayar.

## DialogWidth: Kısa soru, uzun mesaj
Başlık, mesaj ve eylemlerden oluşan dialog en geniş parçası kadar geniştir, stilin iki genişliği arasında. Kısa bir soru en dar hâlindedir (`PantrixDialogStyle.minWidth`); uzun bir mesaj en geniş hâlinde (`maxWidth`), ya da dar bir pencerenin bıraktığı genişlikte alt satıra geçer.

İkisini sırayla aç: fark en çok geniş bir pencerede belirgindir. İlki aynı zamanda en az yazılan dialog'dur: bir başlık ve eylemler.

## DialogOwnColors: Kendi renkleri
`colors` ile verilen renkler değişir, verilmeyen temanın kalır: burada zemin, başlık, mesaj ve ikon uygulamanın kendi morunda, scrim temanın.

Bu mor temanın hiçbir rolünde yok; bu yüzden üstünde okunan başlık ve mesaj rengini de çağıran verir. Zemin temanın bir rol rengi olsaydı başlık, mesaj ve ikon o rolle eşlenen rengi kendiliğinden alırdı.

## DialogOwnStyle: Kendi stili
`style` yalnızca bu dialog'un geometrisini değiştirir: köşeler temanın en küçük yuvarlaklığında (`.extraSmall`), en fazla genişlik 360 punto, ikon 40 punto. Verilmeyen alanlar, aralarında en az genişlik ve pencereyle arasındaki boşluk, temanın stilinden gelir.

## DialogInTheOtherTheme: Başka temadaki bir bölümde
Sayfanın tersi renkte bir bölüm ve içinden açılan bir dialog. Bölüm ikinci bir temadır (`PantrixTheme(darkTheme:)`); dialog'u taşıyan görünüm o temanın içinde olduğu için dialog da onun renklerindedir: açık sayfada koyu, koyu sayfada açık bir dialog açılır.

## DialogLeaving: Kapanırken ağaçta kalan dialog
Kapalı bir dialog hiçbir şey çizmez; bu yüzden onu taşıyan görünüm ağaçta kalır, yalnızca `visible` değişir ve dialog kapanırken temanın hareketiyle çıkar. İlk dialog böyledir: onu düğmesi taşır.

İkincisini bir `if`'in içindeki bir görünüm taşır: dialog kapanınca o görünüm ağaçtan çıkar ve dialog hareketsiz, bir anda gider. Kaybedilen yalnızca çıkış hareketidir. İkisini sırayla kapat ve çıkışlarına bak; sistem daha az hareket istediğinde ikisi de bir anda gider.
