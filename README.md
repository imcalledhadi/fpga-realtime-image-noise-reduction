# FPGA-Based Real-Time Image Noise Reduction 🔬

A pipelined **FPGA hardware accelerator** for real-time Gaussian and impulse noise removal from `128×128` 8-bit grayscale images on **Xilinx Spartan-3E (Nexys-2)**, featuring **MATLAB ↔ UART (RS232)** host communication, **Block RAM** storage, and **640×480 @ 60 Hz VGA** side-by-side display.

## 📊 Visual & PSNR Results

| Original Clean | Noisy Input (~22–25 dB) | Averaging (~29–33 dB) | Median (~30–34 dB) | Gaussian (~32–36 dB) |
| :---: | :---: | :---: | :---: | :---: |
| ![Clean](results/original_clean.png) | ![Noisy](results/original_noisy.png) | ![Averaging](results/result_averaging.png) | ![Median](results/result_median.png) | ![Gaussian](results/result_gaussian.png) |

## 🏗️ System Architecture

```text
PC (MATLAB) ──[RS232 UART RX 115200 baud]──▶ Input BRAM (16 KB)
                                                    │
                                                    ▼
VGA Monitor ◀──[640x480 @ 60Hz]── Output BRAM ◀── Pipelined Filter Core (3x3)
                                                    ▲
                                        Switch Select: Averaging / Median / Gaussian
```

- **Throughput:** `1 pixel/clock` at **50 MHz** (~33 µs per `128×128` frame)
- **Resource Utilization (Spartan-3E):** ~20% LUTs, 810 slices (17%), 10 BRAMs (50%), ~145 mW estimated power
- **Hardware Filters Implemented:**
  - `avg_filter.v` - 9-input parallel adder tree + shift-based division (`>> 3`)
  - `median_filter.v` - 19-stage compare-and-swap (CAS) sorting network
  - `gaussian_filter.v` - `[1 2 1; 2 4 2; 1 2 1]` kernel using shift-and-add + `>> 4`

## 🛠️ Software & Hardware Versions

| Component | Exact Version / Model |
| :--- | :--- |
| **Xilinx Vivado** | `v2014.2 (64-bit)` (`image_filter.xpr`, Project v7.1) |
| **Target FPGA Device** | `xc7a35tcpg236-1` (Vivado project) / **Xilinx Spartan-3E (Nexys-2)** (Report architecture) |
| **MATLAB** | R2019b+ (`serialport`, `psnr`, Image Processing Toolbox) |
| **UART / VGA** | `115200` baud RS232 · `640×480 @ 60 Hz` VGA |

## 📂 Repository Structure

- `rtl/` - Synthesizable Verilog HDL modules (`top.v`, `line_buffer.v`, `avg_filter.v`, `median_filter.v`, `gaussian_filter.v`, `uart_rx.v`, `uart_tx.v`, `vga_controller.v`)
- `matlab/` - Host-side image preparation, serial UART transfer, timing, and PSNR analysis (`setup_image.m`, `compute_psnr_analysis.m`, `time_calculation.m`)
- `results/` - Clean, noisy, and filtered output images + Xilinx synthesis screenshots
- `docs/` - Full 17-page CEP Report (`DSD CEP - Report.pdf`) and presentation (`FPGA_Noise_Removal_CEP.pptx`)

## 👥 Authors

- **Muhammad Abdul Hadi** (`FA23-BCE-056`) - [Portfolio](https://abdulhadi-portfolio.web.app/) · [GitHub](https://github.com/imcalledhadi) · [LinkedIn](https://www.linkedin.com/in/imcalledhadi/)
- **Muhammad Affan** (`FA23-BCE-057`)
