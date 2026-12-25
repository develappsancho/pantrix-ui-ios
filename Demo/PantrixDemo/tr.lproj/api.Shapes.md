## PantrixShapes

> The brand's corners, from square to fully round.
Markanın köşeleri, kareden tam yuvarlağa.

> A component's style names a step by its `PantrixShapeRole`, so the brand decides how round that step is: `sharp` squares every step off, and `pill` makes every step fully round. The two ends of the scale, `none` and `full`, are the same on every brand.
Bir bileşenin stili bir adımı `PantrixShapeRole`'üyle söyler; o adımın ne kadar yuvarlak olduğuna marka karar verir: `sharp` her adımı kareler, `pill` her adımı tam yuvarlak yapar. Ölçeğin iki ucu, `none` ve `full`, her markada aynıdır.

### xs

> The smallest rounding, 2 points by default.
En küçük yuvarlaklık, varsayılanı 2 punto.

### md

> 8 points by default: a button's shape.
Varsayılanı 8 punto: bir düğmenin şekli.

### xl

> 16 points by default, the largest rounding.
Varsayılanı 16 punto, en büyük yuvarlaklık.

### none

> Square corners, on every brand.
Kare köşeler, her markada.

### full

> Fully round ends, on every brand.
Tam yuvarlak uçlar, her markada.

### sharp

> Every step squared off. `full` stays round, as it does on every brand.
Her adım kare. `full` her markada olduğu gibi yuvarlak kalır.

### pill

> Every step fully round: pill buttons, circular avatars.
Her adım tam yuvarlak: hap biçimli düğmeler, yuvarlak avatarlar.

## PantrixShape

> The outline of a surface: square corners, corners of a radius, or fully round ends.
Bir yüzeyin dış çizgisi: kare köşeler, belli bir yarıçapta köşeler ya da tam yuvarlak uçlar.

> It is a value that can be compared, which SwiftUI's own shapes behind `any Shape` are not, so that a theme and a style can hold it. It draws as any `Shape` does.
Karşılaştırılabilen bir değerdir; SwiftUI'ın `any Shape` arkasındaki kendi şekilleri öyle değildir. Böylece bir tema ve bir stil onu tutabilir. Herhangi bir `Shape` gibi çizilir.

### rectangle

> Square corners.
Kare köşeler.

### capsule

> Fully round ends: a circle where the sides are the same.
Tam yuvarlak uçlar: kenarlar eşitse bir daire.

### rounded

> The same radius at every corner.
Her köşede aynı yarıçap.

### rounded radius

> The corners' radius. A side too short for two of them has them meet in its middle.
Köşelerin yarıçapı. İki yarıçapa yetmeyecek kadar kısa bir kenarda köşeler kenarın ortasında buluşur.

### rounded

> A radius for each corner, such as a tab's, which is square where it meets the page.
Her köşe için ayrı bir yarıçap; sayfaya değdiği yerde kare olan bir sekmenin köşeleri gibi.

### rounded bottomLeading

> The radius under it.
Onun altındaki yarıçap.

### rounded bottomTrailing

> The radius under the side a line ends at.
Bir satırın bittiği yanda, alttaki yarıçap.

### rounded topLeading

> The radius over the side a line of text starts at.
Bir metin satırının başladığı yanda, üstteki yarıçap.

### rounded topTrailing

> The radius over it.
Onun üstündeki yarıçap.

### path

> The outline in a rectangle. Its corners are arcs of a circle, as they are in the Compose Multiplatform library, and not iOS's continuous ones.
Bir dikdörtgenin içindeki dış çizgi. Köşeleri, Compose Multiplatform kütüphanesindeki gibi, bir dairenin yaylarıdır; iOS'un sürekli eğrili köşeleri değil.

### path rect

> The rectangle to draw in.
İçine çizilecek dikdörtgen.

### inset

> The outline moved inwards, its round corners staying even with the ones it had.
İçeri alınmış dış çizgi; yuvarlak köşeleri önceki köşelerle eşit aralıkta kalır.

### inset amount

> How far, or how far outwards where it is negative.
Ne kadar içeri; negatifse ne kadar dışarı.

## PantrixShapeRole

> A step of the brand's shape scale.
Markanın şekil ölçeğinin bir adımı.

> A component's style names the step rather than a shape, so one style serves every brand.
Bir bileşenin stili bir şekil değil, adımı söyler; böylece tek bir stil her markaya yeter.

### extraSmall

> The brand's smallest rounding, `xs`.
Markanın en küçük yuvarlaklığı, `xs`.

### small

> The brand's `sm`.
Markanın `sm`'si.

### medium

> The brand's `md`.
Markanın `md`'si.

### large

> The brand's `lg`.
Markanın `lg`'si.

### extraLarge

> The brand's largest rounding, `xl`.
Markanın en büyük yuvarlaklığı, `xl`.

### full

> Fully round ends, the same on every brand.
Tam yuvarlak uçlar, her markada aynı.

## PantrixShapeSpec

> The shape a component's style asks for: a step of the brand's shape scale, `.medium`, or a shape of its own, `.fixed(.rounded(10))`.
Bir bileşenin stilinin istediği şekil: markanın şekil ölçeğinin bir adımı, `.medium`, ya da kendi şekli, `.fixed(.rounded(10))`.

### role

> A step of the brand's scale.
Markanın ölçeğinin bir adımı.

### fixed

> A shape that is the same on every brand.
Her markada aynı olan bir şekil.

### extraSmall

> The brand's smallest rounding.
Markanın en küçük yuvarlaklığı.

### small

> The brand's second step.
Markanın ikinci adımı.

### medium

> The brand's middle step.
Markanın orta adımı.

### large

> The brand's fourth step.
Markanın dördüncü adımı.

### extraLarge

> The brand's largest rounding.
Markanın en büyük yuvarlaklığı.

### full

> Fully round ends.
Tam yuvarlak uçlar.

### resolve

> The shape itself.
Şeklin kendisi.

### resolve shapes

> The brand's scale, which a step is read from.
Markanın, bir adımın okunduğu ölçeği.

## PantrixThemeValues.shape

> The shape a style asks for, on the brand's scale.
Bir stilin istediği şekil, markanın ölçeğinde.
