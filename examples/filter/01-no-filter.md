
## No Filter

About the method - `ts_fil_none()` is the identity filter: it returns
the original series unchanged. - Its role is to provide the baseline
needed to measure whether any denoising or decomposition step really
improves the pipeline.

Didactic goal: use the unfiltered signal as the reference case before
trying any smoothing technique.

``` r
source(url("https://raw.githubusercontent.com/cefet-rj-dal/tspredit/main/examples/seed.R"))
# Filter - none (identity)

# Installing the package (if needed)
#install.packages("tspredit")
```

We start by loading the packages used throughout this example.

``` r
# Loading the packages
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
```

We load the example series that will be used throughout the
demonstration.

``` r
# Series for study with artificial noise and spikes

data(examples_tsd)
tsd <- data.frame(x = examples_tsd$x, y = examples_tsd$noisy_spikes)
```

We plot the data here so the effect of the next transformation can be
compared visually.

``` r
library(ggplot2)
```

    ## Warning: pacote 'ggplot2' foi compilado no R versão 4.5.3

``` r
# Noisy series visualization
plot_ts(x=tsd$x, y=tsd$y) + theme(text = element_text(size=16))
```

![](C:/Git/dal/tspredit/examples/filter/01-no-filter_files/figure-gfm/unnamed-chunk-4-1.png)<!-- -->

Now we applying the identity filter.

``` r
# Applying the identity filter

filter <- ts_fil_none()
set_example_seed()
filter <- fit(filter, tsd$y)
y <- transform(filter, tsd$y)
plot_ts_pred(y=tsd$y, yadj=y) + theme(text = element_text(size=16))
```

![](C:/Git/dal/tspredit/examples/filter/01-no-filter_files/figure-gfm/unnamed-chunk-5-1.png)<!-- -->

References - C. M. Bishop (2006). Pattern Recognition and Machine
Learning. Springer.
