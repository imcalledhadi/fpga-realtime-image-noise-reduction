%% =========================================================
%  STEP 5: TIME CONSUMPTION CALCULATION
%  All numbers for report Task 7
%% =========================================================

clear all; clc;

%% --- System Parameters ---
IMG_WIDTH    = 64;
IMG_HEIGHT   = 64;
BAUD_RATE    = 115200;   % bits per second
CLK_FREQ     = 100e6;    % 100 MHz FPGA clock
UART_BITS    = 10;       % start + 8 data + stop bits per byte
PIPELINE_DEPTH = 5;      % clock cycles for filter pipeline to fill

%% --- Calculate number of pixels ---
num_pixels = IMG_WIDTH * IMG_HEIGHT;
fprintf('Image: %dx%d = %d pixels\n\n', IMG_WIDTH, IMG_HEIGHT, num_pixels);

%% --- UART Receive Time ---
time_per_bit_us   = (1 / BAUD_RATE) * 1e6;           % microseconds per bit
time_per_pixel_us = time_per_bit_us * UART_BITS;      % µs per pixel
time_uart_rx_ms   = (num_pixels * time_per_pixel_us) / 1000;  % total ms

fprintf('=== UART RECEIVE TIME ===\n');
fprintf('Time per bit:      %.4f µs\n', time_per_bit_us);
fprintf('Time per pixel:    %.4f µs (10 bits)\n', time_per_pixel_us);
fprintf('Total receive time: %.2f ms\n\n', time_uart_rx_ms);

%% --- Filter Processing Time (pipelined) ---
clk_period_ns    = (1 / CLK_FREQ) * 1e9;   % nanoseconds
startup_latency  = PIPELINE_DEPTH * clk_period_ns;
pixels_after_fill = num_pixels - PIPELINE_DEPTH;
processing_ns    = startup_latency + pixels_after_fill * clk_period_ns;
processing_us    = processing_ns / 1000;

fprintf('=== FILTER PROCESSING TIME ===\n');
fprintf('Clock period:       %.1f ns\n', clk_period_ns);
fprintf('Pipeline startup:   %d cycles = %.1f ns\n', PIPELINE_DEPTH, startup_latency);
fprintf('Total processing:  %.2f µs (%.4f ms)\n\n', processing_us, processing_us/1000);

%% --- UART Transmit Time ---
time_uart_tx_ms = time_uart_rx_ms;   % same as receive
fprintf('=== UART TRANSMIT TIME ===\n');
fprintf('Total transmit time: %.2f ms\n\n', time_uart_tx_ms);

%% --- Total System Time ---
total_time_ms = time_uart_rx_ms + (processing_us/1000) + time_uart_tx_ms;

fprintf('=== TOTAL SYSTEM TIME ===\n');
fprintf('UART Receive:   %8.2f ms  (%5.1f%%)\n', time_uart_rx_ms,       (time_uart_rx_ms/total_time_ms)*100);
fprintf('Filter Process: %8.4f ms  (%5.1f%%)\n', processing_us/1000,   (processing_us/1000/total_time_ms)*100);
fprintf('UART Transmit:  %8.2f ms  (%5.1f%%)\n', time_uart_tx_ms,       (time_uart_tx_ms/total_time_ms)*100);
fprintf('─────────────────────────────────────\n');
fprintf('TOTAL TIME:     %8.2f ms\n\n', total_time_ms);

%% --- Throughput ---
throughput_pixels_per_sec = num_pixels / (total_time_ms / 1000);
throughput_fps = 1000 / total_time_ms;   % how many 64x64 images per second

fprintf('=== THROUGHPUT ===\n');
fprintf('Pixel throughput: %.0f pixels/second\n', throughput_pixels_per_sec);
fprintf('Frame rate:       %.3f fps (for 64x64 images)\n\n', throughput_fps);

fprintf('KEY INSIGHT: RS232 takes %.0f%% of total time.\n', ...
    ((time_uart_rx_ms + time_uart_tx_ms) / total_time_ms) * 100);
fprintf('Bottleneck is the serial interface, NOT the filter logic.\n');

%% --- Comparison: what if we used SPI at 25MHz? ---
fprintf('\n=== COMPARISON: SPI vs RS232 ===\n');
SPI_FREQ     = 25e6;      % 25 MHz SPI
SPI_BITS     = 8;         % no start/stop bits needed in SPI
time_spi_rx_ms = (num_pixels * SPI_BITS / SPI_FREQ) * 1000;
speedup = time_uart_rx_ms / time_spi_rx_ms;
fprintf('RS232 transfer time: %.2f ms\n', time_uart_rx_ms);
fprintf('SPI transfer time:   %.4f ms\n', time_spi_rx_ms);
fprintf('SPI is %.0fx faster than RS232\n', speedup);