# Robust EMD Filter

Robust EMD-based denoising that separates noise-dominated IMFs and
reconstructs the signal by removing the selected high-frequency IMFs.

## Usage

``` r
ts_fil_remd(
  engine = "emd",
  noise = 0.1,
  trials = 5,
  max_imfs = NULL,
  random_state = NULL
)
```

## Arguments

- engine:

  Decomposition engine: "emd" (single pass, default) or "eemd"
  (noise-assisted ensemble).

- noise:

  Relative noise width used when `engine = "eemd"`.

- trials:

  Number of ensemble trials used when `engine = "eemd"`.

- max_imfs:

  Maximum number of high-frequency IMFs to remove. If `NULL`, the cutoff
  is selected automatically from the cumulative roughness curve.

- random_state:

  Optional seed for the ensemble noise (reproducibility).

## Value

A `ts_fil_remd` object.

## Details

The signal is decomposed into intrinsic mode functions (IMFs) with the
EMD/EEMD engine (see
[`ts_fil_emd`](https://cefet-rj-dal.github.io/tspredit/reference/ts_fil_emd.md)).
Early IMFs usually contain faster oscillations, while later IMFs
represent slower components. This filter estimates a roughness score for
each IMF, selects a cutoff from the cumulative roughness curve (via
`fit_curvature_min`), and removes the selected high-frequency IMFs from
the original series. Use `max_imfs` to cap the number of removed IMFs
when preserving cycles or seasonal behavior is more important than
aggressive denoising.

## References

- Z. Wu and N. E. Huang (2009). Ensemble Empirical Mode Decomposition: a
  noise-assisted data analysis method. Advances in Adaptive Data
  Analysis.

## Examples

``` r
# time series with noise
library(daltoolbox)
library(tspredit)
data(tsd)
tsd$y[9] <- 2*tsd$y[9]

# filter
filter <- ts_fil_remd()
filter <- daltoolbox::fit(filter, tsd$y)
y <- transform(filter, tsd$y)

# plot
plot_ts_pred(y=tsd$y, yadj=y)
```
