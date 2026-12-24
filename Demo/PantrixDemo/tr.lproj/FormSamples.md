Bir formun alanları, kuralları ve gönderilişi. Bileşenlerin kendisi değil, onları bir arada tutan durumdur: hangi alanın hatalı olduğunu, gönderilirken neyin beklediğini ve return tuşunun ne yaptığını bileşenler tek tek değil, form bilir.

- **Alanlar.** `@State`'te tutulan bir `PantrixFormState` bir formun durumudur; `form.field(id, initial, kurallar…)` onun bir alanını verir, ilk istendiğinde kurarak. Alanın id'si formdaki adı ve ona bağlanan bileşenin otomasyon anahtarıdır: formdaki bileşen `tagKey` istemez.
- **Bağlanan bileşenler.** Metin alanları, onay kutusu, radyo grubu, anahtar, Select, MultiSelect, tarih ve saat alanları bir `field` alır: `value`'sunu gösterir, değişince ona yazar, kişi onlardan çıkınca ya da seçimini yapınca `onFocusLost()`'u çağırır ve hatayı altlarına yazar. Bunlardan biri olmayan bir bileşen alana elle bağlanır.
- **Kurallar.** Bir `PantrixRule` değerin hatasını ya da nil verir. En sık olanları hazırdır: `.notBlank`, `.required`, `.mustBeTrue`, `.minLength`, `.maxLength`, `.matches` ve başka bir şeye bakan kural için `.satisfies`. Alanın kuralları sırayla denenir; ilk geçmeyen, hatayı verir.
- **Hata ne zaman görünür.** Dokunulmamış alan hata göstermez: hata alan odaktan çıkınca ya da form gönderilince görünür. Dokunulmuş alan her değişiklikte yeniden denetlenir, düzeltilen hata hemen kalkar.
- **Gönderme.** `await form.submit { … }` önce bütün alanları denetler; geçmeyen varsa ilk hatalı alana odak gider ve blok çalışmaz. Blok sürerken `isSubmitting` doğrudur: `form` verilen düğme o sürede yükleniyor görünür ve ikinci basışı almaz.
- **Return tuşu.** `form` verilen bir metin alanında klavyenin return tuşu formu gönderir: `form` verilen düğmenin işiyle, ya da `registerSubmit(for:perform:)` ile verilen işle. Formun son alanına verilir; ötekilerde tuş klavyeyi kapatır.
- **Elle.** `validateAll()` bütün alanları denetler ve dokunulmuş sayar, `focusFirstError()` ilk hatalı alana odak verir, `isValid` hiçbir hata göstermeden formun geçip geçmediğini söyler, `reset()` formu başa döndürür. `field.reset(_:)` bir alana, hiç dokunulmamış gibi, başka bir değer verir: sunucudan gelen kayıtlı bir adres gibi.

## FormSignUp: Bir kayıt formu
Bir kayıt formu, hazır kuralların hepsiyle: ad boş geçilmez (`.notBlank`), e-posta bir desene uyar (`.matches`), parola en az sekiz, en çok altmış dört karakterdir (`.minLength`, `.maxLength`), ikinci parola birinciye bakar (`.satisfies`), doğum günü ve ülke seçilmeden geçilmez (`.required`), koşullar kabul edilir (`.mustBeTrue`).

Hiçbir şey yazmadan "Hesap aç"a bas: bütün hatalar birlikte görünür ve odak ilk hatalı alana gider. Bir alanı doldur: hatası yazarken kalkar. Form geçerliyse düğme gönderilirken yükleniyor görünür; yazılan son alanda, doğum gününde, return tuşu da aynı işi yapar.

## FormOwnRule: Kendi kuralın
Uygulamanın kendi kuralı: `PantrixRule`, değerin hatasını ya da nil veren tek bir işlevdir. Burada kullanıcı adının üç kuralı var: en az üç karakter (`.minLength`), yalnız a–z arası küçük harf, rakam ve alt çizgi (`.matches`), ve uygulamanın kendisi: ad alınmış olmamalı. Kurallar sırayla denenir; ilk geçmeyen hatayı verir.

"Denetle" formu elle denetler: `validateAll()` bütün alanları dokunulmuş sayıp denetler, geçmeyen varsa `focusFirstError()` odağı ilk hatalı alana verir. "admin", "pantrix" ya da "destek" yaz ve dene.

## FormRegisterSubmit: Return tuşu ve kendi gönderme düğmen
Bir yorum satırı: gönderen, `form` alan bir `PantrixButton` değil, satırın sonundaki ikon düğmesidir. `registerSubmit(for:perform:)` return tuşunu onun işine bağlar; `form` verilen metin alanında tuş formu o işle gönderir.

`isSubmitting` gönderme sürerken doğrudur: ikon düğmesinin yerinde bir spinner durur. İş bitince `reset()` alanı başa döndürür: yeni bir yorum hatasız ve boş başlar. Boş bir yorumu göndermeyi dene: hata görünür, odak alandadır.

## FormStateAndReset: Formun durumu ve başa dönmek
Formun durumunu okumak: `isValid` hiçbir hata göstermeden formun geçip geçmediğini söyler; her alanın `isValid()`'i, `touched`'ı ve `error`'u vardır. Alttaki satırlar yazdıkça değişir.

"Kayıtlı adresi getir" alanlara `reset(_:)` ile başka bir değer verir: sunucudan gelen bir kayıt gibi, dokunulmamış ve hatasız. "Baştan başla" `form.reset()` ile her alanı ilk değerine döndürür.

## FormBoundByHand: Elle bağlanan bir bileşen
Bir `field` almayan bileşen de forma katılır: ona alanın `value`'suna bir bağ verilir, `error` altına elle yazılır. `pantrixFormField(_:)` onun o alan olduğunu söyler, `focusFirstError()` onu böyle bulur. Burada teslimat zamanı bir `PantrixSegmentButton`'dur ve seçilmeden sipariş verilmez. Yazı yazılan bir bileşen, odak ondan çıkınca `onFocusLost()`'u da çağırır.

Bir zaman seçmeden "Siparişi ver"e bas: segmentin altında hata görünür ve segment görüş alanına getirilir.
