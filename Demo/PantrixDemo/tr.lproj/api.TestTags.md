## PantrixTestScope

> Names a screen or a section, so that the tags inside it say where they stand: `PantrixTestScope("Checkout") { … }`.
Bir ekrana ya da bölüme ad verir; böylece içindeki etiketler nerede durduklarını söyler: `PantrixTestScope("Checkout") { … }`.

> A scope inside another is named after both, which makes a tag readable in a test that failed.
Başka bir bölümün içindeki bölüm ikisinin adıyla anılır; bu, bir etiketi başarısız olan bir testte okunur kılar.

### content

> The screen or the section.
Ekran ya da bölüm.

### name

> The screen's or the section's name.
Ekranın ya da bölümün adı.

## EnvironmentValues.pantrixTestScope

> The scopes a view stands in, such as `Checkout.PaymentForm`, or nil outside one.
Bir görünümün içinde durduğu bölümler, örneğin `Checkout.PaymentForm`; bir bölümün dışında nil.

## PantrixTestTagPolicy

> Whether the components put their automation tags where tests and automation tools find them.
Bileşenlerin otomasyon etiketlerini testlerin ve otomasyon araçlarının bulduğu yere koyup koymadığı.

### stable

> Each component carries its tag as its accessibility identifier.
Her bileşen etiketini erişilebilirlik tanımlayıcısı olarak taşır.

### off

> No component does. It still knows its tag, and its analytics events carry it: a release build that keeps its tags out of the tree still tells its events apart. An identifier the app sets itself is left as it is.
Hiçbir bileşen taşımaz. Bileşen etiketini yine bilir ve analitik olayları onu taşır: etiketlerini ağacın dışında tutan bir yayın sürümü olaylarını yine birbirinden ayırır. Uygulamanın kendisinin koyduğu bir tanımlayıcı olduğu gibi kalır.

## View.pantrixTestTag

> Puts an automation tag on the view, as its accessibility identifier, while the theme's policy is `stable`.
Temanın politikası `stable` iken görünüme, erişilebilirlik tanımlayıcısı olarak bir otomasyon etiketi koyar.

> While the theme's diagnostics are on, a tag that two views on a screen carry is reported: a test that looks for it finds them both.
Temanın tanılaması açıkken, bir ekranda iki görünümün taşıdığı bir etiket bildirilir: onu arayan bir test ikisini de bulur.

### tag

> The tag, as `pantrixTestTagOf(_:tagKey:scope:)` makes it, or nil for none.
`pantrixTestTagOf(_:tagKey:scope:)`'un kurduğu etiket; hiçbiri için nil.

## derivedTagKey

> The key of a part of a component that has a key of its own: `order` and `clear` are `order_clear`.
Kendi anahtarı olan bir bileşenin bir parçasının anahtarı: `order` ile `clear`, `order_clear` olur.

> The part's name is kept whole: where the two are longer than a tag carries, the component's key is cut.
Parçanın adı bütün kalır: ikisi bir etiketin taşıdığından uzunsa bileşenin anahtarı kesilir.

### part

> The part's name.
Parçanın adı.

### tagKey

> The component's key.
Bileşenin anahtarı.

## pantrixTestTagOf

> The automation tag a component given a key carries: what a test, or a flow of an automation tool, finds it by.
Anahtar verilen bir bileşenin taşıdığı otomasyon etiketi: bir testin ya da bir otomasyon aracının akışının onu bulduğu ad.

> A `Button` given `save` is `Button_save`, and inside `PantrixTestScope("Checkout")` it is `Checkout.Button_save`. Visible text is never the source of a tag: it changes with the language, and breaks every flow the day a second one ships.
`save` verilen bir `Button`, `Button_save` olur; `PantrixTestScope("Checkout")` içinde ise `Checkout.Button_save`. Bir etiket hiçbir zaman görünen yazıdan gelmez: yazı dille değişir ve ikinci bir dilin yayımlandığı gün bütün akışları kırar.

### component

> The component's name, such as `Button`.
Bileşenin adı, örneğin `Button`.

### scope

> The scopes the component stands in, such as `Checkout.PaymentForm`, or nil outside one.
Bileşenin içinde durduğu bölümler, örneğin `Checkout.PaymentForm`; bir bölümün dışında nil.

### tagKey

> The key the component was given. The tag writes it in small letters and digits.
Bileşene verilen anahtar. Etiket onu küçük harflerle ve rakamlarla yazar.
