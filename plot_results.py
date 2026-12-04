import os
import sys

# Wrapper ensuring plot_results.py executes the IEEE publication-ready generator
script_dir = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, script_dir)

from generate_ieee_plots import generate_all_plots

if __name__ == '__main__':
    csv_file = sys.argv[1] if len(sys.argv) > 1 else os.path.join("data", "toa_nha_e3", "results_1000_e3.csv")
    print(f"[*] Running IEEE Publication Plotting Pipeline on: {csv_file}")
    generate_all_plots(csv_file)
