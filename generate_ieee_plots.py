#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Generate publication-ready IEEE figures (SVG + 600 DPI PNG) from 4G LTE CSV datasets.

Covers system architecture, measurement algorithm flowchart, hardware/terminal proof,
latency distribution + CDF, time-series latency, time-series goodput, multi-location
RTT & goodput comparison, protocol framing overhead, and RSSI/cell-load analysis.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path
from typing import Dict, List, Tuple

import matplotlib
matplotlib.use("Agg")
import matplotlib.patches as patches
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8")
if hasattr(sys.stderr, "reconfigure"):
    sys.stderr.reconfigure(encoding="utf-8")

# Semantic IEEE colorblind-safe palette with grayscale contrast redundancy
PALETTE = {
    "http": "#B64040",       # Brick red (traditional heavier baseline)
    "http_fill": "#F7D9D9",
    "mqtt": "#0B5CAD",       # Deep IEEE blue (lightweight IoT protocol)
    "mqtt_fill": "#D8E8FA",
    "teal": "#0F766E",       # Secondary accent (Circle K / verification)
    "amber": "#B7791F",      # Cost / warning / Phong Tro highlight
    "slate": "#334155",
    "muted": "#64748B",
    "grid": "#D7DEE8",
    "text": "#0F172A",
    "bg_card": "#F8FAFC",
}

ONE_COL_W = 3.45   # ~87.6 mm (IEEE single column)
TWO_COL_W = 7.05   # ~179 mm (IEEE two-column span)


def apply_ieee_rcparams() -> None:
    """Apply consistent IEEE Times New Roman styling and editable vector export settings."""
    plt.rcParams.update({
        "font.family": "serif",
        "font.serif": ["Times New Roman", "DejaVu Serif"],
        "font.size": 8.0,
        "axes.labelsize": 8.0,
        "axes.titlesize": 8.5,
        "xtick.labelsize": 7.5,
        "ytick.labelsize": 7.5,
        "legend.fontsize": 7.2,
        "axes.linewidth": 0.85,
        "axes.edgecolor": PALETTE["text"],
        "axes.labelcolor": PALETTE["text"],
        "axes.spines.top": False,
        "axes.spines.right": False,
        "xtick.direction": "out",
        "ytick.direction": "out",
        "xtick.major.size": 3.5,
        "ytick.major.size": 3.5,
        "grid.color": PALETTE["grid"],
        "grid.linewidth": 0.55,
        "grid.alpha": 0.9,
        "mathtext.fontset": "stix",
        "figure.facecolor": "white",
        "axes.facecolor": "white",
        "svg.fonttype": "none",
        "pdf.fonttype": 42,
        "ps.fonttype": 42,
    })


def save_bundle(fig: plt.Figure, plots_dir: Path, stem: str, pad: float = 0.04) -> None:
    """Export both editable vector SVG and 600 DPI PNG preview, then close figure."""
    plots_dir.mkdir(parents=True, exist_ok=True)
    svg_path = plots_dir / f"{stem}.svg"
    png_path = plots_dir / f"{stem}.png"
    fig.savefig(svg_path, format="svg", bbox_inches="tight", pad_inches=pad)
    fig.savefig(png_path, format="png", dpi=600, bbox_inches="tight", pad_inches=pad)
    plt.close(fig)
    print(f"[+] Exported {stem}.svg + {stem}.png")


def load_three_locations(base_dir: Path) -> Tuple[List[Dict], pd.DataFrame]:
    """Load the three field measurement CSV datasets in chronological collection order."""
    specs = [
        ("e3", "Tòa nhà E3\n(UET/VNU)", "Tòa nhà E3", base_dir / "data" / "toa_nha_e3" / "results_1000_e3.csv"),
        ("ck", "Cửa hàng\nCircle K", "Circle K", base_dir / "data" / "circle_k" / "results_circle_k.csv"),
        ("pt", "Phòng trọ\n(Khu dân cư)", "Phòng trọ", base_dir / "data" / "phong_tro" / "results_phong_tro.csv"),
    ]
    locs, frames = [], []
    for key, label, short, path in specs:
        if not path.exists():
            raise FileNotFoundError(f"Missing dataset: {path}")
        df = pd.read_csv(path)
        df["loc_key"] = key
        df["loc_short"] = short
        locs.append({"key": key, "label": label, "short": short, "df": df})
        frames.append(df)
    return locs, pd.concat(frames, ignore_index=True)


def compute_and_save_stats(base_dir: Path, locs: List[Dict], df_all: pd.DataFrame) -> Dict:
    """Compute exact global and per-location statistics and save summary JSON files."""
    df_valid = df_all[df_all["status"] == "SUCCESS"]
    stats = {}
    for proto in ["HTTP", "MQTT"]:
        sub = df_valid[df_valid["protocol"] == proto]
        total_p = len(df_all[df_all["protocol"] == proto])
        lat = sub["latency_ms"]
        gp = (sub["payload_bytes"] * 8.0) / lat
        stats[proto] = {
            "total_packets": int(total_p),
            "success_packets": int(len(sub)),
            "pdr_pct": round(len(sub) / total_p * 100.0, 2),
            "loss_pct": round(100.0 - len(sub) / total_p * 100.0, 2),
            "retry_packets": int((df_all[df_all["protocol"] == proto]["retry_count"] > 0).sum()),
            "mean_ms": round(float(lat.mean()), 2),
            "median_ms": round(float(lat.median()), 2),
            "std_ms": round(float(lat.std(ddof=1)), 2),
            "min_ms": round(float(lat.min()), 2),
            "max_ms": round(float(lat.max()), 2),
            "p95_ms": round(float(np.percentile(lat, 95)), 2),
            "p99_ms": round(float(np.percentile(lat, 99)), 2),
            "avg_payload_bytes": round(float(sub["payload_bytes"].mean()), 2),
            "goodput_mean_kbps": round(float(gp.mean()), 2),
            "est_overhead_bytes": 350 if proto == "HTTP" else 4,
        }
    with open(base_dir / "stats_summary.json", "w", encoding="utf-8") as f:
        json.dump(stats, f, indent=2, ensure_ascii=False)

    loc_summary = {}
    for loc in locs:
        df_l = loc["df"]
        name_key = loc["label"]
        loc_summary[name_key] = {}
        for proto in ["HTTP", "MQTT"]:
            sub = df_l[(df_l["protocol"] == proto) & (df_l["status"] == "SUCCESS")]
            lat = sub["latency_ms"]
            gp = (sub["payload_bytes"] * 8.0) / lat
            loc_summary[name_key][proto] = {
                "mean_ms": round(float(lat.mean()), 2),
                "median_ms": round(float(lat.median()), 2),
                "p95_ms": round(float(np.percentile(lat, 95)), 2),
                "p99_ms": round(float(np.percentile(lat, 99)), 2),
                "std_ms": round(float(lat.std(ddof=1)), 2),
                "pdr": round(len(sub) / len(df_l[df_l["protocol"] == proto]) * 100.0, 2),
                "retries": int((df_l[df_l["protocol"] == proto]["retry_count"] > 0).sum()),
                "goodput_kbps": round(float(gp.mean()), 2),
            }
    with open(base_dir / "stats_3_locations.json", "w", encoding="utf-8") as f:
        json.dump(loc_summary, f, indent=2, ensure_ascii=False)
    return {"global": stats, "locations": loc_summary}


def draw_box(ax, x, y, w, h, title, body, fc="#FFFFFF", ec="#334155", title_color="#0F172A",
             title_fs=6.8, body_fs=5.9, lw=0.85, pad=0.008):
    """Draw a clean rounded rectangular component card for architecture/flow diagrams."""
    rect = patches.FancyBboxPatch(
        (x, y), w, h, boxstyle=f"round,pad={pad}", fc=fc, ec=ec, lw=lw, zorder=2
    )
    ax.add_patch(rect)
    if body:
        ax.text(x + w / 2, y + h * 0.72, title, ha="center", va="center",
                weight="bold", fontsize=title_fs, color=title_color, linespacing=1.15, zorder=3)
        ax.text(x + w / 2, y + h * 0.30, body, ha="center", va="center",
                fontsize=body_fs, color="#334155", linespacing=1.24, zorder=3)
    else:
        ax.text(x + w / 2, y + h / 2, title, ha="center", va="center",
                weight="bold", fontsize=title_fs, color=title_color, linespacing=1.15, zorder=3)


