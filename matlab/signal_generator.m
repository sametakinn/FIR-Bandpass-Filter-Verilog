close all; clear; clc;

Fs = 10000;   % Sampling frequency (Hz)
SNR = 10;     % Signal-to-noise ratio (dB)

% Generate time vector (20 ms)
t = 0:1/Fs:0.02;

% Generate clean signal (1 kHz sine)
clean_signal = sin(2*pi*1000*t);

% Generate noise
noise_power = 10^(-SNR/10);
noise = sqrt(noise_power) * randn(size(t));

% Add noise to the clean signal
noisy_signal = clean_signal + noise;

%filtering
N    = 50;       % Order
Fc1  = 800;      % First Cutoff Frequency
Fc2  = 1200;     % Second Cutoff Frequency
flag = 'scale';  % Sampling Flag
Beta = 0.5;      % Window Parameter
% Create the window vector for the design algorithm.
win = kaiser(N+1, Beta);

% Calculate the coefficients using the FIR1 function.
b  = fir1(N, [Fc1 Fc2]/(Fs/2), 'bandpass', win, flag);

filtered_signal = filter(b, 1, noisy_signal);

% --- Convert to 16-bit binary and save ---
scaled_signal = int16(noisy_signal * (2^15 - 1));
binary_signal = dec2bin(typecast(scaled_signal, 'uint16'), 16);

fileID = fopen('binary_signal.txt', 'w');
for i = 1:size(binary_signal, 1)
    fprintf(fileID, '%s\n', binary_signal(i, :));
end
fclose(fileID);


% coefficents

% MAT dosyasını yükle
load('Num.mat');  % artık 'num' değişkeni hazır


Nbits = 16;                     % 16-bit integer
scale_factor = 2^(Nbits-1) - 1; % 32767
b_int = round(Num * scale_factor); % integer katsayılar

b_int = int16(b_int);

%writing coefficients

fileID = fopen('filter_coefficients.txt','w');

for i = 1:length(b_int)
    bin_str = dec2bin(typecast(b_int(i),'uint16'), 16); % 16-bit binary
    fprintf(fileID, '%s\n', bin_str);
end

fclose(fileID);

% --- Plot results ---
figure;

subplot(4,1,1);
plot(t, clean_signal);
xlabel('Time (s)'); ylabel('Amplitude');
title('Clean Signal (1 kHz sine)');

subplot(4,1,2);
plot(t, noise);
xlabel('Time (s)'); ylabel('Amplitude');
title('Noise');

subplot(4,1,3);
plot(t, noisy_signal);
xlabel('Time (s)'); ylabel('Amplitude');
title(['Noisy Signal (SNR = ' num2str(SNR) ' dB)']);

subplot(4,1,4);
plot(t, filtered_signal,'r');
xlabel('Time (s)'); ylabel('Amplitude');
title('Filtered Signal (Band-pass 800–1200 Hz)');
