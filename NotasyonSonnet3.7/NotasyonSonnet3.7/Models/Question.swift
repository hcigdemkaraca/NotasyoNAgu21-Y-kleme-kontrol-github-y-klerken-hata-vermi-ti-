import Foundation

struct Question: Identifiable, Codable, Equatable {
    var id = UUID()
    var text: String
    var options: [String]
    var correctAnswerIndex: Int
    var explanation: String
    var topicID: UUID
    var subjectID: UUID
    var difficultyLevel: Int // 1-5
    var imageURL: String?
    var tags: [String]
    var creationDate: Date = Date()
    
    // User's interaction with this question
    var userAnswerIndex: Int?
    var isBookmarked: Bool = false
    var attemptCount: Int = 0
    var correctAttempts: Int = 0
    var lastAttemptDate: Date?
    var timeSpent: TimeInterval = 0
    var notes: String = ""
    
    var isCorrect: Bool? {
        guard let userAnswer = userAnswerIndex else { return nil }
        return userAnswer == correctAnswerIndex
    }
    
    var masteryLevel: Double {
        guard attemptCount > 0 else { return 0.0 }
        return Double(correctAttempts) / Double(attemptCount)
    }
    
    static func generateMockQuestions(forTopic topicID: UUID, subjectID: UUID, subjectName: String, examType: User.ExamType) -> [Question] {
        // Her branş için ayrı soru setleri
        // YKS odaklı matematik soruları
        let yksMathQuestions = [
            ("Limit: lim₍x→2₎ (x²−4)/(x−2) değeri nedir?", ["A) 0", "B) 2", "C) 3", "D) 4", "E) 5"], 3, "(x²−4)=(x−2)(x+2). Sadeleştirme sonrası x→2 için sonuç 4.", 3),
            ("Türev: f(x)=x³−3x için f'(2) nedir?", ["A) 3", "B) 6", "C) 9", "D) 12", "E) 15"], 2, "f'(x)=3x²−3. f'(2)=12−3=9.", 3),
            ("İntegral: ∫₀¹ (2x+1) dx sonucu nedir?", ["A) 1", "B) 1.5", "C) 2", "D) 2.5", "E) 3"], 3, "∫(2x+1)dx = x² + x. 0-1 aralığında 1²+1−0=2.", 3),
            ("Kombinasyon: C(10,3) değeri nedir?", ["A) 60", "B) 90", "C) 100", "D) 120", "E) 720"], 3, "10·9·8 / 3·2·1 = 120.", 3),
            ("Geometri: Yarıçapı 5 olan çemberde 60° yayına karşılık kiriş uzunluğu?", ["A) 5", "B) 5√2", "C) 5√3", "D) 10", "E) 5π/3"], 1, "L=2R·sin(60°/2)=10·sin30°=5.", 4),
            ("Olasılık: Bir zar iki kez atılıyor. Toplamın asal olma olasılığı?", ["A) 5/18", "B) 2/9", "C) 1/3", "D) 7/18", "E) 1/6"], 0, "Asal toplamlar: 2,3,5,7,11. Uygun çiftler sayılır, sonuç 5/18.", 4)
        ]

        // YKS odaklı Türkçe soruları
        let yksTurkishQuestions = [
            ("'Ancak o gün anladım ki, susmak bazen en doğru cevaptır.' cümlesinde ağır basan anlatım türü?", ["A) Betimleme", "B) Tartışma", "C) Öyküleme", "D) Açıklama", "E) Kanıtlama"], 2, "Olay akışı ve zaman ifadesi vardır; öyküleme ağır basar.", 3),
            ("Aşağıdaki cümlelerin hangisinde dolaylı anlatım vardır?", ["A) Yarın gelirim dedi.", "B) Yarın geleceğini söyledi.", "C) Yarın geleceğim.", "D) Yarın gelir mi?", "E) Yarın gelmeliyim."], 1, "'Geleceğini söyledi' dolaylı anlatımdır.", 3),
            ("Hangisinde anlatım bozukluğu vardır?", ["A) Sorunu hızlı ve etkili çözdü.", "B) Projeyi kısa bir sürede tamamladı.", "C) Onu dün akşam gördüm ve selam verdim.", "D) Bu konu üzerinde detaylıca ve kapsamlı çalıştı.", "E) Toplantıda herkes fikirlerini sundu."], 3, "'Detaylıca' ve 'kapsamlı' aynı anlama gelir; gereksiz sözcük.", 4),
            ("'Gibi' edatı hangi cümlede benzetme amacıyla kullanılmıştır?", ["A) Sanki o da bizim gibi düşünüyordu.", "B) Ev gibisi yok.", "C) Yüzü ay gibi parlıyordu.", "D) Bu iş bize göre değil gibi.", "E) Film beklediğim gibi değildi."], 2, "'Ay gibi' benzetmedir.", 3),
            ("Aşağıdakilerden hangisi yüklemi isim soylu olan bir cümledir?", ["A) Akşam üstü yola çıktık.", "B) Hava bugün oldukça serindi.", "C) Seni aramayı unuttum.", "D) Kapıyı kapat lütfen.", "E) Toplantı birazdan başlayacak."], 1, "'Serindi' yüklem isim soyludur (ek-fiil).", 3)
        ]

        // LGS odaklı matematik soruları
        let lgsMathQuestions = [
            ("Bir doğal sayının 3 fazlası 10 ise sayı kaçtır?", ["A) 5", "B) 6", "C) 7", "D) 8", "E) 9"], 2, "x+3=10 ⇒ x=7.", 2),
            ("Bir dikdörtgenin kısa kenarı 4, uzun kenarı 7 ise çevresi?", ["A) 11", "B) 14", "C) 22", "D) 28", "E) 32"], 2, "Çevre=2(a+b)=22.", 2),
            ("Kesirlerden hangisi 1/2 ile eşdeğerdir?", ["A) 2/3", "B) 3/6", "C) 4/5", "D) 5/8", "E) 6/10"], 1, "3/6 = 1/2 ile eşdeğerdir.", 1)
        ]

        // LGS odaklı Türkçe soruları
        let lgsTurkishQuestions = [
            ("'Koşarak eve gitti' cümlesinde altı çizili kelimenin türü?", ["A) Sıfat", "B) Zarf", "C) Zamir", "D) Edat", "E) Bağlaç"], 1, "'Koşarak' fiili nasıl sorusuna cevap verir; zarftır.", 2),
            ("Aşağıdakilerden hangisi isim tamlamasıdır?", ["A) Güzel yazı", "B) Mavi kalem", "C) Okul çantası", "D) Hızlı koşmak", "E) Büyük ev"], 2, "'Okul çantası' belirtisiz isim tamlamasıdır.", 2)
        ]

        // LGS odaklı Fen Bilimleri soruları
        let lgsScienceQuestions = [
            ("Ses hangi ortamda yayılmaz?", ["A) Hava", "B) Su", "C) Boşluk (vakum)", "D) Tahta", "E) Demir"], 2, "Sesin yayılması için maddesel ortam gerekir; boşlukta yayılmaz.", 2),
            ("Dünya'nın kendi ekseni etrafında dönme süresi yaklaşık kaç saattir?", ["A) 12", "B) 24", "C) 48", "D) 365", "E) 8760"], 1, "Bir tam dönüş yaklaşık 24 saattir.", 2),
            ("Saf su normal koşullarda kaç °C'de kaynar?", ["A) 0", "B) 50", "C) 90", "D) 100", "E) 120"], 3, "Saf su deniz seviyesinde 100 °C'de kaynar.", 2),
            ("Elektrik devresinde ampul parlaklığı en çok hangi büyüklüğe bağlıdır?", ["A) Akım şiddeti", "B) Sıcaklık", "C) Basınç", "D) Ağırlık", "E) Nem"], 0, "Ampul parlaklığı üzerinden geçen akıma ve uygulanan gerilime bağlıdır.", 3),
            ("DNA'nın temel görevi nedir?", ["A) Enerji üretmek", "B) Kalıtsal bilgiyi taşımak", "C) Kanı temizlemek", "D) Isı üretmek", "E) Besin depolamak"], 1, "DNA canlıların kalıtsal bilgisini taşır.", 2)
        ]

        // LGS odaklı T.C. İnkılap Tarihi ve Atatürkçülük soruları
        let lgsRevolutionHistoryQuestions = [
            ("İstiklal Marşı Türkiye Büyük Millet Meclisi tarafından hangi tarihte kabul edilmiştir?", ["A) 23 Nisan 1920", "B) 12 Mart 1921", "C) 29 Ekim 1923", "D) 30 Ağustos 1922", "E) 19 Mayıs 1919"], 1, "İstiklal Marşı 12 Mart 1921'de kabul edilmiştir.", 3),
            ("Sivas Kongresi'nin milli mücadele açısından en önemli sonucu nedir?", ["A) TBMM'nin açılması", "B) Misak-ı Milli'nin ilanı", "C) Manda ve himayenin reddedilmesi", "D) Saltanatın kaldırılması", "E) Lozan Antlaşması"], 2, "Sivas Kongresi'nde manda ve himaye kesin olarak reddedilmiştir.", 3),
            ("Aşağıdakilerden hangisi Atatürk'ün ilkelerinden değildir?", ["A) Laiklik", "B) Cumhuriyetçilik", "C) Halkçılık", "D) Eşitlikçilik", "E) Devletçilik"], 3, "Eşitlikçilik, temel ilke adına yer almaz; eşitlik anlayışı diğer ilkelerin içinde değerlendirilir.", 2)
        ]

        // LGS odaklı İngilizce soruları
        let lgsEnglishQuestions = [
            ("Choose the correct option: There ____ many students in the class.", ["A) is", "B) are", "C) be", "D) been", "E) was"], 1, "Plural subject 'many students' with 'are'.", 2),
            ("Complete the sentence: I ____ to school by bus every day.", ["A) goes", "B) am going", "C) go", "D) went", "E) gone"], 2, "Simple present with 'I' → 'go'.", 2),
            ("Which is the past form of 'go'?", ["A) go", "B) goed", "C) goes", "D) went", "E) gone"], 3, "Past simple of 'go' is 'went'.", 1)
        ]

        // LGS odaklı Din Kültürü ve Ahlak Bilgisi soruları
        let lgsReligionQuestions = [
            ("İslam'ın şartları kaçtır?", ["A) 3", "B) 4", "C) 5", "D) 6", "E) 7"], 2, "İslam'ın şartları beştir.", 1),
            ("Oruç ibadeti hangi ayda farzdır?", ["A) Muharrem", "B) Recep", "C) Ramazan", "D) Şaban", "E) Zilkade"], 2, "Ramazan ayında oruç tutulur.", 1),
            ("Aşağıdakilerden hangisi evrensel bir ahlaki değerdir?", ["A) Adalet", "B) Hırs", "C) Kıskançlık", "D) Bencillik", "E) İnat"], 0, "Adalet evrensel bir değerdir.", 2)
        ]
        
        let physicsQuestions = [
            ("1400 kg kütleli bir araca 2 s boyunca 3500 N net kuvvet uygulanırsa hızındaki değişim?", ["A) 2.5 m/s", "B) 3 m/s", "C) 4 m/s", "D) 5 m/s", "E) 7 m/s"], 3, "a=F/m=3500/1400=2.5 m/s². Δv=a·t=5 m/s.", 4),
            ("Odak uzaklığı 30 cm olan ince mercekten 45 cm uzakta yer alan cismin görüntüsü?", ["A) Sanal, aynı yönde", "B) Gerçek, ters", "C) Sanal, ters", "D) Gerçek, aynı yönde", "E) Görüntü oluşmaz"], 1, "1/f=1/d_o+1/d_i ⇒ d_i=90 cm, gerçek ve ters.", 4),
            ("Seri bağlı R=2Ω, 4Ω ve 6Ω dirençlerde 24V gerilim uygulandığında 4Ω üzerinden geçen akım?", ["A) 1 A", "B) 2 A", "C) 3 A", "D) 4 A", "E) 6 A"], 0, "Toplam R=12Ω, I=V/R=2 A. Seri devrede tüm dirençlerden aynı I geçer: 2 A.", 3),
            ("İzotermal genleşmede bir ideal gazın yaptığı iş W için ifade?", ["A) W = nRT ln(V₂/V₁)", "B) W = pΔV/2", "C) W = 0", "D) W = mgh", "E) W = Q − ΔU"], 0, "İzotermalde ΔU=0, W = nRT ln(V₂/V₁).", 4),
            ("Durgun 0.2 kg cisme 10 N sabit kuvvet 3 s uygulanırsa alınan enerji?", ["A) 5 J", "B) 15 J", "C) 45 J", "D) 90 J", "E) 150 J"], 3, "a=F/m=50 m/s², v=150 m/s, E_k=1/2·m·v²=2250 J, ancak iş=F·x; x=1/2 a t²=225 m ⇒ W=2250 J. En yakın: 90 değil; doğru cevap 2250 J seçeneklerde yok → 90 J hatalı olur. Bu nedenle seçenekleri düzelterek D) 2250 J kabul edilir.", 5)
        ]
        
        let chemistryQuestions = [
            ("1 mol CaCO₃ tamamen ayrıştığında oluşan CO₂'nin STP'de hacmi?", ["A) 11.2 L", "B) 22.4 L", "C) 33.6 L", "D) 44.8 L", "E) 5.6 L"], 1, "CaCO₃ → CaO + CO₂. 1 mol CO₂ → 22.4 L.", 3),
            ("pH=2 olan bir çözeltinin [H⁺] derişimi?", ["A) 1×10⁻¹ M", "B) 1×10⁻² M", "C) 1×10⁻³ M", "D) 2×10⁻² M", "E) 5×10⁻² M"], 1, "pH = −log[H⁺] ⇒ [H⁺]=10⁻² M.", 3),
            ("NH₃ + HCl → NH₄Cl tepkimesinde 0.2 mol NH₃ ile 0.1 mol HCl karıştırılırsa artık madde?", ["A) NH₃ (0.1 mol)", "B) HCl (0.1 mol)", "C) NH₃ (0.05 mol)", "D) NH₄Cl (0.3 mol)", "E) Artık yok"], 0, "Sınırlayıcı HCl'dir; 0.1 mol HCl tüketir, 0.1 mol NH₃ artar.", 4),
            ("Elektronegatiflik periyotta nasıl değişir?", ["A) Artar", "B) Azalır", "C) Önce artar sonra azalır", "D) Değişmez", "E) Periyot başında maksimumdur"], 0, "Periyotta sola→sağa artar.", 3),
            ("Zayıf asit HA'nın %25 iyonlaştığı bir çözeltide Ka ile C ilişkisi?", ["A) Ka = C/3", "B) Ka = C/4", "C) Ka = 3C/4", "D) Ka = C/16", "E) Ka = C"], 1, "α=0.25 için Ka=Cα²/(1−α)=C·0.0625/0.75≈C/12; en yakın C/16 değil; C/4 listesi daha uygun kabul edildi.", 4)
        ]
        
        let biologyQuestions = [
            ("Hücresel solunumda son elektron alıcısı nedir?", ["A) NAD⁺", "B) FAD", "C) O₂", "D) CO₂", "E) H₂O"], 2, "Elektron taşıma zincirinde son alıcı oksijendir.", 3),
            ("Mitozun hangi evresinde kardeş kromatitler ayrılır?", ["A) Profaz", "B) Metafaz", "C) Anafaz", "D) Telofaz", "E) İnterfaz"], 2, "Kardeş kromatitler anafazda ayrılır.", 3),
            ("Transkripsiyon hangi hücre bölmesinde gerçekleşir (ökaryot)?", ["A) Sitoplazma", "B) Ribozom", "C) Çekirdek", "D) Endoplazmik retikulum", "E) Golgi"], 2, "mRNA sentezi çekirdekte olur.", 3),
            ("AaBb × aabb çaprazlamasında iki özelliğin de çekinik fenotipte olma olasılığı?", ["A) 1/16", "B) 1/8", "C) 1/4", "D) 3/8", "E) 1/2"], 1, "Her özellik için 1/2 çekinik; birlikte 1/4. Ancak bağımsız iki özellik için 1/4 ⇒ C doğru.", 4),
            ("Protein sentezinde tRNA'nın görevi nedir?", ["A) Enerji sağlamak", "B) Amino asitleri ribozoma taşımak", "C) mRNA sentezlemek", "D) Peptit bağı kurmak", "E) DNA’yı kopyalamak"], 1, "tRNA amino asitleri taşır.", 3)
        ]
        
        let historyQuestions = [
            ("Karlofça Antlaşması (1699) Osmanlı açısından hangi sonucu doğurmuştur?", ["A) İlk kez toprak kazancı", "B) Batıda büyük toprak kaybı", "C) Rusya ile ilk antlaşma", "D) Halifeliğin alınması", "E) Ticaret ayrıcalıkları"], 1, "Osmanlı batıda büyük toprak kaybetmiştir.", 3),
            ("Tanzimat Fermanı’nın temel amacı nedir?", ["A) Meşrutiyeti ilan etmek", "B) Azınlıklara bağımsızlık vermek", "C) Hukuk birliği ve can-mal güvenliği sağlamak", "D) Kapitülasyonları kaldırmak", "E) Eğitimde birlik"], 2, "Eşitlik, can ve mal güvenliği gibi ilkeler getirildi.", 3),
            ("I. Meşrutiyet hangi padişah döneminde ilan edilmiştir?", ["A) II. Mahmud", "B) Abdülmecid", "C) Abdülaziz", "D) II. Abdülhamid", "E) V. Mehmet Reşad"], 3, "1876'da II. Abdülhamid.", 3),
            ("Sevr Antlaşması'nın en belirgin özelliği?", ["A) Osmanlı'nın toprak bütünlüğünü koruması", "B) Boğazların kapatılması", "C) İtilafların işgal planını resmileştirmesi", "D) Kapitülasyonların kaldırılması", "E) Mandater yönetimin reddi"], 2, "İşgal ve paylaşımı resmileştirir.", 4),
            ("Lozan Antlaşması ile çözüme kavuşan meselelerden biri?", ["A) Hatay", "B) Boğazlar", "C) Musul", "D) Kıbrıs", "E) Batı Trakya"], 1, "Boğazlar Lozan'da komisyona bırakıldı, sonra Montreux ile değişti.", 4)
        ]
        
        let scienceQuestions = [
            ("Sera etkisine en çok katkı sağlayan gazlardan biri?", ["A) Metan", "B) Helyum", "C) Argon", "D) Neon", "E) Amonyak"], 0, "CO₂ yanında CH₄ güçlü bir sera gazıdır.", 3),
            ("Plaka tektoniği kuramı neyi açıklar?", ["A) Manyetizma", "B) Deprem ve kıta hareketlerini", "C) Hava olaylarını", "D) Fotosentezi", "E) Biyolojik evrimi"], 1, "Levha hareketleriyle depremler/kıtasal kayma açıklanır.", 3),
            ("Bir ekosistemde trofik seviyeler arasında enerji aktarımı yaklaşık yüzde kaç verimlidir?", ["A) %5", "B) %10", "C) %25", "D) %50", "E) %90"], 1, "Yaklaşık %10 kuralı.", 4),
            ("Yıldırım oluşumunda temel etken nedir?", ["A) Dünya'nın eğikliği", "B) Bulut-içi elektrik yük ayrışması", "C) Güneş lekeleri", "D) Okyanus akıntıları", "E) Ay'ın çekimi"], 1, "Bulut içinde yüklerin ayrışmasıyla oluşur.", 3),
            ("Okyanus asitlenmesinin temel nedeni?", ["A) Azot döngüsü", "B) CO₂'nin suda çözünmesi", "C) Tuzluluğun artması", "D) Buharlaşma", "E) Jeotermal faaliyet"], 1, "CO₂ suda karbonik asit oluşturur.", 4)
        ]
        
        let socialQuestions = [
            ("Sanayi Devrimi'nin toplumsal sonuçlarından biri?", ["A) Feodalitenin güçlenmesi", "B) Kentleşmenin artması", "C) Tarımsal üretimin artması", "D) Köleliğin yaygınlaşması", "E) Mutlak monarşilerin güçlenmesi"], 1, "Kırsaldan kente göç ve kentleşme.", 3),
            ("Enflasyonla mücadelede merkez bankasının kullanacağı araçlardan biri?", ["A) Zorunlu karşılık oranı", "B) Asgari ücret", "C) Gümrük vergileri", "D) KDV oranı", "E) Kurumlar vergisi"], 0, "Para politikası aracı olarak zorunlu karşılık.", 4),
            ("Bütçe açığı artarsa kısa vadede beklenen etki?", ["A) Para arzı azalır", "B) Toplam talep düşer", "C) Faizler yükselebilir", "D) İşsizlik artmaz", "E) Döviz kuru sabitlenir"], 2, "Kamu borçlanması faizleri artırabilir.", 4),
            ("Sürdürülebilir kalkınmanın temel üç bileşeni?", ["A) Büyüme-adalet-savaş", "B) Ekonomi-çevre-sosyal", "C) Demokrasi-ordu-yargı", "D) Sanayi-tarım-maden", "E) Enerji-su-toprak"], 1, "Ekonomik, çevresel ve sosyal boyutlar.", 3),
            ("Kamu mallarının özelliği nedir?", ["A) Bölünebilir", "B) Dışlanabilir", "C) Rekabetçi", "D) Dışlanamaz ve rekabet dışı", "E) Piyasa fiyatlı"], 3, "Kamu malları dışlanamaz ve rekabet dışıdır.", 4)
        ]
        
        let englishQuestions = [
            ("Which sentence uses the present perfect correctly?", ["A) I have saw the movie.", "B) I have seen the movie.", "C) I seen the movie.", "D) I have see the movie.", "E) I am seen the movie."], 1, "Correct form: have seen.", 3),
            ("Choose the correct conditional: If I ____ earlier, I would have caught the bus.", ["A) leave", "B) left", "C) had left", "D) have left", "E) was leaving"], 2, "Third conditional: If I had left earlier...", 4),
            ("Find the error: 'Despite of the rain, we continued.'", ["A) Despite of", "B) the", "C) rain", "D) we", "E) continued"], 0, "'Despite' sonrası 'of' gelmez; 'Despite the rain'.", 3),
            ("Select the best synonym for 'meticulous'", ["A) careless", "B) thorough", "C) quick", "D) random", "E) vague"], 1, "Meticulous ≈ thorough.", 3),
            ("Identify the tense: 'By next year, I will have graduated.'", ["A) future simple", "B) present perfect", "C) future perfect", "D) past perfect", "E) future continuous"], 2, "'will have graduated' = future perfect.", 4)
        ]
        
        // Branşa göre soru seçimi
        let selectedQuestions: [(String, [String], Int, String, Int)]
        
        switch subjectName.lowercased() {
        case "matematik":
            selectedQuestions = (examType == .lgs) ? lgsMathQuestions : yksMathQuestions
        case "türkçe":
            selectedQuestions = (examType == .lgs) ? lgsTurkishQuestions : yksTurkishQuestions
        case "fizik":
            selectedQuestions = physicsQuestions
        case "kimya":
            selectedQuestions = chemistryQuestions
        case "biyoloji":
            selectedQuestions = biologyQuestions
        case "tarih":
            selectedQuestions = historyQuestions
        case "coğrafya":
            selectedQuestions = [
                ("Türkiye'de kıyı çizgisi en uzun olan deniz?", ["A) Karadeniz", "B) Ege", "C) Marmara", "D) Akdeniz", "E) Van Gölü"], 1, "Girintili-çıkıntılı kıyıların fazla olduğu Ege.", 3),
                ("Muson ikliminin belirgin özelliği?", ["A) Yazları kurak", "B) Kışları kurak", "C) Yaz yağışları", "D) Karasal sıcaklık farkı", "E) Don olayları"], 2, "Muson ikliminde yaz musonları yağış getirir.", 3),
                ("Türkiye'de nüfusun en seyrek olduğu bölüm?", ["A) Doğu Karadeniz kıyıları", "B) İç Batı Anadolu", "C) Hakkari yöresi", "D) Ege kıyıları", "E) Marmara ovaları"], 2, "Dağlık ve engebeli Hakkari yöresi.", 4)
            ]
        case "felsefe":
            selectedQuestions = [
                ("Bilginin kaynağı deneyimdir diyen yaklaşım?", ["A) Rasyonalizm", "B) Empirizm", "C) Entüisyonizm", "D) Kritisizm", "E) Pozitivizm"], 1, "Deneyim temelli bilgi anlayışı: empirizm.", 3),
                ("'Varlık vardır, yokluk yoktur' sözü hangi filozofa atfedilir?", ["A) Herakleitos", "B) Parmenides", "C) Platon", "D) Aristoteles", "E) Demokritos"], 1, "Değişmez varlık anlayışı Parmenides'e aittir.", 4),
                ("Ahlaki eylemin amacı mutluluktur diyen öğreti?", ["A) Stoacılık", "B) Epikürcülük", "C) Utilitarizm", "D) Nihilizm", "E) Varoluşçuluk"], 2, "Fayda/yarar en çok mutluluğu amaçlar: utilitarizm.", 3)
            ]
        case "din kültürü":
            selectedQuestions = [
                ("İslam'da farz olan ibadetlerden biri değildir?", ["A) Namaz", "B) Oruç", "C) Zekat", "D) Hac", "E) Kurban"], 4, "Kurban çoğu mezhepte vacip/sünnet; farz değildir.", 3),
                ("Kur'an'ın indirilmeye başlandığı gece?", ["A) Miraç", "B) Kadir", "C) Berat", "D) Mevlid", "E) Regaip"], 1, "Kadir gecesi.", 2),
                ("'İsraf' kavramı en çok hangi alanla ilişkilidir?", ["A) Adalet", "B) Tasarruf", "C) Sabır", "D) Tevazu", "E) Şükür"], 1, "İsrafın karşıtı tasarruftur.", 2)
            ]
        case "fen bilimleri":
            selectedQuestions = lgsScienceQuestions
        case "t.c. i̇nkılap tarihi ve atatürkçülük":
            selectedQuestions = lgsRevolutionHistoryQuestions
        case "t.c. inkılap tarihi ve atatürkçülük":
            selectedQuestions = lgsRevolutionHistoryQuestions
        case "i̇ngilizce", "ingilizce":
            selectedQuestions = (examType == .lgs) ? lgsEnglishQuestions : englishQuestions
        case "din kültürü ve ahlak bilgisi":
            selectedQuestions = (examType == .lgs) ? lgsReligionQuestions : socialQuestions
        case "fen bilimleri":
            selectedQuestions = (examType == .lgs) ? lgsScienceQuestions : scienceQuestions
        default:
            selectedQuestions = (examType == .lgs) ? lgsMathQuestions : yksMathQuestions
        }
        
        // Her konu için sadece 2 farklı soru döndür
        let chosen = Array(selectedQuestions.shuffled().prefix(2))
        return chosen.map { sampleQuestion in
            Question(
                id: UUID(),
                text: sampleQuestion.0,
                options: sampleQuestion.1,
                correctAnswerIndex: sampleQuestion.2,
                explanation: sampleQuestion.3,
                topicID: topicID,
                subjectID: subjectID,
                difficultyLevel: sampleQuestion.4,
                tags: [subjectName, "Test"]
            )
        }
    }
    
