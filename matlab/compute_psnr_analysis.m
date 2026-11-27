%% =========================================================
%  COMPLETE PSNR ANALYSIS - ZERO TOOLBOXES REQUIRED
%  Run after setup_image.m
%% =========================================================

clear all; close all; clc;

%% --- Load image data ---
load('image_data.mat');   % loads img_gray and img_noisy

%% ============================================================
%  APPLY ALL THREE FILTERS (no toolbox needed)
%% ============================================================

%% --- Averaging Filter ---
kernel_avg  = ones(3,3) / 9;
img_avg     = manual_conv(double(img_noisy), kernel_avg);

%% --- Median Filter ---
img_med     = manual_median(img_noisy);

%% --- Gaussian Filter ---
kernel_gaus = [1 2 1; 2 4 2; 1 2 1] / 16;
img_gaus    = manual_conv(double(img_noisy), kernel_gaus);

%% ============================================================
%  LOAD FPGA OUTPUT (if available)
%% ============================================================
fpga_available = false;
if exist('filtered_data.mat', 'file')
    load('filtered_data.mat');
    fpga_available = true;
    fprintf('FPGA filtered image loaded.\n');
else
    fprintf('No FPGA output found. Using software results only.\n');
end

%% ============================================================
%  COMPUTE PSNR AND MSE FOR ALL
%% ============================================================

psnr_noisy = compute_psnr(img_gray, img_noisy);
psnr_avg   = compute_psnr(img_gray, img_avg);
psnr_med   = compute_psnr(img_gray, img_med);
psnr_gaus  = compute_psnr(img_gray, img_gaus);

mse_noisy  = compute_mse(img_gray, img_noisy);
mse_avg    = compute_mse(img_gray, img_avg);
mse_med    = compute_mse(img_gray, img_med);
mse_gaus   = compute_mse(img_gray, img_gaus);

%% ============================================================
%  PRINT RESULTS TABLE
%% ============================================================

fprintf('\n================================================\n');
fprintf('           PSNR ANALYSIS RESULTS\n');
fprintf('================================================\n');
fprintf('%-28s %8s %10s\n', 'Image Version', 'MSE', 'PSNR (dB)');
fprintf('%-28s %8s %10s\n', repmat('-',1,28), repmat('-',1,8), repmat('-',1,10));
fprintf('%-28s %8.2f %10.2f\n', 'Noisy vs Original',  mse_noisy, psnr_noisy);
fprintf('%-28s %8.2f %10.2f\n', 'Averaging Filter',   mse_avg,   psnr_avg);
fprintf('%-28s %8.2f %10.2f\n', 'Median Filter',      mse_med,   psnr_med);
fprintf('%-28s %8.2f %10.2f\n', 'Gaussian Filter',    mse_gaus,  psnr_gaus);

if fpga_available
    psnr_fpga = compute_psnr(img_gray, img_filtered);
    mse_fpga  = compute_mse(img_gray,  img_filtered);
    fprintf('%-28s %8.2f %10.2f\n', 'FPGA Output', mse_fpga, psnr_fpga);
end

fprintf('================================================\n');
fprintf('Higher PSNR = better noise removal\n\n');

fprintf('PSNR Improvement over noisy input:\n');
fprintf('  Averaging Filter : +%.2f dB\n', psnr_avg  - psnr_noisy);
fprintf('  Median Filter    : +%.2f dB\n', psnr_med  - psnr_noisy);
fprintf('  Gaussian Filter  : +%.2f dB\n', psnr_gaus - psnr_noisy);

%% ============================================================
%  FIGURE 1: All images side by side
%% ============================================================

figure('Name','Filter Comparison','Position',[50 50 1200 350]);

subplot(1,5,1);
imshow(img_gray);
title('Original Clean','FontWeight','bold');

subplot(1,5,2);
imshow(img_noisy);
title(sprintf('Noisy\nPSNR = %.2f dB', psnr_noisy),'FontWeight','bold');

subplot(1,5,3);
imshow(img_avg);
title(sprintf('Averaging\nPSNR = %.2f dB', psnr_avg),'FontWeight','bold');

subplot(1,5,4);
imshow(img_med);
title(sprintf('Median\nPSNR = %.2f dB', psnr_med),'FontWeight','bold');

subplot(1,5,5);
imshow(img_gaus);
title(sprintf('Gaussian\nPSNR = %.2f dB', psnr_gaus),'FontWeight','bold');

sgtitle('Noise Removal Filter Comparison','FontSize',13,'FontWeight','bold');

%% ============================================================
%  FIGURE 2: PSNR Bar Chart
%% ============================================================

figure('Name','PSNR Bar Chart','Position',[100 100 600 450]);

categories = {'Noisy','Averaging','Median','Gaussian'};
psnr_vals  = [psnr_noisy, psnr_avg, psnr_med, psnr_gaus];

bar_colors = [0.85 0.25 0.25;
              0.25 0.55 0.85;
              0.25 0.75 0.40;
              0.90 0.60 0.15];

b = bar(psnr_vals, 'FaceColor', 'flat');
for k = 1:4
    b.CData(k,:) = bar_colors(k,:);
end

set(gca, 'XTickLabel', categories, 'FontSize', 12);
ylabel('PSNR (dB)', 'FontSize', 13);
title('PSNR Comparison: All Filters vs Original', 'FontSize', 14, 'FontWeight', 'bold');
grid on; grid minor;
ylim([0, max(psnr_vals) + 6]);

for i = 1:length(psnr_vals)
    text(i, psnr_vals(i) + 0.4, sprintf('%.2f dB', psnr_vals(i)), ...
        'HorizontalAlignment','center','FontWeight','bold','FontSize',11);
end

%% ============================================================
%  FIGURE 3: Residual / Error Maps
%% ============================================================

