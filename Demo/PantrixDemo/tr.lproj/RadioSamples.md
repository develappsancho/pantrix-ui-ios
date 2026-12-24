Birkaç seçenekten biri: bir halka ve yanındaki etiket. Neredeyse her zaman `PantrixRadioGroup` ile kullanılır: grup seçenekleri dizer, ok tuşlarıyla seçimi taşır ve bir formun alanına bağlanır. `PantrixRadioButton` tek başına, grubun kuramayacağı bir düzen içindir: her seçeneğin bir kart olduğu bir liste gibi.

Grup kendiliğinden bir şey seçmez: `selected` hangi değeri söylüyorsa o seçilidir. Basış ve ok tuşları, istenen seçeneğin değerini bağa yazar; seçimi çağıran tutar.

- **Seçenekler.** Bir seçenek bir `PantrixRadioOption`'dır: değeri, etiketi, etiketin altında ne olduğunu söyleyen metni, seçilebilir olup olmadığı ve otomasyon anahtarı.
- **Alt alta ya da yan yana.** `orientation` seçenekleri alt alta (`.vertical`, varsayılan) ya da yan yana dizer (`.horizontal`): satıra sığdığı kadarı yan yana durur, kalanı alt satıra geçer.
- **Klavye.** Odak bir seçenekteyken ok tuşları sonraki ve önceki seçeneği seçer ve odağı da taşır. Sondan başa döner ve seçilemeyeni atlar; sağdan sola düzende sol ve sağ yer değiştirir.
- **Tek hedef.** Halka, etiket ve altındaki metin tek bir hedeftir: yazıya basmak da seçer. Halka ne kadar küçük olursa olsun satır, bir parmağa gereken 44 puntoyu tutar.
- **Hata.** `error` halkaları ve grubun altındaki metni temanın `danger` rolüne çevirir; hatayı VoiceOver'a grup, bir kez söyler.
- **Form.** `field` alan `PantrixRadioGroup` seçimini, hatasını ve adını formun alanından alır. Yapılması zorunlu bir seçim, nil ile başlayan bir alan ve `.required` kuralı ile kurulur.
- **Devre dışı ve salt okunur.** `PantrixRadioOption(enabled: false)` tek bir seçeneği, gruba verilen `.disabled(true)` hepsini kapatır. `readOnly: true` verilen `PantrixRadioButton` basış ve odak almaz, seçili olup olmadığını söyler.
- **Kendi renkleri ve stil.** `PantrixRadioColors` seçili ve seçili olmayan halkanın rengini, `PantrixRadioStyle` halkanın ve içindeki noktanın boyunu ve çizgi kalınlığını verir. Halka 22 punto, noktası 12 puntodur.
- **Halka sonda.** `controlPosition: .end` halkayı etiketin ardına koyar; alt alta bir grupta seçenekler grubun genişliğini alır ve halkalar bir sütunda durur.
- **VoiceOver.** Her seçenek, seçili olup olmadığını söyleyen bir düğmedir; grubun adı `label`'dır. Tek başına kullanılan düğmeler adı olan bir kabın içine alınır ki tek bir seçim olarak duyulsun.
- **Hareket.** Seçilen halkanın noktası büyür ve halka onunla birlikte `primary` rengine döner. Hareketin azaltıldığı temada ikisi de bir anda olur.

## RadioButtonGroupOfOptions: Bir grup ve seçenekleri
`PantrixRadioGroup` seçenekleri `label`'ın altında alt alta dizer, en altına `supportingText`'i yazar. Her seçenek bir `PantrixRadioOption`'dır; burada her birinin altında ne anlama geldiği yazar. "Mağazadan teslim" seçilemez (`enabled: false`): basılmaz ve ok tuşları onu atlar.

Bağlı bir klavyeyle dene: odak bir seçenekteyken aşağı ve yukarı ok seçimi ve odağı birlikte taşır, sondan başa döner.

## RadioButtonSideBySide: Yan yana
`orientation: .horizontal` seçenekleri yan yana dizer: satıra sığdığı kadarı yan yana durur, kalanı alt satıra geçer. Halkalar, altlarında bir metin olsun olmasın, etiketlerinin ilk satırında hizalanır.

Sol ve sağ ok da seçimi taşır; sağdan sola düzende yönleri değişir. Aşağı ve yukarı ok iki dizilişte de sonraki ve önceki seçenektir.

