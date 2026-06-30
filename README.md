# FPGA Digital Clock — DE10-Standard (VHDL)

A fully functional 24-hour digital clock implemented in VHDL on the **DE10-Standard board**
(Cyclone V FPGA), driven by the board's 50 MHz system clock. Displays hours, minutes,
and seconds across all six 7-segment displays with asynchronous key-press controls for
reset and real-time time-setting via switches.

> Built for ECE/ENGI 5500: Digital Systems, Memorial University of Newfoundland.

---

## Demo

[![FPGA Digital Clock Demo 1](https://img.youtube.com/vi/eIKizxVvWFI/maxresdefault.jpg)](https://www.youtube.com/watch?v=eIKizxVvWFI)

*Click to watch Demo 1 - clock running on hardware, including rollover.*

[![FPGA Digital Clock Demo 2](https://img.youtube.com/vi/5ehS_Berhs4/maxresdefault.jpg)](https://www.youtube.com/watch?v=5ehS_Berhs4)

*Click to watch Demo 2 - clock running on hardware, including live time-set*

---

## Features

- 24-hour clock display: `HH:MM:SS` across HEX5–HEX0
- Driven by 50 MHz clock with a 50,000,000-cycle counter generating a precise 1-second tick
- **KEY(0)** — asynchronous reset to `00:00:00`
- **KEY(2)** — asynchronously set hours from switches SW(7:0), seconds reset to 00
- **KEY(3)** — asynchronously set minutes from switches SW(7:0), seconds reset to 00
- Switch values SW(7:4) = tens digit, SW(3:0) = ones digit for intuitive time entry
- Correct rollover: seconds → minutes → hours → midnight wrap (86399 → 0)

---

## How it works

### Time representation

Rather than chaining six separate counters, the design uses a single **`current_second`
integer** (range 0 to 86400 — total seconds in a day). Hours, minutes, and seconds are
derived combinatorially:

```
hour = current_second / 3600
min  = (current_second mod 3600) / 60
sec  = (current_second mod 3600) mod 60
```

This eliminates cascaded carry logic between digit counters and makes rollover trivial —
when `current_second` reaches 86399 it resets to 0 (midnight wrap).

### 1-second tick generation

A `second` counter increments on every rising clock edge. When it reaches 50,000,000
(= 1 second at 50 MHz) it resets to 0 and `current_second` increments by 1.

### Asynchronous key handling

All three keys are in the process sensitivity list alongside `CLOCK_50`, making them
fully asynchronous — they take effect immediately regardless of clock state.

### Time-setting logic

**Setting hours (KEY(2) pressed):**
```
current_second = (SW_tens * 10 + SW_ones) * 3600
```
Validated — only accepted if value < 24. Seconds reset to 00 implicitly.

**Setting minutes (KEY(3) pressed):**
```
current_second = (current_second / 3600) * 3600 + (SW_tens * 10 + SW_ones) * 60
```
Preserves the current hour, replaces minutes, resets seconds to 00.
Validated — only accepted if value < 60.

---

## System Architecture

```
CLOCK_50 ──► [50,000,000 cycle divider] ──► current_second (0–86399)
                                                      │
                                   ┌──────────────────┼──────────────────┐
                                   ▼                  ▼                  ▼
                                /3600             mod 3600            mod 60
                                hour                min                 sec
                                   │                  │                  │
                              [Hex.vhd]          [Hex.vhd]          [Hex.vhd]
                                   │                  │                  │
                              HEX5, HEX4         HEX3, HEX2         HEX1, HEX0

KEY(0) ──► async reset  → current_second = 0
KEY(2) ──► async set hr → current_second = SW_value * 3600
KEY(3) ──► async set min→ current_second = (hour * 3600) + SW_value * 60
```

---

## VHDL Modules

| File | Entity | Description |
|---|---|---|
| `Lab5.vhd` | `Lab5` | Top-level — clock counter, key handling, time extraction, component wiring |
| `Hex.vhd` | `Hex` | BCD-to-7-segment decoder — takes integer 0–59, drives two HEX displays as a 14-bit output vector |

### Hex component interface

```vhdl
entity Hex is
    port(
        clk    : in  std_logic;
        digit  : in  integer range 0 to 60;
        output : out std_logic_vector(13 downto 0)
        -- output(13 downto 7) = tens digit
        -- output(6  downto 0) = ones digit
    );
end Hex;
```

Instantiated three times — for hours, minutes, seconds — keeping the top level clean.

---

## Simulation

Simulating at 50 MHz is impractical for observing rollover. The approach used:

1. Temporarily change the second threshold from `50000000` to `1` so every clock
   cycle = 1 simulated second
2. Use KEY(2)/KEY(3) to preset time near a boundary (e.g. 23:59) to observe rollover
   within a short simulation run
3. Restore `50000000` before synthesis

![Simulation Waveform](docs/waveform_clock.png)
<!-- TODO: ModelSim screenshot showing clk, current_second, hour, min, sec,
     and HEX outputs rolling over correctly -->

---

## How to Simulate (ModelSim)

```bash
vlib work
vcom src/Hex.vhd src/Lab5.vhd
vcom tb/Lab5_tb.vhd
vsim work.Lab5_tb
add wave -r /*
run 5000ns
```

> Compile `Hex.vhd` before `Lab5.vhd` — the top level depends on the component.

---

## How to Synthesize (Quartus Prime)

1. Open Quartus Prime → **New Project** → target device: `5CSXFC6D6F31C6` (DE10-Standard)
2. Add `src/Hex.vhd` and `src/Lab5.vhd`
3. Set `Lab5` as the top-level entity
4. Assign pins per the DE10-Standard pin assignment file
5. **Processing → Start Compilation**
6. **Tools → Programmer** → program the `.sof` to the board

---

## Repository Structure

```
fpga-digital-clock/
├── src/
│   ├── Lab5.vhd        ← top-level clock design
│   └── Hex.vhd         ← BCD to 7-segment decoder component
├── tb/
│   └── Lab5_tb.vhd     ← testbench (use 1-cycle second threshold for simulation)
├── docs/
│   └── waveform_clock.png
└── README.md
```

---

## Tools Used

VHDL · ModelSim · Quartus Prime · DE10-Standard (Cyclone V) · 50 MHz clock domain

---

## License

MIT
