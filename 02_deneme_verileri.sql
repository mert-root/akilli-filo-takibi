USE filo_takip;

INSERT INTO marka_model (marka, model) VALUES
('Ford',     'Transit'),
('Fiat',     'Doblo'),
('Renault',  'Clio'),
('Mercedes', 'Sprinter'),
('Volkswagen','Caddy'),
('Toyota',   'Corolla'),
('Peugeot',  'Partner'),
('Iveco',    'Daily');

INSERT INTO arac (plaka, model_id, model_yili) VALUES
('34 FLT 101', 1, 2021),
('34 FLT 102', 1, 2022),
('34 FLT 103', 2, 2020),
('34 FLT 104', 3, 2023),
('34 FLT 105', 4, 2019),
('34 FLT 106', 5, 2021),
('34 FLT 107', 6, 2022),
('34 FLT 108', 7, 2020),
('34 FLT 109', 8, 2018),
('34 FLT 110', 4, 2022);

INSERT INTO surucu (ad, soyad, ehliyet_no, telefon) VALUES
('Ahmet',  'Yıldız',  'E-100001', '05320000001'),
('Mehmet', 'Kara',    'E-100002', '05320000002'),
('Ayşe',   'Demir',   'E-100003', '05320000003'),
('Fatma',  'Çelik',   'E-100004', '05320000004'),
('Ali',    'Şahin',   'E-100005', '05320000005'),
('Mustafa','Aydın',   'E-100006', '05320000006'),
('Zeynep', 'Koç',     'E-100007', '05320000007'),
('Emre',   'Arslan',  'E-100008', '05320000008');

INSERT INTO servis (ad, sehir) VALUES
('Merkez Oto Servis',   'İstanbul'),
('Hızlı Bakım Merkezi', 'İstanbul'),
('Anadolu Servis',      'Ankara'),
('Ege Teknik Servis',   'İzmir');

INSERT INTO ariza_kodu (kod, aciklama, onem_derecesi) VALUES
('P0217', 'Motor aşırı ısınma',            3),
('P0300', 'Rastgele silindir ateşleme hatası', 3),
('P0420', 'Katalitik konvertör verimi düşük', 2),
('P0171', 'Yakıt karışımı fakir',          2),
('C0035', 'Tekerlek hız sensörü arızası',  1),
('P0562', 'Akü voltajı düşük',             1);

INSERT INTO gorev (arac_id, surucu_id, baslangic, bitis) VALUES
(1,  1, '2026-11-02 08:00:00', NULL),
(2,  2, '2026-11-02 08:00:00', '2026-11-20 18:00:00'),
(3,  3, '2026-11-03 08:00:00', NULL),
(4,  4, '2026-11-03 08:00:00', '2026-11-21 18:00:00'),
(5,  5, '2026-11-04 08:00:00', NULL),
(6,  6, '2026-11-04 08:00:00', '2026-11-22 18:00:00'),
(7,  7, '2026-11-05 08:00:00', NULL),
(8,  8, '2026-11-05 08:00:00', '2026-11-23 18:00:00'),
(9,  1, '2026-11-06 08:00:00', NULL),
(10, 3, '2026-11-06 08:00:00', '2026-11-24 18:00:00');

INSERT INTO bakim (arac_id, servis_id, bakim_tarihi, bakim_km, bakim_turu, maliyet) VALUES
(1,  1, '2026-01-15', 20000, 'Periyodik bakım', 3500.00),
(1,  2, '2026-08-10', 30000, 'Yağ ve filtre',   2200.00),
(2,  1, '2026-03-05', 15000, 'Periyodik bakım', 3200.00),
(3,  3, '2026-02-20', 40000, 'Fren balata',     4100.00),
(3,  3, '2026-09-18', 50000, 'Periyodik bakım', 3900.00),
(4,  2, '2026-05-12',  8000, 'İlk bakım',       1800.00),
(5,  4, '2026-04-02', 60000, 'Motor bakımı',    9500.00),
(5,  4, '2026-10-05', 70000, 'Periyodik bakım', 4200.00),
(6,  1, '2026-06-25', 25000, 'Yağ ve filtre',   2100.00),
(7,  2, '2026-07-14', 18000, 'Periyodik bakım', 3000.00),
(8,  3, '2026-01-30', 45000, 'Lastik değişimi', 6800.00),
(9,  4, '2026-03-22', 90000, 'Şanzıman bakımı', 12500.00),
(9,  1, '2026-09-30', 98000, 'Periyodik bakım', 4500.00),
(10, 2, '2026-08-19', 12000, 'Periyodik bakım', 3100.00),
(10, 1, '2026-11-01', 16000, 'Yağ ve filtre',   2300.00);

