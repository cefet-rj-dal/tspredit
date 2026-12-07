# IBOVESPA's 50 Most Traded Stocks

Historical daily data for the 50 most traded stocks in B3 (IBOVESPA),
including opening, high, low, and closing prices, as well as trading
volume. Data Type: Financial Time Series. Category: Finance. Creation
Date: 2025.

## Usage

``` r
data(stocks)
```

## Format

A list of dataframes containing time series.

## Source

[B3](https://www.b3.com.br)

## Details

Each entry is a data frame with columns `date`, `open`, `high`, `low`,
`close`, and `volume`.

## References

B3 - Brasil, Bolsa, Balcão. 2025. Historical stock trading data. [B3
Official Website](https://www.b3.com.br)

## Examples

``` r
# Load stocks list and plot closing prices for a ticker (if present)
data(stocks)
# stocks <- loadfulldata(stocks)
if ("VALE3" %in% names(stocks)) {
  series <- stocks$VALE3$close
  ts.plot(series, ylab = "Close", xlab = "Index", main = "VALE3 close price")
}
```
