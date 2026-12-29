#!/usr/bin/env python3
"""Check APB project files and package includes."""
from pathlib import Path
import re
import sys

root = Path(__file__).resolve().parents[1]
required = ["rtl/apb_slave_design.sv", "tb/apb_interface.sv", "tb/apb_uvm_pkg.sv",
            "tb/apb_top.sv", "sim/questa.do", "docs/requirements.md",
            "docs/images/apb-waveform.png"]
errors = [f"Missing {name}" for name in required if not (root / name).is_file()]
pkg = root / "tb/apb_uvm_pkg.sv"
if pkg.is_file():
    for name in re.findall(r'`include\s+"([^"]+)"', pkg.read_text(encoding="utf-8")):
        if name != "uvm_macros.svh" and not (root / "tb" / name).is_file():
            errors.append(f"Missing include: {name}")
if errors:
    print("\n".join(errors))
    sys.exit(1)
print("APB project structure checks passed.")
