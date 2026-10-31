@echo off
chcp 65001 >nul
title DO DAC 4G LTE - TAI CUA HANG TIEN LOI (Circle K / WinMart)
echo ======================================================================
echo   CHU DONG DO DAC THUC NGHIEM 4G LTE - TAI CUA HANG TIEN LOI
echo   Chu de 9: So sanh HTTP vs MQTT qua song 4G LTE
echo   Dia diem: Cua hang tien loi (Khong gian do thi thuong mai)
echo ======================================================================
echo.
echo Dang chuan bi do 50 goi HTTP POST va 50 goi MQTT QoS 1...
echo Thoi gian uoc tinh: ~45 giay.
echo.

cd /d "%~dp0"
python -u run_benchmark.py --packets 50 --interval 0.3 --location "Cửa hàng tiện lợi" --output results_cuahang.csv

echo.
echo ======================================================================
echo   HOAN TAT THU THAP DU LIEU TAI CUA HANG TIEN LOI!
echo   Ket qua da duoc luu vao: results_cuahang.csv
echo ======================================================================
pause
