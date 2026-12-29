# APB project notes

The RTL models an APB slave with 32-bit addresses and data, register accesses, configurable wait states and slave errors. The interface includes protocol assertions.

The UVM environment contains a transaction, sequence, sequencer, driver, monitor, agent, scoreboard and coverage subscriber. Tests cover writes, reads, mixed traffic and slave errors. The default test runs all four configurations.

Simulation requires a SystemVerilog simulator with UVM support. The repository structure checker does not compile or simulate the design.
