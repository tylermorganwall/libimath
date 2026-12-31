library(libimath)

dll = getLoadedDLLs()[["libimath"]]
routines = getDLLRegisteredRoutines(dll)[[".Call"]]
arity = vapply(routines, `[[`, integer(1), "numParameters")
expected = c(C_imath_rotate_point = 2L, C_print_imath_version = 0L)
stopifnot(
  identical(dll[["dynamicLookup"]], FALSE),
  identical(arity[names(expected)], expected)
)

# Registered names must still be rejected when supplied as strings.
by_name = try(.Call("C_print_imath_version", PACKAGE = "libimath"), silent = TRUE)
stopifnot(inherits(by_name, "try-error"))

point = c(1, 0, 0)
rotated = imath_rotate_point(point, c(0, 0, pi / 2))
stopifnot(isTRUE(all.equal(rotated, c(x = 0, y = 1, z = 0), tolerance = 1e-6)))

output = capture.output({
  result = withVisible(print_imath_version())
})
stopifnot(
  any(grepl("Imath version", output, fixed = TRUE)),
  is.null(result$value),
  !result$visible
)
