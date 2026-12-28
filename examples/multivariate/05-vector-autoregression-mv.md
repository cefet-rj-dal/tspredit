
## Target-Centered Vector Autoregression

About the method - `ts_var()` models the multivariate system jointly. -
Even so, `tspredit` keeps one target `y` as the main variable of
interest and returns its forecast by default.

Didactic goal: show how a system model can coexist with a
target-centered interface.

``` r
source(url("https://raw.githubusercontent.com/cefet-rj-dal/tspredit/main/examples/seed.R"))
# Target-centered vector autoregression

# Installing the package (if needed)
# install.packages("tspredit")
```

``` r
library(daltoolbox)
library(tspredit)
```

We use the same aligned multivariate system as in the previous singular
examples, so the only change is the model family.

``` r
data(EUNITE)

mv <- ts_data_mv(
  data.frame(y = EUNITE$load_max, x1 = EUNITE$load_mean, x2 = EUNITE$temperature),
  y = "y"
)

samp <- ts_sample(mv, test_size = 5)
```

The vector autoregression is fitted on the whole aligned system. Here,
the target remains `y`, but the system forecast includes `x1` and `x2`
as well.

``` r
model <- ts_var(p_max = 3)
model <- fit(model, samp$train)
```

``` r
pred_1 <- predict(model, steps_ahead = 1)
pred_1
```

    ## [1] 758.0792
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
    ## [1] 692.314
    ## 
    ## attr(,"prediction_x")$x2
    ## [1] -2.584303
    ## 
    ## attr(,"system")
    ##          y      x1        x2
    ## 1 758.0792 692.314 -2.584303
    ## attr(,"class")
    ## [1] "ts_mv_prediction" "numeric"

``` r
pred_5 <- predict(model, steps_ahead = 5)
pred_5
```

    ## [1] 758.0792 780.3746 793.0830 789.2618 779.1994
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
    ## [1] 692.3140 716.6802 733.5909 731.3840 721.1200
    ## 
    ## attr(,"prediction_x")$x2
    ## [1] -2.584303 -3.742128 -3.690428 -2.967040 -2.739391
    ## 
    ## attr(,"system")
    ##          y       x1        x2
    ## 1 758.0792 692.3140 -2.584303
    ## 2 780.3746 716.6802 -3.742128
    ## 3 793.0830 733.5909 -3.690428
    ## 4 789.2618 731.3840 -2.967040
    ## 5 779.1994 721.1200 -2.739391
    ## attr(,"class")
    ## [1] "ts_mv_prediction" "numeric"

``` r
attr(pred_5, "system")
```

    ##          y       x1        x2
    ## 1 758.0792 692.3140 -2.584303
    ## 2 780.3746 716.6802 -3.742128
    ## 3 793.0830 733.5909 -3.690428
    ## 4 789.2618 731.3840 -2.967040
    ## 5 779.1994 721.1200 -2.739391

The target can still be evaluated exactly as in the target-centered
models.

``` r
ev_test <- evaluate(model, tail(samp$test$y, 5), pred_5)
ev_test$metrics
```

    ##       mse      smape        R2
    ## 1 576.152 0.02475276 0.5275274

What this example shows - `ts_var()` models the multivariate system
jointly, not just one regression equation for `y`. - Even in that
systemic setting, the `tspredit` interface can keep a distinguished
target variable. - The target forecast is returned directly, while the
full system forecast remains available as an attribute of that vector.
