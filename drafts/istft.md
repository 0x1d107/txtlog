title: Inverting a Modified Short-time Fourier Transform
date: 2023-09-10
tags: math

# Inverting a Modified Short-Time Fourier Transform
In digital signal processing it can be useful to boost frequencies in the signal at
a certain time. For example, it can be used to compensate for the diispation of sound in the medium.

To know what frequencies are present in the signal mathematicians usually use the *Fourier transform*. 

$$\hat{f}(\omega) = \int_{\infty}^{\infty} f(x) e^{-2\pi i}\,dx$$

Or its discrete variant

$$\hat{f}[k] = \sum_{n=0}^{N-1} f[k] e^{\frac{-2\pi i k n }{ N}}$$

But the *Fourier transform* only tells you what frequencies are present in the entire signal.

## STFT
To know what frequencies are present in a short time frame, the signal is split into regions using
a *window function* and then the Fourier transform is applied. 
This transformation is called *short-time Fourier Transform*(STFT), and it produces a
function of time and frequency called a spectrogram. 

$$M[k, l] = \frac{1}{L} \sum_{m=1}^K x_l[m] e^{-i 2 \pi m k / K},$$

$$x_l[m] = x[m + l H] w[m].$$

Where:

* $L$ is the window length
* $H$ is the step size (window length minus overlap)
* $K$ is the number of samples (DFT size)
* $k = 1 \dots K$  is the frequency sample index
* $l$ is the window index
* $m$ is the time index since the start of the window
* $w[m]$ is the window function

```py
def stft(signal, nperseg, noverlap):
    window = np.hanning(nperseg)
    window_step = nperseg - noverlap
    right_padding = window_step * int(len(signal) / window_step + 1) - len(signal)
    signal= np.pad(signal, (window_step, right_padding), 'constant', constant_values=(0, 0))
    windows = [signal[i:i+nperseg] * window for i in range(0, len(signal) - window_step, window_step)]
    spectrogram = [np.fft.rfft(win) for win in windows]
    return np.array(spectrogram).T
```

## ISTFT
The STFT is invertable, so the signal can be
reconstructed from its spectrogram. This allows us to modify certain frequencies of the signal at a certain time window.

TODO:

* naive code..
* peaks ..
* estimation with LSM..
* code ..

