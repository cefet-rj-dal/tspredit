# CATS Time Series Competition

Univariate time series from the CATS (Competition on Artificial Time
Series) benchmark. Data Type: Artificial time series with missing
blocks. Category: Benchmark. Observations: 5,000 (4,900 known, 100
missing). The dataset contains five non-consecutive blocks of 20 missing
values each. Competitors were asked to predict these 100 unknown points,
and performance was evaluated using MSE (E1 for all unknowns and E2 for
the first 80 points).

## Usage

``` r
data(CATS)
```

## Format

A data frame with five columns and 980 rows. Each column represents a
known segment of the time series.

## Source

[CATS Time Series
Competition](https://archive.ics.uci.edu/dataset/204/cats)

## Details

The CATS benchmark contains artificial series with five nonconsecutive
missing blocks of 20 points each. Models must impute or forecast the
missing blocks; evaluation typically uses MSE over all missing points.

## References

Lendasse, A., Oja, E., Simula, O., Verleysen, M., et al. (2004). *Time
Series Prediction Competition: The CATS Benchmark*. In IJCNN'2004 -
International Joint Conference on Neural Networks. Lendasse, A., Oja,
E., Simula, O., Verleysen, M. (2007). *Time Series Prediction
Competition: The CATS Benchmark*. Neurocomputing, 70(13-15), 2325–2329.

## Examples

``` r
# Load CATS dataset
data(CATS)
# CATS <- loadfulldata(CATS)
```