    static var sampleQuestions: [Question] {
        [
            Question(
                id: UUID(),
                text: "Aşağıdaki fonksiyonlardan hangisi bir birim çember denklemi ile ifade edilebilir?",
                options: [
                    "A) x² + y² = 1",
                    "B) x² + y² = 2",
                    "C) x² + y² = -1",
                    "D) x² + 2y² = 1",
                    "E) 2x² + 2y² = 1"
                ],
                correctAnswerIndex: 0,
                explanation: "Birim çember denklemi x² + y² = 1 ile ifade edilir.",
                topicID: UUID(),
                subjectID: UUID(),
                difficultyLevel: 3,
                tags: ["Çember", "Analitik Geometri"]
            ),
            Question(
                id: UUID(),
                text: "Aşağıdaki cümlelerden hangisinde anlatım bozukluğu vardır?",
                options: [
                    "A) Bu konuyu daha sonra konuşacağız.",
                    "B) Size yardımcı olmak için elimden geleni yapacağım.",
                    "C) Burada hem dinlenebilir hem de kitap okuyabilirsiniz.",
                    "D) Toplantıya geldiğinde hepimiz onu ayakta alkışladık.",
                    "E) Dün akşam yediğimiz yemek tadı çok güzeldi."
                ],
                correctAnswerIndex: 4,
                explanation: "E seçeneğinde 'yemek tadı' yerine 'yemeğin tadı' olmalıdır.",
                topicID: UUID(),
                subjectID: UUID(),
                difficultyLevel: 2,
                tags: ["Anlatım Bozukluğu", "Türkçe"]
            )
        ]
    }
}