def plot_fig0_architecture(plots_dir: Path) -> None:
    """Fig. 1: End-to-end 4G LTE IoT hardware & server architecture across all 3 test cells."""
    fig, ax = plt.subplots(figsize=(TWO_COL_W, 2.15))
    ax.set_xlim(0, 1)
    ax.set_ylim(0, 1)
    ax.axis("off")

    c_w, gap = 0.250, 0.110
    x1, x2, x3 = 0.015, 0.015 + c_w + gap, 0.015 + 2 * (c_w + gap)
    for x0, hdr in [(x1, "1. Nút Cảm biến IoT"), (x2, "2. Hạ tầng 4G LTE"), (x3, "3. Hạ tầng Máy chủ")]:
        outer = patches.FancyBboxPatch((x0, 0.03), c_w, 0.92, boxstyle="round,pad=0.010",
                                       fc=PALETTE["bg_card"], ec=PALETTE["slate"], lw=0.95, zorder=1)
        ax.add_patch(outer)
        ax.text(x0 + c_w / 2, 0.91, hdr, ha="center", va="center",
                weight="bold", fontsize=7.6, color=PALETTE["text"], zorder=3)

    # Col 1: PC Controller -> ESP32 USB-UART2 Bridge -> SIMCom A7680C
    draw_box(ax, x1 + 0.012, 0.662, c_w - 0.024, 0.185,
             "PC Điều khiển (Python)",
             "Sinh JSON (~62 B), đo RTT · Ghi CSV",
             fc="#F8FAFC", ec="#64748B", title_fs=6.35, body_fs=5.15, pad=0.004)
    ax.plot([x1 + c_w / 2, x1 + c_w / 2], [0.583, 0.662], color=PALETTE["mqtt"], lw=1.25, zorder=2)
    ax.text(x1 + c_w / 2 + 0.016, 0.623, "USB-C Serial", fontsize=5.1, color=PALETTE["mqtt"], va="center", weight="bold")

    draw_box(ax, x1 + 0.012, 0.375, c_w - 0.024, 0.205,
             "ESP-WROOM-32 (240 MHz)",
             "Cầu nối UART2 (115,200 bps)\nD16/D17 | MAC: c8:8a:7b:xx:xx:40",
             fc="#EFF6FF", ec=PALETTE["mqtt"], title_color=PALETTE["mqtt"], title_fs=6.25, body_fs=5.15, pad=0.004)
    ax.plot([x1 + c_w / 2, x1 + c_w / 2], [0.296, 0.375], color=PALETTE["mqtt"], lw=1.25, zorder=2)
    ax.text(x1 + c_w / 2 + 0.016, 0.335, "UART2 (TX/RX)", fontsize=5.1, color=PALETTE["mqtt"], va="center", weight="bold")

    draw_box(ax, x1 + 0.012, 0.072, c_w - 0.024, 0.220,
             "SIMCom A7680C-LANS",
             "LTE Cat-1 | FW: V6.9.01\nNguồn 5V + tụ 1,000 µF | IMEI: ...2571",
             ec="#64748B", title_fs=6.35, body_fs=4.75, pad=0.004)

    # Col 2: VinaPhone 4G LTE + 3 measured eNodeB cells
    bts = patches.FancyBboxPatch((x2 + 0.014, 0.08), c_w - 0.028, 0.75, boxstyle="round,pad=0.008",
                                 fc="white", ec="#64748B", lw=0.8, zorder=2)
    ax.add_patch(bts)
    ax.text(x2 + c_w / 2, 0.76, "Mạng VinaPhone 4G\n(PLMN: 452-02)",
            ha="center", va="center", weight="bold", fontsize=6.7, color=PALETTE["mqtt"], linespacing=1.18, zorder=3)
    ax.text(x2 + c_w / 2, 0.635, "4G LTE (E-UTRAN)\nEPC & CGNAT Gateway",
            ha="center", va="center", fontsize=5.7, color=PALETTE["slate"], linespacing=1.2, zorder=3)
    ax.plot([x2 + 0.025, x2 + c_w - 0.025], [0.555, 0.555], color="#CBD5E1", ls=":", lw=0.8, zorder=3)
    ax.text(x2 + c_w / 2, 0.485, "3 Trạm eNodeB (2,000 gói/điểm):",
            ha="center", va="center", weight="bold", fontsize=5.8, color=PALETTE["text"], zorder=3)
    ax.text(x2 + c_w / 2, 0.26,
            "• E3 (29288501): CSQ 20–27\n"
            "• Circle K (28675340): CSQ 30–31\n"
            "• Phòng trọ (29820940): CSQ 13–21\n"
            "(RSSI: −87 đến −51 dBm)",
            ha="center", va="center", fontsize=5.6, color="#1E293B", linespacing=1.35, zorder=3)

    # Col 3: HTTP Server & MQTT Broker
    draw_box(ax, x3 + 0.014, 0.54, c_w - 0.028, 0.29,
             "HTTP/1.1 Server (Port 80)",
             "httpbin.org/post\nStateless POST | 200 OK",
             fc="#FFF5F5", ec=PALETTE["http"], title_color=PALETTE["http"], title_fs=6.8, body_fs=5.8)
    draw_box(ax, x3 + 0.022, 0.415, c_w - 0.044, 0.082,
             "Đo nối tiếp trong cùng phiên", "",
             fc="#F1F5F9", ec="#94A3B8", title_color=PALETTE["muted"], title_fs=5.25, pad=0.004)
    draw_box(ax, x3 + 0.014, 0.08, c_w - 0.028, 0.29,
             "MQTT Broker (Port 1883)",
             "broker.emqx.io | Persistent TCP\nTopic uet/.../sensor | QoS 1",
             fc="#EFF6FF", ec=PALETTE["mqtt"], title_color=PALETTE["mqtt"], title_fs=6.8, body_fs=5.8)

    # Inter-block arrows strictly within gaps
    mid1 = (x1 + c_w + x2) / 2
    ax.annotate("", xy=(x2 - 0.005, 0.47), xytext=(x1 + c_w + 0.005, 0.47),
                arrowprops=dict(arrowstyle="<->", color=PALETTE["teal"], lw=1.35, ls="--", mutation_scale=8))
    ax.text(mid1, 0.525, "Vô tuyến\n4G LTE", ha="center", va="bottom",
            fontsize=6.1, weight="bold", color=PALETTE["teal"], linespacing=1.15)

    mid2 = (x2 + c_w + x3) / 2
    ax.annotate("", xy=(x3 - 0.005, 0.685), xytext=(x2 + c_w + 0.005, 0.685),
                arrowprops=dict(arrowstyle="<->", color=PALETTE["http"], lw=1.25, mutation_scale=8))
    ax.text(mid2, 0.725, "HTTP POST\n(~412 B)", ha="center", va="bottom",
            fontsize=6.0, weight="bold", color=PALETTE["http"], linespacing=1.15)

    ax.annotate("", xy=(x3 - 0.005, 0.225), xytext=(x2 + c_w + 0.005, 0.225),
                arrowprops=dict(arrowstyle="<->", color=PALETTE["mqtt"], lw=1.25, mutation_scale=8))
    ax.text(mid2, 0.265, "MQTT QoS 1\n(Giữ TCP)", ha="center", va="bottom",
            fontsize=6.0, weight="bold", color=PALETTE["mqtt"], linespacing=1.15)

    save_bundle(fig, plots_dir, "fig0_system_architecture")


