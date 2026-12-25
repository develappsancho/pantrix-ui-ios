## PantrixFormField

> One field of a form: its value, what is wrong with it, and whether a person has been at it.
Bir formun bir alanı: değeri, onda neyin yanlış olduğu ve bir kişinin ona dokunup dokunmadığı.

> A component takes it whole, `PantrixTextField(field: email, …)`, and shows its value and its error. Something of an app's own binds to `value` and says that it is the field with `.pantrixFormField(_:)`.
Bir bileşen onu bütün hâlde alır, `PantrixTextField(field: email, …)`, değerini ve hatasını gösterir. Uygulamanın kendi parçası `value`'ya bağlanır ve o alan olduğunu `.pantrixFormField(_:)` ile söyler.

### value

> What the field holds. Once a person has been at it, a new value is checked as it comes.
Alanın tuttuğu. Bir kişi alana dokunduktan sonra, yeni bir değer geldiği gibi denetlenir.

### error

> What is wrong with the value, or nil. It is set once the field is left or the form is submitted, and not while a person writes for the first time.
Değerde neyin yanlış olduğu ya da nil. Alandan çıkılınca ya da form gönderilince belirlenir; kişi ilk kez yazarken değil.

### touched

> Whether a person has been at the field and left it, or has submitted the form.
Bir kişinin alana dokunup ondan çıkıp çıkmadığı ya da formu gönderip göndermediği.

### onFocusLost

> Says that a person has left the field: from now on it shows what is wrong with it.
Bir kişinin alandan çıktığını söyler: alan bundan sonra kendisinde neyin yanlış olduğunu gösterir.

### validate

> Checks the value and shows what is wrong with it.
Değeri denetler ve onda neyin yanlış olduğunu gösterir.

### validate returns

> Whether nothing is.
Her şeyin doğru olup olmadığı.

### isValid

> Whether nothing is wrong with the value, without showing it.
Yanlışı göstermeden, değerin doğru olup olmadığı.

### reset

> Puts another value in the field, as if nobody had been at it.
Kimse dokunmamış gibi, alana başka bir değer koyar.

### reset newValue

> The value.
Değer.

## View.registerSubmit

> Says what submits a form when its last field asks for it with the return key. A `PantrixButton` that is given the form does this by itself.
Son alanı return tuşuyla istediğinde bir formu neyin gönderdiğini söyler. Form verilen bir `PantrixButton` bunu kendiliğinden yapar.

### form

> The form, or nil for none.
Form ya da hiçbiri için nil.

### perform

> What submits it.
Formu gönderen.

## View.pantrixFormField

> Makes the view a form's field, so that a submit that finds it in error puts the focus on it and brings it into view.
Görünümü bir formun alanı yapar: onu hatalı bulan bir gönderim odağı ona verir ve onu görüş alanına getirir.

> The library's own components do this by themselves when they are given a field.
Kütüphanenin kendi bileşenleri, bir alan verildiğinde bunu kendiliğinden yapar.

### field

> The field.
Alan.
