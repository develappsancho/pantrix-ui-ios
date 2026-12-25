## PantrixSecureTextField

> A field for a password or a PIN: the text is drawn as dots, kept out of the keyboard's memory and out of screenshots, and shown for as long as a person asks for it with the button in the box.
Bir şifre ya da PIN için alan: metin nokta nokta çizilir, klavyenin belleğine ve ekran görüntülerine girmez, kişi kutudaki düğmeyle istediği sürece gösterilir.

> SwiftUI's `.textContentType(.newPassword)` has iOS offer a strong one, and `.keyboardType(.numberPad)` makes it a PIN's.
SwiftUI'ın `.textContentType(.newPassword)`'ü iOS'a güçlü bir şifre önertir, `.keyboardType(.numberPad)` klavyeyi bir PIN'inki yapar.

### showRevealButton

> Whether the field has a button that shows the text and hides it again.
Alanda metni gösteren ve yeniden gizleyen bir düğme olup olmadığı.

### tagKey

> The field's automation key: the field is `SecureTextField_<tagKey>`, and its buttons `SecureTextFieldClear_<tagKey>` and `SecureTextFieldReveal_<tagKey>`. Without one it has no tag.
Alanın otomasyon anahtarı: alan `SecureTextField_<tagKey>`, düğmeleri `SecureTextFieldClear_<tagKey>` ve `SecureTextFieldReveal_<tagKey>` adını alır. Anahtar verilmezse etiketi yoktur.
