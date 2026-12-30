# Reverse geocode coordinates

Reverse geocodes latitude and longitude coordinates and returns matching
results as a
[tibble](https://tibble.tidyverse.org/reference/tbl_df-class.html). Use
[`reverse_geo_lite_sf()`](https://dieghernan.github.io/nominatimlite/dev/reference/reverse_geo_lite_sf.md)
to return an [`sf`](https://r-spatial.github.io/sf/reference/sf.html)
object instead.

## Usage

``` r
reverse_geo_lite(
  lat,
  long,
  address = "address",
  full_results = FALSE,
  return_coords = TRUE,
  verbose = FALSE,
  nominatim_server = "https://nominatim.openstreetmap.org/",
  progressbar = TRUE,
  custom_query = list()
)
```

## Arguments

- lat:

  A numeric vector of latitude values in the range \\\left\[-90, 90
  \right\]\\.

- long:

  A numeric vector of longitude values in the range \\\left\[-180, 180
  \right\]\\.

- address:

  A character string specifying the name of the address column in the
  output. Defaults to `"address"`.

- full_results:

  A logical value indicating whether to return all available fields from
  the Nominatim API. If `FALSE`, only query metadata, location data and
  requested address columns are returned.

- return_coords:

  A logical value indicating whether to include the coordinates of the
  matched OSM object. With `full_results = TRUE`, these coordinates are
  always included.

- verbose:

  A logical value indicating whether to display detailed messages in the
  console.

- nominatim_server:

  A character string specifying the base URL of the Nominatim server.
  Defaults to `"https://nominatim.openstreetmap.org/"`.

- progressbar:

  A logical value indicating whether to display a progress bar when
  processing multiple queries.

- custom_query:

  A named list of API-specific parameters, for example `list(zoom = 3)`.
  See **Details**.

## Value

A [tibble](https://tibble.tidyverse.org/reference/tbl_df-class.html)
with one row per coordinate pair. If no match is found or the download
fails, the row contains the query coordinates and an `NA` address.

## Details

Supply numeric vectors of equal length without missing values. Latitude
values outside `[-90, 90]` and longitude values outside `[-180, 180]`
are clamped to the nearest boundary before the query is sent.

See <https://nominatim.org/release-docs/latest/api/Reverse/> for
additional parameters to pass to `custom_query`.

## About zooming

Set `custom_query = list(zoom = 3)` to adjust the output. Selected zoom
levels correspond to these address details:

|          |                         |
|----------|-------------------------|
| **zoom** | **address_detail**      |
| `3`      | country                 |
| `5`      | state                   |
| `8`      | county                  |
| `10`     | city                    |
| `14`     | suburb                  |
| `16`     | major streets           |
| `17`     | major and minor streets |
| `18`     | building                |

## See also

[`geo_lite()`](https://dieghernan.github.io/nominatimlite/dev/reference/geo_lite.md)
for geocoding addresses.

Reverse geocoding functions:
[`reverse_geo_lite_sf()`](https://dieghernan.github.io/nominatimlite/dev/reference/reverse_geo_lite_sf.md)

## Examples

``` r
# \donttest{
reverse_geo_lite(lat = 40.75728, long = -73.98586)
#> # A tibble: 1 × 3
#>   address                                                              lat   lon
#>   <chr>                                                              <dbl> <dbl>
#> 1 Times Square, Manhattan Community Board 5, Manhattan, New York Co…  40.8 -74.0

# Reverse geocode multiple coordinate pairs.
reverse_geo_lite(lat = c(40.75728, 55.95335), long = c(-73.98586, -3.188375))
#> 
  |                                                        
  |                                                  |   0%
  |                                                        
  |=========================                         |  50%
  |                                                        
  |==================================================| 100%
#> # A tibble: 2 × 3
#>   address                                                             lat    lon
#>   <chr>                                                             <dbl>  <dbl>
#> 1 Times Square, Manhattan Community Board 5, Manhattan, New York C…  40.8 -74.0 
#> 2 East End, Waterloo Place, Waterloo Place, Greenside, Broughton, …  56.0  -3.19

# Set the zoom to the country level.
sev <- reverse_geo_lite(
  lat = c(40.75728, 55.95335), long = c(-73.98586, -3.188375),
  custom_query = list(zoom = 0, extratags = TRUE),
  verbose = TRUE, full_results = TRUE
)
#> 
  |                                                        
  |                                                  |   0%
  |                                                        
  |=========================                         |  50%
  |                                                        
  |==================================================| 100%

dplyr::glimpse(sev)
#> Rows: 2
#> Columns: 48
#> $ address                            <chr> "United States", "United Kingdom"
#> $ lat                                <dbl> 39.78373, 54.70235
#> $ lon                                <dbl> -100.445882, -3.276575
#> $ place_id                           <int> 52172514, 274782588
#> $ licence                            <chr> "Data © OpenStreetMap contributors,…
#> $ osm_type                           <chr> "relation", "relation"
#> $ osm_id                             <int> 148838, 62149
#> $ category                           <chr> "boundary", "boundary"
#> $ type                               <chr> "administrative", "administrative"
#> $ place_rank                         <int> 4, 4
#> $ importance                         <dbl> 1.0000000, 0.9388534
#> $ addresstype                        <chr> "country", "country"
#> $ name                               <chr> "United States", "United Kingdom"
#> $ display_name                       <chr> "United States", "United Kingdom"
#> $ address.country                    <chr> "United States", "United Kingdom"
#> $ address.country_code               <chr> "us", "gb"
#> $ extratags.flag                     <chr> "https://upload.wikimedia.org/wikip…
#> $ extratags.wikidata                 <chr> "Q30", "Q145"
#> $ extratags.wikipedia                <chr> "en:United States", "en:United King…
#> $ extratags.population               <chr> "331449281", "69483939"
#> $ extratags.border_type              <chr> "national", NA
#> $ extratags.driving_side             <chr> "right", "left"
#> $ `extratags.flag:wikidata`          <chr> "Q42537", NA
#> $ `extratags.population:date`        <chr> "2020", "2025"
#> $ `extratags.ISO3166-1:alpha2`       <chr> "US", "GB"
#> $ `extratags.ISO3166-1:alpha3`       <chr> "USA", "GBR"
#> $ extratags.default_language         <chr> "en", "en"
#> $ `extratags.ISO3166-1:numeric`      <chr> "840", "826"
#> $ `extratags.alt_short_name:en`      <chr> "US;USA", NA
#> $ `extratags.alt_short_name:es`      <chr> "EUA", NA
#> $ `extratags.alt_short_name:pl`      <chr> "St. Zj.", NA
#> $ `extratags.old_short_name:ru`      <chr> "САСШ", NA
#> $ extratags.wikimedia_commons        <chr> "Category:United States", "Category…
#> $ extratags.short_official_name      <chr> "U.S.A.", NA
#> $ `extratags.alt_official_name:en`   <chr> "The United States of America", NA
#> $ `extratags.not:official_name:vi`   <chr> "Hợp chủng quốc Hoa Kỳ;Hợp chúng qu…
#> $ `extratags.short_official_name:en` <chr> "U.S.A.", NA
#> $ extratags.admin_level              <chr> "2", "2"
#> $ boundingbox                        <list> <-14.76084, 71.58895, -180.00000, 1…
#> $ extratags.sqkm                     <chr> NA, "243610"
#> $ `extratags.ref:gss`                <chr> NA, "K02000001"
#> $ extratags.currency                 <chr> NA, "GBP"
#> $ extratags.timezone                 <chr> NA, "Europe/London"
#> $ extratags.native_name              <chr> NA, "United Kingdom of Great Britai…
#> $ extratags.linked_place             <chr> NA, "country"
#> $ `extratags.native_name:da`         <chr> NA, "Det Forenede Kongerige Storbri…
#> $ `extratags.native_name:es`         <chr> NA, "Reino Unido de Gran Bretaña e …
#> $ `extratags.native_name:vi`         <chr> NA, "Vương quốc Liên hiệp Anh và Bắ…
# }
```