INSERT INTO yakit_alimi (gorev_id, tarih, litre, tutar)
SELECT g.gorev_id, DATE_ADD(g.baslangic, INTERVAL 10 HOUR),
       30 + g.gorev_id * 2, (30 + g.gorev_id * 2) * 38.50
FROM gorev g;

INSERT INTO yakit_alimi (gorev_id, tarih, litre, tutar)
SELECT g.gorev_id, DATE_ADD(g.baslangic, INTERVAL 22 HOUR),
       25 + g.gorev_id, (25 + g.gorev_id) * 38.50
FROM gorev g;

DELIMITER //
CREATE PROCEDURE sp_deneme_olcum()
BEGIN
    DECLARE g INT DEFAULT 1;
    DECLARE n INT;
    DECLARE v_km INT;
    DECLARE v_isi DECIMAL(5,2);
    DECLARE v_yakit INT;
    DECLARE v_hiz INT;
    DECLARE v_fren INT;
    DECLARE v_baslangic DATETIME;

    WHILE g <= 10 DO
        SELECT baslangic INTO v_baslangic FROM gorev WHERE gorev_id = g;
        SELECT MAX(bakim_km) INTO v_km FROM bakim WHERE arac_id = g;
        SET v_km = v_km + 2000 + 3000 * (g MOD 4);
        SET n = 1;

        WHILE n <= 30 DO
            SET v_km    = v_km + 15 + FLOOR(RAND() * 10);
            SET v_isi   = 82 + RAND() * 22;
            IF RAND() < 0.06 THEN
                SET v_isi = 111 + RAND() * 14;
            END IF;
            SET v_yakit = GREATEST(5, 100 - n * 3 - FLOOR(RAND() * 3));
            SET v_hiz   = 20 + FLOOR(RAND() * 100);
            SET v_fren  = 0;
            IF RAND() < 0.08 THEN
                SET v_fren = 1;
            END IF;

            INSERT INTO telematik_olcum
                (gorev_id, olcum_zamani, km, motor_sicakligi, yakit_seviyesi, hiz, ani_fren)
            VALUES
                (g, DATE_ADD(v_baslangic, INTERVAL n HOUR), v_km, v_isi, v_yakit, v_hiz, v_fren);

            SET n = n + 1;
        END WHILE;

        SET g = g + 1;
    END WHILE;
END//
DELIMITER ;

CALL sp_deneme_olcum();
DROP PROCEDURE sp_deneme_olcum;

INSERT INTO uyari (olcum_id, ariza_kodu_id, uyari_tipi, mesaj)
SELECT olcum_id, 1 + (olcum_id MOD 6), 'ARIZA_KODU', 'Arıza kodu algılandı'
FROM telematik_olcum
WHERE olcum_id MOD 37 = 0;

INSERT INTO uyari (olcum_id, ariza_kodu_id, uyari_tipi, mesaj)
SELECT olcum_id, 1, 'ARIZA_KODU', 'Arıza kodu algılandı'
FROM telematik_olcum
WHERE gorev_id = 1 AND olcum_id MOD 10 = 0;

INSERT INTO arac (plaka, model_id, model_yili)
VALUES ('34 FLT 111', 3, 2024);

SELECT 'marka_model' AS tablo, COUNT(*) AS kayit FROM marka_model
UNION ALL SELECT 'arac',            COUNT(*) FROM arac
UNION ALL SELECT 'surucu',          COUNT(*) FROM surucu
UNION ALL SELECT 'servis',          COUNT(*) FROM servis
UNION ALL SELECT 'ariza_kodu',      COUNT(*) FROM ariza_kodu
UNION ALL SELECT 'gorev',           COUNT(*) FROM gorev
UNION ALL SELECT 'bakim',           COUNT(*) FROM bakim
UNION ALL SELECT 'yakit_alimi',     COUNT(*) FROM yakit_alimi
UNION ALL SELECT 'telematik_olcum', COUNT(*) FROM telematik_olcum
UNION ALL SELECT 'uyari',           COUNT(*) FROM uyari;
