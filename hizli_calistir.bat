@echo off
chcp 65001 >nul
setlocal
title Akilli Filo Takibi - Hizli Calistir
cd /d "%~dp0"

echo ==================================================
echo  Akilli Filo Takip ve Telematik Veri Tabani
echo  01 - 04 SQL dosyalari sirayla calistirilacak
echo ==================================================
echo.
echo Calisma klasoru: %CD%
echo.

rem --- SQL dosyalarini bul (01 icin iki olasi ad) ---
set "SQL01="
if exist "01_tablolar.sql" set "SQL01=01_tablolar.sql"
if not defined SQL01 if exist "01_veritabani_olustur.sql" set "SQL01=01_veritabani_olustur.sql"
set "EKSIK="
if not defined SQL01 set "EKSIK=1" & echo EKSIK: 01_tablolar.sql ^(veya 01_veritabani_olustur.sql^)
if not exist "02_deneme_verileri.sql" set "EKSIK=1" & echo EKSIK: 02_deneme_verileri.sql
if not exist "03_sorgular.sql" set "EKSIK=1" & echo EKSIK: 03_sorgular.sql
if not exist "04_view_ve_testler.sql" set "EKSIK=1" & echo EKSIK: 04_view_ve_testler.sql
if defined EKSIK (
  echo.
  echo HATA: Yukaridaki dosyalar bu klasorde yok.
  echo Bu dosya SQL dosyalariyla AYNI klasorde olmali.
  pause
  exit /b 1
)

echo UYARI: %SQL01% "filo_takip" veri tabani varsa SILER ve yeniden olusturur.
echo.

rem --- mysql.exe bul ---
set "MYSQL=mysql"
where mysql >nul 2>nul
if errorlevel 1 (
  for /d %%D in ("%ProgramFiles%\MySQL\MySQL Server *") do (
    if exist "%%D\bin\mysql.exe" set "MYSQL=%%D\bin\mysql.exe"
  )
)
"%MYSQL%" --version >nul 2>nul
if errorlevel 1 (
  echo HATA: mysql.exe bulunamadi. MySQL Server 8 kurulu olmali.
  echo Alternatif: SQL dosyalarini MySQL Workbench ile 01 - 04 sirasiyla calistirin.
  pause
  exit /b 1
)

set "DBUSER=root"
set /p DBUSER=MySQL kullanici adi [root]: 
if "%DBUSER%"=="" set "DBUSER=root"
set /p MYSQL_PWD=MySQL sifresi (yazarken gorunur): 
if not defined MYSQL_PWD echo UYARI: Sifre bos birakildi. Root sifreniz varsa hata alirsiniz.
echo.

if not exist "cikti" mkdir "cikti"
del "cikti\OZET.txt" >nul 2>nul

echo [1/4] Tablolar ve trigger olusturuluyor...
"%MYSQL%" -u %DBUSER% --default-character-set=utf8mb4 < "%SQL01%"
if errorlevel 1 goto :hata

echo [2/4] Ornek veriler ve 300 olcum uretiliyor...
"%MYSQL%" -u %DBUSER% --default-character-set=utf8mb4 < "02_deneme_verileri.sql"
if errorlevel 1 goto :hata

echo [3/4] 8 sorgu calistiriliyor...
"%MYSQL%" -u %DBUSER% --table --verbose --comments --default-character-set=utf8mb4 < "03_sorgular.sql" > "cikti\sonuc_03_sorgular.txt" 2>&1
if errorlevel 1 goto :hata

rem --- testten once uyari sayisi ---
"%MYSQL%" -u %DBUSER% -N -B -e "SELECT COUNT(*) FROM filo_takip.uyari" > "cikti\_a.tmp" 2>nul
if errorlevel 1 goto :hata
set "UY1="
set /p UY1=<"cikti\_a.tmp"

echo [4/4] View'lar ve 6 birim testi calistiriliyor...
echo       (Test 1-5 BILEREK hata verir; bu beklenen sonuctur)
"%MYSQL%" -u %DBUSER% --table --force --verbose --comments --default-character-set=utf8mb4 < "04_view_ve_testler.sql" > "cikti\sonuc_04_testler.txt" 2>&1

"%MYSQL%" -u %DBUSER% -N -B -e "SELECT COUNT(*) FROM filo_takip.uyari" > "cikti\_b.tmp" 2>nul
if errorlevel 1 goto :hata
set "UY2="
set /p UY2=<"cikti\_b.tmp"
"%MYSQL%" -u %DBUSER% -N -B -e "SELECT COUNT(*) FROM filo_takip.telematik_olcum" > "cikti\_c.tmp" 2>nul
set "OLCUM="
set /p OLCUM=<"cikti\_c.tmp"
del "cikti\_a.tmp" "cikti\_b.tmp" "cikti\_c.tmp" >nul 2>nul
if not defined OLCUM goto :hata
if not defined UY1 goto :hata
if not defined UY2 goto :hata
set /a FARK=UY2-UY1

