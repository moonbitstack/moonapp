///|
test "monitor geometry, fractional DPI, and work area helpers" {
  let primary : @moonapp.MonitorInfo = {
    name: "DP-1",
    x: 0,
    y: 0,
    width: 1920,
    height: 1080,
    refresh_mhz: 144000,
    scale_factor: 1.0,
  }
  let hidpi : @moonapp.MonitorInfo = {
    name: "eDP-1",
    x: 1920,
    y: 0,
    width: 3000,
    height: 2000,
    refresh_mhz: 60000,
    scale_factor: 1.5,
  }
  assert_eq(monitor_scale(primary), 1.0)
  assert_eq(monitor_dpi(primary), 96.0)
  assert_eq(monitor_dpi(hidpi), 144.0)
  assert_eq(monitor_logical_size(hidpi), (2000.0, 2000.0 / 1.5))
  assert_eq(monitor_scale({ ..primary, scale_factor: 0.0, }), 1.0)
  assert_eq(monitor_contains(primary, 1919, 1079), true)
  assert_eq(monitor_contains(primary, 1920, 0), false)
  assert_eq(monitor_contains(hidpi, 1920, 0), true)
  assert_eq(monitor_contains(hidpi, 4919, 1999), true)
  let list = [primary, hidpi]
  assert_eq(monitor_at(list, 100, 100).map(fn(m) { m.name }), Some("DP-1"))
  assert_eq(monitor_at(list, 2000, 500).map(fn(m) { m.name }), Some("eDP-1"))
  assert_eq(monitor_at(list, -1, 0) is None, true)
  assert_eq(scale_changed(1.0, 1.0001), false)
  assert_eq(scale_changed(1.0, 1.25), true)
  assert_eq(scale_changed(1.5, 2.0), true)
}

///|
test "memory monitors implement MonitorSource and track work areas" {
  let m1 : @moonapp.MonitorInfo = {
    name: "HDMI-1",
    x: 0,
    y: 0,
    width: 2560,
    height: 1440,
    refresh_mhz: 120000,
    scale_factor: 1.25,
  }
  let m2 : @moonapp.MonitorInfo = {
    name: "DP-2",
    x: 2560,
    y: 0,
    width: 3840,
    height: 2160,
    refresh_mhz: 60000,
    scale_factor: 2.0,
  }
  let area1 : WorkArea = { x: 0, y: 0, width: 2560, height: 1392, }
  let source = MemoryMonitors::new([m1, m2], areas=[area1], primary_index=1)
  assert_eq(source.monitors().length(), 2)
  assert_eq(source.primary_monitor().name, "DP-2")
  assert_eq(source.work_area(m1), area1)
  assert_eq(area1.contains(100, 1391), true)
  assert_eq(area1.contains(100, 1392), false)
  assert_eq(area1.is_empty(), false)
  assert_eq(source.work_area(m2), WorkArea::{
    x: 2560,
    y: 0,
    width: 3840,
    height: 2160,
  })
  assert_eq(source.work_area(m2).logical_size(2.0), (1920.0, 1080.0))
}

///|
test "live app reports monitors and window current monitor" {
  guard rig(@moonapp.window_config) is Some(rig) else { return }
  let monitors = rig.app.monitors()
  assert_eq(monitors.length() >= 1, true)
  let primary = rig.app.primary_monitor()
  assert_eq(primary.scale_factor > 0.0, true)
  let current = rig.window.current_monitor()
  assert_eq(current.width, rig.width)
  assert_eq(current.height, rig.height)
  assert_eq(current.scale_factor > 0.0, true)
  rig.window.close()
  rig.app.close()
}
