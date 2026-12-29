# APB UVM Slave

SystemVerilog APB slave and UVM verification environment.

## Features

- 32-bit address and data interface with register and memory behavior
- Configurable wait states and slave error handling
- UVM driver, monitor, sequencer, scoreboard and functional coverage
- Write, read, mixed read/write and slave-error test classes
- Interface protocol assertions

## Requirements

Use a SystemVerilog simulator with UVM support. For Questa, set `UVM_HOME` to the UVM source directory and run from the repository root.

```text
python scripts/check_project.py
vsim -c -do "do sim/questa.do apb_test"
vsim -c -do "do sim/questa.do apb_write_test"
vsim -c -do "do sim/questa.do apb_read_test"
vsim -c -do "do sim/questa.do apb_read_write_test"
vsim -c -do "do sim/questa.do apb_slverr_test"
```

The default `apb_test` runs all four configurations. Compilation and simulation should be verified in your simulator installation.

## Project layout

```text
rtl/apb_slave_design.sv       APB slave DUT
tb/apb_interface.sv           Interface and assertions
tb/apb_uvm_pkg.sv             UVM package and class include order
tb/classes/                   UVM components and tests
tb/apb_top.sv                 Clock, reset, DUT and UVM entry point
sim/questa.do                 Questa compile and run script
scripts/check_project.py      Source-tree checks
docs/requirements.md           Project notes
docs/images/apb-waveform.png   APB waveform capture
```

## Waveform capture

![APB simulation waveform](docs/images/apb-waveform.png)
