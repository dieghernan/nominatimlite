# General ----
#' Report an unreachable API endpoint
#'
#' @param url The requested URL.
#' @returns Invisible `NULL`.
#' @noRd
message_api_unavailable <- function(url) {
  message("Could not reach the API endpoint: ", url, ".")
}

#' Report an empty response
#'
#' @param query Optional text identifying the query.
#' @returns Invisible `NULL`.
#' @noRd
message_no_results <- function(query = NULL) {
  if (is.null(query)) {
    message("No results were found for the query.")
    return(invisible(NULL))
  }

  message("No results were found for the query: ", query, ".")
}

#' Limit the number of results per query
#'
#' @inheritParams geo_lite limit
#' @returns The requested limit capped at 50.
#' @noRd
cap_limit <- function(limit) {
  if (limit <= 50) {
    return(limit)
  }

  message(paste0(
    "Nominatim returns at most 50 results per query. ",
    "`limit` has been set to 50."
  ))
  min(50, limit)
}

#' Apply a function to indices with optional progress reporting
#'
#' Show progress only for two or more iterations.
#'
#' @param n Number of iterations.
#' @inheritParams geo_lite progressbar
#' @param f A function that takes a single index.
#' @returns A list of results in index order.
#' @noRd
progress_lapply <- function(n, progressbar, f) {
  progressbar <- all(progressbar, n > 1)

  if (progressbar) {
    pb <- txtProgressBar(min = 0, max = n, width = 50, style = 3)
    on.exit(close(pb))
  }

  lapply(seq_len(n), function(i) {
    if (progressbar) {
      setTxtProgressBar(pb, i)
    }
    f(i)
  })
}

#' Validate and clamp coordinate pairs
#'
#' Reject missing values and report any adjustments.
#'
#' @param lat,long Numeric latitude and longitude vectors of equal length.
#' @returns A list with `lat` in `[-90, 90]` and `long` in `[-180, 180]`.
#' @noRd
cap_coordinates <- function(lat, long) {
  if (!is.numeric(lat) || !is.numeric(long)) {
    stop("`lat` and `long` must be numeric.", call. = FALSE)
  }

  if (length(lat) != length(long)) {
    stop("`lat` and `long` must have the same length.", call. = FALSE)
  }

  if (anyNA(lat) || anyNA(long)) {
    stop("`lat` and `long` must not contain missing values.", call. = FALSE)
  }

  lat_cap <- pmax(pmin(lat, 90), -90)
  if (any(lat_cap != lat)) {
    message("Latitude values outside [-90, 90] were clamped to that range.")
  }

  long_cap <- pmax(pmin(long, 180), -180)
  if (any(long_cap != long)) {
    message("Longitude values outside [-180, 180] were clamped to that range.")
  }

  list(lat = lat_cap, long = long_cap)
}

#' Rename the default coordinate columns
#'
#' @param x A data frame with `lat` and `lon` columns.
#' @inheritParams geo_lite lat long
#' @returns The input with the requested coordinate column names.
#' @noRd
rename_coordinate_cols <- function(x, lat = "lat", long = "lon") {
  nmes <- names(x)
  nmes[nmes == "lat"] <- lat
  nmes[nmes == "lon"] <- long
  names(x) <- nmes

  x
}

#' Convert coordinates to double precision
#'
#' @param x A data frame containing the coordinate columns.
#' @param lat,long Names of the latitude and longitude columns.
#' @returns The input with both coordinate columns converted to doubles.
#' @noRd
convert_coordinate_cols <- function(x, lat = "lat", long = "lon") {
  x[lat] <- as.double(x[[lat]])
  x[long] <- as.double(x[[long]])

  x
}

#' Extract bounding box coordinates
#'
#' Transform spatial inputs to WGS 84 before computing their extent.
#'
#' @inheritParams geo_amenity bbox
#' @returns A vector of bounding box coordinates.
#' @noRd
normalize_bbox <- function(bbox) {
  if (any(inherits(bbox, "sf"), inherits(bbox, "sfc"))) {
    bbox <- sf::st_transform(bbox, 4326)
    bbox <- sf::st_bbox(bbox)
  }

  as.vector(bbox)
}