def plot_fig_flowchart(plots_dir: Path) -> None:
    """Fig. 2: Benchmark measurement, ACK timing, and bounded retry algorithm flowchart."""
    fig, ax = plt.subplots(figsize=(ONE_COL_W, 4.10))
    ax.set_xlim(0, 1)
    ax.set_ylim(0, 1)
    ax.axis("off")

    def node(xc, yc, w, h, text, fc="#FFFFFF", ec=PALETTE["slate"], bold=False, fs=5.8):
        box = patches.FancyBboxPatch((xc - w / 2, yc - h / 2), w, h,
                                     boxstyle="round,pad=0.008", fc=fc, ec=ec, lw=0.85, zorder=2)
        ax.add_patch(box)
        ax.text(xc, yc, text, ha="center", va="center", fontsize=fs,
                weight="bold" if bold else "normal", color=PALETTE["text"], linespacing=1.18, zorder=3)

    def diamond(xc, yc, w, h, text, fc="#FEF3C7", ec=PALETTE["amber"], fs=5.7):
        pts = [(xc, yc + h / 2), (xc + w / 2, yc), (xc, yc - h / 2), (xc - w / 2, yc)]
        poly = patches.Polygon(pts, closed=True, fc=fc, ec=ec, lw=0.9, zorder=2)
        ax.add_patch(poly)
        ax.text(xc, yc, text, ha="center", va="center", fontsize=fs, weight="bold",
                color=PALETTE["text"], linespacing=1.15, zorder=3)

    def arrow(x1, y1, x2, y2, color=PALETTE["slate"]):
        ax.annotate("", xy=(x2, y2), xytext=(x1, y1),
                    arrowprops=dict(arrowstyle="->", color=color, lw=0.95, mutation_scale=7.5), zorder=2)

    xc, mw = 0.36, 0.58
    node(xc, 0.950, mw, 0.066, "Bắt đầu: Mở UART2, AT+NETOPEN,\nđọc Cell ID (AT+CPSI?)",
         fc="#EFF6FF", ec=PALETTE["mqtt"], bold=True, fs=5.25)
    arrow(xc, 0.917, xc, 0.878)

    node(xc, 0.842, mw, 0.060, "Khởi tạo phiên: HTTPINIT /\nCMQTTCONNECT (seq ← 1)", fc="white", fs=5.2)
    arrow(xc, 0.812, xc, 0.774)

    node(xc, 0.735, mw, 0.068, "Nếu seq mod 10 = 1: đọc AT+CSQ;\ntạo JSON (~62 B); attempt ← 0", fc="white", fs=5.1)
    arrow(xc, 0.701, xc, 0.662)

    node(xc, 0.625, mw, 0.068, "attempt ← attempt + 1; nạp dữ liệu;\nghi t_send; phát HTTPACTION / CMQTTPUB", fc="#F8FAFC", fs=4.75)
    arrow(xc, 0.593, xc, 0.550)

    diamond(xc, 0.495, 0.44, 0.104, "Nhận URC ACK\ntrong timeout?", fs=5.2)

    # Yes branch (down)
    arrow(xc, 0.443, xc, 0.394, PALETTE["teal"])
    ax.text(xc + 0.02, 0.420, "Đúng (200 OK / PUBACK)", fontsize=5.0, color=PALETTE["teal"], weight="bold", ha="left")
    node(xc, 0.354, mw, 0.070, "t_recv ← clock(); RTT = (t_recv − t_send) · 1000\nGhi CSV: SUCCESS, RTT, retry = attempt − 1",
         fc="#ECFDF5", ec=PALETTE["teal"], fs=4.95)

    # No branch (right -> retry check)
    rx = 0.825
    ax.plot([xc + 0.22, rx], [0.495, 0.495], color=PALETTE["http"], lw=0.95)
    ax.text(0.62, 0.508, "Lỗi / Quá giờ", fontsize=5.0, color=PALETTE["http"], weight="bold", ha="left")
    arrow(rx, 0.495, rx, 0.415, PALETTE["http"])
    diamond(rx, 0.358, 0.22, 0.104, "attempt\n< 2?", fs=5.2)

    # Retry loop back to attempt++ / send
    ax.plot([rx + 0.11, 0.975, 0.975], [0.358, 0.358, 0.625], color=PALETTE["http"], lw=0.95)
    arrow(0.975, 0.625, xc + mw / 2 + 0.008, 0.625, PALETTE["http"])
    ax.text(0.962, 0.535, "Có:\nReset\nstack", fontsize=4.95, color=PALETTE["http"], ha="right", va="center",
            bbox=dict(boxstyle="square,pad=0.08", fc="white", ec="none"))

    # Exhausted retries -> log ERROR -> merge horizontally into interval box
    arrow(rx, 0.306, rx, 0.258, PALETTE["http"])
    ax.text(rx + 0.015, 0.283, "Không", fontsize=5.0, color=PALETTE["http"], weight="bold")
    node(rx, 0.223, 0.23, 0.062, "Ghi CSV: ERROR,\nRTT = −1", fc="#FEF2F2", ec=PALETTE["http"], fs=5.0)
    arrow(rx - 0.115, 0.223, xc + mw / 2 + 0.008, 0.223, PALETTE["slate"])

    # Merge into interval & loop check
    arrow(xc, 0.319, xc, 0.260)
    node(xc, 0.223, mw, 0.060, "Nghỉ 0.05 s; seq ← seq + 1", fc="white", fs=5.2)
    arrow(xc, 0.193, xc, 0.152)
    diamond(xc, 0.098, 0.38, 0.096, "seq ≤ 1,000?", fs=5.3)

    # Loop left back to CSQ + JSON + attempt=0 box
    ax.plot([xc - 0.19, 0.025, 0.025], [0.098, 0.098, 0.735], color=PALETTE["mqtt"], lw=0.95)
    arrow(0.025, 0.735, xc - mw / 2 - 0.008, 0.735, PALETTE["mqtt"])
    ax.text(0.04, 0.114, "Có", fontsize=5.2, color=PALETTE["mqtt"], weight="bold")

    # End
    arrow(xc + 0.19, 0.098, 0.695, 0.098)
    ax.text(0.585, 0.114, "Xong", fontsize=5.2, color=PALETTE["slate"], weight="bold")
    node(rx, 0.098, 0.23, 0.062, "Đóng phiên &\nHoàn tất tệp CSV", fc="#F1F5F9", ec=PALETTE["slate"], bold=True, fs=5.0)

    save_bundle(fig, plots_dir, "fig_flowchart_benchmark")


