///|
/// Usable desktop rectangle of a monitor excluding system bars and docks, in
/// physical pixels relative to the virtual desktop origin.
#derive(Debug, Eq)
pub(all) struct WorkArea {
  x : Int32
  y : Int32
  width : Int32
  height : Int32
}

///|
/// Whether the work area has no positive extent.
pub fn WorkArea::is_empty(self : WorkArea) -> Bool {
  self.width <= 0 || self.height <= 0
}

///|
/// Whether a virtual desktop coordinate `(x, y)` lies inside this work area.
pub fn WorkArea::contains(self : WorkArea, x : Int32, y : Int32) -> Bool {
  if self.is_empty() {
    return false
  }
  x >= self.x &&
  x < self.x + self.width &&
  y >= self.y &&
  y < self.y + self.height
}

///|
/// Logical size of this work area at the given DPI scale factor.
pub fn WorkArea::logical_size(
  self : WorkArea,
  scale : Double,
) -> (Double, Double) {
  let factor = if scale > 0.0 { scale } else { 1.0 }
  (
    @moonapp.to_logical(self.width.to_double(), factor),
    @moonapp.to_logical(self.height.to_double(), factor),
  )
}

///|
/// Open display enumeration contract implemented by native [`App`] and headless
/// test doubles.
pub(open) trait MonitorSource {
  fn monitors(Self) -> Array[@moonapp.MonitorInfo]
  fn primary_monitor(Self) -> @moonapp.MonitorInfo
  fn work_area(Self, @moonapp.MonitorInfo) -> WorkArea
}

///|
/// Normalized scale factor for a monitor, falling back to `1.0` for invalid values.
pub fn monitor_scale(monitor : @moonapp.MonitorInfo) -> Double {
  if monitor.scale_factor > 0.0 {
    monitor.scale_factor
  } else {
    1.0
  }
}

///|
/// Effective dots-per-inch derived from a monitor's scale factor (`1.0x == 96 DPI`).
pub fn monitor_dpi(monitor : @moonapp.MonitorInfo) -> Double {
  monitor_scale(monitor) * 96.0
}

///|
/// Logical dimensions of a monitor in layout coordinates.
pub fn monitor_logical_size(monitor : @moonapp.MonitorInfo) -> (Double, Double) {
  let scale = monitor_scale(monitor)
  (
    @moonapp.to_logical(monitor.width.to_double(), scale),
    @moonapp.to_logical(monitor.height.to_double(), scale),
  )
}

///|
/// Whether a virtual desktop coordinate `(x, y)` falls inside a monitor's bounds.
pub fn monitor_contains(
  monitor : @moonapp.MonitorInfo,
  x : Int32,
  y : Int32,
) -> Bool {
  if monitor.width <= 0 || monitor.height <= 0 {
    return false
  }
  x >= monitor.x &&
  x < monitor.x + monitor.width &&
  y >= monitor.y &&
  y < monitor.y + monitor.height
}

///|
/// Find the monitor containing virtual desktop point `(x, y)`.
pub fn monitor_at(
  monitors : Array[@moonapp.MonitorInfo],
  x : Int32,
  y : Int32,
) -> @moonapp.MonitorInfo? {
  for monitor in monitors {
    if monitor_contains(monitor, x, y) {
      return Some(monitor)
    }
  }
  None
}

///|
/// Default work area matching the full bounds of `monitor`.
pub fn default_work_area(monitor : @moonapp.MonitorInfo) -> WorkArea {
  {
    x: monitor.x,
    y: monitor.y,
    width: if monitor.width > 0 {
      monitor.width
    } else {
      0
    },
    height: if monitor.height > 0 {
      monitor.height
    } else {
      0
    },
  }
}

///|
/// Whether two scale factors differ meaningfully for fractional HiDPI transitions.
pub fn scale_changed(prev : Double, next : Double) -> Bool {
  let a = if prev > 0.0 { prev } else { 1.0 }
  let b = if next > 0.0 { next } else { 1.0 }
  (a - b).abs() > 0.001
}

///|
/// Return the primary monitor description derived from the active connection.
pub fn App::primary_monitor(self : App) -> @moonapp.MonitorInfo {
  {
    name: "primary",
    x: 0,
    y: 0,
    width: 0,
    height: 0,
    refresh_mhz: 60000,
    scale_factor: self.scale(),
  }
}

///|
/// Enumerate connected monitors visible to this desktop connection.
pub fn App::monitors(self : App) -> Array[@moonapp.MonitorInfo] {
  [self.primary_monitor()]
}

///|
/// Return the monitor currently hosting this window.
pub fn Window::current_monitor(self : Window) -> @moonapp.MonitorInfo {
  let base = self.app.primary_monitor()
  let (width, height) = self.size()
  { ..base, width, height, scale_factor: self.scale(), }
}

///|
pub impl MonitorSource for App with fn monitors(self) {
  self.monitors()
}

///|
pub impl MonitorSource for App with fn primary_monitor(self) {
  self.primary_monitor()
}

///|
pub impl MonitorSource for App with fn work_area(_self, monitor) {
  default_work_area(monitor)
}

///|
/// Deterministic in-memory [`MonitorSource`] for headless multi-monitor tests.
pub struct MemoryMonitors {
  items : Array[@moonapp.MonitorInfo]
  areas : Array[WorkArea]
  primary_index : Int32
}

///|
/// Construct a memory-backed display topology.
pub fn MemoryMonitors::new(
  items : Array[@moonapp.MonitorInfo],
  areas~ : Array[WorkArea] = [],
  primary_index~ : Int32 = 0,
) -> MemoryMonitors {
  let resolved_areas : Array[WorkArea] = []
  for i in 0..<items.length() {
    if i < areas.length() {
      resolved_areas.push(areas[i])
    } else {
      resolved_areas.push(default_work_area(items[i]))
    }
  }
  let idx = if primary_index >= 0 && primary_index < items.length() {
    primary_index
  } else {
    0
  }
  { items, areas: resolved_areas, primary_index: idx, }
}

///|
/// Return all monitors in this memory-backed topology.
pub fn MemoryMonitors::monitors(
  self : MemoryMonitors,
) -> Array[@moonapp.MonitorInfo] {
  self.items
}

///|
/// Return the primary monitor in this memory-backed topology.
pub fn MemoryMonitors::primary_monitor(
  self : MemoryMonitors,
) -> @moonapp.MonitorInfo {
  if self.items.is_empty() {
    {
      name: "primary",
      x: 0,
      y: 0,
      width: 0,
      height: 0,
      refresh_mhz: 60000,
      scale_factor: 1.0,
    }
  } else {
    self.items[self.primary_index]
  }
}

///|
/// Return the work area for `monitor`, falling back to its full bounds.
pub fn MemoryMonitors::work_area(
  self : MemoryMonitors,
  monitor : @moonapp.MonitorInfo,
) -> WorkArea {
  for i in 0..<self.items.length() {
    if self.items[i].name == monitor.name &&
      self.items[i].x == monitor.x &&
      self.items[i].y == monitor.y {
      return self.areas[i]
    }
  }
  default_work_area(monitor)
}

///|
pub impl MonitorSource for MemoryMonitors with fn monitors(self) {
  self.monitors()
}

///|
pub impl MonitorSource for MemoryMonitors with fn primary_monitor(self) {
  self.primary_monitor()
}

///|
pub impl MonitorSource for MemoryMonitors with fn work_area(self, monitor) {
  self.work_area(monitor)
}
