Etiketi kutusunun içinde duran güvenli metin alanı: bir şifre, bir PIN ya da bir kartın güvenlik kodu, dolgulu metin alanının kutusunda. Yazılan nokta nokta çizilir; gizliyken kesilemez, kopyalanamaz ve ekran görüntüsüne girmez. Kutunun sonundaki göz düğmesi metni gösterir ve yeniden gizler.

`PantrixSecureTextField`'ın yaptığı her şeyi `PantrixFilledTextField`'ın kutusunda yapar. Dolgulu alanın `style` ve `colors`'ını alır: iki dolgulu alan birlikte biçimlenir. Alan tek satırdır; metnine bir bağ alır ve bir formun alanını alan bir başlatıcısı daha vardır.

- **Kutunun içindeki etiket.** `label` alan boşken ve odakta değilken yazının yerinde durur; odakta ya da bir metin varken yazının üstündeki satırına çıkar. `placeholder` etiket yerinden çıkmışken, alan boş ve odaktayken görünür.
- **Dolgu ve çerçeve.** Kutu dinlenirken dolgulu ve çerçevesizdir; odakta ve hatada çerçevelenir. Devre dışı alanın dolgusu yoktur.
- **Gizli metin.** Alan iOS'un kendi şifre alanıdır: VoiceOver şifreyi okumaz ve klavye onu öğrenmez, şifre yöneticisi ise alanı yine doldurur.
- **Gösterme düğmesi.** Göz metni gösterir ve yeniden gizler; odak alanda kalır. Metnin gösterildiği saklanmaz. `showRevealButton: false` düğmeyi kaldırır.
- **Noktalar iOS'undur.** Gizli bir karakterin yerinde hangisinin durduğunu ve son yazılanın bir an görünüp görünmediğini sistem belirler: alanın ikisi için de bir parametresi yoktur.
- **Klavye ve otomatik doldurma.** Yazılan, gizliyken de gösterilirken de düzeltilmez; `numberKeyboard()` klavyeyi bir PIN'inki yapar. SwiftUI'ın `textContentType`'ı iOS'a bunun hangi şifre olduğunu söyler, kayıtlı olan mı yeni bir şifre mi; alan kendiliğinden bir şey vermez.
- **Metni almak.** Metin çağıranın kendi `String`'idir: bağ her değişikliği ona yazar, `onChange(of:)` onu yazıldıkça izler.
- **Form.** `field` alan başlatıcı değerini, hatasını ve adını formdaki alanından alır; `form` verilirse klavyenin return tuşu formu gönderir.
- **Dolgulu alandan gelenler.** `supportingText`, `error`, `leadingIcon`, `showClearButton` ve `maxLength` dolgulu metin alanındaki gibidir. `trailingIcon` temizleme ve gösterme düğmelerinden sonra durur.
- **Otomasyon.** `tagKey` ile alan `FilledSecureTextField_<tagKey>`, temizleme düğmesi `FilledSecureTextFieldClear_<tagKey>`, gösterme düğmesi `FilledSecureTextFieldReveal_<tagKey>` adını alır. Alan metnini asla bildirmez.

## FilledSecureTextFieldPlain: En yalın hâli
En az yazılan: bir `String`'e bir bağ ve bir etiket. Etiket kutunun içindedir: alan boşken yazının yerinde durur, alana basınca yazının üstündeki satırına çıkar. Yazılan nokta nokta çizilir; gizliyken kesilemez ve kopyalanamaz.

Bir şey yazıp kutunun sonundaki göz düğmesine bas: metin görünür, bir daha basınca yeniden gizlenir. Bu sırada odak alanda kalır. Metnin gösterildiği saklanmaz.

## FilledSecureTextFieldSupportingTextAndError: Yardım metni ve hata
`supportingText` kutunun altında durur. `error: true` kutuyu `danger` rengiyle çerçeveler; yardım metni ve imleç de o renge döner ve VoiceOver mesajı alanın adıyla birlikte okur. Etiket kendi renginde kalır.

Alan hatada başlar: metninde bir boşluk var. Göz düğmesine basıp metni gör ve boşluğu sil: hata kalkar. Hatayı alan değil çağıran hesaplar; burada `password`'ü okuyarak.

