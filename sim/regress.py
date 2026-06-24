from pathlib import Path
import re
import subprocess
import sys


SIM_DIR = Path(__file__).resolve().parent
QUESTA = Path(r"G:\Softwares\QuestaSim\win64\vsim.exe")
DEFAULT_TESTS = ["apb_test"]


def run_test(test_name):
    cmd = [
        str(QUESTA),
        "-c",
        "-do",
        f"do compile.do; set TEST {test_name}; do run.do",
    ]

    print(f"\n=== Running {test_name} ===")
    result = subprocess.run(
        cmd,
        cwd=SIM_DIR,
        text=True,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
    )

    log_path = SIM_DIR / f"{test_name}.log"
    passed, details = analyze_log(log_path)

    if result.returncode != 0:
        passed = False
        details.append(f"vsim returned {result.returncode}")

    print(f"{test_name}: {'PASS' if passed else 'FAIL'}")
    for detail in details:
        print(f"  {detail}")

    if not passed:
        print("  Last simulator output lines:")
        for line in result.stdout.splitlines()[-12:]:
            print(f"    {line}")

    return passed


def analyze_log(log_path):
    if not log_path.exists():
        return False, [f"missing log: {log_path.name}"]

    text = log_path.read_text(errors="replace")
    details = []

    uvm_error = extract_count(text, r"UVM_ERROR\s*:\s*(\d+)")
    uvm_fatal = extract_count(text, r"UVM_FATAL\s*:\s*(\d+)")
    sim_errors = extract_count(text, r"Errors:\s*(\d+)")
    coverage = re.search(r"APB functional coverage = ([0-9.]+)%", text)

    if uvm_error is not None:
        details.append(f"UVM_ERROR={uvm_error}")
    if uvm_fatal is not None:
        details.append(f"UVM_FATAL={uvm_fatal}")
    if sim_errors is not None:
        details.append(f"sim_errors={sim_errors}")
    if coverage:
        details.append(f"coverage APB={coverage.group(1)}%")
    else:
        details.append("coverage summary not found")

    passed = (
        uvm_error == 0
        and uvm_fatal == 0
        and sim_errors == 0
        and coverage is not None
    )

    return passed, details


def extract_count(text, pattern):
    match = re.search(pattern, text)
    if not match:
        return None
    return int(match.group(1))


def main():
    if not QUESTA.exists():
        print(f"ERROR: Questa executable not found: {QUESTA}")
        return 1

    tests = sys.argv[1:] if len(sys.argv) > 1 else DEFAULT_TESTS
    results = [run_test(test) for test in tests]

    passed = sum(1 for result in results if result)
    total = len(results)

    print("\n=== Regression Summary ===")
    print(f"PASS {passed}/{total}")

    return 0 if passed == total else 1


if __name__ == "__main__":
    raise SystemExit(main())

