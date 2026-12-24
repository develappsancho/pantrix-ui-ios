Omuz üstünden okunmaması gereken metin için alan: bir şifre, bir PIN, bir kartın güvenlik kodu. Yazılan nokta nokta çizilir; gizliyken kesilemez, kopyalanamaz ve ekran görüntüsüne girmez. Kutunun sonundaki göz düğmesi metni gösterir ve yeniden gizler.

Etiketi, kutusu ve yardım metni `PantrixTextField`'ınkilerdir ve onun `style` ile `colors`'ını alır: metin alanlarını yeniden biçimleyen bir ürün şifre alanlarını da biçimlemiş olur. Alan tek satırdır. Metnine bir bağ alır; bir formun alanını alan bir başlatıcısı daha vardır.

- **Gizli metin.** Alan iOS'un kendi şifre alanıdır: VoiceOver şifreyi okumaz ve klavye onu öğrenmez, şifre yöneticisi ise alanı yine doldurur.
- **Gösterme düğmesi.** Kutunun sonundaki göz metni gösterir ve yeniden gizler; odak alanda kalır. VoiceOver ona, temanın dilinde, "Şifreyi göster" ya da "Şifreyi gizle" der. `showRevealButton: false` düğmeyi kaldırır.
- **Metnin gösterildiği saklanmaz.** Alan yeniden kurulduğunda, sayfası yeniden açılınca olduğu gibi, metin yine gizlidir.
- **Noktalar iOS'undur.** Gizli bir karakterin yerinde hangisinin durduğunu ve son yazılanın bir an görünüp görünmediğini sistem belirler: alanın ikisi için de bir parametresi yoktur.
- **Klavye.** Yazılan, gizliyken de gösterilirken de düzeltilmez. `numberKeyboard()` klavyeyi bir PIN'inki yapar; SwiftUI'ın `submitLabel`'ı return tuşunun adını verir, `onSubmit` o tuşa basılınca çalışır.
- **Otomatik doldurma.** SwiftUI'ın `textContentType(.password)`'ü ile iOS kayıtlı şifreyi önerir, `textContentType(.newPassword)` ile seçilmekte olan bir şifre için yenisini. Alan kendiliğinden ikisini de vermez.
- **Metni almak.** Metin çağıranın kendi `String`'idir: bağ her değişikliği ona yazar, `onChange(of:)` onu yazıldıkça izler.
- **Form.** `field` alan başlatıcı değerini, hatasını ve adını formdaki alanından alır. Odak alandan çıkınca alan denetlenir; `form` verilirse return tuşu formu gönderir.
- **Metin alanından gelenler.** `label`, `placeholder`, `supportingText`, `error`, `leadingIcon`, `showClearButton` ve `maxLength` metin alanındaki gibidir. `trailingIcon` temizleme ve gösterme düğmelerinden sonra durur.
- **Otomasyon.** `tagKey` ile alan `SecureTextField_<tagKey>`, temizleme düğmesi `SecureTextFieldClear_<tagKey>`, gösterme düğmesi `SecureTextFieldReveal_<tagKey>` adını alır. Alan odağı aldığını, temizlendiğini ve metninin gösterilip gizlendiğini bildirir; metnini asla.

## SecureTextFieldPlain: En yalın hâli
En az yazılan: bir `String`'e bir bağ ve bir etiket. Yazılan nokta nokta çizilir; gizliyken kesilemez ve kopyalanamaz. Metin çağıranındır: alttaki satır `password`'ün yalnızca uzunluğunu okur.

Kutunun sonundaki göz düğmesi metni gösterir ve yeniden gizler; odak alanda kalır. Metnin gösterildiği saklanmaz: alan yeniden kurulduğunda yine gizlidir. Metin yeniden gizlendikten sonra yazılan ilk harf onu baştan başlatır: iOS'un odağı yeni almış her şifre alanında böyledir.

## SecureTextFieldSupportingTextAndError: Yardım metni ve hata
`supportingText` kutunun altında durur. `error: true` kenarlığı, etiketi, yardım metnini ve imleci `danger` rolüne çevirir ve VoiceOver mesajı alanın adıyla birlikte okur. İki alana farklı şeyler yaz: ikincisi hataya geçer ve neyin yanlış olduğunu söyler.

