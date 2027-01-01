# Search for addresses with structured queries

Searches for addresses already split into components and returns
matching results as a
[tibble](https://tibble.tidyverse.org/reference/tbl_df-class.html). Use
[`geo_lite_struct_sf()`](https://dieghernan.github.io/nominatimlite/dev/reference/geo_lite_struct_sf.md)
to return an [`sf`](https://r-spatial.github.io/sf/reference/sf.html)
object instead.

This function performs the **structured address search** described in
the [API
endpoint](https://nominatim.org/release-docs/latest/api/Search/). To
perform a free-form search, use
[`geo_lite()`](https://dieghernan.github.io/nominatimlite/dev/reference/geo_lite.md).

## Usage

``` r
geo_lite_struct(
  amenity = NULL,
  street = NULL,
  city = NULL,
  county = NULL,
  state = NULL,
  country = NULL,
  postalcode = NULL,
  lat = "lat",
  long = "lon",
  limit = 1,
  full_results = FALSE,
  return_addresses = TRUE,
  verbose = FALSE,
  nominatim_server = "https://nominatim.openstreetmap.org/",
  custom_query = list()
)
```

## Arguments

- amenity:

  A character string specifying the name or type of amenity. See
  [`geo_amenity()`](https://dieghernan.github.io/nominatimlite/dev/reference/geo_amenity.md).

- street:

  A character string specifying the house number and street name.

- city:

  A character string specifying the city.

- county:

  A character string specifying the county.

- state:

  A character string specifying the state.

- country:

  A character string specifying the country.

- postalcode:

  A character string specifying the postal code.

- lat:

  A character string specifying the name of the latitude column in the
  output. Defaults to `"lat"`.

- long:

  A character string specifying the name of the longitude column in the
  output. Defaults to `"lon"`.

- limit:

  A positive integer specifying the maximum number of results to return
  per query. Nominatim returns at most 50 results per query.

- full_results:

  A logical value indicating whether to return all available fields from
  the Nominatim API. If `FALSE`, only query metadata, location data and
  requested address columns are returned.

- return_addresses:

  A logical value indicating whether to include single-line addresses in
  the results.

- verbose:

  A logical value indicating whether to display detailed messages in the
  console.

- nominatim_server:

  A character string specifying the base URL of the Nominatim server.
  Defaults to `"https://nominatim.openstreetmap.org/"`.

- custom_query:

  A named list of additional API parameters, for example
  `list(countrycodes = "US")`. See **Details**.

## Value

A [tibble](https://tibble.tidyverse.org/reference/tbl_df-class.html)
with one row per match. If a query returns no matches or the download
fails, its row contains `NA` coordinates.

## Details

A structured address search accepts an address already split into
components. Supply one address per call. Only the first value of each
component is used. Provide at least one component to run a search.

See <https://nominatim.org/release-docs/latest/api/Search/> for
additional parameters to pass to `custom_query`.

## See also

Address search functions:
[`geo_lite()`](https://dieghernan.github.io/nominatimlite/dev/reference/geo_lite.md),
[`geo_lite_sf()`](https://dieghernan.github.io/nominatimlite/dev/reference/geo_lite_sf.md),
[`geo_lite_struct_sf()`](https://dieghernan.github.io/nominatimlite/dev/reference/geo_lite_struct_sf.md)

## Examples

``` r
# \donttest{
pl_mayor <- geo_lite_struct(
  street = "Plaza Mayor", country = "Spain",
  limit = 50, full_results = TRUE
)

dplyr::glimpse(pl_mayor)
#> Rows: 34
#> Columns: 44
#> $ q_amenity                <chr> NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, N…
#> $ q_street                 <chr> "Plaza Mayor", "Plaza Mayor", "Plaza Mayor", …
#> $ q_city                   <chr> NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, N…
#> $ q_county                 <chr> NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, N…
#> $ q_state                  <chr> NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, N…
#> $ q_country                <chr> "Spain", "Spain", "Spain", "Spain", "Spain", …
#> $ q_postalcode             <chr> NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, N…
#> $ lat                      <dbl> 40.41539, 40.96503, 41.65206, 36.72108, 40.95…
#> $ lon                      <dbl> -3.7069974, -5.6640563, -4.7285484, -4.421982…
#> $ address                  <chr> "Plaza Mayor, Barrio de los Austrias, Sol, Ce…
#> $ place_id                 <int> 292554588, 434801495, 292389199, 295797060, 2…
#> $ licence                  <chr> "Data © OpenStreetMap contributors, ODbL 1.0.…
#> $ osm_type                 <chr> "relation", "way", "way", "way", "relation", …
#> $ osm_id                   <int> 16657232, 78180390, 24432960, 392521109, 1822…
#> $ category                 <chr> "place", "place", "highway", "place", "highwa…
#> $ type                     <chr> "square", "square", "pedestrian", "square", "…
#> $ place_rank               <int> 26, 26, 26, 26, 26, 26, 26, 26, 26, 26, 26, 2…
#> $ importance               <dbl> 0.43695500, 0.35441159, 0.32592895, 0.2521482…
#> $ addresstype              <chr> "square", "square", "pedestrian", "square", "…
#> $ name                     <chr> "Plaza Mayor", "Plaza Mayor", "Plaza Mayor", …
#> $ display_name             <chr> "Plaza Mayor, Barrio de los Austrias, Sol, Ce…
#> $ address.square           <chr> "Plaza Mayor", "Plaza Mayor", NA, "Plaza de l…
#> $ address.neighbourhood    <chr> "Barrio de los Austrias", NA, NA, "Centro His…
#> $ address.city_district    <chr> "Centro", "Centro", NA, NA, "Comunidad de Ciu…
#> $ address.city             <chr> "Madrid", "Salamanca", "Valladolid", "Málaga"…
#> $ address.province         <chr> "Comunidad de Madrid", "Salamanca", "Valladol…
#> $ `address.ISO3166-2-lvl6` <chr> "ES-M", "ES-SA", "ES-VA", "ES-MA", "ES-SG", "…
#> $ address.state            <chr> "Comunidad de Madrid", "Castilla y León", "Ca…
#> $ `address.ISO3166-2-lvl4` <chr> "ES-MD", "ES-CL", "ES-CL", "ES-AN", "ES-CL", …
#> $ address.postcode         <chr> "28012", "37002", "47003", "29008", "40001", …
#> $ address.country          <chr> "España", "España", "España", "España", "Espa…
#> $ address.country_code     <chr> "es", "es", "es", "es", "es", "es", "es", "es…
#> $ address.road             <chr> NA, NA, "Plaza Mayor", NA, "Plaza Mayor", "Pl…
#> $ address.suburb           <chr> NA, NA, "Plaza Mayor", NA, "La Albuera", NA, …
#> $ address.borough          <chr> NA, NA, NA, "Centro", NA, NA, NA, NA, NA, NA,…
#> $ address.municipality     <chr> NA, NA, NA, "Málaga", NA, NA, NA, NA, NA, NA,…
#> $ address.county           <chr> NA, NA, NA, "Málaga-Costa del Sol", NA, NA, N…
#> $ address.quarter          <chr> NA, NA, NA, NA, NA, "Miralvalle", NA, NA, "Sa…
#> $ address.hamlet           <chr> NA, NA, NA, NA, NA, "Olivar del Puerto", NA, …
#> $ address.town             <chr> NA, NA, NA, NA, NA, "Plasencia", NA, NA, NA, …
#> $ address.region           <chr> NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, "la P…
#> $ address.village          <chr> NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, N…
#> $ address.retail           <chr> NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, NA, N…
#> $ boundingbox              <list> <40.414989, 40.415813, -3.708120, -3.706629>…
# }
```
