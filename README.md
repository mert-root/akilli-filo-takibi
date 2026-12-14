[README.md](https://github.com/user-attachments/files/36347461/README.md)
# Akıllı Filo Takibi ve Öngörücü Bakım – MySQL Veri Tabanı Projesi

Doğuş Üniversitesi Meslek Yüksekokulu – Bilgisayar Programcılığı  
Ders: Veri Tabanı Yönetim Sistemleri · Öğretim Görevlisi: Öğr. Gör. Hasan Balcı

**Ekip:** Naz Kurt (SQL betikleri, sorgular, rapor, sunum) · Mert Demirci (ER diyagramı, veri tabanı modelleme, SQL betikleri)

## Proje Hakkında
Klasik araç takip otomasyonlarının aksine, IoT/telematik sensör verilerini (kilometre, hız, motor sıcaklığı, yakıt seviyesi, ani fren) işleyen ilişkisel bir veri tabanıdır. Motor sıcaklığı 110 °C'yi aşınca **trigger** otomatik uyarı üretir; bakım zamanı, riskli sürücü ve maliyet analizleri **8 SQL sorgusu** ve **2 view** ile raporlanır.

## Veri Tabanı Tasarımı
- 10 tablo, **3. Normal Form (3NF)**: `marka_model`, `arac`, `surucu`, `gorev`, `telematik_olcum`, `ariza_kodu`, `uyari`, `servis`, `bakim`, `yakit_alimi`
- PRIMARY KEY, FOREIGN KEY, UNIQUE ve CHECK kısıtlamaları tüm tablolarda tanımlıdır
- Tetikleyici: `trg_kritik_sicaklik` · Saklı yordam: `sp_deneme_olcum` · View: `v_bakima_girecekler`, `v_kritik_uyarilar`

## Klasör Yapısı
```
├── 01_veritabani_olustur.sql   Veri tabanı, tablolar, kısıtlamalar, trigger
├── 02_deneme_verileri.sql      Örnek veriler + 300 telematik ölçümü (sp_deneme_olcum)
├── 03_sorgular.sql             8 analiz / raporlama sorgusu
├── 04_view_ve_testler.sql      2 view + 6 birim testi
├── hizli_calistir.bat          Tek tıkla kurulum ve test (Windows)
├── ER_Diyagrami.png            ER diyagramı
├── filo_takip.mwb              MySQL Workbench modeli
└── ekran_goruntuleri/
    ├── sorgu_sonuclar/         8 sorgunun çıktı görüntüsü
    └── test_sonuclar/          Birim testlerinin çıktı görüntüsü
```

## Çalıştırma
Gereksinim: **MySQL Server 8.0+** (MySQL Workbench ile birlikte kurulabilir).

**Yöntem 1 – Hızlı kurulum (Windows):** `hizli_calistir.bat` dosyasına çift tıklayın, MySQL kullanıcı adı ve şifrenizi girin. Dosyalar sırayla çalıştırılır; her birim testinin sonucu ve tablo kayıt sayıları ekrana yazılır, ayrıntılar `cikti/` klasörüne kaydedilir (`OZET.txt`, `sonuc_03_sorgular.txt`, `sonuc_04_testler.txt`).

**Yöntem 2 – MySQL Workbench:** Dosyaları sırasıyla (01 → 04) açıp çalıştırın.

> **Uyarı:** `01_veritabani_olustur.sql` başında `DROP DATABASE IF EXISTS filo_takip` bulunur; aynı isimli veri tabanı varsa silinir.  
> **Not:** Ölçüm verileri `RAND()` ile üretildiği için Sorgu 1'deki km değerleri, Sorgu 3 ve Sorgu 6 sonuçları ve Test 6'daki kayıt numaraları her çalıştırmada değişebilir. Raporda verilen değerler bir çalıştırmanın çıktısıdır.

## Birim Testleri (`04_view_ve_testler.sql`)
| Test | Senaryo | Beklenen |
|------|---------|----------|
| 1 | Aynı plaka (UNIQUE) | Error 1062 |
| 2 | Olmayan araç ID (FOREIGN KEY) | Error 1452 |
| 3 | Yakıt seviyesi %120 (CHECK) | Error 3819 |
| 4 | Negatif kilometre (CHECK) | Error 3819 |
| 5 | Bitişi başlangıçtan önce olan görev (CHECK) | Error 3819 |
| 6 | 120 °C motor sıcaklığı (TRIGGER) | Otomatik uyarı kaydı |

## Bağlantılar
- LinkedIn duyurusu: _(bağlantıyı buraya ekleyin)_
- Proje raporu ve sunum: teslim klasöründe
