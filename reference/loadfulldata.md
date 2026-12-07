# Load Full Dataset From Mini Data Object

Downloads and loads the full `.RData` object referenced by
`attr(x, "url")` from a mini dataset object loaded from `data/`.

## Usage

``` r
loadfulldata(x)
```

## Arguments

- x:

  A mini dataset object that contains `attr(x, "url")`.

## Value

The full dataset object loaded from the remote `.RData` file.