figure('Name','Residual Error Maps','Position',[150 150 900 400]);

diff_noisy = abs(double(img_gray) - double(img_noisy));
diff_avg   = abs(double(img_gray) - double(img_avg));
diff_med   = abs(double(img_gray) - double(img_med));
diff_gaus  = abs(double(img_gray) - double(img_gaus));

subplot(2,2,1); imagesc(diff_noisy); colorbar; colormap(gca,'hot');
title(sprintf('Noisy  (MSE=%.2f)',  mse_noisy)); axis image off;

subplot(2,2,2); imagesc(diff_avg);   colorbar; colormap(gca,'hot');
title(sprintf('Averaging (MSE=%.2f)', mse_avg)); axis image off;

subplot(2,2,3); imagesc(diff_med);   colorbar; colormap(gca,'hot');
title(sprintf('Median (MSE=%.2f)',   mse_med)); axis image off;

subplot(2,2,4); imagesc(diff_gaus);  colorbar; colormap(gca,'hot');
title(sprintf('Gaussian (MSE=%.2f)', mse_gaus)); axis image off;

sgtitle('Pixel Error Maps — Lower Intensity = Better Filter', ...
        'FontSize',12,'FontWeight','bold');

%% ============================================================
%  FIGURE 4: Intensity Profile Comparison (1 row slice)
%% ============================================================

figure('Name','Intensity Profile','Position',[200 200 800 400]);

row_slice = 32;   % middle row of 64x64 image
plot(double(img_gray(row_slice,:)),  'k-',  'LineWidth', 2, 'DisplayName','Original');  hold on;
plot(double(img_noisy(row_slice,:)), 'r--', 'LineWidth', 1, 'DisplayName','Noisy');
plot(double(img_avg(row_slice,:)),   'b-',  'LineWidth', 1.5, 'DisplayName','Averaging');
plot(double(img_med(row_slice,:)),   'g-',  'LineWidth', 1.5, 'DisplayName','Median');
plot(double(img_gaus(row_slice,:)),  'm-',  'LineWidth', 1.5, 'DisplayName','Gaussian');
hold off;

legend('Location','best','FontSize',10);
xlabel('Pixel Column','FontSize',12);
ylabel('Intensity (0-255)','FontSize',12);
title(sprintf('Row %d Intensity Profile — Original vs All Filters', row_slice), ...
      'FontSize',13,'FontWeight','bold');
grid on;

%% ============================================================
%  SAVE ALL OUTPUT IMAGES
%% ============================================================

imwrite(img_avg,  'result_averaging.png');
imwrite(img_med,  'result_median.png');
imwrite(img_gaus, 'result_gaussian.png');

results.psnr_noisy = psnr_noisy;
results.psnr_avg   = psnr_avg;
results.psnr_med   = psnr_med;
results.psnr_gaus  = psnr_gaus;
results.mse_noisy  = mse_noisy;
results.mse_avg    = mse_avg;
results.mse_med    = mse_med;
results.mse_gaus   = mse_gaus;
save('psnr_results.mat', 'results');

fprintf('\nAll images saved:\n');
fprintf('  result_averaging.png\n');
fprintf('  result_median.png\n');
fprintf('  result_gaussian.png\n');
fprintf('\nScreenshot all 4 figures for your report.\n');
fprintf('Run time_calculation.m next.\n');

%% ============================================================
%  LOCAL FUNCTIONS  (must stay at bottom of file)
%% ============================================================

function output = manual_conv(img, kernel)
    % 3x3 convolution — zero toolboxes needed
    [rows, cols] = size(img);
    output = zeros(rows, cols);

    % Replicate-pad manually
    padded = zeros(rows+2, cols+2);
    padded(2:end-1, 2:end-1) = img;
    padded(1,   2:end-1) = img(1,:);
    padded(end, 2:end-1) = img(end,:);
    padded(2:end-1, 1)   = img(:,1);
    padded(2:end-1, end) = img(:,end);
    padded(1,   1)   = img(1,1);
    padded(1,   end) = img(1,end);
    padded(end, 1)   = img(end,1);
    padded(end, end) = img(end,end);

    for r = 1:rows
        for c = 1:cols
            region = padded(r:r+2, c:c+2);
            output(r,c) = sum(sum(region .* kernel));
        end
    end
    output = uint8(min(255, max(0, round(output))));
end

function output = manual_median(img)
    % 3x3 median filter — zero toolboxes needed
    [rows, cols] = size(img);
    output = zeros(rows, cols, 'uint8');
    img_d  = double(img);

    % Replicate-pad manually
    padded = zeros(rows+2, cols+2);
    padded(2:end-1, 2:end-1) = img_d;
    padded(1,   2:end-1) = img_d(1,:);
    padded(end, 2:end-1) = img_d(end,:);
    padded(2:end-1, 1)   = img_d(:,1);
    padded(2:end-1, end) = img_d(:,end);
    padded(1,   1)   = img_d(1,1);
    padded(1,   end) = img_d(1,end);
    padded(end, 1)   = img_d(end,1);
    padded(end, end) = img_d(end,end);

    for r = 1:rows
        for c = 1:cols
            region = padded(r:r+2, c:c+2);
            vals   = sort(region(:));     % sort 9 values ascending
            output(r,c) = uint8(vals(5)); % 5th value = median
        end
    end
end

function psnr_val = compute_psnr(original, processed)
    original  = double(original(:));
    processed = double(processed(:));
    mse = mean((original - processed).^2);
    if mse == 0
        psnr_val = Inf;
    else
        psnr_val = 10 * log10(255^2 / mse);
    end
end

function mse_val = compute_mse(original, processed)
    original  = double(original(:));
    processed = double(processed(:));
    mse_val   = mean((original - processed).^2);
end