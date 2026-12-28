
## Adaptive Normalization – AN-shift Gearbox (`ts_an`)

About the technique

- `ts_an()` is the experiment-line entry point for adaptive
  normalization. During `fit()`, it causally selects one of three
  adaptive gears (`"S"` subtract, `"L"` last-value anchor with
  `diff_mad`, or `"D"` saturating divide via `stab`) from the
  reconstructed training series, calibrates the global range with
  one-step successor margin (`margin = 0.1`), and clamps inverted
  one-step forecasts onto the causal historical change envelope
  (`envelope = TRUE`).

Didactic goal: plug `ts_an()` and automatic PACF lag detection
(`ts_lagmap(method = "pacf_sig")`) directly into a sliding-window
forecasting pipeline (`ts_regsw`) with iterative multi-step feedback.

``` r
library(daltoolbox)
```

    ## Warning: pacote 'daltoolbox' foi compilado no R versão 4.5.3

    ## 
    ## Anexando pacote: 'daltoolbox'

    ## O seguinte objeto é mascarado por 'package:base':
    ## 
    ##     transform

``` r
library(tspredit)
library(ggplot2)
```

    ## Warning: pacote 'ggplot2' foi compilado no R versão 4.5.3

``` r
data(tsd)
```

Build sliding windows and split into train and test partitions:

``` r
w <- ts_data(tsd$y, 10)
samp <- ts_sample(w, test_size = 5)
io_tr <- ts_projection(samp$train)
io_te <- ts_projection(samp$test)
```

Fit `ts_knn()` with `ts_an()` preprocessing and
`ts_lagmap(method = "pacf_sig")`:

``` r
model <- ts_knn(
  preprocess = ts_an(),
  input_map = ts_lagmap(method = "pacf_sig")
)
model <- fit(model, x = io_tr$input, y = io_tr$output)
model$preprocess$gear
```

    ## [1] "S"

``` r
model$input_map$lags
```

    ## [1] 2 1

Forecast 5 steps ahead by iterative feedback and evaluate:

``` r
pred <- predict(model, x = io_te$input[1, , drop = FALSE], steps_ahead = 5)
ev <- evaluate(model, as.vector(io_te$output), pred)
ev$metrics
```

    ##            mse     smape        R2
    ## 1 0.0004614349 0.1115176 0.9960146

Plot training series, actual test values, and multi-step predictions:

``` r
adjust <- as.vector(predict(model, x = io_tr$input))
plot_ts_pred(y = c(as.vector(io_tr$output), as.vector(io_te$output)), yadj = adjust, ypre = pred) +
  theme(text = element_text(size = 16))
```

![](C:/Git/dal/tspredit/examples/normalization/10-adaptive-shift-normalization_files/figure-gfm/unnamed-chunk-5-1.png)<!-- -->

What to observe

- `ts_an()` requires no data at construction time and fits cleanly
  inside `ts_regsw` and `ts_integtune`.
- At each iterative feedback step, `inverse_transform()` automatically
  enforces the causal one-step change envelope learned during `fit()`.

References

- Ogasawara, E., Martinez, L. C., De Oliveira, D., Zimbrão, G.,
  Pappa, G. L., Mattoso, M. (2010). Adaptive Normalization: A novel data
  normalization approach for non-stationary time series. Proceedings of
  the International Joint Conference on Neural Networks (IJCNN).
  <doi:10.1109/IJCNN.2010.5596746>
- Taylor, L. R. (1961). Aggregation, variance and the mean. Nature, 189,
  732-735. <doi:10.1038/189732a0>
- Efron, B., Tibshirani, R. J. (1993). An Introduction to the Bootstrap.
  Chapman & Hall/CRC.
