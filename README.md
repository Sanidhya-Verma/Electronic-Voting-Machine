# Electronic-Voting-Machine
Verilog HDL implementation of an Electronic Voting Machine (EVM) deployed on PYNQ-Z2 FPGA

# Secure FSM-Controlled Electronic Voting Machine (PYNQ-Z2 FPGA)

A modular, hardware-enforced Electronic Voting Machine (EVM) implemented in Verilog HDL and verified on the **Xilinx PYNQ-Z2 (`xc7z020clg400-1`)** FPGA.

Unlike basic counter-based voting demos, this design enforces election integrity directly in digital logic: mechanical switch debouncing, single-vote-per-voter locking (100 voters), multi-button tamper detection, Presiding Officer PIN authentication, and strict ballot secrecy until results are declared.

---

## Key Features
* **100-Voter Duplicate Prevention:** 100-bit hardware token bitmap (`voter_token_ram.v`) supporting Voter IDs `0–99`; once a voter casts a ballot, their ID is locked until a new election starts.
* **4-State Master Control FSM:** Manages `IDLE`, `ACTIVE`, `FAULT`, and `RESULTS` phases with live status on `LD0–LD3`.
* **Presiding Officer PIN Lock:** Sequential 4-button authentication (`BTN2 -> BTN0 -> BTN3 -> BTN1`) required to start polling, recover from a tamper fault, or declare results.
* **Noise & Tamper Immunity:** 1 kHz shift-register debouncer with single-cycle rising-edge pulse generation (`button_conditioner.v`) and simultaneous multi-button fault lockout (`fault_detector.v`).
* **8-Bit Overflow-Protected Counters:** Tracks Candidate A, Candidate B, Candidate C, NOTA, and Total Votes (up to 255 votes each).
* **Ballot Secrecy & Live VIO Interface:** Integrates Xilinx Vivado VIO (`vio_0`) with a hardware blanking gate (`safe_tally`) that holds all tallies at `0` until the `RESULTS` state.
* **Visible LED Feedback:** 0.5-second pulse stretchers on RGB `LED4` flash **Green** on a valid vote and **Red** on a wrong Officer PIN press.

---

## Repository Structure
```text
├── src/
│   ├── clk_div_debounce.v     # 125 MHz to 1 kHz (1 ms) tick generator
│   ├── button_conditioner.v   # 4-bit shift-register debouncer & edge detector
│   ├── fault_detector.v       # Simultaneous multi-button tamper detector
│   ├── voter_token_ram.v      # 100-bit Voter ID (0-99) lock bitmap
│   ├── pin_lock_fsm.v         # 4-step sequential Presiding Officer PIN lock
│   ├── master_election_fsm.v  # Main 4-state election controller
│   ├── vote_counters.v        # 5x 8-bit synchronous vote counters & tally mux
│   └── evm_top.v              # Top-level wrapper, LED timers & VIO instantiation
├── sim/
│   └── tb_evm_top.v           # Full-system behavioral testbench
├── constraints/
│   └── pynq_z2_evm.xdc        # PYNQ-Z2 pin & 125 MHz clock constraints
├── docs/
│   └── EVM_Project_Report.pdf # Full design report, schematics & waveforms
└── create_evm_project.tcl     # One-click Vivado project & VIO IP builder
