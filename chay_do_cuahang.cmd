@echo off
chcp 65001 >nul
title BENCHMARK 4G LTE - CỬA HÀNG TIỆN LỢI CIRCLE K
echo ======================================================================
echo   CHƯƠNG TRÌNH ĐO ĐẠC 4G LTE - CỬA HÀNG TIỆN LỢI CIRCLE K
echo   Địa điểm: Cửa hàng tiện lợi Circle K (Thương mại mặt đường)
echo   Số lượng: 1000 gói HTTP + 1000 gói MQTT
echo   File lưu trữ: data\circle_k\results_circle_k.csv
echo ======================================================================
echo.

cd /d "%~dp0"
python -u run_benchmark.py --packets 1000 --interval 0.05 --location "Cửa hàng tiện lợi Circle K" --output "data\circle_k\results_circle_k.csv"

echo.
echo ======================================================================
echo   HOÀN TẤT THU THẬP TẠI CIRCLE K!
echo   Dữ liệu đã được lưu vào: data\circle_k\results_circle_k.csv
echo ======================================================================
pause