## FilledSecureTextFieldIconAndButtons: İkon, temizleme düğmesi ve sayaç
`leadingIcon` etiketin ve metnin önünde durur. Yuva içine konanı boyutlandırmaz: buradaki ikona dolgulu alanın stilindeki boyutu örnek kendisi verir, `theme.style(PantrixFilledTextFieldStyle.self).iconSize`. Kutunun sonundakiler hep aynı sıradadır: önce temizleme düğmesi, sonra metni gösteren düğme, verilmişse en sonda `trailingIcon`.

Temizleme düğmesi alan boş değilken görünür ve imleci alanda bırakır. `maxLength: 16` daha uzun bir şifreyi almaz ve sayacı kutunun altına yazar.

## FilledSecureTextFieldChangePasswordForm: Forma bağlı bir şifre değişikliği
İki alan da değerini, hatasını ve adını formdaki alanından alır. Mevcut şifrede klavyenin "Sonraki" tuşu odağı yeni şifreye taşır; `form` verilen yeni şifrede return tuşu formu "Şifreyi değiştir" düğmesi üzerinden gönderir. İki alanı boş bırakıp düğmeye bas: form gönderilmez, hatalı ilk alan odağı alır.

Yeni şifre iOS'a seçilmekte olan bir şifre olarak bildirilir (`textContentType(.newPassword)`): iOS buraya kayıtlı olanı doldurmayı değil, yenisini önermeyi teklif eder. Mevcut şifreye `textContentType(.password)` verildi.

## FilledSecureTextFieldCardCode: Kullanılacağı anda okunan güvenlik kodu
Kartın arkasındaki üç rakamlı güvenlik kodu: klavyesi rakam klavyesidir, rakam olmayanı bir giriş dönüşümü dışarıda bırakır ve sayacı gösterilmez. Göz düğmesi durur: kullanıcı yazdığı kodu karttakiyle karşılaştırabilsin diye. `textContentType(.creditCardSecurityCode)` iOS'a alanın ne tuttuğunu söyler.

Metin kullanılacağı anda okunur: düğmeye basılınca `code`. Arada bir yere kopyalanmaz; alanın bağlı olduğu `@State` tek kaynağıdır. Snackbar kodun kendisini değil, kaç rakam alındığını söyler.

## FilledSecureTextFieldFollowed: Yazıldıkça izlenen metin
Metni yazıldıkça isteyen bir çağıranda o zaten vardır: bağ her değişikliği `password`'e yazar, ondan çizilenler de onu izler. Yardım metni o `String`'ten üretilir ve şifrede neyin eksik olduğunu söyler.

Her değişiklikte yalnızca çizilmeyecek, yapılacak olan SwiftUI'ın `onChange(of: password)`'üne yazılır. Bir modeldeki metin de aynı biçimde bağlanır: `$account.password`.

## FilledSecureTextFieldPin: Hiç gösterilmeyen bir PIN
`showRevealButton: false` göz düğmesini kaldırır: metin gizli kalır, iOS'un kendi noktalarıyla çizilir.

Klavyesi bir PIN'inkidir: yalnızca rakamların olduğu `numberKeyboard()`. `maxLength: 4` beşinci rakamı almaz ve sayacı kutunun altına yazar.

## FilledSecureTextFieldDisabledAndReadOnly: Devre dışı ve salt okunur
SwiftUI'ın kendi `.disabled(true)`'su alanın dolgusunu kaldırır: alan temanın devre dışı yazı rengiyle çizilir, odak almaz ve metnini gösteren düğmesi yoktur.

`readOnly: true` ile alanın dolgusu yerindedir: metni göz düğmesiyle gösterilebilir ve o zaman kopyalanabilir, ama değiştirilemez.

## FilledSecureTextFieldOwnColorsAndStyle: Kendi renkleri ve stili
Dolgulu güvenli alan, dolgulu metin alanının `PantrixFilledTextFieldColors`'ını ve `PantrixFilledTextFieldStyle`'ını alır: iki dolgulu alan birlikte biçimlenir.

İlk alanın dolgusu, etiketi, yazısı, ikonu, çerçevesi ve imleci uygulamanın kendi morundandır; göz düğmesi ikon rengiyle çizilir. Verilmeyenler, odaktaki dolgu gibi, temadaki rolünde kalır. İkincinin kutusu tam yuvarlaktır: `PantrixFilledTextFieldStyle(shape: .full)`.