## RadioButtonInAForm: Bir forma bağlı beden seçimi
`field` alan `PantrixRadioGroup` bir formun alanına bağlıdır: seçimini, hatasını ve adını alandan alır. Yapılması zorunlu bir seçim böyle kurulur: alan nil ile başlar ve `.required` kuralını taşır. Alanın kimliği otomasyon anahtarıdır: grup `RadioGroup_size`'dır, seçenekleri onun içinde adlandırılır.

Beden seçmeden "Sepete ekle"ye bas: kuralın mesajı yardım metninin yerine geçer, halkalar hata rengine döner ve sayfa grubu görünür yere getirir. Bedenler yan yana dizildi; tükenen "XL" seçilemez.

## RadioButtonError: Hata
`error` halkaları ve grubun altındaki metni temanın `danger` rolüne çevirir; VoiceOver'a girdinin geçersiz olduğunu grup, bir kez söyler. Seçeneklerin altındaki metinler rengini korur: onlar seçeneğin ne olduğunu söyler, neyin yanlış olduğunu değil.

Burada hatayı örnek kendisi hesaplar: hiçbiri seçili değilken `error` true'dur. Birini seç: halkalar ve alttaki metin eski hâline döner.

## RadioButtonDisabledAndReadOnly: Devre dışı ve salt okunur
Gruba verilen, SwiftUI'ın kendi `.disabled(true)`'su her seçeneği kapatır; etiket ve yardım metni de devre dışı yazı rengiyle yazılır. Hangi seçeneğin seçili olduğu yine görünür.

`readOnly: true` verilen `PantrixRadioButton` basış ve odak almaz, renkleri değişmez, adını ve seçili olduğunu yine söyler.

## RadioButtonInCards: Tek başına: kartların içinde
`PantrixRadioButton` tek başına, grubun kuramayacağı bir düzen içindir: burada her seçenek bir kartın içindedir. Seçimi çağıran tutar: her düğme seçili olup olmadığını `selected` ile alır, basılınca eylemiyle sorar.

Sütun, `.accessibilityElement(children: .contain)` ve `.accessibilityLabel(_:)` ile adı olan bir kaptır: VoiceOver içine girerken adı söyler ve düğmeler tek bir seçim olarak duyulur. Ok tuşlarıyla gezmek grubun işidir, burada yoktur.

## RadioButtonOwnColors: Kendi renkleri
`colors` grubun her seçeneğini boyar. Burada yalnızca seçili halkanın rengi verildi (`PantrixRadioColors(selected: …)`): seçili halka ve noktası uygulamanın kendi morundadır, ötekiler temanın renginde kalır.

Bu renkler seçilebilen ve hatasız bir halkanındır. Devre dışı bir seçenek ve hatalı bir grup, renk verilse de temanın renkleriyle çizilir.

## RadioButtonOwnStyle: Stil
`style` grubun her seçeneğinin halkasını değiştirir: `size` halkanın, `dotSize` içindeki noktanın boyudur, `strokeWidth` halkanın çizgi kalınlığı. Yalnızca verilen alanlar değişir; gerisi temanın stilinden gelir.

Buradaki halka 28 punto, noktası 14, çizgisi 3 puntodur. Halkanın rengi stilin parçası değildir: o durumdan ve `colors`'tan gelir.

## RadioButtonAtTheEnd: Halkalar sonda
Halkalar etiketlerin ardında (`controlPosition: .end`): alt alta seçenekler grubun genişliğini alır ve halkalar grubun sonunda bir sütunda durur.

## RadioButtonLabelStyle: Etiketin yazısı
`labelStyle` etiketin yazısıdır; verilmezse temanın `label`'ı. Burada seçenekler birer model adıdır ve kodun yazısıyla yazılır, seçili olanın adı `primary` renginde. Halka, yazı ne olursa olsun etiketin ilk satırında durur. Yazının rengi, düğme etkinken etiketin rengidir; devre dışı bir düğme etiketini devre dışı renkte yazar.

## RadioSupportingColor: Yardımın rengi
Yardım metninin kendi rengi (`supportingTextStyle`): saklanamayan bir anahtar isteyen sağlayıcının notu uyarı renginde. Renk, düğme etkinken ve hatada değilken geçerlidir; devre dışı düğme onu devre dışı renkte yazar.
