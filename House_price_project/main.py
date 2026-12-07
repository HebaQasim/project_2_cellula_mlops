# Entry point of the project: one command runs everything.
# It asks DVC to run the pipeline in dvc.yaml (preprocess -> train -> evaluate).
# DVC only reruns the stages whose inputs changed, and keeps dvc.lock up to date.

import json
import subprocess

subprocess.run(["dvc", "repro"], check=True)

with open("reports/metrics.json") as f:
    metrics = json.load(f)

print("\nFinal metrics:")
for name, value in metrics.items():
    print(f"{name}: {value:,.2f}")