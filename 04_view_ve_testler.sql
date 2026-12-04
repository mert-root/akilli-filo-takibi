USE filo_takip;
CREATE OR REPLACE VIEW v_bakima_girecekler AS
SELECT
a.plaka,
mm.marka,
mm.model,
son_olcum.km AS mevcut_km,
son_bakim.bakim_km,
(son_olcum.km - son_bakim.bakim_km) AS yapilan_km
FROM arac a
JOIN marka_model mm ON a.model_id = mm.model_id

JOIN (
SELECT g.arac_id, t.km
FROM gorev g
JOIN telematik_olcum t ON g.gorev_id = t.gorev_id
WHERE t.olcum_zamani = (
SELECT MAX(t2.olcum_zamani)
FROM gorev g2
JOIN telematik_olcum t2
ON g2.gorev_id = t2.gorev_id
WHERE g2.arac_id = g.arac_id
)
)son_olcum ON a.arac_id = son_olcum.arac_id

JOIN (
SELECT b1.arac_id, b1.bakim_km
FROM bakim b1
WHERE b1.bakim_tarihi = (
SELECT MAX(b2.bakim_tarihi)
FROM bakim b2
WHERE b2.arac_id = b1.arac_id
)
)son_bakim ON a.arac_id = son_bakim.arac_id

WHERE son_olcum.km - son_bakim.bakim_km >= 10000;

SELECT * FROM v_bakima_girecekler;

CREATE OR REPLACE VIEW v_kritik_uyarilar AS
SELECT
  a.plaka,
  s.ad,
  s.soyad,
  t.motor_sicakligi,
  t.olcum_zamani
FROM uyari u
JOIN telematik_olcum t ON u.olcum_id = t.olcum_id
JOIN gorev g ON t.gorev_id = g.gorev_id
JOIN arac a ON g.arac_id = a.arac_id
JOIN surucu s ON g.surucu_id = s.surucu_id
WHERE u.uyari_tipi = 'MOTOR_SICAKLIGI'
ORDER BY t.olcum_zamani DESC;

SELECT * FROM v_kritik_uyarilar;

-- Aşağıdaki testler tek tek çalıştırılır (her biri hata vermesi beklenen durumlardır)

-- Test 1: Aynı plaka (UNIQUE) -> Error 1062
INSERT INTO arac (plaka, model_id, model_yili) VALUES ('34 FLT 101', 1, 2021);

-- Test 2: Olmayan araç (FOREIGN KEY) -> Error 1452
INSERT INTO gorev (arac_id, surucu_id, baslangic) VALUES (999, 1, '2026-12-05 08:00:00');

-- Test 3: Yakıt seviyesi 120 (CHECK) -> Error 3819
INSERT INTO telematik_olcum (gorev_id, olcum_zamani, km, motor_sicakligi, yakit_seviyesi, hiz, ani_fren)
VALUES (1, '2026-12-05 10:00:00', 40000, 90, 120, 60, 0);

-- Test 4: Negatif km (CHECK) -> Error 3819
INSERT INTO telematik_olcum (gorev_id, olcum_zamani, km, motor_sicakligi, yakit_seviyesi, hiz, ani_fren)
VALUES (1, '2026-12-05 10:00:00', -5, 90, 50, 60, 0);

-- Test 5: Bitişi başlangıçtan önce olan görev (CHECK) -> Error 3819
INSERT INTO gorev (arac_id, surucu_id, baslangic, bitis)
VALUES (1, 1, '2026-12-05 10:00:00', '2026-12-04 10:00:00');

-- Test 6 (olumlu test): Kritik sıcaklık, hata yok, trigger uyarı üretir
INSERT INTO telematik_olcum (gorev_id, olcum_zamani, km, motor_sicakligi, yakit_seviyesi, hiz, ani_fren)
VALUES (1, '2026-12-05 11:00:00', 35600, 120, 50, 60, 0);
SELECT * FROM uyari ORDER BY uyari_id DESC LIMIT 1;