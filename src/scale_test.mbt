///|
/// The arithmetic the site's window stage prints, checked here so the page and
/// the library cannot disagree: the same four steps — a density becomes a scale,
/// a logical length becomes physical, a physical length becomes whole pixels —
/// at the densities the four desktops report.
test "a window at four screen densities is the frame the stage reports" {
  let cases : Array[(Double, Int32, Int32)] = [
    (96.0, 800, 500),
    (120.0, 1000, 625),
    (144.0, 1200, 750),
    (192.0, 1600, 1000),
  ]
  for window in cases {
    let (density, width, height) = window
    let scale = @moonapp.scale_from_dpi(density)
    let physical_width = @moonapp.to_extent(@moonapp.to_physical(800.0, scale))
    let physical_height = @moonapp.to_extent(@moonapp.to_physical(500.0, scale))
    assert_eq(physical_width, width)
    assert_eq(physical_height, height)
    // The frame is laid out again at the size the desktop granted, and the
    // logical size comes back the same.
    assert_eq(@moonapp.to_logical(physical_width.to_double(), scale), 800.0)
    assert_eq(@moonapp.to_logical(physical_height.to_double(), scale), 500.0)
  }
}

///|
test "a pointer anywhere in the window lands on one physical pixel" {
  let corners : Array[(Double, Double, Double, Int32, Int32)] = [
    (0.0, 0.0, 1.5, 0, 0),
    (400.0, 250.0, 1.5, 600, 375),
    (800.0, 500.0, 1.5, 1200, 750),
    (400.0, 250.0, 2.0, 800, 500),
    (400.0, 250.0, 1.25, 500, 313),
  ]
  for spot in corners {
    let (x, y, scale, want_x, want_y) = spot
    assert_eq(@moonapp.to_pixel(@moonapp.to_physical(x, scale)), want_x)
    assert_eq(@moonapp.to_pixel(@moonapp.to_physical(y, scale)), want_y)
  }
}

///|
/// A host that reports no density is at the base one, and a window still has a
/// size: nothing on the page can come out zero by dividing by nothing.
test "a density nobody reported still gives a window a size" {
  assert_eq(@moonapp.scale_from_dpi(0.0), 1.0)
  assert_eq(
    @moonapp.to_extent(
      @moonapp.to_physical(800.0, @moonapp.scale_from_dpi(0.0)),
    ),
    800,
  )
  assert_eq(
    @moonapp.to_pixel(@moonapp.to_physical(1.0, @moonapp.to_physical(1.0, 0.0))),
    1,
  )
}
