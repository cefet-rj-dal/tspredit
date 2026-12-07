# Wavelet Filter

Denoise a series using the Maximal Overlap Discrete Wavelet Transform
(MODWT): decompose the signal, zero the finest-scale detail, and
reconstruct.

## Usage

``` r
ts_fil_wavelet(filter = "haar")
```

## Arguments

- filter:

  Available wavelet filters: 'haar', 'd4', 'la8', 'bl14', 'c6'. A vector
  of names selects, in `fit`, the filter that best preserves the signal
  (highest R2).

## Value

A `ts_fil_wavelet` object.

## Details

The MODWT is a shift-invariant, undecimated wavelet transform
implemented as a pyramid algorithm (Percival & Walden, 2000), with the
wavelet/scaling filter coefficients (Daubechies, least-asymmetric,
coiflet, best-localized) carried as internal constants. Because the
MODWT is a deterministic linear transform, the decomposition is exactly
invertible up to floating-point precision. Note: the published coiflet
('c6') coefficients are only approximately orthogonal, so c6
reconstructs to ~1e-6 (as in any package).

## References

- S. Mallat (1989). A Theory for Multiresolution Signal Decomposition:
  The Wavelet Representation. IEEE Transactions on Pattern Analysis and
  Machine Intelligence.

- D. B. Percival and A. T. Walden (2000). Wavelet Methods for Time
  Series Analysis. Cambridge University Press (MODWT pyramid algorithm).

- I. Daubechies (1992). Ten Lectures on Wavelets. SIAM (source of the
  Daubechies / least-asymmetric / coiflet filter coefficient families).

## Examples

``` r
# Denoising with discrete wavelets (optionally selecting best filter)
# Load package and example data
library(daltoolbox)
library(tspredit)
data(tsd)
tsd$y[9] <- 2 * tsd$y[9]  # inject an outlier

# Fit wavelet filter ("haar" by default; can pass a vector to select best)
filter <- ts_fil_wavelet()
filter <- daltoolbox::fit(filter, tsd$y)
y <- transform(filter, tsd$y)

# Compare original vs wavelet-denoised series
plot_ts_pred(y = tsd$y, yadj = y)
```