#' Collect the first value of each structured search field
#'
#' @inheritParams geo_lite_struct
#' @returns A named list of strings with `NA` for omitted fields.
#' @noRd
structured_query_params <- function(
  amenity = NULL,
  street = NULL,
  city = NULL,
  county = NULL,
  state = NULL,
  country = NULL,
  postalcode = NULL
) {
  pars <- list(
    amenity = amenity[1],
    street = street[1],
    city = city[1],
    county = county[1],
    state = state[1],
    country = country[1],
    postalcode = postalcode[1]
  )

  lapply(pars, function(x) {
    if (is.null(x)) {
      return(NA_character_)
    }
    as.character(x)
  })
}

#' Label structured search fields for inclusion in the results
#'
#' @param pars A named list from `structured_query_params()`.
#' @returns A [tibble][tibble::tbl_df] with column names prefixed by `q_`.
#' @noRd
structured_query_tbl <- function(pars) {
  tbl_query <- dplyr::as_tibble(pars)
  names(tbl_query) <- paste0("q_", names(tbl_query))

  tbl_query
}

#' Drop query options that are NULL or contain missing values
#'
#' @param x A named list of query options.
#' @returns The list of remaining options in their original order.
#' @noRd
compact_query_options <- function(x) {
  is_missing <- vapply(
    x,
    function(option) {
      any(is.null(option), is.na(option))
    },
    FUN.VALUE = logical(1)
  )

  x[!is_missing]
}

#' Format one API parameter value
#'
#' @param x A logical flag or a vector of values.
#' @returns A string with flags encoded as `1` or `0` and values joined by
#'   commas.
#' @noRd
encode_query_value <- function(x) {
  if (is.logical(x)) {
    x <- ifelse(isTRUE(x), 1, 0)
  }
  paste0(x, collapse = ",")
}

#' Replace spaces in search text with plus signs
#'
#' @param x A character vector of search terms.
#' @returns The modified character vector.
#' @noRd
encode_search_text <- function(x) {
  gsub(" ", "+", x, fixed = TRUE)
}

#' Set the address details option
#'
#' @param url The request URL.
#' @inheritParams geo_lite full_results
#' @param always Whether to append `addressdetails=0` when details are off.
#' @returns The URL with the requested address details setting.
#' @noRd
add_address_details <- function(url, full_results, always = FALSE) {
  if (isTRUE(full_results)) {
    return(paste0(url, "&addressdetails=1"))
  }

  if (always) {
    return(paste0(url, "&addressdetails=0"))
  }

  url
}

#' Request full GeoJSON geometry when needed
#'
#' @param url The request URL.
#' @inheritParams geo_lite_sf points_only
#' @returns The URL with `polygon_geojson=1` appended for full geometry.
#' @noRd
add_polygon_geojson <- function(url, points_only) {
  if (!isTRUE(points_only)) {
    return(paste0(url, "&polygon_geojson=1"))
  }

  url
}

#' Build a Nominatim search URL
#'
#' @inheritParams geo_lite nominatim_server limit full_results custom_query
#' @inheritParams geo_lite_sf points_only
#' @param format The API response format.
#' @param query Free-form search text or `NULL` for a structured search.
#' @returns The search URL with the requested options.
#' @noRd
build_search_url <- function(
  nominatim_server,
  format,
  limit,
  full_results,
  custom_query = list(),
  query = NULL,
  points_only = TRUE
) {
  if (is.null(query)) {
    url <- paste0(
      prepare_api_url(nominatim_server, "search?"),
      "format=",
      format,
      "&limit=",
      limit
    )
  } else {
    url <- paste0(
      prepare_api_url(nominatim_server, "search?q="),
      encode_search_text(query),
      "&format=",
      format,
      "&limit=",
      limit
    )
  }

  url <- add_address_details(url, full_results)
  url <- add_polygon_geojson(url, points_only)
  add_custom_query(custom_query, url)
}

