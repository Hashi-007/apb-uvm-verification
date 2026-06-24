# APB UVM Verification Environment

This repository contains a standalone UVM verification environment for a simple APB memory slave. It drives APB read/write transfers, monitors completed bus transactions, checks read data with a scoreboard, collects functional coverage, and runs a 30-case directed/random sequence.

## What Is Included

```text
apb_slave.sv        APB memory slave DUT
apb_if.sv           APB interface with protocol assertions
apb_seq_item.sv     APB sequence item
apb_sequence.sv     30-case APB verification sequence
apb_sequencer.sv    APB sequencer
apb_driver.sv       Active APB driver
apb_monitor.sv      Passive APB monitor
apb_agent.sv        APB agent
apb_scoreboard.sv   Reference memory scoreboard
apb_coverage.sv     Functional coverage collector
apb_env.sv          UVM environment
apb_test.sv         UVM test
tb_top.sv           Testbench top
sim/                Questa compile/run/regression scripts
```

## Testbench Architecture

```text
apb_30_test_sequence
        |
        v
 APB sequencer -> APB driver -> APB slave DUT
                         |
                         v
                    APB monitor
                    /        \
             scoreboard    coverage
```

The scoreboard keeps a reference memory model. Writes update the expected memory, and reads compare DUT `PRDATA` against the expected value for the addressed word.

## Main Test Content

The default `apb_test` runs `apb_30_test_sequence`, which covers:

- reset/default reads
- basic write/read
- immediate write-read to catch stale read data
- low/high boundary addresses
- address-region coverage
- repeated writes to the same address
- back-to-back writes and reads
- all-zero, all-one, alternating, walking-one, and walking-zero data patterns
- sequential and reverse-order access patterns
- data retention after unrelated writes
- random write/read stress traffic

## Assertions And Coverage

`apb_if.sv` includes simple APB protocol assertions:

- setup phase followed by access phase
- `PENABLE` requires `PSEL`
- address stable from setup to access
- write data stable from setup to access
- `PWRITE` stable from setup to access

`apb_coverage.sv` samples:

- read/write transfer type
- address regions
- address alignment
- write data ranges
- slave error status
- transfer type vs address region cross

## How To Run

From a Windows terminal:

```bat
cd /d G:\DV\axi_lite_to_apb_bridge_uvm\legacy_apb_uvm\sim
python regress.py
```

Or run Questa directly:

```bat
G:\Softwares\QuestaSim\win64\vsim.exe -c -do "do compile.do; set TEST apb_test; do run.do"
```

Expected result:

```text
=== Regression Summary ===
PASS 1/1
```

The simulator log is written to `sim/apb_test.log`.

## Notes

- APB address width is 10 bits.
- APB data width is 32 bits.
- The slave is a zero-wait-state memory model.
- `PSLVERR` is tied low in this legacy project, so the error coverage bin only records no-error transfers.

