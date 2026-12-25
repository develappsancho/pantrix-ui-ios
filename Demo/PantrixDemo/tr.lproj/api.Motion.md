## PantrixMotion

> The durations and the curves everything in the library moves with.
Kütüphanedeki her şeyin hareket ettiği süreler ve eğriler.

> Each animation takes its duration from here, so honouring Reduce Motion is one place and not a rule each component has to remember.
Her animasyon süresini buradan alır; böylece "Hareketi Azalt"a uymak tek bir yerdedir, her bileşenin hatırlaması gereken bir kural değildir.

### emphasizedEasing

> The curve for a transition meant to be noticed.
Fark edilmesi istenen bir geçiş için eğri.

### fast

> A quick transition, in seconds.
Hızlı bir geçiş, saniye olarak.

### normal

> The usual transition, in seconds.
Olağan geçiş, saniye olarak.

### reduceMotion

> Whether nothing is to move.
Hiçbir şeyin hareket etmemesi gerekip gerekmediği.

### slow

> A long transition, in seconds.
Uzun bir geçiş, saniye olarak.

### standardEasing

> The curve most transitions follow.
Çoğu geçişin izlediği eğri.

### fast

> A quick transition, in seconds: a button's press.
Hızlı bir geçiş, saniye olarak: bir düğmenin basılışı.

### reduceMotion

> Whether the system asks for less motion. A `duration(_:)` is then 0, and a spinner or a skeleton stops moving.
Sistemin daha az hareket isteyip istemediği. O zaman bir `duration(_:)` 0'dır ve bir spinner ya da bir iskelet durur.

### duration

> How long a transition takes: as long as it is written with, or no time at all while the system asks for less motion.
Bir geçişin ne kadar sürdüğü: yazıldığı kadar; sistem daha az hareket isterken hiç sürmez.

### duration seconds

> The duration the transition is written with.
Geçişin yazıldığı süre.

## PantrixEasing

> The curve a transition follows.
Bir geçişin izlediği eğri.

### standard

> The curve most transitions follow: quick to start, gentle to stop.
Çoğu geçişin izlediği eğri: başlarken çabuk, dururken yumuşak.

### emphasized

> The curve of a transition meant to be noticed.
Fark edilmesi istenen bir geçişin eğrisi.

### linear

> An even pace from start to end: for what moves along with something else, such as a progress bar.
Baştan sona eşit bir hız: bir ilerleme çubuğu gibi, başka bir şeyle birlikte ilerleyen için.

### curve

> SwiftUI's curve.
SwiftUI'ın eğrisi.