#' Build a Nominatim reverse geocoding URL
#'
#' @inheritParams build_search_url
#' @param lat,long Latitude and longitude of one location in degrees.
#' @returns The reverse geocoding URL for the location.
#' @noRd
build_reverse_url <- function(
  nominatim_server,
  lat,
  long,
  format,
  full_results,
  custom_query = list(),
  points_only = TRUE
) {
  url <- paste0(
    prepare_api_url(nominatim_server, "reverse?"),
    "lat=",
    lat,
    "&lon=",
    long,
    "&format=",
    format
  )

  url <- add_polygon_geojson(url, points_only)
  url <- add_address_details(url, full_results, always = TRUE)
  add_custom_query(custom_query, url)
}

#' Build a Nominatim lookup URL
#'
#' @inheritParams geo_lite nominatim_server full_results custom_query
#' @param nodes A comma-separated string of OSM object IDs with type prefixes.
#' @returns The lookup URL for a JSONv2 response.
#' @noRd
build_lookup_url <- function(
  nominatim_server,
  nodes,
  full_results,
  custom_query = list()
) {
  url <- paste0(
    prepare_api_url(nominatim_server, "lookup?"),
    "osm_ids=",
    nodes,
    "&format=jsonv2"
  )

  url <- add_address_details(url, full_results)
  add_custom_query(custom_query, url)
}

#' Pair original coordinates with their clamped values
#'
#' @inheritParams cap_coordinates
#' @returns A list of all rows (`init`) and distinct rows (`unique`).
#' @noRd
reverse_query_keys <- function(lat, long) {
  coords <- cap_coordinates(lat, long)
  init_key <- dplyr::tibble(
    lat_key_int = lat,
    long_key_int = long,
    lat_cap_int = coords$lat,
    long_cap_int = coords$long
  )

  list(init = init_key, unique = dplyr::distinct(init_key))
}

#' Run reverse queries and retain the original coordinate keys
#'
#' @param key The distinct rows from `reverse_query_keys()`.
#' @inheritParams geo_lite progressbar
#' @param f A function accepting `lat_cap` and `long_cap`.
#' @returns The combined results with the original keys for joining.
#' @noRd
run_reverse_queries <- function(key, progressbar, f) {
  all_res <- progress_lapply(nrow(key), progressbar, function(i) {
    rw <- key[i, ]
    res_single <- f(
      lat_cap = as.double(rw$lat_cap_int),
      long_cap = as.double(rw$long_cap_int)
    )

    dplyr::bind_cols(res_single, rw[, c(1, 2)])
  })

  dplyr::bind_rows(all_res)
}

#' Append named API parameters to a URL
#'
#' @inheritParams geo_lite custom_query
#' @param url The request URL.
#' @returns The updated URL or the original URL for empty or unnamed options.
#' @noRd
add_custom_query <- function(custom_query = list(), url) {
  if (any(length(custom_query) == 0, isFALSE(is_named(custom_query)))) {
    return(url)
  }

  custom_query <- lapply(custom_query, encode_query_value)

  opts <- paste0(names(custom_query), "=", custom_query, collapse = "&")

  end_url <- paste0(url, "&", opts)

  end_url
}

#' Check that all elements have names
#'
#' @param x An object to inspect.
#' @returns `TRUE` if names exist and none are missing or empty.
#' @noRd
is_named <- function(x) {
  nm <- names(x)

  if (is.null(nm)) {
    return(FALSE)
  }
  if (anyNA(nm)) {
    return(FALSE)
  }
  if (!all(nzchar(nm))) {
    return(FALSE)
  }

  TRUE
}

#' Select search result columns and normalize bounding boxes
#'
#' @param x Search results with a `display_name` column.
#' @inheritParams geo_lite return_addresses full_results
#' @param colstokeep Names of columns to retain in every result.
#' @returns The selected columns with `address` taken from `display_name` when
#'   requested.
#' @noRd
keep_names <- function(
  x,
  return_addresses,
  full_results,
  colstokeep = "query"
) {
  x$address <- x$display_name
  if ("boundingbox" %in% names(x)) {
    bbun <- lapply(x$boundingbox, function(y) {
      unl <- unlist(y)
      bb <- dplyr::tibble(boundingbox = list(as.double(unl)))
      bb
    })
    bbun <- dplyr::bind_rows(bbun)
    cln <- x[, names(x) != "boundingbox"]
    x <- dplyr::bind_cols(cln, bbun)
  }

  out_cols <- colstokeep
  if (return_addresses) {
    out_cols <- c(out_cols, "address")
  }
  if (full_results) {
    out_cols <- c(out_cols, "address", names(x))
  }

  out_cols <- unique(out_cols)
  out <- x[, out_cols]

  out
}

