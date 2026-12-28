
## Target-Centered Multivariate Linear Regression

About the method - `ts_lm_mv()` is the simplest model in the singular
multivariate branch. - It keeps one target `y` as the main forecasting
objective and expresses its relation with the auxiliary variables
through a regression formula.

Didactic goal: show how the formula-based style from `daltoolbox` enters
the multivariate time-series workflow of `tspredit`.

``` r
source(url("https://raw.githubusercontent.com/cefet-rj-dal/tspredit/main/examples/seed.R"))
# Target-centered multivariate linear regression

# Installing the package (if needed)
# install.packages("tspredit")
```

``` r
library(daltoolbox)
library(tspredit)
```

We reuse a compact synthetic multivariate system built from the
benchmark series `tsd$y`.

``` r
data(EUNITE)

mv <- ts_data_mv(
  data.frame(y = EUNITE$load_max, x1 = EUNITE$load_mean, x2 = EUNITE$temperature),
  y = "y"
)

samp <- ts_sample(mv, test_size = 5)
```

The experiment now follows the same structure used in the other singular
multivariate notebooks: define the split, fit the model, inspect the
one-step forecast, inspect the multi-step target forecast, inspect the
synchronized system forecast, and then evaluate the target trajectory.

The formula makes the relation between the target and the auxiliaries
explicit.

``` r
model <- ts_lm_mv(formula = y ~ x1 + x2)
model <- fit(model, samp$train)
```

In this first singular example, we assume that the future auxiliaries
are known and therefore use the held-out rows directly during
prediction.

``` r
pred_1 <- predict(model, x = samp$test, steps_ahead = 1)
pred_1
```

    ## [1] 715.4648
    ## attr(,"y_name")
    ## [1] "y"
    ## attr(,"x_names")
    ## [1] "x1" "x2"
    ## attr(,"variables")
    ## [1] "y"  "x1" "x2"
    ## attr(,"steps_ahead")
    ## [1] 1
    ## attr(,"prediction_x")
    ## attr(,"prediction_x")$x1
    ## [1] 639.4167
    ## 
    ## attr(,"prediction_x")$x2
    ## [1] -5
    ## 
    ## attr(,"system")
    ##          y       x1 x2
    ## 1 715.4648 639.4167 -5
    ## attr(,"class")
    ## [1] "ts_mv_prediction" "numeric"

``` r
pred_5 <- predict(model, x = samp$test, steps_ahead = 5)
pred_5
```

    ## [1] 715.4648 802.8416 826.0110 798.6132 796.0420
    ## attr(,"y_name")
    ## [1] "y"
    ## attr(,"x_names")
    ## [1] "x1" "x2"
    ## attr(,"variables")
    ## [1] "y"  "x1" "x2"
    ## attr(,"steps_ahead")
    ## [1] 5
    ## attr(,"prediction_x")
    ## attr(,"prediction_x")$x1
    ## [1] 639.4167 733.2917 753.5417 733.7500 731.8125
    ## 
    ## attr(,"prediction_x")$x2
    ## [1]  -5.0  -7.5 -10.0  -5.4  -5.0
    ## 
    ## attr(,"system")
    ##          y       x1    x2
    ## 1 715.4648 639.4167  -5.0
    ## 2 802.8416 733.2917  -7.5
    ## 3 826.0110 753.5417 -10.0
    ## 4 798.6132 733.7500  -5.4
    ## 5 796.0420 731.8125  -5.0
    ## attr(,"class")
    ## [1] "ts_mv_prediction" "numeric"

The prediction itself is the target path. The synchronized multivariate
forecast is attached as an attribute.

``` r
attr(pred_5, "system")
```

    ##          y       x1    x2
    ## 1 715.4648 639.4167  -5.0
    ## 2 802.8416 733.2917  -7.5
    ## 3 826.0110 753.5417 -10.0
    ## 4 798.6132 733.7500  -5.4
    ## 5 796.0420 731.8125  -5.0

The target values remain available for direct evaluation.

``` r
ev_test <- evaluate(model, tail(samp$test$y, 5), pred_5)
ev_test$metrics
```

    ##        mse       smape        R2
    ## 1 85.76131 0.009760775 0.9296716

What this example shows - `ts_lm_mv()` is the most direct entry point
into the singular multivariate branch. - The `formula` argument makes
the structural relation between `y` and the auxiliary variables
explicit. - When future auxiliary values are known, singular
multivariate prediction can use the held-out aligned rows directly.
