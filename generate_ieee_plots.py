import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import matplotlib.patches as patches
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

def generate_all_plots(csv_file="results_indoor.csv", output_dir="plots"):
    script_dir = os.path.dirname(os.path.abspath(__file__))
    csv_path = os.path.join(script_dir, csv_file)
    plots_dir = os.path.join(script_dir, output_dir)
    os.makedirs(plots_dir, exist_ok=True)

    df = pd.read_csv(csv_path)
    df_valid = df[df['status'] == 'SUCCESS'].copy()

    stats = {}
    for proto in ['HTTP', 'MQTT']:
        sub = df_valid[df_valid['protocol'] == proto]['latency_ms']
        total_p = len(df[df['protocol'] == proto])
        succ_p = len(sub)
        pdr = (succ_p / total_p * 100) if total_p > 0 else 0
        stats[proto] = {
            "total_packets": total_p,
            "success_packets": succ_p,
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
            "est_overhead_bytes": 350 if proto == 'HTTP' else 4
        }

    # Save stats
    with open(os.path.join(script_dir, "stats_summary.json"), 'w', encoding='utf-8') as f:
        json.dump(stats, f, indent=2, ensure_ascii=False)

    # -------------------------------------------------------------
    # FIG 1: ARCHITECTURE & SYSTEM BLOCK DIAGRAM (88mm single column)
    # -------------------------------------------------------------
    fig, ax = plt.subplots(figsize=(3.46, 1.75))
    ax.axis('off')

    # Hardware Block
    hw_outer = patches.FancyBboxPatch((0.02, 0.10), 0.30, 0.82, boxstyle="round,pad=0.02",
                                     fc="#f8fafc", ec="#334155", lw=1.0)
    ax.add_patch(hw_outer)
    ax.text(0.17, 0.85, "Khối Thiết Bị IoT", ha="center", weight="bold", fontsize=7.5, color="#0f172a")

    esp = patches.Rectangle((0.04, 0.52), 0.26, 0.27, fc="#ffffff", ec="#64748b", lw=0.7)
    ax.add_patch(esp)
    ax.text(0.17, 0.70, "ESP-WROOM-32", ha="center", weight="bold", fontsize=7)
    ax.text(0.17, 0.58, "Firmware & Sensor\nUART2 (115.2 kbps)", ha="center", fontsize=5.8, color="#475569")

    sim = patches.Rectangle((0.04, 0.15), 0.26, 0.27, fc="#ffffff", ec="#64748b", lw=0.7)
    ax.add_patch(sim)
    ax.text(0.17, 0.33, "SIMCom A7680C", ha="center", weight="bold", fontsize=7)
    ax.text(0.17, 0.21, "LTE Cat-1 / TCP Stack\nNguồn 5V + 1000µF", ha="center", fontsize=5.8, color="#475569")

    # Double Arrow ESP32 <-> SIMCom
    ax.annotate("", xy=(0.17, 0.43), xytext=(0.17, 0.51),
                arrowprops=dict(arrowstyle="<->", color="#0284c7", lw=1.0))

    # BTS Block
    bts = patches.FancyBboxPatch((0.40, 0.22), 0.22, 0.58, boxstyle="round,pad=0.02",
                                fc="#f0fdf4", ec="#16a34a", lw=1.0)
    ax.add_patch(bts)
    ax.text(0.51, 0.72, "Trạm eNodeB", ha="center", weight="bold", fontsize=7.5, color="#15803d")
    ax.text(0.51, 0.52, "VinaPhone 4G\nBand 3 (1.8 GHz)\nCell: 29820979", ha="center", fontsize=5.8, color="#166534")
    ax.text(0.51, 0.30, "RSSI: 14 – 16\n(-77 dBm)", ha="center", fontsize=5.8, weight="bold", color="#b91c1c")

    # RF link
    ax.annotate("", xy=(0.39, 0.38), xytext=(0.31, 0.28),
                arrowprops=dict(arrowstyle="<->", color="#b91c1c", lw=1.0, ls="--"))
    ax.text(0.35, 0.36, "Sóng 4G", fontsize=6, weight="bold", color="#b91c1c", rotation=40, ha="center")

    # Cloud Block
    cloud = patches.FancyBboxPatch((0.66, 0.10), 0.32, 0.82, boxstyle="round,pad=0.02",
                                  fc="#f8fafc", ec="#334155", lw=1.0)
    ax.add_patch(cloud)
    ax.text(0.82, 0.85, "Hạ Tầng Cloud", ha="center", weight="bold", fontsize=7.5, color="#0f172a")

    http = patches.Rectangle((0.69, 0.52), 0.26, 0.27, fc="#ffffff", ec="#e11d48", lw=0.7)
    ax.add_patch(http)
    ax.text(0.82, 0.70, "HTTP Server", ha="center", weight="bold", fontsize=7, color="#e11d48")
    ax.text(0.82, 0.58, "httpbin.org/post\n(REST API)", ha="center", fontsize=5.8, color="#475569")

    mqtt = patches.Rectangle((0.69, 0.15), 0.26, 0.27, fc="#ffffff", ec="#16a34a", lw=0.7)
    ax.add_patch(mqtt)
    ax.text(0.82, 0.33, "MQTT Broker", ha="center", weight="bold", fontsize=7, color="#16a34a")
    ax.text(0.82, 0.21, "broker.emqx.io:1883\n(QoS 1 Pub/Sub)", ha="center", fontsize=5.8, color="#475569")

    # Links from BTS to Servers
    ax.annotate("", xy=(0.68, 0.65), xytext=(0.63, 0.58),
                arrowprops=dict(arrowstyle="->", color="#e11d48", lw=0.9))
    ax.annotate("", xy=(0.68, 0.28), xytext=(0.63, 0.44),
                arrowprops=dict(arrowstyle="->", color="#16a34a", lw=0.9))

    ax.set_xlim(0.0, 1.0)
    ax.set_ylim(0.05, 0.95)
    fig.tight_layout(pad=0.1)
    fig0_path = os.path.join(plots_dir, "fig0_system_architecture.png")
    fig.savefig(fig0_path, bbox_inches='tight')
    plt.close(fig)
    print(f"[+] Da cap nhat: {fig0_path}")

    # -------------------------------------------------------------
    # FIG 2: BOX PLOT (LATENCY DISTRIBUTION) - Zero Overlap
    # -------------------------------------------------------------
    fig, ax = plt.subplots(figsize=(3.46, 1.75))
    data_to_plot = [
        df_valid[df_valid['protocol'] == 'HTTP']['latency_ms'].values,
        df_valid[df_valid['protocol'] == 'MQTT']['latency_ms'].values
    ]
    box = ax.boxplot(data_to_plot, patch_artist=True, tick_labels=['HTTP POST', 'MQTT (QoS 1)'],
                     widths=0.40,
                     medianprops=dict(color="#0f172a", linewidth=1.2),
                     flierprops=dict(marker='o', markersize=2.5, alpha=0.35, markerfacecolor='#475569'))
    
    colors = ['#e2e8f0', '#dcfce7']
    edge_colors = ['#475569', '#15803d']
    for patch, c, ec in zip(box['boxes'], colors, edge_colors):
        patch.set_facecolor(c)
        patch.set_edgecolor(ec)
        patch.set_linewidth(1.0)

    ax.set_ylabel("Độ Trễ RTT (ms)")
    ax.grid(axis='y', linestyle=':', color='#cbd5e1', linewidth=0.7)
    ax.set_axisbelow(True)

    # Offset annotations cleanly above boxes with clear spacing
    ax.text(1, 622, f"Mean: {stats['HTTP']['mean_ms']:.1f} ms",
            ha='center', fontsize=7.2, weight='bold', color='#1e293b',
            bbox=dict(boxstyle="round,pad=0.25", fc="#ffffff", ec="#cbd5e1", lw=0.6))
    ax.text(2, 315, f"Mean: {stats['MQTT']['mean_ms']:.1f} ms",
            ha='center', fontsize=7.2, weight='bold', color='#15803d',
            bbox=dict(boxstyle="round,pad=0.25", fc="#ffffff", ec="#86efac", lw=0.6))

    ax.set_ylim(180, 710)
    fig.tight_layout(pad=0.2)
    fig1_path = os.path.join(plots_dir, "fig1_latency_distribution.png")
    fig.savefig(fig1_path, bbox_inches='tight')
    plt.close(fig)
    print(f"[+] Da cap nhat: {fig1_path}")

    # -------------------------------------------------------------
    # FIG 3: TIME-SERIES JITTER ANALYSIS - IEEE Clean Style
    # -------------------------------------------------------------
    fig, ax = plt.subplots(figsize=(3.46, 1.65))
    http_sub = df_valid[df_valid['protocol'] == 'HTTP']
    mqtt_sub = df_valid[df_valid['protocol'] == 'MQTT']

    ax.plot(http_sub['seq'], http_sub['latency_ms'], label='HTTP POST (200 OK)',
            color='#2563eb', linewidth=0.9, alpha=0.9)
    ax.plot(mqtt_sub['seq'], mqtt_sub['latency_ms'], label='MQTT QoS 1 (PUBACK)',
            color='#16a34a', linewidth=0.9, alpha=0.9)

    ax.set_xlabel("Chỉ Số Gói Tin (Sequence Index)")
    ax.set_ylabel("Độ Trễ RTT (ms)")
    ax.legend(loc='upper right', framealpha=0.9, edgecolor='#e2e8f0', fontsize=7)
    ax.grid(True, linestyle=':', color='#cbd5e1', linewidth=0.7)
    ax.set_axisbelow(True)
    ax.set_ylim(200, 680)

    fig.tight_layout(pad=0.2)
    fig2_path = os.path.join(plots_dir, "fig2_latency_time_series.png")
    fig.savefig(fig2_path, bbox_inches='tight')
    plt.close(fig)
    print(f"[+] Da cap nhat: {fig2_path}")

    # -------------------------------------------------------------
    # FIG 4: CDF LATENCY - IEEE Clean Style
    # -------------------------------------------------------------
    fig, ax = plt.subplots(figsize=(3.46, 1.65))
    for proto, color, label in [('HTTP', '#2563eb', 'HTTP (Median: 583.4 ms)'), 
                                ('MQTT', '#16a34a', 'MQTT (Median: 260.2 ms)')]:
        sub_lat = np.sort(df_valid[df_valid['protocol'] == proto]['latency_ms'].values)
        if len(sub_lat) > 0:
            cdf = np.arange(1, len(sub_lat) + 1) / len(sub_lat)
            ax.plot(sub_lat, cdf, label=label, color=color, linewidth=1.2)

    ax.set_xlabel("Độ Trễ Round-Trip RTT (ms)")
    ax.set_ylabel("Xác Suất Tích Lũy P(RTT ≤ t)")
    ax.legend(loc='lower right', framealpha=0.9, edgecolor='#e2e8f0', fontsize=7)
    ax.grid(True, linestyle=':', color='#cbd5e1', linewidth=0.7)
    ax.set_axisbelow(True)
    ax.set_ylim(0, 1.05)
    ax.set_xlim(220, 660)

    fig.tight_layout(pad=0.2)
    fig3_path = os.path.join(plots_dir, "fig3_cdf_latency.png")
    fig.savefig(fig3_path, bbox_inches='tight')
    plt.close(fig)
    print(f"[+] Da cap nhat: {fig3_path}")

    # -------------------------------------------------------------
    # FIG 5: OVERHEAD COMPARISON - IEEE Clean Style
    # -------------------------------------------------------------
    fig, ax = plt.subplots(figsize=(3.46, 1.75))
    protocols = ['HTTP (REST)', 'MQTT (QoS 1)']
    payload_sizes = [stats['HTTP']['avg_payload_bytes'], stats['MQTT']['avg_payload_bytes']]
    overhead_sizes = [stats['HTTP']['est_overhead_bytes'], stats['MQTT']['est_overhead_bytes']]

    bar_width = 0.38
    indices = np.arange(len(protocols))
    p1 = ax.bar(indices, payload_sizes, bar_width, label='Payload Cảm Biến Hữu Ích',
                color='#38bdf8', edgecolor='#0284c7', linewidth=0.8)
    p2 = ax.bar(indices, overhead_sizes, bar_width, bottom=payload_sizes,
                label='Tiêu Đề Giao Thức (Overhead)', color='#f87171', edgecolor='#dc2626', linewidth=0.8)

    ax.set_xticks(indices)
    ax.set_xticklabels(protocols)
    ax.set_ylabel("Dung Lượng (Bytes / Gói)")
    ax.legend(loc='upper right', framealpha=0.9, edgecolor='#e2e8f0', fontsize=7)
    ax.grid(axis='y', linestyle=':', color='#cbd5e1', linewidth=0.7)
    ax.set_axisbelow(True)

    # Overhead annotations clearly above bars
    for i in range(len(protocols)):
        total = payload_sizes[i] + overhead_sizes[i]
        pct = (overhead_sizes[i] / total) * 100
        ax.text(i, total + 12, f"{pct:.1f}% ({int(total)} Bytes)",
                ha='center', fontsize=7.0, weight='bold', color='#1e293b')

    ax.set_ylim(0, 520)
    fig.tight_layout(pad=0.2)
    fig4_path = os.path.join(plots_dir, "fig4_overhead_comparison.png")
    fig.savefig(fig4_path, bbox_inches='tight')
    plt.close(fig)
    print(f"[+] Da cap nhat: {fig4_path}")

if __name__ == '__main__':
    generate_all_plots()
