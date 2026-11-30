-- =====================================================
-- Akıllı Filo Takibi ve Öngörücü Bakım
-- 01_tablolar.sql  (MySQL 8.0+ / MySQL Workbench)
-- Tüm tablolar 3NF. PK, FK, UNIQUE ve CHECK kısıtları tanımlı.
-- =====================================================

DROP DATABASE IF EXISTS filo_takip;
CREATE DATABASE filo_takip CHARACTER SET utf8mb4 COLLATE utf8mb4_turkish_ci;
USE filo_takip;

-- 1) Marka / Model
CREATE TABLE marka_model (
    model_id   INT AUTO_INCREMENT PRIMARY KEY,
    marka      VARCHAR(50) NOT NULL,
    model      VARCHAR(50) NOT NULL,
    CONSTRAINT uq_marka_model UNIQUE (marka, model)
);

-- 2) Araç
CREATE TABLE arac (
    arac_id     INT AUTO_INCREMENT PRIMARY KEY,
    plaka       VARCHAR(12) NOT NULL,
    model_id    INT NOT NULL,
    model_yili  SMALLINT NOT NULL,
    CONSTRAINT uq_arac_plaka UNIQUE (plaka),
    CONSTRAINT ck_arac_yil CHECK (model_yili BETWEEN 1990 AND 2100),
    CONSTRAINT fk_arac_model FOREIGN KEY (model_id) REFERENCES marka_model(model_id)
);

-- 3) Sürücü
CREATE TABLE surucu (
    surucu_id  INT AUTO_INCREMENT PRIMARY KEY,
    ad         VARCHAR(50) NOT NULL,
    soyad      VARCHAR(50) NOT NULL,
    ehliyet_no VARCHAR(20) NOT NULL,
    telefon    VARCHAR(15),
    CONSTRAINT uq_surucu_ehliyet UNIQUE (ehliyet_no)
);

-- 4) Görev (Araç - Sürücü arasındaki N-N ilişkiyi çözen tablo)
CREATE TABLE gorev (
    gorev_id    INT AUTO_INCREMENT PRIMARY KEY,
    arac_id     INT NOT NULL,
    surucu_id   INT NOT NULL,
    baslangic   DATETIME NOT NULL,
    bitis       DATETIME NULL,
    CONSTRAINT ck_gorev_tarih CHECK (bitis IS NULL OR bitis > baslangic),
    CONSTRAINT fk_gorev_arac   FOREIGN KEY (arac_id)   REFERENCES arac(arac_id),
    CONSTRAINT fk_gorev_surucu FOREIGN KEY (surucu_id) REFERENCES surucu(surucu_id)
);

-- 5) Arıza kodu
CREATE TABLE ariza_kodu (
    ariza_kodu_id  INT AUTO_INCREMENT PRIMARY KEY,
    kod            VARCHAR(10) NOT NULL,
    aciklama       VARCHAR(200) NOT NULL,
    onem_derecesi  TINYINT NOT NULL,
    CONSTRAINT uq_ariza_kod UNIQUE (kod),
    CONSTRAINT ck_ariza_onem CHECK (onem_derecesi BETWEEN 1 AND 3)
);

-- 6) Telematik ölçüm (sensör verisi, simüle edilecek)
--    Araç ve sürücü bilgisi gorev_id üzerinden bulunur (tekrar yok -> 3NF)
CREATE TABLE telematik_olcum (
    olcum_id         BIGINT AUTO_INCREMENT PRIMARY KEY,
    gorev_id         INT NOT NULL,
    olcum_zamani     DATETIME NOT NULL,
    km               INT NOT NULL,
    motor_sicakligi  DECIMAL(5,2) NOT NULL,
    yakit_seviyesi   TINYINT NOT NULL,
    hiz              SMALLINT NOT NULL,
    ani_fren         BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT ck_olcum_km    CHECK (km >= 0),
    CONSTRAINT ck_olcum_isi   CHECK (motor_sicakligi BETWEEN -40 AND 150),
    CONSTRAINT ck_olcum_yakit CHECK (yakit_seviyesi BETWEEN 0 AND 100),
    CONSTRAINT ck_olcum_hiz   CHECK (hiz BETWEEN 0 AND 250),
    CONSTRAINT fk_olcum_gorev FOREIGN KEY (gorev_id) REFERENCES gorev(gorev_id)
);

-- 7) Uyarı (eşik aşımında trigger ile otomatik oluşur)
CREATE TABLE uyari (
    uyari_id        INT AUTO_INCREMENT PRIMARY KEY,
    olcum_id        BIGINT NOT NULL,
    ariza_kodu_id   INT NULL,
    uyari_tipi      VARCHAR(30) NOT NULL,
    mesaj           VARCHAR(200) NOT NULL,
    olusma_zamani   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_uyari_olcum FOREIGN KEY (olcum_id) REFERENCES telematik_olcum(olcum_id),
    CONSTRAINT fk_uyari_ariza FOREIGN KEY (ariza_kodu_id) REFERENCES ariza_kodu(ariza_kodu_id)
);

-- 8) Servis
CREATE TABLE servis (
    servis_id  INT AUTO_INCREMENT PRIMARY KEY,
    ad         VARCHAR(100) NOT NULL,
    sehir      VARCHAR(50) NOT NULL
);

-- 9) Bakım
CREATE TABLE bakim (
    bakim_id      INT AUTO_INCREMENT PRIMARY KEY,
    arac_id       INT NOT NULL,
    servis_id     INT NOT NULL,
    bakim_tarihi  DATE NOT NULL,
    bakim_km      INT NOT NULL,
    bakim_turu    VARCHAR(50) NOT NULL,
    maliyet       DECIMAL(10,2) NOT NULL,
    CONSTRAINT ck_bakim_km      CHECK (bakim_km >= 0),
    CONSTRAINT ck_bakim_maliyet CHECK (maliyet >= 0),
    CONSTRAINT fk_bakim_arac   FOREIGN KEY (arac_id)   REFERENCES arac(arac_id),
    CONSTRAINT fk_bakim_servis FOREIGN KEY (servis_id) REFERENCES servis(servis_id)
);

-- 10) Yakıt alımı (araç ve sürücü gorev_id üzerinden bulunur)
CREATE TABLE yakit_alimi (
    yakit_id   INT AUTO_INCREMENT PRIMARY KEY,
    gorev_id   INT NOT NULL,
    tarih      DATETIME NOT NULL,
    litre      DECIMAL(6,2) NOT NULL,
    tutar      DECIMAL(10,2) NOT NULL,
    CONSTRAINT ck_yakit_litre CHECK (litre > 0),
    CONSTRAINT ck_yakit_tutar CHECK (tutar >= 0),
    CONSTRAINT fk_yakit_gorev FOREIGN KEY (gorev_id) REFERENCES gorev(gorev_id)
);

-- =====================================================
-- TRIGGER: motor sıcaklığı 110 °C'yi aşarsa otomatik uyarı
-- =====================================================
DELIMITER //
CREATE TRIGGER trg_kritik_sicaklik
AFTER INSERT ON telematik_olcum
FOR EACH ROW
BEGIN
    IF NEW.motor_sicakligi > 110 THEN
        INSERT INTO uyari (olcum_id, uyari_tipi, mesaj)
        VALUES (NEW.olcum_id, 'MOTOR_SICAKLIGI',
                CONCAT('Kritik motor sıcaklığı: ', NEW.motor_sicakligi, ' °C'));
    END IF;
END//
DELIMITER ;