def plot_fig_testbed_evidence(plots_dir: Path, locs: List[Dict]) -> None:
    """Fig. 3: Real soldered hardware photograph (a) + verified AT & CSV telemetry log excerpt (b)."""
    img = plt.imread(plots_dir / "fig_hardware_raw.png")
    h_img, w_img = img.shape[:2]

    # Clean white callout margins around tight hardware crop so badges never obscure parts
    pad_x, pad_top, pad_bot = 10, 56, 70
    aspect_a = (w_img + 2 * pad_x) / (h_img + pad_top + pad_bot)

    left, right, top, bottom, wspace = 0.012, 0.988, 0.885, 0.030, 0.045
    r1, r2 = 0.84, 1.66
    ax_w1_frac = (right - left) * r1 / ((r1 + r2) * (1.0 + wspace / 2.0))
    target_ax_h_in = (TWO_COL_W * ax_w1_frac) / aspect_a
    fig_h = target_ax_h_in / (top - bottom)

    fig = plt.figure(figsize=(TWO_COL_W, fig_h))
    gs = fig.add_gridspec(1, 2, width_ratios=[r1, r2], wspace=wspace,
                          left=left, right=right, top=top, bottom=bottom)

    ax_img = fig.add_subplot(gs[0, 0])
    ax_img.set_facecolor("white")
    ax_img.imshow(img, extent=[0, w_img, h_img, 0])
    ax_img.set_xlim(-pad_x, w_img + pad_x)
    ax_img.set_ylim(h_img + pad_bot, -pad_top)
    ax_img.set_xticks([])
    ax_img.set_yticks([])
    for sp in ax_img.spines.values():
        sp.set_visible(True)
        sp.set_color("#334155")
        sp.set_linewidth(0.9)

    # Non-overlapping component callout badges in white margins with crisp leader arrows
    ax_img.annotate(
        "SIMCom A7680C + Anten LTE",
        xy=(68, 22), xytext=(2, -46), ha="left", va="top",
        fontsize=5.35, weight="bold", color="white",
        bbox=dict(boxstyle="round,pad=0.20", fc="#0B5CAD", ec="none"),
        arrowprops=dict(arrowstyle="->", color="#0B5CAD", lw=0.95, shrinkA=0, shrinkB=2),
        zorder=5,
    )
    ax_img.annotate(
        "ESP-WROOM-32 (USB-C)",
        xy=(292, 46), xytext=(w_img - 2, -46), ha="right", va="top",
        fontsize=5.35, weight="bold", color="white",
        bbox=dict(boxstyle="round,pad=0.20", fc="#0F172A", ec="none"),
        arrowprops=dict(arrowstyle="->", color="#0F172A", lw=0.95, shrinkA=0, shrinkB=2),
        zorder=5,
    )
    ax_img.annotate(
        "Tụ lọc 1,000 µF",
        xy=(126, 266), xytext=(2, h_img + 58), ha="left", va="bottom",
        fontsize=5.35, weight="bold", color="#92400E",
        bbox=dict(boxstyle="round,pad=0.20", fc="#FEF3C7", ec="#B7791F", lw=0.7),
        arrowprops=dict(arrowstyle="->", color="#B7791F", lw=0.95, shrinkA=0, shrinkB=2),
        zorder=5,
    )
    ax_img.annotate(
        "Bo hàn UART2 (GPIO16/17)\n+ Nguồn 5V/GND",
        xy=(214, 198), xytext=(w_img - 2, h_img + 61), ha="right", va="bottom",
        fontsize=5.15, weight="bold", color="#0F172A", linespacing=1.15,
        bbox=dict(boxstyle="round,pad=0.20", fc="#F8FAFC", ec="#334155", lw=0.65),
        arrowprops=dict(arrowstyle="->", color="#334155", lw=0.90, shrinkA=0, shrinkB=2),
        zorder=5,
    )
    ax_img.set_title("(a) Mạch hàn thực nghiệm ESP32 – A7680C", fontsize=7.6, pad=4)

    by_key = {l["key"]: l["df"] for l in locs}
    e3_1 = by_key["e3"].query("protocol == 'HTTP' and seq == 1").iloc[0]
    e3_419 = by_key["e3"].query("protocol == 'HTTP' and seq == 419").iloc[0]
    pt_56 = by_key["pt"].query("protocol == 'HTTP' and seq == 56").iloc[0]
    pt_m1 = by_key["pt"].query("protocol == 'MQTT' and seq == 1").iloc[0]
    ck_m500 = by_key["ck"].query("protocol == 'MQTT' and seq == 500").iloc[0]

    ax_log = fig.add_subplot(gs[0, 1])
    ax_log.set_xlim(0, 1)
    ax_log.set_ylim(0, 1)
    ax_log.set_facecolor("#0F172A")
    ax_log.set_xticks([])
    ax_log.set_yticks([])
    for sp in ax_log.spines.values():
        sp.set_visible(True)
        sp.set_color("#334155")
        sp.set_linewidth(0.9)
    log_text = (
        "# [1] Lệnh AT kiểm chứng (SIMCom A7680C-LANS, VinaPhone 452-02)\n"
        "> ATI         -> Model: A7680C-LANS | Revision: V6.9.01\n"
        "> AT+CGSN     -> IMEI: 86694007810**** | +CPIN: READY\n"
        "> AT+CPSI?    -> +CPSI: LTE,Online,452-02,0x490,29288501 (E3)\n"
        "> AT+NETOPEN  -> +NETOPEN: 0 | +IPADDR: 10.41.169.160\n"
        "# [2] Bản ghi trích trực tiếp từ 3 tệp CSV (3 điểm × 2,000 gói)\n"
        f"[CSV: E3 ] HTTP seq=1   {int(e3_1['payload_bytes'])}B RTT={e3_1['latency_ms']:.2f}ms  CSQ={int(e3_1['rssi'])} retry={int(e3_1['retry_count'])}\n"
        f"[CSV: E3 ] HTTP seq=419 {int(e3_419['payload_bytes'])}B RTT={e3_419['latency_ms']:.2f}ms CSQ={int(e3_419['rssi'])} retry={int(e3_419['retry_count'])}\n"
        f"[CSV: PT ] HTTP seq=56  {int(pt_56['payload_bytes'])}B RTT={pt_56['latency_ms']:.2f}ms  CSQ={int(pt_56['rssi'])} retry={int(pt_56['retry_count'])}\n"
        f"[CSV: PT ] MQTT seq=1   {int(pt_m1['payload_bytes'])}B RTT={pt_m1['latency_ms']:.2f}ms  CSQ={int(pt_m1['rssi'])} retry={int(pt_m1['retry_count'])}\n"
        f"[CSV: CK ] MQTT seq=500 {int(ck_m500['payload_bytes'])}B RTT={ck_m500['latency_ms']:.2f}ms  CSQ={int(ck_m500['rssi'])} retry={int(ck_m500['retry_count'])}\n"
        "[SUMMARY ] 6,000/6,000 SUCCESS (100.0% PDR) | HTTP retry=1, MQTT=0"
    )
    ax_log.text(0.025, 0.945, log_text, ha="left", va="top", family="Consolas",
                fontsize=5.55, color="#E2E8F0", linespacing=1.72)
    ax_log.set_title("(b) Kiểm chứng lệnh AT & trích xuất bản ghi CSV thực tế", fontsize=7.6, pad=4)

    save_bundle(fig, plots_dir, "fig_testbed_evidence")


def plot_fig1_and_fig3_combined(plots_dir: Path, df_valid: pd.DataFrame, stats: Dict) -> None:
    """Fig. 4: Combined Boxplot (a) and Empirical CDF (b) across 6,000 packets."""
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(TWO_COL_W, 1.98), constrained_layout=True)

    http_lat = df_valid[df_valid["protocol"] == "HTTP"]["latency_ms"].values
    mqtt_lat = df_valid[df_valid["protocol"] == "MQTT"]["latency_ms"].values

    box = ax1.boxplot(
        [http_lat, mqtt_lat],
        patch_artist=True,
        tick_labels=["HTTP POST\n(3 điểm × 1,000 gói)", "MQTT QoS 1\n(3 điểm × 1,000 gói)"],
        widths=0.40,
        showfliers=False,
        showmeans=True,
        meanprops=dict(marker="D", markerfacecolor=PALETTE["amber"], markeredgecolor=PALETTE["text"], markersize=4.5),
        medianprops=dict(color=PALETTE["text"], linewidth=1.4),
    )
    for patch, fc, ec in zip(box["boxes"], [PALETTE["http_fill"], PALETTE["mqtt_fill"]], [PALETTE["http"], PALETTE["mqtt"]]):
        patch.set_facecolor(fc)
        patch.set_edgecolor(ec)
        patch.set_linewidth(1.1)
    for w in box["whiskers"] + box["caps"]:
        w.set_color(PALETTE["text"])
        w.set_linewidth(0.95)

    ax1.set_ylabel("Độ trễ khứ hồi RTT (ms)")
    ax1.set_ylim(180, 915)
    ax1.grid(True, axis="y")
    ax1.set_axisbelow(True)
    ax1.text(1, 712, f"Mean: {stats['HTTP']['mean_ms']:.2f} ms\nMedian: {stats['HTTP']['median_ms']:.2f} ms\nMax: {stats['HTTP']['max_ms']:,.2f} ms",
             ha="center", va="bottom", fontsize=6.4, color=PALETTE["http"], weight="bold",
             bbox=dict(boxstyle="round,pad=0.22", fc="white", ec=PALETTE["http"], lw=0.65))
    ax1.text(2, 435, f"Mean: {stats['MQTT']['mean_ms']:.2f} ms\nMedian: {stats['MQTT']['median_ms']:.2f} ms\nMax: {stats['MQTT']['max_ms']:,.2f} ms",
             ha="center", va="bottom", fontsize=6.4, color=PALETTE["mqtt"], weight="bold",
             bbox=dict(boxstyle="round,pad=0.22", fc="white", ec=PALETTE["mqtt"], lw=0.65))
    from matplotlib.lines import Line2D
    ax1.legend(
        handles=[
            Line2D([0], [0], marker="D", color="none", markerfacecolor=PALETTE["amber"], markeredgecolor=PALETTE["text"], markersize=4.3, label="Mean"),
            Line2D([0], [0], color=PALETTE["text"], lw=1.4, label="Median"),
        ],
        loc="upper right", frameon=True, facecolor="white", edgecolor=PALETTE["grid"], fontsize=5.8, handlelength=1.4
    )
    ax1.set_title("(a) Phân bố độ trễ RTT (ẩn điểm ngoại lai > 1.5 IQR)", fontsize=8.0)

    h_s = np.sort(http_lat)
    m_s = np.sort(mqtt_lat)
    ax2.plot(m_s, np.arange(1, len(m_s) + 1) / len(m_s),
             color=PALETTE["mqtt"], ls="-", lw=1.4, label=f"MQTT (Med: {stats['MQTT']['median_ms']:.1f}, P95: {stats['MQTT']['p95_ms']:.1f} ms)")
    ax2.plot(h_s, np.arange(1, len(h_s) + 1) / len(h_s),
             color=PALETTE["http"], ls="--", lw=1.4, label=f"HTTP (Med: {stats['HTTP']['median_ms']:.1f}, P95: {stats['HTTP']['p95_ms']:.1f} ms)")
    ax2.axhline(0.95, color=PALETTE["muted"], ls=":", lw=0.8)
    ax2.text(205, 0.96, "P95", fontsize=6.4, color=PALETTE["muted"], va="bottom")
    ax2.set_xlim(195, 760)
    ax2.set_ylim(0, 1.04)
    ax2.set_xlabel("Độ trễ khứ hồi RTT (ms)")
    ax2.set_ylabel("Xác suất tích lũy P(RTT ≤ t)")
    ax2.grid(True, axis="both")
    ax2.legend(loc="center", bbox_to_anchor=(0.435, 0.45), frameon=True, facecolor="white",
               edgecolor=PALETTE["grid"], framealpha=0.98, fontsize=5.55)
    ax2.set_title("(b) Hàm phân bố tích lũy thực nghiệm (CDF)", fontsize=8.0)

    save_bundle(fig, plots_dir, "fig1_latency_cdf_combined")


