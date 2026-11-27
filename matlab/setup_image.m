%% =========================================================
%  STEP 1: SETUP - Load image, add noise, save everything
%  Run this ONCE before anything else
%% =========================================================

clear all; close all; clc;

%% --- Load your image ---
% Use a standard 64x64 grayscale image
% Option A: Use built-in image
img_color = imread('peppers.png');   % already grayscale, 256x256

% Option B: Use your own image
% img_color = imread('yourimage.jpg');

%% --- Convert to grayscale and resize to 64x64 ---
if size(img_color, 3) == 3
    img_gray = rgb2gray(img_color);    % convert RGB to grayscale
else
    img_gray = img_color;              % already grayscale
end

img_gray = imresize(img_gray, [64 64]);  % resize to 64x64
img_gray = uint8(img_gray);              % ensure 8-bit (0-255)

%% --- Add Gaussian noise ---
% imnoise works on [0,1] range, so convert then convert back
img_double = double(img_gray) / 255;
img_noisy_double = img_double + 0.05 * randn(size(img_double)); % sigma=0.05
img_noisy_double = max(0, min(1, img_noisy_double));  % clip to [0,1]
img_noisy = uint8(img_noisy_double * 255);             % back to uint8

%% --- Display all images to verify ---
figure('Name', 'Image Preparation');
subplot(1,2,1); imshow(img_gray);  title('Original (Clean)');
subplot(1,2,2); imshow(img_noisy); title('Noisy (Gaussian noise added)');

%% --- Save images to disk ---
imwrite(img_gray,  'original_clean.png');
imwrite(img_noisy, 'original_noisy.png');

%% --- Save as .mat for use in other scripts ---
save('image_data.mat', 'img_gray', 'img_noisy');

%% --- Compute PSNR of noisy image vs clean (baseline) ---
mse_noisy = mean(double(img_gray(:) - img_noisy(:)).^2);
psnr_noisy = 10 * log10(255^2 / mse_noisy);
fprintf('PSNR (Noisy vs Original): %.2f dB\n', psnr_noisy);
fprintf('Image size: %dx%d = %d pixels\n', 64, 64, 64*64);
fprintf('Image saved. Ready to send to FPGA.\n');