// SPDX-License-Identifier: ISC
/*
 * Servant wrapper for Vicharak Shrike-lite board
 * https://github.com/vicharak-in/shrike-lite
 *
 * Board features:
 * - Renesas Forge FPGA SLG47910 (1120 LUTs)
 * - RP2040 microcontroller
 * - 14 exposed FPGA GPIO pins
 * - 2 user LEDs
 *
 * Note: ForgeFPGA uses attribute-based pin assignment rather than constraint files.
 * Pin assignments must be completed using the ForgeFPGA Workshop IO Planner tool.
 */

`default_nettype none

(* top *)
module servant_shrike_lite
(
 (* iopad_external_pin *) input wire  i_clk,
 (* iopad_external_pin *) output wire q
);

   parameter memfile = "zephyr_hello.hex";
   parameter memsize = 8192;

   wire wb_clk;
   wire wb_rst;

   // Simple clock divider for initial testing
   // ForgeFPGA has a 50 MHz internal oscillator
   // This generates a slower clock for SERV
   reg [4:0] clk_div;
   always @(posedge i_clk)
     clk_div <= clk_div + 1;

   assign wb_clk = clk_div[4]; // Divide by 32 for ~1.5 MHz
   assign wb_rst = 1'b0;

   servant
     #(.memfile (memfile),
       .memsize (memsize))
   servant
     (.wb_clk (wb_clk),
      .wb_rst (wb_rst),
      .q      (q));

endmodule
`default_nettype wire
