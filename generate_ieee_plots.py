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

# Strict IEEE Typography & Journal Standards (Fig. 1 IEEE-EIT Template)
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
plt.rcParams['xtick.direction'] = 'in'
plt.rcParams['ytick.direction'] = 'in'
plt.rcParams['xtick.top'] = True
plt.rcParams['ytick.right'] = True
plt.rcParams['xtick.major.size'] = 4.0
plt.rcParams['ytick.major.size'] = 4.0
plt.rcParams['axes.linewidth'] = 1.0
plt.rcParams['axes.edgecolor'] = 'black'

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
    # FIG 1: ARCHITECTURE & SYSTEM BLOCK DIAGRAM (88mm - Perfect Symmetry & Generous Gaps)
    # -------------------------------------------------------------
    fig, ax = plt.subplots(figsize=(3.46, 1.82))
    ax.axis('off')

    # Symmetric Layout Parameters with generous 0.120 gap (Zero border collision)
    col_w = 0.240
    gap = 0.120
    x1 = 0.020
    x2 = x1 + col_w + gap  # 0.380
    x3 = x2 + col_w + gap  # 0.740
    y_bot = 0.04
    h_outer = 0.92

    c_bg = "#f8fafc"
    c_border = "#334155"

    # 1. Outer Container 1: IoT Node
    b1 = patches.FancyBboxPatch((x1, y_bot), col_w, h_outer, boxstyle="round,pad=0.012",
                                fc=c_bg, ec=c_border, lw=0.85)
    ax.add_patch(b1)
    ax.text(x1 + col_w/2, 0.905, "Khối Thiết Bị IoT", ha="center", weight="bold", fontsize=6.6, color="#0f172a")

    # Sub-box 1A: ESP32 (y = 0.52 to 0.83, h = 0.31)
    esp = patches.FancyBboxPatch((x1 + 0.012, 0.52), col_w - 0.024, 0.31, boxstyle="round,pad=0.008",
                                 fc="#ffffff", ec="#94a3b8", lw=0.7)
    ax.add_patch(esp)
    ax.text(x1 + col_w/2, 0.75, "ESP-WROOM-32", ha="center", weight="bold", fontsize=6.0, color="#0f172a")
    ax.text(x1 + col_w/2, 0.62, "Vi điều khiển đo đạc\nFreeRTOS / Bấm giờ RTT\nMAC: c8:8a:7b:8c:27:40",
            ha="center", fontsize=4.3, color="#475569")

    # Sub-box 1B: SIMCom (y = 0.09 to 0.40, h = 0.31)
    sim = patches.FancyBboxPatch((x1 + 0.012, 0.09), col_w - 0.024, 0.31, boxstyle="round,pad=0.008",
                                 fc="#ffffff", ec="#94a3b8", lw=0.7)
    ax.add_patch(sim)
    ax.text(x1 + col_w/2, 0.32, "SIMCom A7680C", ha="center", weight="bold", fontsize=6.0, color="#0f172a")
    ax.text(x1 + col_w/2, 0.19, "Modem 4G LTE Cat-1\nNguồn 5V + Tụ 1000 µF\nIMEI: 866940078102571",
            ha="center", fontsize=4.3, color="#475569")

    # Interconnect Badge: UART2 (y = 0.435 to 0.485)
    uart_bg = patches.FancyBboxPatch((x1 + 0.024, 0.435), col_w - 0.048, 0.050, boxstyle="round,pad=0.005",
                                     fc="#f0f9ff", ec="#0284c7", lw=0.6)
    ax.add_patch(uart_bg)
    ax.text(x1 + col_w/2, 0.460, "UART2 (115.2 kbps)", ha="center", va="center", weight="bold", fontsize=4.3, color="#0369a1")
    ax.plot([x1 + col_w/2, x1 + col_w/2], [0.485, 0.520], color="#0284c7", lw=0.8)
    ax.plot([x1 + col_w/2, x1 + col_w/2], [0.400, 0.435], color="#0284c7", lw=0.8)

    # 2. Outer Container 2: 4G Network (Identical outer size & border)
    b2 = patches.FancyBboxPatch((x2, y_bot), col_w, h_outer, boxstyle="round,pad=0.012",
                                fc=c_bg, ec=c_border, lw=0.85)
    ax.add_patch(b2)
    ax.text(x2 + col_w/2, 0.905, "Mạng Di Động 4G", ha="center", weight="bold", fontsize=6.6, color="#0f172a")

    # Technical Card for eNodeB BTS (y = 0.09 to 0.83, h = 0.74)
    bts = patches.FancyBboxPatch((x2 + 0.012, 0.09), col_w - 0.024, 0.74, boxstyle="round,pad=0.008",
                                 fc="#ffffff", ec="#94a3b8", lw=0.7)
    ax.add_patch(bts)
    ax.text(x2 + col_w/2, 0.76, "Trạm eNodeB (BTS)", ha="center", weight="bold", fontsize=6.0, color="#0369a1")
    ax.text(x2 + col_w/2, 0.66, "VinaPhone 4G (VNPT)\nLTE Band 3 (1.8 GHz)", ha="center", fontsize=4.6, color="#1e293b")

    # Dotted divider 1
    ax.plot([x2 + 0.022, x2 + col_w - 0.022], [0.57, 0.57], color="#cbd5e1", lw=0.6, linestyle=":")

    ax.text(x2 + col_w/2, 0.47, "TAC: 0x490 | PLMN: 452-02\nCell ID: 29820979\nAPN: m3-world",
            ha="center", fontsize=4.4, color="#334155")

    # Dotted divider 2
    ax.plot([x2 + 0.022, x2 + col_w - 0.022], [0.36, 0.36], color="#cbd5e1", lw=0.6, linestyle=":")

    # Channel metrics
    ax.text(x2 + col_w/2, 0.28, "Cường độ tín hiệu:", ha="center", fontsize=4.4, color="#64748b")
    ax.text(x2 + col_w/2, 0.20, "RSSI: 14 – 16 / 31", ha="center", weight="bold", fontsize=5.0, color="#dc2626")
    ax.text(x2 + col_w/2, 0.13, "(≈ -77 dBm, Phòng kín)", ha="center", fontsize=4.1, color="#7f1d1d")

    # 3. Outer Container 3: Cloud Infrastructure (Identical outer size & border)
    b3 = patches.FancyBboxPatch((x3, y_bot), col_w, h_outer, boxstyle="round,pad=0.012",
                                fc=c_bg, ec=c_border, lw=0.85)
    ax.add_patch(b3)
    ax.text(x3 + col_w/2, 0.905, "Hạ Tầng Máy Chủ", ha="center", weight="bold", fontsize=6.6, color="#0f172a")

    # Sub-box 3A: HTTP Server (y = 0.52 to 0.83, h = 0.31)
    http = patches.FancyBboxPatch((x3 + 0.012, 0.52), col_w - 0.024, 0.31, boxstyle="round,pad=0.008",
                                  fc="#fff5f5", ec="#f87171", lw=0.7)
    ax.add_patch(http)
    ax.text(x3 + col_w/2, 0.75, "HTTP Server", ha="center", weight="bold", fontsize=6.0, color="#b91c1c")
    ax.text(x3 + col_w/2, 0.62, "httpbin.org/post\nPort 80 (REST / JSON)\nPhản hồi: 200 OK",
            ha="center", fontsize=4.4, color="#7f1d1d")

    # Sub-box 3B: MQTT Broker (y = 0.09 to 0.40, h = 0.31)
    mqtt = patches.FancyBboxPatch((x3 + 0.012, 0.09), col_w - 0.024, 0.31, boxstyle="round,pad=0.008",
                                  fc="#f0fdf4", ec="#4ade80", lw=0.7)
    ax.add_patch(mqtt)
    ax.text(x3 + col_w/2, 0.32, "MQTT Broker", ha="center", weight="bold", fontsize=6.0, color="#15803d")
    ax.text(x3 + col_w/2, 0.19, "broker.emqx.io\nPort 1883 (QoS 1)\nPhản hồi: PUBACK",
            ha="center", fontsize=4.4, color="#14532d")

    # Divider badge in Cloud (y = 0.435 to 0.485)
    cloud_div = patches.FancyBboxPatch((x3 + 0.024, 0.435), col_w - 0.048, 0.050, boxstyle="round,pad=0.005",
                                       fc="#f8fafc", ec="#cbd5e1", lw=0.6)
    ax.add_patch(cloud_div)
    ax.text(x3 + col_w/2, 0.460, "Endpoint Độc Lập", ha="center", va="center", fontsize=4.3, color="#64748b")

    # =========================================================
    # SLEEK CONNECTORS WITH ZERO COLLISION (GAP = 0.120)
    # =========================================================
    # Gap 1 (0.260 to 0.380, center = 0.320)
    # Centered 4G Wireless Channel arrow at y = 0.460
    ax.annotate("", xy=(x2, 0.460), xytext=(x1 + col_w, 0.460),
                arrowprops=dict(arrowstyle="<->", color="#0284c7", lw=1.2, ls="--", mutation_scale=6))
    ax.text(0.320, 0.485, "4G LTE", ha="center", va="bottom", fontsize=4.6, weight="bold", color="#0284c7")

    # Gap 2 (0.620 to 0.740, center = 0.680)
    # HTTP Connection at y = 0.675
    ax.annotate("", xy=(x3, 0.675), xytext=(x2 + col_w, 0.675),
                arrowprops=dict(arrowstyle="->", color="#b91c1c", lw=1.1, mutation_scale=6))
    ax.text(0.680, 0.700, "HTTP", ha="center", va="bottom", fontsize=4.6, weight="bold", color="#b91c1c")

    # MQTT Connection at y = 0.245
    ax.annotate("", xy=(x3, 0.245), xytext=(x2 + col_w, 0.245),
                arrowprops=dict(arrowstyle="->", color="#15803d", lw=1.1, mutation_scale=6))
    ax.text(0.680, 0.270, "MQTT", ha="center", va="bottom", fontsize=4.6, weight="bold", color="#15803d")

    ax.set_xlim(0.0, 1.0)
    ax.set_ylim(0.0, 1.0)
    fig.tight_layout(pad=0.01)
    fig0_path = os.path.join(plots_dir, "fig0_system_architecture.png")
    fig.savefig(fig0_path, bbox_inches='tight')
    plt.close(fig)
    print(f"[+] Da cap nhat can bang hoan hao: {fig0_path}")

    # -------------------------------------------------------------
    # FIG 2: BOX PLOT (LATENCY DISTRIBUTION) - Pure IEEE Journal Style
    # -------------------------------------------------------------
    fig, ax = plt.subplots(figsize=(3.46, 1.75))
    data_to_plot = [
        df_valid[df_valid['protocol'] == 'HTTP']['latency_ms'].values,
        df_valid[df_valid['protocol'] == 'MQTT']['latency_ms'].values
    ]
    box = ax.boxplot(data_to_plot, patch_artist=True, tick_labels=['HTTP POST', 'MQTT (QoS 1)'],
                     widths=0.38,
                     medianprops=dict(color="#000000", linewidth=1.2),
                     flierprops=dict(marker='o', markersize=2.5, alpha=0.4, markerfacecolor='#000000', markeredgecolor='#000000'))
    
    # Classic IEEE Shades
    colors = ['#f1f5f9', '#dcfce7']
    edge_colors = ['#000000', '#000000']
    for patch, c, ec in zip(box['boxes'], colors, edge_colors):
        patch.set_facecolor(c)
        patch.set_edgecolor(ec)
        patch.set_linewidth(1.0)
    for whisker in box['whiskers']:
        whisker.set_color('#000000')
        whisker.set_linewidth(1.0)
    for cap in box['caps']:
        cap.set_color('#000000')
        cap.set_linewidth(1.0)

    ax.set_ylabel("Độ Trễ Round-Trip RTT (ms)")
    ax.tick_params(direction='in', top=True, right=True, length=3.5)
    for spine in ax.spines.values():
        spine.set_color('black')
        spine.set_linewidth(1.0)

    # Offset annotations cleanly above boxes
    ax.text(1, 622, f"Mean: {stats['HTTP']['mean_ms']:.1f} ms",
            ha='center', fontsize=7.0, weight='bold', color='#000000',
            bbox=dict(boxstyle="square,pad=0.2", fc="#ffffff", ec="#000000", lw=0.6))
    ax.text(2, 315, f"Mean: {stats['MQTT']['mean_ms']:.1f} ms",
            ha='center', fontsize=7.0, weight='bold', color='#15803d',
            bbox=dict(boxstyle="square,pad=0.2", fc="#ffffff", ec="#15803d", lw=0.6))

    ax.set_ylim(180, 710)
    fig.tight_layout(pad=0.2)
    fig1_path = os.path.join(plots_dir, "fig1_latency_distribution.png")
    fig.savefig(fig1_path, bbox_inches='tight')
    plt.close(fig)
    print(f"[+] Da cap nhat: {fig1_path}")

    # -------------------------------------------------------------
    # FIG 3: TIME-SERIES JITTER ANALYSIS - Pure IEEE Journal Style
    # -------------------------------------------------------------
    fig, ax = plt.subplots(figsize=(3.46, 1.65))
    http_sub = df_valid[df_valid['protocol'] == 'HTTP']
    mqtt_sub = df_valid[df_valid['protocol'] == 'MQTT']

    ax.plot(http_sub['seq'], http_sub['latency_ms'], label='HTTP POST (200 OK)',
            color='#1d4ed8', linewidth=1.0, alpha=0.9)
    ax.plot(mqtt_sub['seq'], mqtt_sub['latency_ms'], label='MQTT QoS 1 (PUBACK)',
            color='#15803d', linewidth=1.0, alpha=0.9)

    ax.set_xlabel("Chỉ Số Gói Tin (Sequence Index)")
    ax.set_ylabel("Độ Trễ Round-Trip RTT (ms)")
    ax.tick_params(direction='in', top=True, right=True, length=3.5)
    for spine in ax.spines.values():
        spine.set_color('black')
        spine.set_linewidth(1.0)

    ax.legend(loc='upper right', framealpha=1.0, edgecolor='black', facecolor='white', fancybox=False, fontsize=7.0)
    ax.set_ylim(200, 680)

    fig.tight_layout(pad=0.2)
    fig2_path = os.path.join(plots_dir, "fig2_latency_time_series.png")
    fig.savefig(fig2_path, bbox_inches='tight')
    plt.close(fig)
    print(f"[+] Da cap nhat: {fig2_path}")

    # -------------------------------------------------------------
    # FIG 4: CDF LATENCY - Pure IEEE Journal Style
    # -------------------------------------------------------------
    fig, ax = plt.subplots(figsize=(3.46, 1.65))
    for proto, color, label in [('HTTP', '#1d4ed8', 'HTTP (Trung vị: 583.4 ms)'), 
                                ('MQTT', '#15803d', 'MQTT (Trung vị: 260.2 ms)')]:
        sub_lat = np.sort(df_valid[df_valid['protocol'] == proto]['latency_ms'].values)
        if len(sub_lat) > 0:
            cdf = np.arange(1, len(sub_lat) + 1) / len(sub_lat)
            ax.plot(sub_lat, cdf, label=label, color=color, linewidth=1.2)

    ax.set_xlabel("Độ Trễ Round-Trip RTT (ms)")
    ax.set_ylabel("Xác Suất Tích Lũy P(RTT ≤ t)")
    ax.tick_params(direction='in', top=True, right=True, length=3.5)
    for spine in ax.spines.values():
        spine.set_color('black')
        spine.set_linewidth(1.0)

    ax.legend(loc='lower right', framealpha=1.0, edgecolor='black', facecolor='white', fancybox=False, fontsize=7.0)
    ax.set_ylim(0, 1.05)
    ax.set_xlim(220, 660)

    fig.tight_layout(pad=0.2)
    fig3_path = os.path.join(plots_dir, "fig3_cdf_latency.png")
    fig.savefig(fig3_path, bbox_inches='tight')
    plt.close(fig)
    print(f"[+] Da cap nhat: {fig3_path}")

    # -------------------------------------------------------------
    # FIG 5: OVERHEAD COMPARISON - Pure IEEE Journal Style
    # -------------------------------------------------------------
    fig, ax = plt.subplots(figsize=(3.46, 1.75))
    protocols = ['HTTP (REST)', 'MQTT (QoS 1)']
    payload_sizes = [stats['HTTP']['avg_payload_bytes'], stats['MQTT']['avg_payload_bytes']]
    overhead_sizes = [stats['HTTP']['est_overhead_bytes'], stats['MQTT']['est_overhead_bytes']]

    bar_width = 0.36
    indices = np.arange(len(protocols))
    p1 = ax.bar(indices, payload_sizes, bar_width, label='Payload Cảm Biến Hữu Ích',
                color='#94a3b8', edgecolor='black', linewidth=0.8)
    p2 = ax.bar(indices, overhead_sizes, bar_width, bottom=payload_sizes,
                label='Tiêu Đề Giao Thức (Overhead)', color='#f87171', edgecolor='black', linewidth=0.8)

    ax.set_xticks(indices)
    ax.set_xticklabels(protocols)
    ax.set_ylabel("Dung Lượng Gói Tin (Bytes)")
    ax.tick_params(direction='in', top=True, right=True, length=3.5)
    for spine in ax.spines.values():
        spine.set_color('black')
        spine.set_linewidth(1.0)

    ax.legend(loc='upper right', framealpha=1.0, edgecolor='black', facecolor='white', fancybox=False, fontsize=7.0)

    # Overhead annotations clearly above bars
    for i in range(len(protocols)):
        total = payload_sizes[i] + overhead_sizes[i]
        pct = (overhead_sizes[i] / total) * 100
        ax.text(i, total + 12, f"{pct:.1f}% ({int(total)} B)",
                ha='center', fontsize=7.0, weight='bold', color='#000000')

    ax.set_ylim(0, 520)
    fig.tight_layout(pad=0.2)
    fig4_path = os.path.join(plots_dir, "fig4_overhead_comparison.png")
    fig.savefig(fig4_path, bbox_inches='tight')
    plt.close(fig)
    print(f"[+] Da cap nhat: {fig4_path}")

if __name__ == '__main__':
    generate_all_plots()
