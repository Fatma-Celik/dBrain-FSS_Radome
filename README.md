<div align="center">

<img src="gorseller/uni_logo.png" alt="KTO Karatay Üniversitesi logosu" height="120">
&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;
<img src="gorseller/logo.png" alt="dBrain logosu" height="120">

# FSS Radom Projesi

**Makine Öğrenmesi Tabanlı Vekil Modellerle Optimize Edilmiş Frekans Seçici Yüzey Birim Hücre Tasarımı**

KTO Karatay Üniversitesi · Mühendislik ve Doğa Bilimleri Fakültesi · Bitirme Projesi 2026–2027

</div>

## Projenin Amacı

**Radom**, anteni yağmur, rüzgâr ve darbe gibi dış etkilerden koruyan kapaktır. Antenin sinyali bu kapağın içinden geçtiği için radomun sinyali olabildiğince az zayıflatması gerekir.

**Frekans seçici yüzey (FSS)**, aynı küçük metal desenin yan yana tekrarlanmasıyla oluşan bir yüzeydir. Tekrar eden bu desene **birim hücre** denir. FSS bir filtre gibi çalışır: bazı frekansları geçirir, diğerlerini yansıtır. Radomda kullanıldığında antenin çalıştığı bandı geçirir, bant dışındaki sinyalleri yansıtır.

Hangi frekansın geçeceğini birim hücrenin şekli, boyutları ve malzemesi belirler. Zor olan, istenen frekansı geçiren boyutları bulmaktır. Bugün bu iş büyük ölçüde deneme-yanılmayla yapılıyor ve her deneme ayrı bir bilgisayar simülasyonu gerektiriyor.

**Amacımız bu süreci hızlandırmak.** Bunun için:

1. Çok sayıda birim hücreyi otomatik olarak simüle edip bir veri kümesi oluşturuyoruz.
2. Bu veriyle, simülasyonun sonucunu tahmin eden bir makine öğrenmesi modeli eğiteceğiz. Simülasyonun yerine geçtiği için buna **vekil model** denir.
3. Bir optimizasyon algoritması, vekil modeli kullanarak en uygun boyutları arayacak.
4. Bulunan tasarımı önce simülasyonla, sonra üretip ölçerek doğrulayacağız.

Proje sonunda kullanıcı geçirmek istediği frekans bandını ve iletim seviyesini girecek, araç da uygun birim hücre boyutlarını ve beklenen frekans yanıtını gösterecek.

### Hedeflediğimiz Frekans Yanıtı

Amacımız, X bandının tamamında (8–12 GHz) sinyali en az kayıpla geçiren, bu bandın dışında ise zayıflatan en uygun birim hücre tasarımını bulmak.

<div align="center">
<img src="gorseller/hedef_grafik.png" alt="Hedeflenen S11 ve S21 grafiği" width="650">
<br>
<em>Hedeflenen frekans yanıtı</em>
</div>

- **8–12 GHz:** S21 > −1 dB. Sinyalin en az %79'u bandın her noktasında geçmeli.
- **7 GHz altı ve 13 GHz üstü:** S21 < −10 dB. Sinyalin en fazla %10'u geçmeli.

## Ekip

