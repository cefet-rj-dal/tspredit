# Ipea Monthly Macroeconomic Dataset

Monthly economic time series from Ipea (Institute for Applied Economic
Research, Brazil). Data Type: Macroeconomic indicators. Category: Public
data. Observations: 156 to 1019 per series, 23 series. This dataset
contains the most requested time series provided by Ipea, including
exchange rates, inflation indices, unemployment rates, interest rates,
minimum wage, and GDP. The series span from 1930 to September 2017.
Missing values were removed using `na.omit`. The last 12 observations
are for testing set.

## Usage

``` r
data(ipeadata.m)
```

## Format

A data frame with up to 1019 rows and 23 columns. Each column
corresponds to a different univariate monthly time series.

## Source

[Ipea - Ipeadata Portal](https://www.ipeadata.gov.br/), section "Most
Requested Series", filtered by frequency "Monthly".

## Details

Contains monthly macroeconomic indicators; the last 12 observations are
intended as a test set.

## References

Ipea (2017). *Ipeadata – Macroeconomic and Regional Data*. Technical
Report. <https://www.ipeadata.gov.br/>

## Examples

``` r
# Load Ipea monthly dataset and plot the first series
data(ipeadata.m)
# ipeadata.m <- loadfulldata(ipeadata.m)
series <- ipeadata.m[[1]]
ts.plot(series, ylab = "Value", xlab = "Month", main = "Ipea monthly example")
```
