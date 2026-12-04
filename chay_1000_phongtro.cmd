@echo off
chcp 65001 >nul
title BENCHMARK 4G LTE CHUẨN 1000 GÓI - PHÒNG TRỌ (INDOOR)
echo ======================================================================
echo   CHƯƠNG TRÌNH ĐO ĐẠC 1000 GÓI TIN 4G LTE - PHÒNG TRỌ (INDOOR)
echo   Số lượng: 1000 gói HTTP POST + 1000 gói MQTT QoS 1 (Tổng: 2000 gói)
echo   Vị trí: Phòng trọ (Khu dân cư trong nhà, nhiều vật cản)
echo   File lưu trữ: data\phong_tro\results_phong_tro.csv
echo   Thời gian dự kiến: ~15 - 16 phút
echo ======================================================================
echo.

cd /d "%~dp0"
python -u run_benchmark.py --packets 1000 --interval 0.05 --location "Phòng trọ (Khu dân cư)" --output "data\phong_tro\results_phong_tro.csv"

echo.
echo ======================================================================
echo   HOÀN TẤT THU THẬP 1000 GÓI MỖI GIAO THỨC TẠI PHÒNG TRỌ!
echo   Dữ liệu đã được lưu vào: data\phong_tro\results_phong_tro.csv
echo ======================================================================
pause