def _setup_three_site_panels(height: float, ylabel: str) -> Tuple[plt.Figure, np.ndarray]:
    """Create a 1x3 faceted IEEE figure with shared Y axis and seq 0..1,000 X axes."""
    fig, axes = plt.subplots(1, 3, figsize=(TWO_COL_W, height), sharey=True, constrained_layout=True)
    for ax in axes:
        ax.set_xlim(-20, 1020)
        ax.set_xticks([0, 250, 500, 750, 1000])
        ax.grid(True, axis="y")
    axes[0].set_ylabel(ylabel)
    fig.supxlabel("Chỉ số gói tin seq tại mỗi địa điểm (1,000 HTTP + 1,000 MQTT mỗi nơi)", fontsize=7.8)
    return fig, axes


def plot_fig2_latency_series(plots_dir: Path, locs: List[Dict]) -> None:
    """Fig. 5: RTT time series per site (seq = 1..1,000) in 1x3 faceted panels."""
    fig, axes = _setup_three_site_panels(2.12, "Độ trễ RTT (ms) [Cắt tại 1,600 ms]")

    for idx, (ax, loc) in enumerate(zip(axes, locs)):
        df_l = loc["df"]
        h = df_l[df_l["protocol"] == "HTTP"].sort_values("seq")
        m = df_l[df_l["protocol"] == "MQTT"].sort_values("seq")

        ax.plot(h["seq"].values, h["latency_ms"].values, color=PALETTE["http"], lw=0.55,
                alpha=0.88, label="HTTP POST (200 OK)" if idx == 0 else "_nolegend_")
        ax.plot(m["seq"].values, m["latency_ms"].values, color=PALETTE["mqtt"], lw=0.65,
                alpha=0.92, label="MQTT QoS 1 (PUBACK)" if idx == 0 else "_nolegend_")
        ax.set_ylim(150, 1600)
        ax.set_title(f"({chr(97 + idx)}) {loc['short']}\n(1,000 HTTP + 1,000 MQTT)", fontsize=7.2, pad=4)

    # Panel (a) Tòa nhà E3 callout inside spike-free zone
    axes[0].annotate(
        "Đỉnh E3: 4,685.2 ms\n(gói 419; và 4,315.1;\n4,008.9 ms)",
        xy=(419, 1450), xytext=(455, 1130), ha="left", va="center",
        fontsize=5.4, color=PALETTE["http"], weight="bold", zorder=6,
        bbox=dict(boxstyle="round,pad=0.18", fc="white", ec="#FCA5A5", lw=0.55, alpha=1.0),
        arrowprops=dict(arrowstyle="->", color=PALETTE["http"], lw=0.85, zorder=6),
    )
    # Panel (b) Circle K stability + explicit Y-cap note
    axes[1].text(
        0.50, 0.94,
        "Không có gói > 1 s\n(Max HTTP: 801.0 ms)\nTrục Y cắt tại 1,600 ms",
        transform=axes[1].transAxes, ha="center", va="top",
        fontsize=5.55, color=PALETTE["slate"],
        bbox=dict(boxstyle="round,pad=0.20", fc="#F8FAFC", ec=PALETTE["grid"], lw=0.6),
    )
    # Panel (c) Phòng trọ burst callout strictly right of seq=386 spike
    axes[2].annotate(
        "Bùng phát đầu phiên\n(Max 5,932.6 ms, gói 7)\n28 gói >1 s; retry=1 (gói 56)",
        xy=(56, 1390), xytext=(420, 1140), ha="left", va="center",
        fontsize=5.3, color=PALETTE["http"], weight="bold", zorder=6,
        bbox=dict(boxstyle="round,pad=0.18", fc="white", ec="#FCA5A5", lw=0.55, alpha=1.0),
        arrowprops=dict(arrowstyle="->", color=PALETTE["http"], lw=0.85,
                        connectionstyle="arc3,rad=0.14", zorder=6),
    )

    handles, labels = axes[0].get_legend_handles_labels()
    fig.legend(handles, labels, loc="outside upper center", ncol=2, frameon=False, fontsize=7.3)
    save_bundle(fig, plots_dir, "fig2_latency_time_series")


def plot_fig5_throughput_series(plots_dir: Path, locs: List[Dict]) -> None:
    """Fig. 6: Application Goodput per site (seq = 1..1,000) with per-site rolling window."""
    fig, axes = _setup_three_site_panels(2.08, "Thông lượng hữu ích Goodput (kbps)")

    h_all, m_all = [], []
    for idx, (ax, loc) in enumerate(zip(axes, locs)):
        df_l = loc["df"]
        h = df_l[(df_l["protocol"] == "HTTP") & (df_l["status"] == "SUCCESS")].sort_values("seq")
        m = df_l[(df_l["protocol"] == "MQTT") & (df_l["status"] == "SUCCESS")].sort_values("seq")

        h_gp = (h["payload_bytes"] * 8.0) / h["latency_ms"]
        m_gp = (m["payload_bytes"] * 8.0) / m["latency_ms"]
        # Compute 50-packet rolling mean independently per site (no cross-site boundary bleed)
        h_roll = h_gp.rolling(50, min_periods=1).mean()
        m_roll = m_gp.rolling(50, min_periods=1).mean()
        h_all.append(h_gp)
        m_all.append(m_gp)

        ax.plot(m["seq"].values, m_gp.values, color=PALETTE["mqtt"], lw=0.35, alpha=0.28, label="_nolegend_")
        ax.plot(h["seq"].values, h_gp.values, color=PALETTE["http"], lw=0.35, alpha=0.28, label="_nolegend_")
        ax.plot(m["seq"].values, m_roll.values, color=PALETTE["mqtt"], ls="-", lw=1.40,
                label="MQTT" if idx == 0 else "_nolegend_")
        ax.plot(h["seq"].values, h_roll.values, color=PALETTE["http"], ls="--", lw=1.40,
                label="HTTP" if idx == 0 else "_nolegend_")
        ax.set_ylim(0, 2.50)
        ax.set_title(
            f"({chr(97 + idx)}) {loc['short']}\n(TB: {m_gp.mean():.2f} vs {h_gp.mean():.2f} kbps)",
            fontsize=7.2, pad=4,
        )

    # Annotate ห้อง/Phòng trọ initial HTTP rolling dip (min 0.45 kbps at seq=55) cleanly in empty mid-band
    axes[2].annotate(
        "Tụt đầu phiên: 0.45 kbps\n(gói 55; 28/67 gói >1 s)",
        xy=(55, 0.46), xytext=(280, 1.34), ha="left", va="center",
        fontsize=5.35, color=PALETTE["http"], weight="bold", zorder=6,
        bbox=dict(boxstyle="round,pad=0.16", fc="white", ec="#FCA5A5", lw=0.55, alpha=0.98),
        arrowprops=dict(arrowstyle="->", color=PALETTE["http"], lw=0.85, zorder=6),
    )

    m_global = pd.concat(m_all).mean()
    h_global = pd.concat(h_all).mean()
    handles, _ = axes[0].get_legend_handles_labels()
    fig.legend(
        handles,
        [
            f"MQTT QoS 1 – TB trượt 50 gói (Toàn cục: {m_global:.2f} kbps)",
            f"HTTP POST – TB trượt 50 gói (Toàn cục: {h_global:.2f} kbps)",
        ],
        loc="outside upper center", ncol=2, frameon=False, fontsize=7.0,
    )
    save_bundle(fig, plots_dir, "fig5_throughput_time_series")