#' Select reverse geocoding result columns
#'
#' @param x Reverse results with a `display_name` column.
#' @param address Name for the output address column.
#' @param return_coords Whether to include coordinates in reduced results.
#' @inheritParams geo_lite full_results
#' @param colstokeep Names of columns to retain in every result.
#' @returns The selected columns, including coordinates for full results.
#' @noRd
keep_names_rev <- function(
  x,
  address = "address",
  return_coords = FALSE,
  full_results = FALSE,
  colstokeep = address
) {
  x$xxxyyyzzz <- x$display_name
  nm <- names(x)
  nm <- gsub("xxxyyyzzz", address, nm, fixed = TRUE)
  names(x) <- nm
  out_cols <- colstokeep
  if (return_coords) {
    out_cols <- c(out_cols, "lat", "lon")
  }
  if (full_results) {
    out_cols <- c(out_cols, "lat", "lon", names(x))
  }

  out_cols <- unique(out_cols)
  out <- x[, out_cols]

  out
}

#' Join the server URL and API endpoint
#'
#' @inheritParams geo_lite nominatim_server
#' @param entry Endpoint path and query string without a leading slash.
#' @returns The complete endpoint URL.
#' @noRd
prepare_api_url <- function(
  nominatim_server = "https://nominatim.openstreetmap.org/",
  entry
) {
  api <- paste0(gsub("/$", "", nominatim_server), "/", entry)
  api
}

# Tibble helpers ----

#' Preserve unmatched queries with missing coordinates
#'
#' @param x A table of input queries.
#' @param lat,lon Output names for the latitude and longitude columns.
#' @returns A [tibble][tibble::tbl_df] with missing numeric coordinates.
#' @noRd
empty_tbl <- function(x, lat, lon) {
  init_nm <- names(x)
  x <- dplyr::as_tibble(x)
  x$lat <- NA_real_
  x$lon <- x$lat

  names(x) <- c(init_nm, lat, lon)

  x
}

#' Preserve reverse queries with missing addresses
#'
#' @param x A table of input coordinates.
#' @param address Name for the output address column.
#' @returns A [tibble][tibble::tbl_df] with a missing address as the first
#'   column.
#' @noRd
empty_tbl_rev <- function(x, address) {
  init_nm <- names(x)
  x <- dplyr::as_tibble(x)
  x$n <- NA_character_

  names(x) <- c(init_nm, address)

  # Put the address column first.
  x <- x[, c(address, init_nm)]

  x
}

#' Flatten a reverse geocoding response
#'
#' @param x A parsed JSON response for one location.
#' @returns A [tibble][tibble::tbl_df] with prefixed address and extra tag
#'   fields.
#' @noRd
unnest_reverse <- function(x) {
  # Unnest nested fields.

  lngths <- lengths(x)

  # Remove `NULL` fields.
  x <- x[lngths > 0]

  endobj <- dplyr::as_tibble(x[lngths == 1])

  # Add OSM address fields.
  if ("address" %in% names(x)) {
    ad <- dplyr::as_tibble(x$address)[1, ]
    names(ad) <- paste0("address.", names(ad))

    endobj <- dplyr::bind_cols(endobj, ad)
  }

  if ("extratags" %in% names(x)) {
    xtra <- dplyr::as_tibble(x$extratags)[1, ]
    names(xtra) <- paste0("extratags.", names(xtra))
    endobj <- dplyr::bind_cols(endobj, xtra)
  }

  if ("boundingbox" %in% names(x)) {
    bb <- dplyr::tibble(boundingbox = list(as.double(x$boundingbox)))
    endobj <- dplyr::bind_cols(endobj, bb)
  }

  endobj
}
# sf helpers ----
#' Preserve unmatched queries with empty point geometries
#'
#' @param x A table of input queries.
#' @returns An [sf][sf::st_sf] object with empty points in WGS 84.
#' @noRd
empty_sf <- function(x) {
  x <- dplyr::as_tibble(x)
  x$geometry <- "POINT EMPTY"

  out <- sf::st_as_sf(x, wkt = "geometry", crs = sf::st_crs(4326))

  out
}

