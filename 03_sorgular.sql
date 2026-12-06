USE filo_takip;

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


SELECT
a.plaka,
mm.marka,
mm.model,
SUM(y.litre) AS toplam_yakit_litresi
FROM arac a
JOIN marka_model mm ON a.model_id = mm.model_id
JOIN gorev g ON a.arac_id = g.arac_id
JOIN yakit_alimi y ON g.gorev_id = y.gorev_id
GROUP BY a.arac_id, a.plaka, mm.marka, mm.model
ORDER BY toplam_yakit_litresi DESC
LIMIT 5;


SELECT 
s.surucu_id,
s.ad,
s.soyad,
COUNT(*) AS ani_fren_sayisi
FROM surucu s
JOIN gorev g ON s.surucu_id = g.surucu_id
JOIN telematik_olcum t ON g.gorev_id = t.gorev_id
WHERE t.ani_fren = TRUE
GROUP BY s.surucu_id, s.ad, s.soyad
HAVING COUNT(*) > 3
ORDER BY ani_fren_sayisi DESC;


SELECT
a.plaka,
mm.marka,
mm.model,
SUM(b.maliyet) AS toplam_bakim_maliyeti
FROM arac a
JOIN marka_model mm ON a.model_id = mm.model_id
JOIN bakim b ON a.arac_id = b.arac_id
GROUP BY a.arac_id, a.plaka, mm.marka, mm.model
ORDER BY toplam_bakim_maliyeti DESC;


SELECT 
a.plaka,
mm.marka,
mm.model,
ak.kod AS ariza_kodu,
ak.aciklama,
COUNT(*) AS ariza_sayisi
FROM arac a
JOIN marka_model mm ON a.model_id = mm.model_id
JOIN gorev g ON a.arac_id = g.arac_id
JOIN telematik_olcum t ON g.gorev_id = t.gorev_id
JOIN uyari u ON t.olcum_id = u.olcum_id
JOIN ariza_kodu ak ON u.ariza_kodu_id = ak.ariza_kodu_id
GROUP BY
a.arac_id, a.plaka, mm.marka, mm.model,
ak.ariza_kodu_id, ak.kod,ak.aciklama
HAVING COUNT(*) >= 2
ORDER BY ariza_sayisi DESC;


SELECT
a.plaka,
mm.marka,
mm.model,
COUNT(u.uyari_id)AS kritik_uyari_sayisi
FROM arac a 
JOIN marka_model mm ON a.model_id = mm.model_id
LEFT JOIN gorev g ON a.arac_id = g.arac_id
LEFT JOIN telematik_olcum t ON g.gorev_id = t.gorev_id
LEFT JOIN uyari u
ON t.olcum_id = u.olcum_id
AND u.uyari_tipi = 'MOTOR_SICAKLIGI'
GROUP BY a.arac_id, a.plaka, mm.marka, mm.model
ORDER BY kritik_uyari_sayisi DESC;


 SELECT
 s.ad AS servis_adi,
 s.sehir,
 COUNT(b.bakim_id) AS bakim_sayisi,
 AVG(b.maliyet) AS ortalama_bakim_maliyeti
 FROM servis s
 JOIN  bakim b ON s.servis_id = b.servis_id
 GROUP BY s.servis_id, s.ad,s.sehir
 ORDER BY ortalama_bakim_maliyeti DESC;

 SELECT
 a.plaka,
 mm.marka,
 mm.model
 FROM arac a
 JOIN marka_model mm ON a.model_id = mm.model_id
 WHERE NOT EXISTS (
 SELECT 1
 FROM gorev g
 JOIN telematik_olcum t ON g.gorev_id = t.gorev_id
 JOIN uyari u ON t.olcum_id = u.olcum_id
 WHERE g.arac_id = a.arac_id
 )
 ORDER BY a.plaka;
