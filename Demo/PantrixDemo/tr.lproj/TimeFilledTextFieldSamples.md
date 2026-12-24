Günün bir saati için dolu bir metin alanı: `PantrixTimeTextField`'ın dolu kutudaki hâli. Etiket kutunun içindedir: alan boş ve odaksızken yazının yerinde durur, odaklanınca yukarı çıkar ve düzen (`SS:DD`) görünür. Rakamlar, yapıştırma, 12 saat, kendi hataları ve seçici `PantrixTimeTextField`'daki gibidir.

## TimeFilledTextFieldMeeting: Toplantı başlangıcı, çeyrek saatlerle
Bir toplantının başlangıcı, çeyrek saatlerle: seçicinin dakikaları on beşer dakika arayla gelir.

## TimeFilledTextFieldWorkingHours: Çalışma saatleri içinde
Çalışma saatleri içinde bir arama: aralık dışında yazılan bir saat alınmaz ve alan iki ucu söyler.

## TimeFilledTextFieldTwelveHours: 12 saatlik saat
12 saatlik bir saat: günün yarısı kutuda rakamların yanında durur ve basınca çevrilir.

## TimeFilledTextFieldForm: Forma bağlı
Bir formun alanına bağlı: saat boşken "Kaydet" hatayı gösterir ve odağı alana gönderir.

## TimeFilledTextFieldOnAState: Bir durumla
Bir durumla: `state.time` alanın saati, `state.text` yazılan rakamlar. İkisi birlikte boş alanı yarım yazılmış alandan ayırır. Düğme durumun saatini değiştirir; alan onu kendisi yazar, 12 saatte günün yarısıyla birlikte.
