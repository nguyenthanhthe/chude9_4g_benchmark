@echo off
chcp 65001 >nul
title BENCHMARK 4G LTE CHUẨN 1000 GÓI - TOÀ NHÀ E3 (UET/VNU)
echo ======================================================================
echo   CHƯƠNG TRÌNH ĐO ĐẠC 1000 GÓI TIN 4G LTE - TÒA NHÀ E3 (UET/VNU)
echo   Số lượng: 1000 gói HTTP POST + 1000 gói MQTT QoS 1 (Tổng: 2000 gói)
echo   Vị trí: Tòa nhà E3, Trường ĐH Công nghệ, ĐHQGHN
echo   File lưu trữ: data\toa_nha_e3\results_1000_e3.csv
echo   Thời gian dự kiến: ~15 - 16 phút
echo ======================================================================
echo.

cd /d "%~dp0"
python -u run_benchmark.py --packets 1000 --interval 0.05 --location "Tòa nhà E3, ĐH Công nghệ, ĐHQGHN" --output "data\toa_nha_e3\results_1000_e3.csv"

echo.
echo ======================================================================
echo   HOÀN TẤT THU THẬP 1000 GÓI MỖI GIAO THỨC TẠI TÒA NHÀ E3!
echo   Dữ liệu đã được lưu vào: data\toa_nha_e3\results_1000_e3.csv
echo ======================================================================
pause