def plot_fig6_multi_location(plots_dir: Path, locs: List[Dict]) -> None:
    """Fig. 7: Multi-location Mean/Median/P95 RTT (a) and Goodput (b) comparison."""
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(TWO_COL_W, 1.98), constrained_layout=True)

    labels = [l["label"] for l in locs]
    x = np.arange(len(labels))
    w = 0.32

    for idx, proto, col, fill, hatch in [
        (-0.5, "HTTP", PALETTE["http"], PALETTE["http_fill"], "//"),
        (0.5, "MQTT", PALETTE["mqtt"], PALETTE["mqtt_fill"], ""),
    ]:
        means, meds, p95s, gps = [], [], [], []
        for l in locs:
            sub = l["df"][(l["df"]["protocol"] == proto) & (l["df"]["status"] == "SUCCESS")]
            lat = sub["latency_ms"]
            means.append(lat.mean())
            meds.append(lat.median())
            p95s.append(np.percentile(lat, 95))
            gps.append(((sub["payload_bytes"] * 8.0) / lat).mean())

        xpos = x + idx * w
        lbl = "HTTP POST" if proto == "HTTP" else "MQTT QoS 1"
        ax1.bar(xpos, means, w, facecolor=fill, edgecolor=col, hatch=hatch, lw=0.95, label=f"{lbl} (Mean)", zorder=2)
        ax1.scatter(xpos, p95s, marker="D", s=24, facecolor=col, edgecolor="white", lw=0.5, zorder=4,
                    label=f"{lbl} (P95)")
        for xi, mn, md, p95 in zip(xpos, means, meds, p95s):
            ax1.plot([xi - w * 0.36, xi + w * 0.36], [md, md], color=PALETTE["text"], lw=1.4, zorder=5)
            ax1.plot([xi, xi], [mn, p95], color=col, lw=0.9, ls=":", zorder=3)
            ax1.text(xi, p95 + 22, f"{p95:.0f}", ha="center", va="bottom", fontsize=6.4, color=col, weight="bold")
            ax1.text(xi, mn / 2, f"{mn:.0f}", ha="center", va="center", fontsize=6.6, color=PALETTE["text"], weight="bold",
                     bbox=dict(boxstyle="square,pad=0.1", fc="white", alpha=0.85, ec="none"))

        ax2.bar(xpos, gps, w, facecolor=fill, edgecolor=col, hatch=hatch, lw=0.95, label=lbl, zorder=2)
        for xi, gp in zip(xpos, gps):
            ax2.text(xi, gp + 0.04, f"{gp:.2f}", ha="center", va="bottom", fontsize=6.8, color=col, weight="bold")

    ax1.set_xticks(x)
    ax1.set_xticklabels(labels)
    ax1.set_ylabel("Độ trễ RTT (ms)\n[Cột: Mean | Vạch: Med | Thoi: P95]", fontsize=7.6)
    ax1.set_ylim(0, 1120)
    ax1.grid(True, axis="y")
    ax1.legend(loc="upper left", ncol=2, frameon=True, facecolor="white", edgecolor=PALETTE["grid"], fontsize=6.0)
    ax1.set_title("(a) Độ trễ Mean, Median và Phân vị P95 qua 3 địa điểm", fontsize=7.9)

    ax2.set_xticks(x)
    ax2.set_xticklabels(labels)
    ax2.set_ylabel("Thông lượng hữu ích Goodput (kbps)")
    ax2.set_ylim(0, 2.55)
    ax2.grid(True, axis="y")
    ax2.legend(loc="upper left", frameon=True, facecolor="white", edgecolor=PALETTE["grid"], fontsize=6.7)
    ax2.set_title("(b) Thông lượng Goodput trung bình qua 3 địa điểm", fontsize=7.9)

    save_bundle(fig, plots_dir, "fig6_multi_location_combined")


def plot_fig4_overhead(plots_dir: Path, avg_payload: float) -> None:
    """Fig. 8: Transparent protocol framing & header overhead comparison."""
    fig, ax = plt.subplots(figsize=(ONE_COL_W, 2.02), constrained_layout=True)

    cats = ["HTTP/1.1\nPOST", "MQTT QoS 1\n(Toàn khung+PUBACK)", "MQTT QoS 1\n(Header điều khiển)"]
    payloads = np.array([avg_payload, avg_payload, avg_payload])
    overheads = np.array([350.0, 40.0, 4.0])

    x = np.arange(len(cats))
    w = 0.42
    ax.bar(x, payloads, w, label="Payload cảm biến JSON (61.9 B)", color="#CBD5E1", edgecolor=PALETTE["text"], lw=0.85, zorder=2)
    ax.bar(x, overheads, w, bottom=payloads, label="Mào đầu giao thức (Header / Topic / ACK)",
           color=PALETTE["http_fill"], edgecolor=PALETTE["http"], hatch="//", lw=0.85, zorder=2)

    for xi, pl, ov in zip(x, payloads, overheads):
        tot = pl + ov
        pct = ov / tot * 100.0
        ax.text(xi, tot + 12, f"{tot:.1f} B\n({pct:.1f}% OH)", ha="center", va="bottom",
                fontsize=6.5, weight="bold", color=PALETTE["text"])

    ax.set_xticks(x)
    ax.set_xticklabels(cats, fontsize=6.9)
    ax.set_ylabel("Dung lượng gói tin (Bytes)")
    ax.set_ylim(0, 580)
    ax.grid(True, axis="y")
    ax.legend(loc="upper right", frameon=True, facecolor="white", edgecolor=PALETTE["grid"], fontsize=6.0)

    save_bundle(fig, plots_dir, "fig4_overhead_comparison")


def plot_fig7_rssi_vs_latency(plots_dir: Path, locs: List[Dict]) -> None:
    """Fig. 9: CSQ / RSSI vs RTT across locations showing cell-load confounding vs NLOS tail risk."""
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(TWO_COL_W, 1.95), sharex=True, constrained_layout=True)

    loc_styles = {
        "e3": ("Tòa nhà E3 (29288501)", PALETTE["mqtt"], "o"),
        "ck": ("Circle K (28675340)", PALETTE["teal"], "^"),
        "pt": ("Phòng trọ (29820940)", PALETTE["amber"], "s"),
    }

    for ax, proto, title, ylim, note in [
        (ax1, "HTTP", "(a) HTTP POST — Bất ổn đuôi trễ ở E3 & Phòng trọ", (450, 1680),
         "Ngoài khung: E3 (4,685; 4,315; 4,009 ms)\nPhòng trọ (top 3/5 >1.68 s: 5,933; 3,384; 1,983 ms); 33 gói >1 s"),
        (ax2, "MQTT", "(b) MQTT QoS 1 — Nội trạm bất biến (|r| ≤ 0.026)", (180, 530),
         "r nội trạm: E3 (−0.025), CK (+0.021), PT (+0.008)\nChênh giữa trạm (~50 ms) do tải trạm/giờ đo"),
    ]:
        for l in locs:
            key = l["key"]
            lbl, col, mk = loc_styles[key]
            sub = l["df"][(l["df"]["protocol"] == proto) & (l["df"]["status"] == "SUCCESS")]
            ax.scatter(sub["rssi"], sub["latency_ms"], color=col, marker=mk, s=13, alpha=0.45, edgecolors="none", label=lbl)
            mx = sub["rssi"].mean()
            q25, q50, q75 = np.percentile(sub["latency_ms"], [25, 50, 75])
            ax.errorbar(mx, q50, yerr=[[q50 - q25], [q75 - q50]], fmt="D", color=PALETTE["text"],
                        mfc="white", ms=4.5, elinewidth=1.4, capsize=3.5, zorder=5)

        ax.set_ylim(*ylim)
        ax.set_xlim(12, 32.5)
        ax.set_xlabel("Chỉ số tín hiệu 3GPP CSQ (RSSI ≈ 2×CSQ − 113 dBm)")
        ax.set_ylabel("Độ trễ khứ hồi RTT (ms)")
        ax.grid(True, axis="both")
        ax.text(0.03, 0.96, note, transform=ax.transAxes, va="top", ha="left", fontsize=6.1,
                color=PALETTE["slate"], bbox=dict(boxstyle="round,pad=0.2", fc="white", ec=PALETTE["grid"], alpha=0.96))
        ax.set_title(title, fontsize=7.8, pad=6)

    handles, labels = ax1.get_legend_handles_labels()
    fig.legend(handles, labels, loc="upper center", bbox_to_anchor=(0.5, 1.11), ncol=3, frameon=False, fontsize=7.2)

    save_bundle(fig, plots_dir, "fig7_rssi_vs_latency")


