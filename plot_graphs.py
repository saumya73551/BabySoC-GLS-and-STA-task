import csv, os
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

def load(path):
    with open(path) as f:
        return list(csv.DictReader(f))

ref  = load("sta_output/ref/summary.csv")
mine = load("sta_output/mine/summary.csv")
corners = [r["corner"] for r in ref]
x = list(range(len(corners)))
os.makedirs("graphs", exist_ok=True)

for key, title in [("worst_setup", "Worst Setup Slack"),
                   ("worst_hold",  "Worst Hold Slack"),
                   ("wns", "WNS"),
                   ("tns", "TNS")]:
    plt.figure(figsize=(11, 5))
    plt.plot(x, [float(r[key]) for r in ref],  "o-", label="Reference (10 ns, no uncertainty)")
    plt.plot(x, [float(r[key]) for r in mine], "s-", label="Mine (8.25 ns, setup 0.40 / hold 0.10)")
    plt.xticks(x, corners, rotation=60, ha="right")
    plt.ylabel("ns")
    plt.title(title + " vs corner")
    plt.grid(True)
    plt.legend()
    plt.tight_layout()
    plt.savefig("graphs/%s.png" % key, dpi=150)
    plt.close()
print("graphs saved in ./graphs")