İki alanın metni de örneğin birer `String`'idir; karşılaştırma ikisini de okur. İlk alanın return tuşunda "Sonraki" yazar (`submitLabel`) ve `onSubmit` odağı ikinci alana taşır. `textContentType(.newPassword)` iOS'a ikisinin de seçilmekte olan bir şifre tuttuğunu söyler.

## SecureTextFieldButtonsAndIcon: Temizleme düğmesi, sayaç ve ikon
Kutunun sonunda üç şey yan yana durabilir, hep aynı sırada: temizleme düğmesi, metni gösteren düğme ve `trailingIcon`. Buradaki ikon şifrenin yeterince uzun olup olmadığını söyler; süs olmadığı için bir `accessibilityLabel`'ı vardır.

`showClearButton`'ın temizleme düğmesi alan boş değilken görünür ve imleci alanda bırakır. `maxLength: 32` daha uzun bir şifreyi almaz; sayaç kutunun altında, yardım metninin karşısında yazar. `placeholder` yalnızca alan boşken görünür.

## SecureTextFieldLoginForm: Forma bağlı bir giriş
`field` alan `PantrixSecureTextField` değerini, hatasını ve adını formdaki alanından alır: şifre kısa bırakılıp çıkılırsa kuralın mesajı yardım metninin yerine geçer. Göz düğmesine basınca alandan çıkılmış sayılmaz, hata o zaman görünmez. Forma bağlı bir alanın metni formdaki alanın değeridir: ayrıca tutulması gerekmez.

`form` verilen son alanda klavyenin return tuşu formu "Giriş yap" düğmesi üzerinden gönderir; e-posta alanında "Sonraki" tuşu odağı şifreye taşır. E-posta bir `PantrixTextField`'dır: iki bileşen aynı etiketi ve aynı kutuyu çizer.

## SecureTextFieldAccountForm: Metnini bir modele yazan form
Metin uygulamanın bir modelindeyse alan modelin özelliğine bağlanır: `$account.password`. Her değişiklik yazıldığı anda modeldedir, onu taşıyan bir kod yoktur. Metin bir alandan böyle alınır: düz metin alanında da, güvenli alanda da aynı yolla.

Akış iki yönlüdür: modelde yapılan bir değişiklik alanda görünür. Buradaki model örneğin `@State`'inde durur ve onunla birlikte gider; ekrandan uzun yaşayacak olanı ekranın dışında kurulur ve ona verilir.

Alttaki satır modelin tuttuğunu gösterir: kullanıcı adını, ve şifrenin kendisini değil uzunluğunu. Düğme de ondan okur: kullanıcı adı ve yeterince uzun bir şifre gelmeden basılamaz.

## SecureTextFieldPin: Uygulamanın kendi PIN alanı
Bir PIN uygulamanın birden çok yerinde sorulur ve her birinde aynı alandır: `PinInput` güvenli alandan bir kez yapılır ve alanın kendisi gibi PIN'e bir bağ alır. Yardım metni çağıranın tuttuğu `String`'ten üretilir ve kaç rakamın eksik olduğunu söyler.

Bu bir PIN'dir: `showRevealButton: false` ile metnini gösteren düğmesi yoktur. Klavyesi rakam klavyesidir (`numberKeyboard()`); rakam olmayanı, yapıştırılan bir metinde de, bir giriş dönüşümü dışarıda bırakır.

## SecureTextFieldDisabledAndReadOnly: Devre dışı ve salt okunur
SwiftUI'ın kendi `.disabled(true)`'su verilen alan odak almaz, temanın devre dışı renkleriyle çizilir ve metnini gösteren düğmesi yoktur.

`readOnly: true` verilen alana yazılamaz, ama metni düğmeyle gösterilebilir ve o zaman kopyalanabilir: bir kez verilen bir kurtarma kodu gibi.

## SecureTextFieldOwnColorsAndStyle: Kendi renkleri ve stili
Güvenli alanın kendi stili ve renkleri yoktur: `PantrixTextField`'ın `PantrixTextFieldColors`'ını ve `PantrixTextFieldStyle`'ını alır. Temada metin alanlarını yeniden biçimleyen bir ürün şifre alanlarını da biçimlemiş olur.

İlk alanda odaktaki kenarlık, imleç ve ikon rengi uygulamanın kendi morudur: göz düğmesi de ikon rengiyle çizilir. Verilmeyen renkler temadaki rolünde kalır. İkincinin kutusu tam yuvarlaktır: `PantrixTextFieldStyle(shape: .full)`.