def plot_fig_v2_cdf_bimodal(plots_dir: Path, locs: List[Dict]) -> None:
    """Fig. 4 (v2): (a) Full log-scale per-site ECDF up to 6,000 ms; (b) MQTT bimodal & 10 ms step zoom."""
    from matplotlib.ticker import FixedLocator, FixedFormatter

    fig, (ax1, ax2) = plt.subplots(
        1, 2, figsize=(TWO_COL_W, 2.55),
        gridspec_kw={"width_ratios": [1.22, 1.0], "wspace": 0.25},
        constrained_layout=False,
    )
    fig.subplots_adjust(left=0.075, right=0.985, top=0.80, bottom=0.19)

    site_cfg = [
        ("e3", "Tòa nhà E3", "#0B5CAD", "#B64040", "-"),
        ("ck", "Circle K",   "#0F766E", "#D97706", "-."),
        ("pt", "Phòng trọ",  "#4338CA", "#7F1D1D", ":"),
    ]
    by_key = {l["key"]: l["df"] for l in locs}

    # (a) Log-scale ECDF showing all 6 curves + full HTTP heavy tail
    ax1.axvspan(478.26, 530.29, color="#E2E8F0", alpha=0.65, zorder=1)
    ax1.axhline(0.95, color=PALETTE["muted"], ls="--", lw=0.75, zorder=2)
    ax1.text(215, 0.962, "P95", fontsize=6.4, color=PALETTE["slate"], weight="bold")

    for key, label, c_m, c_h, ls in site_cfg:
        df = by_key[key]
        for proto, col, lw, ptag in [("MQTT", c_m, 1.45, "MQTT"), ("HTTP", c_h, 1.35, "HTTP")]:
            vals = np.sort(df[df["protocol"] == proto]["latency_ms"].to_numpy())
            y = np.arange(1, len(vals) + 1) / len(vals)
            ax1.plot(vals, y, color=col, ls="-" if proto == "MQTT" else "--",
                     lw=lw, alpha=0.95 if key == "pt" else 0.85,
                     label=f"{ptag} – {label}", zorder=4 if proto == "MQTT" else 3)

    ax1.set_xscale("log")
    ax1.set_xlim(205, 6600)
    ax1.set_ylim(0.0, 1.03)
    ticks = [250, 400, 600, 1000, 2000, 5000]
    ax1.xaxis.set_major_locator(FixedLocator(ticks))
    ax1.xaxis.set_major_formatter(FixedFormatter([f"{t:,}" for t in ticks]))
    ax1.xaxis.set_minor_locator(FixedLocator([]))
    ax1.set_xlabel("Độ trễ khứ hồi RTT (ms, thang logarit)")
    ax1.set_ylabel("Xác suất tích lũy P(RTT ≤ t)")
    ax1.grid(True, which="major", color=PALETTE["grid"], lw=0.6)
    ax1.text(504, 0.50, "Khoảng trống\n478–530 ms\n(δ = 1.00)", fontsize=5.8,
             ha="center", va="center", color=PALETTE["slate"],
             bbox=dict(boxstyle="round,pad=0.18", fc="white", ec=PALETTE["grid"], alpha=0.92), zorder=5)
    ax1.annotate("Đuôi HTTP\nMax 5,933 ms", xy=(5932.6, 1.0), xytext=(2200, 0.55),
                 fontsize=5.9, color="#7F1D1D", weight="bold",
                 arrowprops=dict(arrowstyle="->", color="#7F1D1D", lw=0.8), zorder=5)
    ax1.set_title("(a) Hàm phân bố tích lũy ECDF theo 3 địa điểm", fontsize=7.8, pad=5)

    handles, labels = ax1.get_legend_handles_labels()
    # Reorder legend into 2 clean rows (3 MQTT top, 3 HTTP bottom)
    order = [0, 2, 4, 1, 3, 5]
    fig.legend([handles[i] for i in order], [labels[i] for i in order],
               loc="upper center", bbox_to_anchor=(0.31, 0.99), ncol=3,
               frameon=False, fontsize=6.2, columnspacing=0.9, handlelength=1.6)

    # (b) MQTT fine histogram (2 ms bins) showing bimodal clusters + 10 ms polling step
    bins = np.arange(220, 366, 2.0)
    for key, label, c_m, _, _ in site_cfg:
        vals = by_key[key].query("protocol == 'MQTT'")["latency_ms"].to_numpy()
        ax2.hist(vals, bins=bins, density=True, histtype="stepfilled",
                 color=c_m, alpha=0.22, edgecolor=c_m, lw=1.05, label=label)

    # Subtle vertical tick lines every 10 ms in Phòng trọ region (230..270)
    for xq in range(230, 271, 10):
        ax2.axvline(xq, color="#CBD5E1", ls=":", lw=0.6, zorder=0)

    ax2.set_xlim(220, 365)
    ax2.set_xlabel("Độ trễ RTT của MQTT QoS 1 (ms, bước cột 2 ms)")
    ax2.set_ylabel("Mật độ xác suất (1/ms)")
    ax2.grid(True, axis="y", color=PALETTE["grid"], lw=0.6)
    ax2.legend(loc="upper right", frameon=True, facecolor="white", edgecolor=PALETTE["grid"], fontsize=6.3)
    ax2.annotate("Phòng trọ: 1 cụm\n(64% |ΔRTT| ≈ bội 10 ms)", xy=(242, 0.095), xytext=(248, 0.112),
                 fontsize=5.75, color="#4338CA", weight="bold",
                 arrowprops=dict(arrowstyle="->", color="#4338CA", lw=0.75))
    ax2.annotate("2 cụm E3 & CK\n(~275 vs ~315 ms)", xy=(312, 0.025), xytext=(282, 0.047),
                 fontsize=5.8, color="#0F766E", weight="bold",
                 arrowprops=dict(arrowstyle="->", color="#0F766E", lw=0.75))
    ax2.set_title("(b) Phân bố hai cụm MQTT & bước lượng tử 10 ms", fontsize=7.8, pad=5)

    save_bundle(fig, plots_dir, "fig_v2_cdf_bimodal")


def plot_fig_v2_timeseries_aligned(plots_dir: Path, locs: List[Dict]) -> None:
    """Fig. 5 (v2): Aligned 2x3 RTT (top) + unbiased ratio-of-sums rolling Goodput (bottom)."""
    fig, axes = plt.subplots(
        2, 3, figsize=(TWO_COL_W, 3.35), sharex="col", sharey="row",
        gridspec_kw={"wspace": 0.11, "hspace": 0.14},
    )
    fig.subplots_adjust(left=0.075, right=0.988, top=0.86, bottom=0.125)

    titles = ["(a) Tòa nhà E3 (Cell 29288501)", "(b) Circle K (Cell 28675340)", "(c) Phòng trọ (Cell 29820940)"]
    clip_y = 1600.0

    for col_idx, loc in enumerate(locs):
        df = loc["df"]
        h = df[df["protocol"] == "HTTP"].sort_values("seq")
        m = df[df["protocol"] == "MQTT"].sort_values("seq")
        ax_top = axes[0, col_idx]
        ax_bot = axes[1, col_idx]

        # Highlight warm-up zone on Phòng trọ
        if loc["key"] == "pt":
            ax_top.axvspan(1, 100, color="#FEF3C7", alpha=0.65, zorder=0)
            ax_bot.axvspan(1, 100, color="#FEF3C7", alpha=0.65, zorder=0)

        # Top: RTT with clipped spike markers
        h_seq = h["seq"].to_numpy()
        h_rtt = h["latency_ms"].to_numpy()
        m_seq = m["seq"].to_numpy()
        m_rtt = m["latency_ms"].to_numpy()

        ax_top.plot(h_seq, np.minimum(h_rtt, clip_y), color=PALETTE["http"], lw=0.65, alpha=0.85, label="HTTP POST (200 OK)")
        ax_top.plot(m_seq, m_rtt, color=PALETTE["mqtt"], lw=0.65, alpha=0.92, label="MQTT QoS 1 (PUBACK)")

        clipped = h_rtt > clip_y
        if np.any(clipped):
            ax_top.scatter(h_seq[clipped], np.full(np.sum(clipped), clip_y - 35),
                           marker="^", s=16, color="#7F1D1D", zorder=5,
                           label="Đỉnh HTTP > 1,600 ms" if col_idx == 0 else None)

        ax_top.set_ylim(0, clip_y + 70)
        ax_top.set_xlim(0, 1000)
        ax_top.set_yticks([0, 500, 1000, 1500])
        ax_top.grid(True, color=PALETTE["grid"], lw=0.55)
        ax_top.set_title(titles[col_idx], fontsize=7.6, pad=4)

        if loc["key"] == "e3":
            ax_top.text(445, 1340, "4 gói >1 s\nMax 4,685 ms", fontsize=5.8, color="#7F1D1D",
                        bbox=dict(boxstyle="round,pad=0.14", fc="white", ec="#F1C4C4", alpha=0.9))
        elif loc["key"] == "ck":
            ax_top.text(500, 1280, "0 gói >1 s\nMax HTTP: 801 ms", fontsize=5.8, ha="center", color=PALETTE["slate"],
                        bbox=dict(boxstyle="round,pad=0.14", fc="white", ec=PALETTE["grid"], alpha=0.9))
        else:
            ax_top.annotate("Warm-up (1–100)\n28/29 gói >1 s\nMax 5,933 ms; retry=1",
                            xy=(85, 1380), xytext=(445, 1265), fontsize=5.6, color="#7F1D1D",
                            bbox=dict(boxstyle="round,pad=0.14", fc="white", ec="#F1C4C4", alpha=0.92),
                            arrowprops=dict(arrowstyle="->", color="#B64040", lw=0.75))

        # Bottom: Rolling 50-packet unbiased Ratio-of-Sums Goodput (sum bits / sum RTT)
        for sub, col, lbl in [(m, PALETTE["mqtt"], "MQTT QoS 1 (TB trượt 50 gói)"),
                              (h, PALETTE["http"], "HTTP POST (TB trượt 50 gói)")]:
            bits = sub["payload_bytes"].to_numpy() * 8.0
            rtts = sub["latency_ms"].to_numpy()
            seqs = sub["seq"].to_numpy()
            inst_gp = bits / rtts
            win = 50
            csum_b = np.cumsum(np.insert(bits, 0, 0.0))
            csum_t = np.cumsum(np.insert(rtts, 0, 0.0))
            roll_gp = (csum_b[win:] - csum_b[:-win]) / (csum_t[win:] - csum_t[:-win])
            ax_bot.plot(seqs, inst_gp, color=col, lw=0.32, alpha=0.22)
            ax_bot.plot(seqs[win - 1:], roll_gp, color=col, lw=1.35, label=lbl)

        gp_m = (m["payload_bytes"].sum() * 8.0) / m["latency_ms"].sum()
        gp_h = (h["payload_bytes"].sum() * 8.0) / h["latency_ms"].sum()
        ax_bot.text(970, 2.32, f"MQTT {gp_m:.2f} | HTTP {gp_h:.2f} kbps",
                    ha="right", va="top", fontsize=5.8, color=PALETTE["slate"],
                    bbox=dict(boxstyle="round,pad=0.12", fc="white", ec=PALETTE["grid"], alpha=0.9))
        if loc["key"] == "pt":
            ax_bot.text(125, 0.25, "Đáy warm-up:\n0.45 kbps (seq 55)", fontsize=5.6, color="#7F1D1D")

        ax_bot.set_ylim(0, 2.55)
        ax_bot.set_yticks([0.0, 0.5, 1.0, 1.5, 2.0, 2.5])
        ax_bot.set_xticks([0, 250, 500, 750, 1000])
        ax_bot.grid(True, color=PALETTE["grid"], lw=0.55)

    axes[0, 0].set_ylabel("Độ trễ RTT (ms)\n[Cắt tại 1,600 ms]", fontsize=7.4)
    axes[1, 0].set_ylabel("Goodput giao thức\n(kbps, tỷ số tổng)", fontsize=7.4)
    fig.supxlabel("Chỉ số gói tin seq tại mỗi địa điểm (1,000 HTTP + 1,000 MQTT mỗi điểm)", fontsize=7.8, y=0.025)

    h0, l0 = axes[0, 0].get_legend_handles_labels()
    fig.legend(h0, l0, loc="upper center", bbox_to_anchor=(0.5, 0.985), ncol=3, frameon=False, fontsize=7.0)

    save_bundle(fig, plots_dir, "fig_v2_timeseries_aligned")


