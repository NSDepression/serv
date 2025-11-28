# SERV on Vicharak Shrike-lite

This guide explains how to run the SERV RISC-V core on the [Vicharak Shrike-lite](https://github.com/vicharak-in/shrike-lite) board.

## Board Overview

The Shrike-lite is a low-cost development board featuring:
- **FPGA**: Renesas Forge SLG47910 (1120 LUTs, 1120 flip-flops)
- **MCU**: RP2040 (dual-core ARM Cortex-M0+)
- **GPIO**: 14 exposed FPGA pins
- **LEDs**: 2 user LEDs
- **Interface**: USB Type-C for power and programming

## Prerequisites

### Required Software

1. **FuseSoC**: For managing the SERV project
```bash
pip3 install fusesoc
```

2. **Yosys**: For Verilog synthesis
```bash
# On Ubuntu/Debian
sudo apt-get install yosys

# Or build from source
git clone https://github.com/YosysHQ/yosys.git
cd yosys
make
sudo make install
```

3. **ForgeFPGA Workshop**: Renesas' development tool for the SLG47910
   - Download from [Renesas website](https://www.renesas.com/en/products/slg47910)
   - This is a GUI tool required for place-and-route and bitstream generation
   - The tool includes Yosys integration

4. **Shrike Firmware**: For programming the FPGA via RP2040
   - Follow the instructions at [Shrike-lite Getting Started](https://github.com/vicharak-in/shrike-lite)

## Build Process

### Step 1: Generate Verilog with FuseSoC

The ForgeFPGA toolchain uses a different workflow than typical FPGAs. We'll use FuseSoC to prepare the project, then complete the build in ForgeFPGA Workshop.

```bash
# Navigate to your workspace
cd /path/to/workspace

# Add SERV library to FuseSoC
fusesoc library add serv /path/to/serv

# Run FuseSoC to generate the design files
fusesoc run --target=shrike_lite award-winning:serv:servant
```

This will synthesize the design using Yosys and prepare the Verilog files.

### Step 2: Import into ForgeFPGA Workshop

Since the ForgeFPGA uses a GUI-based IO Planner for pin assignments, you'll need to:

1. **Open ForgeFPGA Workshop**

2. **Create a new project** or import the generated Verilog files:
   - The main file is `servant_shrike_lite.v`
   - Include all files from the FuseSoC build directory

3. **Configure Pin Assignments** using the IO Planner:
   - `i_clk`: Connect to the FPGA's internal oscillator (50 MHz) or an external clock pin
   - `q`: Connect to a GPIO pin for UART output (e.g., GPIO pin routed to RP2040 or external header)

   Pin assignments in ForgeFPGA use the `(* iopad_external_pin *)` attribute already present in the Verilog code.

4. **Run Synthesis** in ForgeFPGA Workshop
   - The tool will use Yosys for synthesis

5. **Generate Bitstream**
   - This performs place-and-route and creates the `.bin` file for programming

### Step 3: Program the FPGA

1. **Connect the Shrike-lite** board via USB

2. **Flash the RP2040 firmware** if not already done:
   - Download `shrike_rp2350.uf2` from the Shrike-lite repository
   - Enter bootloader mode and copy the UF2 file to the RP2040

3. **Program the FPGA bitstream**:

   Using the Python script on the RP2040:
   ```python
   import shrike
   shrike.flash('servant.bin')  # Use your bitstream filename
   ```

   Or use the Shrike CLI tool if available.

## Verifying the Design

The default configuration runs a "hello world" program that outputs text via UART:

1. **Connect to the UART output**:
   - The `q` output can be monitored on the GPIO pin you assigned in the IO Planner
   - Default baud rate: Based on your clock frequency (check `servant_shrike_lite.v`)

2. **Expected output**:
   - The design will output the preloaded program (`zephyr_hello.hex` by default)
   - You should see serial output on the configured GPIO pin

## Customization

### Changing the Program

To run a different program, modify the `memfile` parameter when running FuseSoC:

```bash
fusesoc run --target=shrike_lite award-winning:serv:servant --memfile=blinky.hex
```

Available programs in `sw/`:
- `blinky.hex`: Simple LED blinker
- `zephyr_hello.hex`: Zephyr "Hello World"

### Adjusting Memory Size

The default memory size is 8 KiB. To change it:

```bash
fusesoc run --target=shrike_lite award-winning:serv:servant --memsize=16384
```

### Clock Configuration

The current design uses a simple clock divider from the 50 MHz internal oscillator. You may want to:
- Use an external clock source
- Adjust the clock divider in `servant_shrike_lite.v`
- Implement a PLL if needed (check ForgeFPGA documentation)

## Resources

- **Shrike-lite GitHub**: https://github.com/vicharak-in/shrike-lite
- **Shrike FPGA Examples**: https://github.com/vicharak-in/shrike_fpga
- **ForgeFPGA Documentation**: https://www.renesas.com/en/products/slg47910
- **SERV Documentation**: https://github.com/olofk/serv

## Troubleshooting

### Synthesis Errors

If you encounter synthesis errors:
- Check that all required files are included in the ForgeFPGA project
- Verify the Verilog attributes are correctly set
- Review the FuseSoC build output for warnings

### Pin Assignment Issues

- Use the ForgeFPGA IO Planner to verify all external pins are properly assigned
- Check that `i_clk` is connected to a valid clock source
- Ensure `q` is routed to an accessible GPIO pin

### Programming Failures

- Verify the RP2040 firmware is correctly installed
- Check USB connection and permissions
- Ensure the bitstream file is valid (no synthesis/P&R errors)

## Notes

- The ForgeFPGA SLG47910 has limited resources (1120 LUTs), which is sufficient for SERV but may limit additional peripherals
- The current implementation uses a clock divider; for better performance, consider using the FPGA's PLL resources
- Pin assignments must be completed in the ForgeFPGA Workshop GUI; there is no text-based constraint file (.pcf/.xdc) support

## Quick Start Summary (Linux)

```bash
# 1. Install dependencies
pip3 install fusesoc
sudo apt-get install yosys

# 2. Add SERV to FuseSoC
fusesoc library add serv /path/to/serv

# 3. Generate design
fusesoc run --target=shrike_lite award-winning:serv:servant

# 4. Import to ForgeFPGA Workshop (GUI)
#    - Open generated Verilog files
#    - Assign pins using IO Planner
#    - Generate bitstream

# 5. Program FPGA
#    - Use Shrike Python tools to flash the .bin file
```

For detailed hardware documentation and pin assignments, refer to the [Shrike-lite hardware repository](https://github.com/vicharak-in/shrike-lite).