| Ad | Bölüm | Projedeki alanı | Bağlantı |
|---|---|---|---|
| **Fatma Çelik** | Bilgisayar / Elektrik-Elektronik Mühendisliği | CST modelleri, MATLAB–CST otomasyonu, üretim ve ölçüm | [GitHub](https://github.com/Fatma-Celik) · [LinkedIn](https://www.linkedin.com/in/fatmaacelik/) |
| **Zuhal Güler** | Bilgisayar / Endüstri Mühendisliği | Örnekleme, vekil modeller, optimizasyon, arayüz | [GitHub](https://github.com/ZuhalGuler) · [LinkedIn](https://www.linkedin.com/in/zuhal-güler-b0943b389/) |

**Danışmanlar:** Dr. Öğr. Üyesi Fatih Tutar · Dr. Öğr. Üyesi Sümeyye Bakım · Doç. Dr. Esra Boz

## Gantt Şeması ve İş Paketleri

<div align="center">
<img src="gorseller/gantt.png" alt="Gantt şeması: yedi iş paketinin zaman planı" width="900">
</div>

<details>
<summary><b>📅 Tüm görevleri göster</b></summary>
<br>

<div align="center">
<img src="gorseller/gantt_semasi.png" alt="Ayrıntılı Gantt şeması: 39 görev" width="900">
</div>

</details>

</details>

---

# Proje Detayları

Başlıklara tıklayarak ayrıntıları açabilirsiniz.

<details>
<summary><b>📖 Hangi sorunu çözüyoruz?</b></summary>
<br>

**Sorun:** CST Studio Suite gibi programlar bir FSS'nin davranışını ayrıntılı olarak hesaplar, ama her yeni boyut için hesabı baştan yapar. Pilot çalışmamızda 250 örneğin çözümü yaklaşık 9,7 saat sürdü. Boyutları elle arayan bir tasarımcı her denemede yeni bir simülasyonu bekler ve sonuç büyük ölçüde onun deneyimine bağlı kalır.

**Çözümümüz:** Simülasyonları baştan, planlı bir şekilde yapıp sonuçlarından öğrenen bir model eğitmek. Optimizasyon binlerce adayı bu modelle değerlendirecek, simülasyon yalnızca en iyi adayları doğrulamak için kullanılacak.

**Farkımız:** Vekil modelle FSS tasarımı yeni bir fikir değil. Ancak benzer çalışmalar çoğunlukla tek bir hücre şekli ve sabit malzemeyle sınırlı. Biz şunları tek bir akışta birleştirmeyi hedefliyoruz:

- En az iki farklı birim hücre
- Boyutların yanında malzemenin dielektrik sabitinin ve kalınlığının da değişken olması
- S11 ve S21'in tek bir frekansta değil, tüm bant boyunca tahmin edilmesi
- Sonucun prototip ölçümüyle doğrulanması

**Proje sonunda elde edilecekler:** birim hücre kütüphanesi, simülasyon veri kümesi, eğitilmiş modeller, tasarım arayüzü, ölçülmüş bir prototip, kaynak kodlar ve kullanıcı kılavuzu.

</details>

<details>
<summary><b>⚙️ Yöntem: Sistem nasıl çalışacak?</b></summary>
<br>

```mermaid
flowchart TD
    A["Örnekleme planı (LHS)"] --> B["MATLAB–CST otomasyonu"]
    B --> C["S11 / S21 veri kümesi"]
    C --> D["Vekil modeller: YSA, rastgele orman, GPR"]
    D --> E["PSO ile boyut optimizasyonu"]
    E --> F["CST ile doğrulama"]
    F -->|"yeni veri"| C
    F --> G["Prototip üretimi ve ölçüm"]
```

| Adım | Ne yapılıyor? | Çıktısı |
|---|---|---|
| **1. Örnekleme** | Simüle edilecek boyutlar Latin hiperküp örneklemeyle (LHS) seçilir. Bu yöntem, az sayıda örneği tasarım aralığına dengeli dağıtır. | Örnek listesi |
| **2. Simülasyon** | MATLAB, listedeki boyutları sırayla CST'ye yazar ve çözdürür. | S11 ve S21 eğrileri |
| **3. Veri kontrolü** | Fiziksel olarak tutarsız sonuçlar ayrılır, veri eğitim ve test olarak bölünür. | Temiz veri kümesi |
| **4. Model eğitimi** | En az üç model eğitilir ve modelin hiç görmediği test verisiyle karşılaştırılır. | Seçilen vekil model |
| **5. Optimizasyon** | PSO, hedefe en çok yaklaşan boyutları vekil model üzerinde arar. | Aday tasarımlar |
| **6. Doğrulama** | Adaylar CST'de yeniden çözülür. Sonuçlar veri kümesine eklenir ve model güncellenir. | Doğrulanmış tasarım |
| **7. Üretim ve ölçüm** | Seçilen tasarım üretilir ve laboratuvarda ölçülür. | Ölçülmüş prototip |

**Sonuçları okumak için iki temel terim**

- **S21 (iletim):** Sinyalin ne kadarının karşıya geçtiğini gösterir. 0 dB'ye yaklaştıkça geçiş artar. −1 dB'de gücün yaklaşık %79'u, −10 dB'de %10'u geçer.
- **S11 (yansıma):** Sinyalin ne kadarının geri yansıdığını gösterir. Geçirme bandında düşük olması istenir.

</details>

<details>
<summary><b>📡 Elektrik-Elektronik Mühendisliği: FSS'nin tasarımı ve doğrulanması</b></summary>
<br>

**Sorumlu:** Fatma Çelik · **Klasör:** [`elektrik/`](elektrik/)

**Bu bölümün amacı:** Birim hücreyi fiziksel olarak doğru tasarlamak, simülasyon modelini kurmak ve önerilen tasarımın gerçekte de çalıştığını göstermek.

### 1. Teorik analiz
Birim hücrenin frekans yanıtı eşdeğer devre yaklaşımıyla incelenir. Metal desen bobin ve kondansatör gibi davranır; ikisi birlikte rezonans frekansını, yani sinyalin en iyi geçtiği frekansı belirler. Bu analiz, hangi boyutun sonucu nasıl etkilediğini anlamamızı sağlar.

### 2. CST modeli
İlk modelimiz **kare yarık** birim hücredir: bakır yüzeyde kare çerçeve biçiminde bir boşluk bulunur. Bu yapı bant geçirendir. En az bir hücre türü daha eklenecek.

| Özellik | Değer |
|---|---|
| Alt tabaka | FR-4, εr = 4,4, tan δ = 0,02, kalınlık 1,6 mm |
| İletken | Bakır, 0,035 mm |
| Katman sayısı | Tek katman |
| Simülasyon aralığı | 2–18 GHz, dik geliş |

| Değişken | Anlamı |
|---|---|
| `p` | Birim hücrenin kenar uzunluğu (periyot) |
| `a` | Kare yarığın dış kenar uzunluğu |
| `w` | Yarığın genişliği |

### 3. Tasarım hedefi

| Bölge | Hedef |
|---|---|
| 8–12 GHz (X bandı) | S21 > −1 dB, sinyal geçsin |
| 7 GHz altı ve 13 GHz üstü | S21 < −10 dB, sinyal geçmesin |

### 4. Doğrulama, üretim ve ölçüm
Optimizasyonun önerdiği tasarımlar CST'de yeniden çözülür. Seçilen tasarım düşük kayıplı bir alt tabaka üzerinde üretilir ve yankısız odada serbest uzay yöntemiyle ölçülür. Son olarak ölçüm, simülasyon ve model tahmini karşılaştırılır.

<!-- GÖRSEL: CST birim hücre ekran görüntüsü -->
<!-- ![CST birim hücre modeli](gorseller/cst_birim_hucre.png) -->

<!-- GÖRSEL: CST S11/S21 grafiği -->
<!-- ![S11 ve S21 grafiği](gorseller/cst_s_parametreleri.png) -->

</details>

<details>
<summary><b>💻 Bilgisayar Mühendisliği: Otomasyon, vekil model ve arayüz</b></summary>
<br>

**Sorumlular:** Fatma Çelik, Zuhal Güler · **Klasör:** [`bilgisayar/`](bilgisayar/)

**Bu bölümün amacı:** Simülasyonları elle müdahale olmadan çalıştırmak, sonuçlardan öğrenen modeli eğitmek ve sistemi kullanıcının kolayca kullanabileceği bir araca dönüştürmek.

### 1. MATLAB–CST otomasyonu
**Sorumlu:** Fatma Çelik · **Durum:** Çalışıyor

Her örnek için şu adımlar otomatik yapılır:

1. `p`, `a` ve `w` değerleri CST modeline yazılır.
2. Geometrinin doğru oluştuğu kontrol edilir.
3. Simülasyon çalıştırılır.
4. S11 ve S21 sonuçları okunur.
5. Enerji kontrolü yapılır: yansıyan ve geçen gücün toplamı, gelen güçten fazla olamaz. Küçük sayısal hatalar için sınır 1,01 alınmıştır.

Bir örnek hata verirse döngü durmaz. Koşu yarıda kesilirse kaldığı yerden devam eder.

### 2. Vekil model
**Sorumlu:** Zuhal Güler (lider), Fatma Çelik · **Durum:** Başlangıç aşamasında

- **Girdi:** Birim hücrenin boyutları. İleride malzeme özellikleri de eklenecek.
- **Çıktı:** Frekansa göre S11 ve S21 eğrileri.
- **Denenecek modeller:** Gauss süreç regresyonu (GPR), yapay sinir ağı (YSA) ve rastgele orman.

| Ölçüt | Ne söyler? |
|---|---|
| MAE | Tahminler ortalama ne kadar yanılıyor? |
| RMSE | Büyük hatalar ne kadar etkili? |
| R² | Model verideki değişimi ne kadar açıklıyor? 1'e yakın olması istenir. |
| Tahmin süresi | Model ne kadar hızlı cevap veriyor? |

### 3. Tasarım arayüzü
**Sorumlu:** Zuhal Güler · **Durum:** Planlandı

- **Kullanıcı girer:** hücre türü, geçirilecek frekans bandı, istenen iletim seviyesi.
- **Araç gösterir:** önerilen boyutlar ve tahmini S-parametresi grafiği.
- **CST'ye aktarma:** Önerilen tasarımı doğrulama için CST'ye gönderen modülü Fatma Çelik geliştirecek.

<!-- GÖRSEL: MATLAB otomasyon çıktısı -->
<!-- ![Otomasyon çıktısı](gorseller/matlab_otomasyon.png) -->

<!-- GÖRSEL: Vekil model tahmini ile CST sonucunun karşılaştırması -->
<!-- ![Model tahmini ve CST](gorseller/model_tahmini.png) -->

<!-- GÖRSEL: Arayüz ekranı -->
<!-- ![Tasarım arayüzü](gorseller/arayuz.png) -->

</details>

<details>
<summary><b>📊 Endüstri Mühendisliği: Deney tasarımı, optimizasyon ve yönetim</b></summary>
<br>

**Sorumlu:** Zuhal Güler · **Klasör:** [`endustri/`](endustri/)

**Bu bölümün amacı:** Az sayıda simülasyondan en çok bilgiyi almak, hedefe en uygun tasarımı sistemli biçimde bulmak ve projeyi zaman, risk ve maliyet açısından yönetmek.

### 1. Deney tasarımı
Bütün boyut kombinasyonlarını simüle etmek mümkün değildir. Latin hiperküp örnekleme her değişkenin aralığını eşit parçalara böler ve her parçadan örnek alır. Böylece örnekler tek bir bölgede toplanmaz.

| Örneklenen büyüklük | Pilot aralık (mm) |
|---|---|
| `a − w` | 3,8–6,2 |
| `w` | 0,2–1,8 |
| `p − a` | 0,2–1,2 |

Pilot planda 200 eğitim ve 50 bağımsız test örneği vardır.

### 2. Amaç fonksiyonu
Amaç fonksiyonu, bir tasarımın hedefe ne kadar yakın olduğunu tek bir sayıyla gösterir. Geçirme bandında sinyal fazla zayıflarsa veya bant dışında yeterince zayıflamazsa tasarıma ceza puanı eklenir. En düşük puanlı tasarım en iyisidir.

### 3. Optimizasyon
Ana yöntem **parçacık sürüsü optimizasyonudur (PSO)**. Çok sayıda aday tasarım aynı anda arama yapar; her aday kendi en iyi sonucuna ve grubun en iyi sonucuna bakarak ilerler.

- Her hücre türü için ayrı optimizasyon yapılır.
- Boyutlar eğitim verisinin aralığıyla sınırlanır, çünkü model bu aralığın dışında güvenilir değildir.
- Malzeme, piyasada bulunan standart değerlerden seçilir. Böylece tasarım üretilebilir olur.
- PSO; genetik algoritma ve diferansiyel evrimle, her biri en az 30 bağımsız koşuda karşılaştırılır.

### 4. Proje yönetimi
Zaman planı, risk yönetimi, üretim maliyeti ve tedarik analizi bu bölümde yürütülür.

<!-- GÖRSEL: Örnekleme dağılımı -->
<!-- ![LHS örnek dağılımı](gorseller/lhs_dagilimi.png) -->

<!-- GÖRSEL: PSO yakınsama grafiği -->
<!-- ![PSO yakınsaması](gorseller/pso_yakinsama.png) -->

</details>

<details>
<summary><b>🧪 Pilot Veri ve İlk Sonuçlar</b></summary>
<br>

| Pilot koşu | Sonuç |
|---|---|
| Planlanan örnek | 250 (200 eğitim, 50 test) |
| Kaydedilen örnek | 241 (191 eğitim, 50 test) |
| Enerji kontrolüne takılan örnek | 9 (inceleniyor) |
| Toplam çözüm süresi | Yaklaşık 9,7 saat |
| Tepe frekansı aralığı | 6,30–13,28 GHz |

Kaydedilen 241 tasarım arasında 8–12 GHz bandındaki en iyi sonuç: p = 6,90 mm, a = 6,56 mm, w = 1,78 mm. Bu tasarımda S21 bandın en kötü noktasında −0,97 dB.

**Şu anki sınır:** 241 tasarımın hiçbiri, 7 GHz altında ve 13 GHz üstünde S21 < −10 dB şartını birlikte sağlamıyor.

<!-- GÖRSEL: En iyi pilot tasarımın S21 eğrisi -->
<!-- ![En iyi pilot tasarım](gorseller/pilot_en_iyi_s21.png) -->

</details>

<details>
<summary><b>🏭 Prototip Üretimi ve Ölçüm</b></summary>
<br>

**Durum:** Planlandı. Seçilen tasarım düşük kayıplı bir alt tabaka üzerinde üretilecek ve yankısız odada serbest uzay yöntemiyle ölçülecek. Ölçüm, simülasyon ve model tahmini birlikte karşılaştırılacak.

<!-- GÖRSEL: Üretilen prototip panel -->
<!-- ![Prototip panel](gorseller/prototip.png) -->

<!-- GÖRSEL: Ölçüm düzeneği -->
<!-- ![Ölçüm düzeneği](gorseller/olcum_duzenegi.png) -->

</details>

<details>
<summary><b>📁 Klasör Yapısı ve Çalışma Kuralları</b></summary>
<br>

```text
├── elektrik/      cst_modelleri, teori, dogrulama, uretim_olcum
├── bilgisayar/    otomasyon, vekil_model, arayuz
├── endustri/      ornekleme, optimizasyon, yonetim
├── veri/          ortak veri, tek kopya
├── rapor/         bitirme raporu
└── gorseller/     README görselleri
```

- Commit etiketleri: `[EE]`, `[CENG]`, `[IE]`
- `veri/` içindeki dosyanın üzerine yazılmaz, yeni sürüm yeni adla eklenir.

</details>

---

## Kullanılan Teknolojiler

| Alan | Araç |
|---|---|
| Elektromanyetik simülasyon | CST Studio Suite 2023 |
| Otomasyon | MATLAB |
| Vekil modeller | Python, Google Colab |
| Sürüm kontrolü | Git, GitHub, VS Code |