call :say "=================================================="
call :say " OZET - Akilli Filo Takip Veri Tabani"
call :say "=================================================="
call :say " Veri tabani: filo_takip   Telematik olcum sayisi: %OLCUM%"
call :say ""
call :say " BIRIM TESTLERI"

findstr /c:"uq_arac_plaka" "cikti\sonuc_04_testler.txt" >nul
if errorlevel 1 (call :say "  Test 1 Ayni plaka (UNIQUE)          : BASARISIZ") else (call :say "  Test 1 Ayni plaka (UNIQUE)          : BASARILI - Error 1062 engellendi")
findstr /c:"fk_gorev_arac" "cikti\sonuc_04_testler.txt" >nul
if errorlevel 1 (call :say "  Test 2 Olmayan arac (FOREIGN KEY)    : BASARISIZ") else (call :say "  Test 2 Olmayan arac (FOREIGN KEY)    : BASARILI - Error 1452 engellendi")
findstr /c:"ck_olcum_yakit" "cikti\sonuc_04_testler.txt" >nul
if errorlevel 1 (call :say "  Test 3 Yakit 120 (CHECK)            : BASARISIZ") else (call :say "  Test 3 Yakit 120 (CHECK)            : BASARILI - Error 3819 engellendi")
findstr /c:"ck_olcum_km" "cikti\sonuc_04_testler.txt" >nul
if errorlevel 1 (call :say "  Test 4 Negatif km (CHECK)           : BASARISIZ") else (call :say "  Test 4 Negatif km (CHECK)           : BASARILI - Error 3819 engellendi")
findstr /c:"ck_gorev_tarih" "cikti\sonuc_04_testler.txt" >nul
if errorlevel 1 (call :say "  Test 5 Ters gorev tarihi (CHECK)    : BASARISIZ") else (call :say "  Test 5 Ters gorev tarihi (CHECK)    : BASARILI - Error 3819 engellendi")
if "%FARK%"=="1" (call :say "  Test 6 120 C olcum (TRIGGER)        : BASARILI - otomatik uyari uretildi") else (call :say "  Test 6 120 C olcum (TRIGGER)        : BASARISIZ")

call :say ""
call :say " TABLO KAYIT SAYILARI"
"%MYSQL%" -u %DBUSER% --table --default-character-set=utf8mb4 filo_takip -e "SELECT 'marka_model' AS tablo, COUNT(*) AS kayit FROM marka_model UNION ALL SELECT 'arac', COUNT(*) FROM arac UNION ALL SELECT 'surucu', COUNT(*) FROM surucu UNION ALL SELECT 'servis', COUNT(*) FROM servis UNION ALL SELECT 'ariza_kodu', COUNT(*) FROM ariza_kodu UNION ALL SELECT 'gorev', COUNT(*) FROM gorev UNION ALL SELECT 'bakim', COUNT(*) FROM bakim UNION ALL SELECT 'yakit_alimi', COUNT(*) FROM yakit_alimi UNION ALL SELECT 'telematik_olcum', COUNT(*) FROM telematik_olcum UNION ALL SELECT 'uyari', COUNT(*) FROM uyari" > "cikti\_t.tmp" 2>nul
type "cikti\_t.tmp"
type "cikti\_t.tmp" >> "cikti\OZET.txt"
del "cikti\_t.tmp" >nul 2>nul

call :say ""
call :say " Ayrintili sonuclar:"
call :say "   cikti\sonuc_03_sorgular.txt  (8 sorgu, sorgu metniyle birlikte)"
call :say "   cikti\sonuc_04_testler.txt   (2 view + 6 test)"
call :say " NOT: Olcumler RAND() ile uretildigi icin bazi sayilar her calistirmada degisir."
echo.
set /p ACIK=Sonuclari simdi acmak ister misiniz? (E/H): 
if /i "%ACIK%"=="E" (
  start "" notepad "cikti\OZET.txt"
  start "" notepad "cikti\sonuc_03_sorgular.txt"
  start "" notepad "cikti\sonuc_04_testler.txt"
)
set "MYSQL_PWD="
pause
exit /b 0

:say
echo.%~1
>>"cikti\OZET.txt" echo.%~1
exit /b 0

:hata
echo.
echo HATA olustu. Kullanici adi/sifreyi, MySQL servisinin calistigini ve
echo SQL dosyalarinin bu klasorde oldugunu kontrol edin.
set "MYSQL_PWD="
pause
exit /b 1