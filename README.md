# Synchronous FIFO

A single-clock FIFO in Verilog HDL with full and empty flags.

## Overview Diagram

![Synchronous FIFO overview diagram](docs/overview.png)

## Parameters

| Parameter | Default | Description |
|---|---|---|
| `WIDTH` | 8 | Data width in bits |
| `DEPTH` | 32 | Number of entries (2 or more) |

## Ports

| Port | Direction | Description |
|---|---|---|
| `clk` | Input | Clock |
| `rst_n` | Input | Synchronous reset, active low |
| `wr_en`, `data_in` | Input | Write request and data; ignored when full |
| `r_en` | Input | Read request; ignored when empty |
| `data_out` | Output | Read data, valid after the clock edge that accepts the read |
| `full`, `empty` | Output | Status flags |

## Verification

`Testbench/FIFO_tb.v` applies 2000 cycles of random reads and writes and compares flags and data with a reference model.

```bash
iverilog -g2012 -o fifo.vvp main_design/FIFO.v Testbench/FIFO_tb.v
vvp fifo.vvp
```
