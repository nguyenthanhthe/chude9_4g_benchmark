@echo off
chcp 65001 >nul
title DO DAC 4G LTE - TAI GIANG DUONG (UET/VNU)
echo ======================================================================
echo   CHU DONG DO DAC THUC NGHIEM 4G LTE - TAI GIANG DUONG (UET/VNU)
echo   Chu de 9: So sanh HTTP vs MQTT qua song 4G LTE
echo   Dia diem: Giang duong dai hoc (Khong gian rong, ban mo)
echo ======================================================================
echo.
echo Dang chuan bi do 50 goi HTTP POST va 50 goi MQTT QoS 1...
echo Thoi gian uoc tinh: ~45 giay.
echo.

cd /d "%~dp0"
python -u run_benchmark.py --packets 50 --interval 0.3 --location "Giảng đường" --output results_giangduong.csv

echo.
echo ======================================================================
echo   HOAN TAT THU THAP DU LIEU TAI GIANG DUONG!
echo   Ket qua da duoc luu vao: results_giangduong.csv
echo ======================================================================
pause
