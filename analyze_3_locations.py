import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import os
import sys
import json

if hasattr(sys.stdout, 'reconfigure'):
    sys.stdout.reconfigure(encoding='utf-8')
if hasattr(sys.stderr, 'reconfigure'):
    sys.stderr.reconfigure(encoding='utf-8')

# Strict IEEE Typography Configuration
plt.rcParams['font.family'] = 'serif'
plt.rcParams['font.serif'] = ['Times New Roman', 'DejaVu Serif']
plt.rcParams['font.size'] = 8.5
plt.rcParams['axes.labelsize'] = 8.5
plt.rcParams['axes.titlesize'] = 9.0
plt.rcParams['xtick.labelsize'] = 8.0
plt.rcParams['ytick.labelsize'] = 8.0
plt.rcParams['legend.fontsize'] = 7.5
plt.rcParams['figure.dpi'] = 300
plt.rcParams['lines.linewidth'] = 1.1
plt.rcParams['lines.markersize'] = 3.5
plt.rcParams['mathtext.fontset'] = 'stix'

def analyze_three_environments():
    script_dir = os.path.dirname(os.path.abspath(__file__))
    plots_dir = os.path.join(script_dir, "plots")
    os.makedirs(plots_dir, exist_ok=True)

    f_indoor = os.path.join(script_dir, "results_indoor.csv")
    f_giangduong = os.path.join(script_dir, "results_giangduong.csv")
    f_cuahang = os.path.join(script_dir, "results_cuahang.csv")

    if not os.path.exists(f_indoor):
        print(f"[!] Chua co du lieu phong tro: {f_indoor}")
        return

    # Check if field measurements exist
    missing = []
    if not os.path.exists(f_giangduong):
        missing.append("Giảng đường (results_giangduong.csv)")
    if not os.path.exists(f_cuahang):
        missing.append("Cửa hàng tiện lợi (results_cuahang.csv)")

    if missing:
        print("=" * 70)
        print("  THONG BAO: CHUA CO DU LIEU THUC TE TAI 2 DIA DIEM NGOAI HIEN TRUONG")
        print("=" * 70)
        print("He thong tuan thu tuyet doi tinh trung thuc hoc thuat va quy tac IEEE:")
        print("KHONG tu y sinh so lieu gia lap / mo phong khi nguoi dung chua do thuc te.")
        print("\nCac file con thieu:")
        for m in missing:
            print(f"  - {m}")
        print("\nHuong dan thuc hien khi den dia diem:")
        print("  1. Tai Giang duong: Cam ESP32 qua cong USB, chay file 'chay_do_giangduong.cmd' (45s).")
        print("  2. Tai Cua hang tien loi: Cam ESP32, chay file 'chay_do_cuahang.cmd' (45s).")
        print("Khi da co du 3 file CSV that, chay lai script nay de xuat do thi so sanh 3 dia diem.")
        print("=" * 70)
        return

    # When both files actually exist from real measurement:
    print("[*] Phat hien day du 3 tap du lieu thuc te. Tien hanh tong hop va phan tich...")
    df_indoor = pd.read_csv(f_indoor)
    df_giangduong = pd.read_csv(f_giangduong)
    df_cuahang = pd.read_csv(f_cuahang)

    locations = [
        {"name": "Phòng trọ kín", "df": df_indoor},
        {"name": "Giảng đường", "df": df_giangduong},
        {"name": "Cửa hàng tiện lợi", "df": df_cuahang}
    ]

    summary = {}
    print("\n" + "=" * 80)
    print("  BẢNG TỔNG HỢP HIỆU NĂNG TRUYỀN DẪN 4G LTE QUA 3 ĐỊA ĐIỂM THỰC TẾ")
    print("=" * 80)
    print(f"{'Địa điểm đo':<20} | {'Giao thức':<10} | {'Mean (ms)':<10} | {'Median':<8} | {'P95 (ms)':<8} | {'PDR (%)':<8}")
    print("-" * 80)

    for loc in locations:
        loc_name = loc["name"]
        df_l = loc["df"]
        summary[loc_name] = {}

        for proto in ["HTTP", "MQTT"]:
            sub = df_l[(df_l["protocol"] == proto) & (df_l["status"] == "SUCCESS")]["latency_ms"]
            total = len(df_l[df_l["protocol"] == proto])
            pdr = (len(sub) / total * 100) if total > 0 else 0
            mean_v = float(sub.mean()) if len(sub) > 0 else 0
            med_v = float(sub.median()) if len(sub) > 0 else 0
            p95_v = float(np.percentile(sub, 95)) if len(sub) > 0 else 0
            std_v = float(sub.std()) if len(sub) > 0 else 0
            
            summary[loc_name][proto] = {
                "mean_ms": round(mean_v, 2),
                "median_ms": round(med_v, 2),
                "p95_ms": round(p95_v, 2),
                "std_ms": round(std_v, 2),
                "pdr": round(pdr, 2)
            }
            print(f"{loc_name:<20} | {proto:<10} | {mean_v:<10.2f} | {med_v:<8.2f} | {p95_v:<8.2f} | {pdr:<8.1f}")

    with open(os.path.join(script_dir, "stats_3_locations.json"), "w", encoding="utf-8") as f:
        json.dump(summary, f, indent=2, ensure_ascii=False)

    # FIG 6: SO SÁNH ĐỘ TRỄ RTT GIỮA 3 ĐỊA ĐIỂM
    fig, ax = plt.subplots(figsize=(3.46, 2.0))
    loc_labels = ["Phòng trọ\n(Kín)", "Giảng đường\n(Bán mở)", "Cửa hàng\n(Thương mại)"]
    x = np.arange(len(loc_labels))
    width = 0.32

    http_means = [summary[l["name"]]["HTTP"]["mean_ms"] for l in locations]
    mqtt_means = [summary[l["name"]]["MQTT"]["mean_ms"] for l in locations]

    b1 = ax.bar(x - width/2, http_means, width, label="HTTP POST",
                color="#cbd5e1", edgecolor="#475569", linewidth=0.8)
    b2 = ax.bar(x + width/2, mqtt_means, width, label="MQTT (QoS 1)",
                color="#bbf7d0", edgecolor="#15803d", linewidth=0.8)

    ax.set_ylabel("Độ Trễ Trung Bình RTT (ms)")
    ax.set_xticks(x)
    ax.set_xticklabels(loc_labels)
    ax.legend(loc="upper right", framealpha=0.9, edgecolor="#e2e8f0", fontsize=7.2)
    ax.grid(axis="y", linestyle=":", color="#cbd5e1", linewidth=0.7)
    ax.set_axisbelow(True)

    for i in range(len(locations)):
        ax.text(x[i] - width/2, http_means[i] + 12, f"{http_means[i]:.0f}",
                ha="center", fontsize=6.8, weight="bold", color="#1e293b")
        ax.text(x[i] + width/2, mqtt_means[i] + 12, f"{mqtt_means[i]:.0f}",
                ha="center", fontsize=6.8, weight="bold", color="#15803d")

    ax.set_ylim(0, max(max(http_means), max(mqtt_means)) * 1.35)
    fig.tight_layout(pad=0.2)
    fig6_path = os.path.join(plots_dir, "fig6_multi_location_comparison.png")
    fig.savefig(fig6_path, bbox_inches="tight")
    plt.close(fig)
    print(f"\n[+] Da tao do thi so sanh 3 dia diem thuc te: {fig6_path}")

    # FIG 7: TƯƠNG QUAN CƯỜNG ĐỘ SÓNG (RSSI) VÀ ĐỘ TRỄ
    fig, ax = plt.subplots(figsize=(3.46, 1.85))
    all_dfs = pd.concat([df_indoor, df_giangduong, df_cuahang], ignore_index=True)
    http_all = all_dfs[all_dfs["protocol"] == "HTTP"]
    mqtt_all = all_dfs[all_dfs["protocol"] == "MQTT"]

    ax.scatter(http_all["rssi"], http_all["latency_ms"], color="#2563eb", alpha=0.45,
               s=16, label="HTTP POST", edgecolors="none")
    ax.scatter(mqtt_all["rssi"], mqtt_all["latency_ms"], color="#16a34a", alpha=0.55,
               s=16, label="MQTT QoS 1", edgecolors="none")

    z_http = np.polyfit(http_all["rssi"], http_all["latency_ms"], 1)
    p_http = np.poly1d(z_http)
    rssi_min = min(all_dfs["rssi"].min(), 12)
    rssi_max = max(all_dfs["rssi"].max(), 25)
    rssi_range = np.linspace(rssi_min, rssi_max, 50)
    ax.plot(rssi_range, p_http(rssi_range), color="#1d4ed8", linestyle="--", linewidth=1.1)

    z_mqtt = np.polyfit(mqtt_all["rssi"], mqtt_all["latency_ms"], 1)
    p_mqtt = np.poly1d(z_mqtt)
    ax.plot(rssi_range, p_mqtt(rssi_range), color="#15803d", linestyle="--", linewidth=1.1)

    ax.set_xlabel("Cường Độ Tín Hiệu Thu Được CSQ (RSSI / 31)")
    ax.set_ylabel("Độ Trễ RTT (ms)")
    ax.legend(loc="upper right", framealpha=0.9, edgecolor="#e2e8f0", fontsize=7)
    ax.grid(True, linestyle=":", color="#cbd5e1", linewidth=0.7)
    ax.set_axisbelow(True)

    fig.tight_layout(pad=0.2)
    fig7_path = os.path.join(plots_dir, "fig7_rssi_vs_latency.png")
    fig.savefig(fig7_path, bbox_inches="tight")
    plt.close(fig)
    print(f"[+] Da tao do thi tuong quan Fading RSSI: {fig7_path}")

if __name__ == "__main__":
    analyze_three_environments()
