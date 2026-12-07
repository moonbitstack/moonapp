///|
#export_name("inspect_window")
pub fn inspect_window(
  host : String,
  dpi : Double,
  lx : Double,
  ly : Double,
  ime_text : String,
) -> String {
  let scale = @moonapp.scale_from_dpi(dpi)
  let log_w = 800.0
  let log_h = 500.0
  let phys_w = @moonapp.to_extent(@moonapp.to_physical(log_w, scale))
  let phys_h = @moonapp.to_extent(@moonapp.to_physical(log_h, scale))
  let px = @moonapp.to_pixel(@moonapp.to_physical(lx, scale))
  let py = @moonapp.to_pixel(@moonapp.to_physical(ly, scale))

  let mini = @moonapp.Frame::new(32, 20)
  mini.fill(@moonapp.Rgba::solid(135, 170, 70))
  mini.fill_rect(6, 5, 20, 10, @moonapp.Rgba::solid(238, 245, 221))
  let sample = mini.get(10, 8)

  let vp = @spec.Viewport::new(log_w, log_h, dpr=scale)
  let bridge = @surf.EventBridge::new(vp)
  let evs : Array[@moonapp.Event] = [
    @moonapp.PointerMoved(px.to_double(), py.to_double()),
    if ime_text != "" {
      @moonapp.Text(ime_text)
    } else {
      @moonapp.Focused(true)
    },
  ]
  let raw = bridge.feed(evs)

  let backend_api = match host {
    "cocoa" => "AppKit / Objective-C Runtime · CAMetalLayer / CGContext"
    "wayland" => "Wayland wl_surface + xdg_toplevel · wp_fractional_scale_v1"
    "x11" => "Xlib / XInput2 + XIM · MIT-SHM PutImage"
    _ => "Win32 CreateWindowExW · PerMonitorV2 DPI + IMM32 IME"
  }

  let out : Json = {
    "host": Json::string(backend_api),
    "scale": Json::number((scale * 100.0).round() / 100.0),
    "physW": Json::number(phys_w.to_double()),
    "physH": Json::number(phys_h.to_double()),
    "physX": Json::number(px.to_double()),
    "physY": Json::number(py.to_double()),
    "bridgedCount": Json::number(raw.events.length().to_double()),
    "sampleRgba": Json::string(
      "rgba(\{sample.r}, \{sample.g}, \{sample.b}, \{sample.a})",
    ),
    "imeEcho": Json::string(
      if ime_text == "" {
        "(awaiting IME commit)"
      } else {
        "Event::Text(\"\{ime_text}\")"
      },
    ),
  }
  out.stringify()
}