def plot_fig_v2_csq_spearman(plots_dir: Path, locs: List[Dict]) -> None:
    """Fig. 6 (v2): CSQ vs RTT scatter with 100-sample direct Spearman rho & Simpson's paradox."""
    from scipy.stats import spearmanr

    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(TWO_COL_W, 2.50), gridspec_kw={"wspace": 0.20})
    fig.subplots_adjust(left=0.08, right=0.985, top=0.80, bottom=0.19)

    site_styles = [
        ("e3", "Tòa nhà E3 (29288501)", "#0B5CAD", "o"),
        ("ck", "Circle K (28675340)",   "#0F766E", "^"),
        ("pt", "Phòng trọ (29820940)",  "#B7791F", "s"),
    ]
    by_key = {l["key"]: l["df"] for l in locs}
    rng = np.random.default_rng(7)

    for ax, proto, ylim, title in [
        (ax1, "HTTP", (480, 1550), "(a) HTTP POST — Đuôi trễ tại E3 & Phòng trọ"),
        (ax2, "MQTT", (200, 505),  "(b) MQTT QoS 1 — Nội trạm bất biến (n = 100/điểm)"),
    ]:
        sp_parts = []
        c300, r300 = [], []
        for key, label, col, mk in site_styles:
            sub = by_key[key].query("protocol == @proto").sort_values("seq")
            # Direct AT+CSQ samples (seq mod 10 == 1)
            sub100 = sub[sub["seq"] % 10 == 1]
            c_dir = sub100["rssi"].to_numpy(dtype=float)
            r_dir = sub100["latency_ms"].to_numpy(dtype=float)
            c300.append(c_dir)
            r300.append(r_dir)
            rho, pval = spearmanr(c_dir, r_dir)
            short = {"e3": "E3", "ck": "CK", "pt": "PT"}[key]
            sp_parts.append(f"{short}: {rho:+.3f}")

            # Plot subtle background points (all 1,000) + crisp foreground 100 direct readings
            jit_all = rng.uniform(-0.22, 0.22, size=len(sub))
            ax.scatter(sub["rssi"] + jit_all, np.minimum(sub["latency_ms"], ylim[1] - 10),
                       s=4.5, alpha=0.14, color=col, edgecolors="none", zorder=2)
            jit_100 = rng.uniform(-0.18, 0.18, size=len(sub100))
            ax.scatter(c_dir + jit_100, np.minimum(r_dir, ylim[1] - 10),
                       s=11, alpha=0.65, color=col, marker=mk, edgecolors="white", linewidths=0.25,
                       label=label, zorder=3)

            # Intra-cell median & IQR diamond at mean CSQ
            med_c = float(np.mean(c_dir))
            q25, med_r, q75 = np.percentile(sub["latency_ms"], [25, 50, 75])
            ax.errorbar(med_c, med_r, yerr=[[med_r - q25], [q75 - med_r]],
                        fmt="D", ms=4.8, color="#0F172A", mfc=col, mec="#0F172A",
                        elinewidth=1.35, capsize=3, zorder=5)

        if proto == "HTTP":
            note = "Ngoài khung: 33 gói >1 s (E3: 4, PT: 29)\nMax 5,933 ms (PT); 0 gói >1 s tại Circle K"
        else:
            rho_p, p_p = spearmanr(np.concatenate(c300), np.concatenate(r300))
            note = (f"Spearman ρ (n=100/điểm): {', '.join(sp_parts)} (p > 0.47)\n"
                    f"Gộp 300 mẫu: ρ = {rho_p:+.3f} (p < 10⁻¹⁶) — Nghịch lý Simpson")

        ax.set_ylim(*ylim)
        ax.set_xlim(12.2, 32.3)
        ax.set_xlabel("Chỉ số tín hiệu 3GPP CSQ (RSSI ≈ 2×CSQ − 113 dBm)")
        ax.set_ylabel("Độ trễ khứ hồi RTT (ms)")
        ax.grid(True, color=PALETTE["grid"], lw=0.55)
        ax.text(0.025, 0.96, note, transform=ax.transAxes, va="top", ha="left", fontsize=5.85,
                color=PALETTE["slate"],
                bbox=dict(boxstyle="round,pad=0.18", fc="white", ec=PALETTE["grid"], alpha=0.95), zorder=6)
        ax.set_title(title, fontsize=7.6, pad=5)

    handles, labels = ax1.get_legend_handles_labels()
    fig.legend(handles, labels, loc="upper center", bbox_to_anchor=(0.5, 0.985), ncol=3, frameon=False, fontsize=7.0)

    save_bundle(fig, plots_dir, "fig_v2_csq_spearman")


def generate_all_plots(_csv_file: str | None = None) -> None:
    """Run full verified IEEE plotting pipeline from raw 4G LTE CSV datasets."""
    apply_ieee_rcparams()
    base_dir = Path(__file__).resolve().parent
    plots_dir = base_dir / "plots"

    locs, df_all = load_three_locations(base_dir)
    df_valid = df_all[df_all["status"] == "SUCCESS"].copy()
    summary = compute_and_save_stats(base_dir, locs, df_all)
    stats = summary["global"]

    plot_fig0_architecture(plots_dir)
    plot_fig_flowchart(plots_dir)
    plot_fig_testbed_evidence(plots_dir, locs)
    plot_fig1_and_fig3_combined(plots_dir, df_valid, stats)
    plot_fig2_latency_series(plots_dir, locs)
    plot_fig5_throughput_series(plots_dir, locs)
    plot_fig6_multi_location(plots_dir, locs)
    plot_fig4_overhead(plots_dir, stats["HTTP"]["avg_payload_bytes"])
    plot_fig7_rssi_vs_latency(plots_dir, locs)
    plot_fig_v2_cdf_bimodal(plots_dir, locs)
    plot_fig_v2_timeseries_aligned(plots_dir, locs)
    plot_fig_v2_csq_spearman(plots_dir, locs)
    print("[DONE] All IEEE vector SVG + 600 DPI PNG figures generated successfully.")


if __name__ == "__main__":
    generate_all_plots()
