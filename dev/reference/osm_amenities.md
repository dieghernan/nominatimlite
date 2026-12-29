# OpenStreetMap amenities

A dataset of amenity values available on OpenStreetMap.

## Format

A [tibble](https://tibble.tidyverse.org/reference/tbl_df-class.html)
with 140 rows and three columns:

- category:

  Amenity category.

- amenity:

  Amenity value.

- comment:

  Brief description of the amenity type.

## Source

<https://wiki.openstreetmap.org/wiki/Key:amenity>

## Note

The data were extracted on **July 11, 2026**. See `inst/COPYRIGHTS` for
copyright and license details.

## See also

Amenity lookup functions and data:
[`geo_amenity()`](https://dieghernan.github.io/nominatimlite/dev/reference/geo_amenity.md),
[`geo_amenity_sf()`](https://dieghernan.github.io/nominatimlite/dev/reference/geo_amenity_sf.md)

## Examples

``` r
data("osm_amenities")

osm_amenities
#> # A tibble: 140 × 3
#>    category   amenity        comment                                            
#>    <chr>      <chr>          <chr>                                              
#>  1 Sustenance bar            Bar is a purpose-built commercial establishment th…
#>  2 Sustenance biergarten     Biergarten or beer garden is an open-air area wher…
#>  3 Sustenance cafe           Cafe is generally an informal place that offers ca…
#>  4 Sustenance fast_food      Fast food restaurant (see also amenity=restaurant)…
#>  5 Sustenance food_court     An area with several different restaurant food cou…
#>  6 Sustenance ice_cream      Ice cream shop or ice cream parlour. A place that …
#>  7 Sustenance pub            A place selling beer and other alcoholic drinks; m…
#>  8 Sustenance restaurant     Restaurant (not fast food, see amenity=fast_food).…
#>  9 Education  college        Campus or buildings of an institute of Further Edu…
#> 10 Education  dancing_school A dancing school or dance studio                   
#> # ℹ 130 more rows
```