#' Prepare spatial results for tibble operations
#'
#' @param x An [sf][sf::st_sf] object.
#' @returns An [sf][sf::st_sf] tibble with geometry last after
#'   `sf::st_make_valid()`.
#' @noRd
sf_to_tbl <- function(x) {
  if (all(!inherits(x, "tbl"), inherits(x, "sf"))) {
    # Add the expected `sf` tibble classes when they are missing.
    template <- class(empty_sf(dplyr::tibble(a = 1)))
    class(x) <- template
  }

  # Reorder columns because geometry remains last even when not selected.
  x <- x[, setdiff(names(x), "geometry")]

  result_out <- sf::st_make_valid(x)

  result_out
}

#' Expand nested GeoJSON search fields
#'
#' @param x Spatial search results with optional JSON fields.
#' @returns An [sf][sf::st_sf] object with prefixed address and extra tag
#'   columns.
#' @noRd
unnest_sf <- function(x) {
  # Unnest nested fields.
  if ("address" %in% names(x)) {
    # Unnest address fields.
    add <- as.character(x$address)
    newadd <- lapply(add, function(x) {
      df <- jsonlite::fromJSON(x, simplifyVector = TRUE)
      dplyr::as_tibble(df)
    })

    newadd <- dplyr::bind_rows(newadd)
    names(newadd) <- paste0("address.", names(newadd))

    newsfobj <- x[, setdiff(names(x), "address")]
    x <- dplyr::bind_cols(newsfobj, newadd)
  }

  if ("extratags" %in% names(x)) {
    # Unnest extra tag fields.
    xtra <- as.character(x$extratags)

    newxtra <- lapply(xtra, function(x) {
      if (any(is.null(x), is.na(x))) {
        return(dplyr::tibble(xxx_empty_remove = NA))
      }
      df <- jsonlite::fromJSON(x, simplifyVector = TRUE)
      dplyr::as_tibble(df)
    })

    newxtra <- dplyr::bind_rows(newxtra)
    names(newxtra) <- paste0("extratags.", names(newxtra))

    newsfobj <- x[, setdiff(names(x), "extratags")]
    x <- dplyr::bind_cols(newsfobj, newxtra)
    x <- x[, setdiff(names(x), "extratags.xxx_empty_remove")]
  }

  x <- sf_to_tbl(x)

  x
}

#' Expand nested GeoJSON fields for one reverse query
#'
#' @param x Spatial reverse geocoding results for one location.
#' @returns An [sf][sf::st_sf] object with missing fields removed and nested
#'   fields expanded.
#' @noRd
unnest_sf_reverse <- function(x) {
  # Remove `NULL` fields.
  nulls_or_nas <- vapply(
    x,
    function(a_col) {
      any(is.null(a_col), is.na(a_col))
    },
    FUN.VALUE = logical(1)
  )

  x <- x[!nulls_or_nas]

  # Unnest nested fields.
  if ("address" %in% names(x)) {
    # Unnest address fields.
    add <- as.character(x$address)
    newadd <- lapply(add, function(x) {
      df <- jsonlite::fromJSON(x, simplifyVector = TRUE)
      dplyr::as_tibble(df)
    })

    newadd <- dplyr::bind_rows(newadd)[1, ]
    names(newadd) <- paste0("address.", names(newadd))

    newsfobj <- x[, setdiff(names(x), "address")]
    x <- dplyr::bind_cols(newsfobj, newadd)
  }

  if ("extratags" %in% names(x)) {
    # Unnest extra tag fields.
    xtra <- as.character(x$extratags)

    newxtra <- lapply(xtra, function(x) {
      df <- jsonlite::fromJSON(x, simplifyVector = TRUE)
      dplyr::as_tibble(df)
    })

    newxtra <- dplyr::bind_rows(newxtra)[1, ]
    names(newxtra) <- paste0("extratags.", names(newxtra))

    newsfobj <- x[, setdiff(names(x), "extratags")]
    x <- dplyr::bind_cols(newsfobj, newxtra)
  }

  x <- sf_to_tbl(x)

  x
}
