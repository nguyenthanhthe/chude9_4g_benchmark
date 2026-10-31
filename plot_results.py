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

# Set standard academic plotting style
plt.rcParams['font.family'] = 'DejaVu Sans'
plt.rcParams['font.size'] = 10
plt.rcParams['axes.labelsize'] = 11
plt.rcParams['axes.titlesize'] = 12
plt.rcParams['xtick.labelsize'] = 10
plt.rcParams['ytick.labelsize'] = 10
plt.rcParams['legend.fontsize'] = 10
plt.rcParams['figure.titlesize'] = 13
plt.rcParams['figure.dpi'] = 300

def generate_analytics(csv_file="results_indoor.csv", output_dir="plots"):
    script_dir = os.path.dirname(os.path.abspath(__file__))
    csv_path = os.path.join(script_dir, csv_file)
    plots_dir = os.path.join(script_dir, output_dir)
    os.makedirs(plots_dir, exist_ok=True)

    if not os.path.exists(csv_path):
        print(f"[!] File {csv_path} khong ton tai!")
        return

    df = pd.read_csv(csv_path)
    print("=" * 65)
    print(f"  PHAN TICH SO LIEU THUC NGHIEM ({len(df)} BAN GHI)")
    print("=" * 65)

    # Filter successful transmissions for latency analysis
    df_valid = df[df['status'] == 'SUCCESS'].copy()

    # Calculate statistics per protocol
    stats = {}
    for proto in ['HTTP', 'MQTT']:
        sub = df_valid[df_valid['protocol'] == proto]['latency_ms']
        total_packets = len(df[df['protocol'] == proto])
        success_packets = len(sub)
        pdr = (success_packets / total_packets * 100) if total_packets > 0 else 0

        if len(sub) > 0:
            stats[proto] = {
                "total_packets": total_packets,
                "success_packets": success_packets,
                "pdr_pct": round(pdr, 2),
                "loss_pct": round(100 - pdr, 2),
                "mean_ms": round(float(sub.mean()), 2),
                "median_ms": round(float(sub.median()), 2),
                "std_ms": round(float(sub.std()), 2),
                "min_ms": round(float(sub.min()), 2),
                "max_ms": round(float(sub.max()), 2),
                "p95_ms": round(float(np.percentile(sub, 95)), 2),
                "p99_ms": round(float(np.percentile(sub, 99)), 2),
                "avg_payload_bytes": round(float(df[df['protocol'] == proto]['payload_bytes'].mean()), 1),
                "est_overhead_bytes": 350 if proto == 'HTTP' else 4 # HTTP request header ~350B, MQTT fixed header ~4B
            }
        else:
            stats[proto] = {"pdr_pct": 0, "mean_ms": 0}

    print("\n[+] BANG THONG KE CHI TIET:")
    print(f"{'Giao thuc':<10} | {'Tong goi':<8} | {'PDR (%)':<8} | {'Mean (ms)':<10} | {'Median':<8} | {'P95 (ms)':<8} | {'Std (ms)':<8}")
    print("-" * 75)
    for p in ['HTTP', 'MQTT']:
        if p in stats and 'mean_ms' in stats[p]:
            s = stats[p]
            print(f"{p:<10} | {s['total_packets']:<8} | {s['pdr_pct']:<8.1f} | {s['mean_ms']:<10.2f} | {s['median_ms']:<8.2f} | {s['p95_ms']:<8.2f} | {s['std_ms']:<8.2f}")

    # Save stats summary JSON for Typst paper embedding
    stats_json_path = os.path.join(script_dir, "stats_summary.json")
    with open(stats_json_path, 'w', encoding='utf-8') as f:
        json.dump(stats, f, indent=2, ensure_ascii=False)
    print(f"\n[+] Da luu thong so vao: {stats_json_path}")

    # -------------------------------------------------------------
    # HINH 1: BOX PLOT SO SANH PHAN PHOI DO TRE (LATENCY DISTRIBUTION)
    # -------------------------------------------------------------
    fig, ax = plt.subplots(figsize=(6, 4))
    data_to_plot = [
        df_valid[df_valid['protocol'] == 'HTTP']['latency_ms'].values,
        df_valid[df_valid['protocol'] == 'MQTT']['latency_ms'].values
    ]
    box = ax.boxplot(data_to_plot, patch_artist=True, labels=['HTTP (POST)', 'MQTT (QoS 1)'],
                     medianprops=dict(color="black", linewidth=1.5),
                     flierprops=dict(marker='o', markersize=4, alpha=0.5))
    
    colors = ['#4285F4', '#34A853']
    for patch, color in zip(box['boxes'], colors):
        patch.set_facecolor(color)
        patch.set_alpha(0.7)

    ax.set_ylabel("Round-Trip Latency (ms)")
    ax.set_title("Hinh 1: Phan phoi do tre Round-Trip (HTTP vs MQTT)")
    ax.grid(axis='y', linestyle='--', alpha=0.5)

    # Annotate means
    if 'HTTP' in stats and 'MQTT' in stats:
        ax.text(1, stats['HTTP']['mean_ms'], f" Mean: {stats['HTTP']['mean_ms']} ms", verticalalignment='bottom', fontweight='bold', color='#1a53ff')
        ax.text(2, stats['MQTT']['mean_ms'], f" Mean: {stats['MQTT']['mean_ms']} ms", verticalalignment='bottom', fontweight='bold', color='#1e7e34')

    fig1_path = os.path.join(plots_dir, "fig1_latency_distribution.png")
    fig.tight_layout()
    fig.savefig(fig1_path)
    plt.close(fig)
    print(f"[+] Da tao do thi: {fig1_path}")

    # -------------------------------------------------------------
    # HINH 2: TIME-SERIES DO TRE THEO CHUOI GOI TIN (SEQUENCE INDEX)
    # -------------------------------------------------------------
    fig, ax = plt.subplots(figsize=(8, 4))
    http_sub = df_valid[df_valid['protocol'] == 'HTTP']
    mqtt_sub = df_valid[df_valid['protocol'] == 'MQTT']

    ax.plot(http_sub['seq'], http_sub['latency_ms'], label='HTTP POST (200 OK)', color='#4285F4', alpha=0.8, linewidth=1.2)
    ax.plot(mqtt_sub['seq'], mqtt_sub['latency_ms'], label='MQTT Publish QoS 1 (PUBACK)', color='#34A853', alpha=0.8, linewidth=1.2)
    
    ax.set_xlabel("So thu tu goi tin (Sequence Index)")
    ax.set_ylabel("Round-Trip Latency (ms)")
    ax.set_title("Hinh 2: Do tre Round-Trip theo chuoi goi tin (Jitter Analysis)")
    ax.legend(loc='upper right')
    ax.grid(True, linestyle='--', alpha=0.4)

    fig2_path = os.path.join(plots_dir, "fig2_latency_time_series.png")
    fig.tight_layout()
    fig.savefig(fig2_path)
    plt.close(fig)
    print(f"[+] Da tao do thi: {fig2_path}")

    # -------------------------------------------------------------
    # HINH 3: HAM PHAN PHOI TICH LUY (CDF - Cumulative Distribution Function)
    # -------------------------------------------------------------
    fig, ax = plt.subplots(figsize=(6, 4))
    for proto, color in [('HTTP', '#4285F4'), ('MQTT', '#34A853')]:
        sub_lat = np.sort(df_valid[df_valid['protocol'] == proto]['latency_ms'].values)
        if len(sub_lat) > 0:
            cdf = np.arange(1, len(sub_lat) + 1) / len(sub_lat)
            ax.plot(sub_lat, cdf, label=f'{proto} (Median: {stats[proto]["median_ms"]} ms)', color=color, linewidth=2)

    ax.set_xlabel("Latency (ms)")
    ax.set_ylabel("Xac suat tich luy P(Latency <= x)")
    ax.set_title("Hinh 3: Ham phan phoi tich luy CDF cua do tre")
    ax.legend(loc='lower right')
    ax.grid(True, linestyle='--', alpha=0.4)
    ax.set_ylim([0, 1.05])

    fig3_path = os.path.join(plots_dir, "fig3_cdf_latency.png")
    fig.tight_layout()
    fig.savefig(fig3_path)
    plt.close(fig)
    print(f"[+] Da tao do thi: {fig3_path}")

    # -------------------------------------------------------------
    # HINH 4: CHI PHI BANG THONG & OVERHEAD (HEADER VS PAYLOAD)
    # -------------------------------------------------------------
    fig, ax = plt.subplots(figsize=(6, 4))
    protocols = ['HTTP', 'MQTT']
    payload_sizes = [stats[p]['avg_payload_bytes'] for p in protocols]
    overhead_sizes = [stats[p]['est_overhead_bytes'] for p in protocols]

    bar_width = 0.45
    p1 = ax.bar(protocols, payload_sizes, bar_width, label='Useful Payload (Sensor Data)', color='#FBBC05', alpha=0.85)
    p2 = ax.bar(protocols, overhead_sizes, bar_width, bottom=payload_sizes, label='Protocol Overhead (Headers)', color='#EA4335', alpha=0.85)

    ax.set_ylabel("Kich thuoc goi tin trung binh (Bytes)")
    ax.set_title("Hinh 4: So sanh kich thuoc Payload va Header Overhead")
    ax.legend(loc='upper right')
    ax.grid(axis='y', linestyle='--', alpha=0.4)

    # Annotate percentage overhead
    for i, p in enumerate(protocols):
        total = payload_sizes[i] + overhead_sizes[i]
        pct = (overhead_sizes[i] / total) * 100
        ax.text(i, total + 10, f"Overhead: {pct:.1f}%\n({total} B)", ha='center', fontweight='bold', fontsize=9)

    ax.set_ylim([0, max(payload_sizes[0]+overhead_sizes[0], payload_sizes[1]+overhead_sizes[1]) * 1.25])
    fig4_path = os.path.join(plots_dir, "fig4_overhead_comparison.png")
    fig.tight_layout()
    fig.savefig(fig4_path)
    plt.close(fig)
    print(f"[+] Da tao do thi: {fig4_path}")

    print("\n[THANH CONG] Toan bo 4 do thi khoa hoc da duoc xuat ra thu muc:", plots_dir)

if __name__ == '__main__':
    csv_file = sys.argv[1] if len(sys.argv) > 1 else "results_indoor.csv"
    generate_analytics(csv_file)
