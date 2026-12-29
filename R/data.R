#' OpenStreetMap amenities
#'
#' @description
#' A dataset of amenity values available on OpenStreetMap.
#'
#' @format
#' A [tibble][tibble::tbl_df] with
#' `r prettyNum(nrow(nominatimlite::osm_amenities), big.mark = ",")` rows and
#' three columns:
#' \describe{
#'   \item{category}{Amenity category.}
#'   \item{amenity}{Amenity value.}
#'   \item{comment}{Brief description of the amenity type.}
#' }
#'
#' @source <https://wiki.openstreetmap.org/wiki/Key:amenity>
#'
#' @note The data were extracted on **July 11, 2026**. See
#' `inst/COPYRIGHTS` for copyright and license details.
#'
#' @family amenity
#' @keywords datasets
#'
#' @docType data
#' @name osm_amenities
#' @encoding UTF-8
#'
#' @examples
#' data("osm_amenities")
#'
#' osm_amenities
NULL
