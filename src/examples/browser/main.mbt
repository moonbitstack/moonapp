// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

// The docs stage runs this package in the browser. Every number it prints is
// computed here by moonapp itself; none is written into the page by hand.

///|
/// The logical client area the stage draws: a window asked for at 800 by 500
/// points, which is what the reader sees framed.
let stage_logical_width : Double = 800.0

///|
let stage_logical_height : Double = 500.0

///|
/// The modifiers of a press, written the way a shortcut is written.
fn modifiers_label(m : @moonapp.Modifiers) -> String {
  let parts : Array[String] = []
  if m.control {
    parts.push("Ctrl")
  }
  if m.alt {
    parts.push("Alt")
  }
  if m.shift {
    parts.push("Shift")
  }
  if m.meta {
    parts.push("Meta")
  }
  if parts.is_empty() {
    "none"
  } else {
    parts.join("+")
  }
}

///|
/// A moonsurf key, spelled the way `moonsurf` names it, so the reading shows both
/// sides of the bridge rather than only the desktop one.
fn surf_key_label(k : @spec.Key) -> String {
  match k {
    @spec.Key::Char(c) => "Char(\{c})"
    @spec.Key::Enter => "Enter"
    @spec.Key::Escape => "Escape"
    @spec.Key::Tab => "Tab"
    @spec.Key::Backspace => "Backspace"
    @spec.Key::Delete => "Delete"
    @spec.Key::Insert => "Insert"
    @spec.Key::Home => "Home"
    @spec.Key::End => "End"
    @spec.Key::PageUp => "PageUp"
    @spec.Key::PageDown => "PageDown"
    @spec.Key::Up => "Up"
    @spec.Key::Down => "Down"
    @spec.Key::Left => "Left"
    @spec.Key::Right => "Right"
    @spec.Key::F(n) => "F(\{n})"
    @spec.Key::Space => "Space"
    @spec.Key::Unknown(s) => "Unknown(\{s})"
  }
}

///|
/// A window's worth of arithmetic and one trip through the bridge: what a pointer
/// move, a key press and a line of composed text produce.
///
/// `host` names a desktop, `dpi` is the screen's dots per inch, `lx` and `ly` are
/// logical points inside the client area, `vk` is a Windows virtual-key code and
/// `mods_bits` packs shift, control, alt and meta.
#export_name("bridge_probe")
pub fn bridge_probe(
  host : String,
  dpi : Double,
  lx : Double,
  ly : Double,
  ime_text : String,
  vk : Int32,
  mods_bits : Int32,
) -> String {
  let scale = @moonapp.scale_from_dpi(dpi)
  let phys_width = @moonapp.to_extent(
    @moonapp.to_physical(stage_logical_width, scale),
  )
  let phys_height = @moonapp.to_extent(
    @moonapp.to_physical(stage_logical_height, scale),
  )
  let px = @moonapp.to_pixel(@moonapp.to_physical(lx, scale))
  let py = @moonapp.to_pixel(@moonapp.to_physical(ly, scale))
  let key = @moonapp.Key::from_windows(vk)
  let mods = @moonapp.Modifiers::from_bits(mods_bits)
  let backend = match host {
    "cocoa" => "AppKit · NSWindow + CAMetalLayer"
    "wayland" => "Wayland · xdg_toplevel + wp_fractional_scale_v1"
    "x11" => "X11 · XInput2 + MIT-SHM"
    _ => "Win32 · CreateWindowExW + IMM32"
  }
  let viewport = @spec.Viewport::new(
    stage_logical_width,
    stage_logical_height,
    dpr=scale,
  )
  let bridge = @surf.EventBridge::new(viewport)
  let spoken = if ime_text == "" {
    @moonapp.Event::Focused(true)
  } else {
    @moonapp.Event::Ime(@moonapp.Ime::Commit(ime_text))
  }
  let events : Array[@moonapp.Event] = [
    @moonapp.Event::PointerMoved(px.to_double(), py.to_double()),
    @moonapp.Event::KeyDown(@moonapp.KeyEvent::{
      key,
      repeat: false,
      modifiers: mods,
    }),
    spoken,
  ]
  let raw = bridge.feed(events)
  let patch = @moonapp.Frame::new(24, 14)
  patch.fill(@moonapp.Rgba::solid(126, 164, 70))
  patch.fill_rect(4, 3, 15, 8, @moonapp.Rgba::solid(251, 247, 230))
  let sampled = patch.get(7, 5)
  let out : Json = {
    "host": Json::string(backend),
    "scale": Json::number((scale * 100.0).round() / 100.0),
    "physW": Json::number(phys_width.to_double()),
    "physH": Json::number(phys_height.to_double()),
    "physX": Json::number(px.to_double()),
    "physY": Json::number(py.to_double()),
    "key": Json::string(
      match key {
        @moonapp.Key::Unknown(code) => "Unknown(\{code})"
        named => named.name()
      },
    ),
    "surfKey": Json::string(surf_key_label(@surf.to_moonsurf_key(key))),
    "keyCode": Json::number(vk.to_double()),
    "mods": Json::string(modifiers_label(mods)),
    "bridged": Json::number(raw.events.length().to_double()),
    "sample": Json::string(
      "rgba(\{sampled.r}, \{sampled.g}, \{sampled.b}, \{sampled.a})",
    ),
    "imeEcho": Json::string(
      if ime_text == "" {
        "awaiting a commit"
      } else {
        "Text(\{ime_text})"
      },
    ),
  }
  out.stringify()
}

///|
/// A small frame drawn here and read back pixel by pixel, so the mosaic behind the
/// window is the library's own output rather than a picture placed on the page.
#export_name("frame_tiles")
pub fn frame_tiles() -> String {
  let width = 32
  let height = 20
  let frame = @moonapp.Frame::new(width, height)
  frame.fill(@moonapp.Rgba::solid(244, 249, 226))
  frame.fill_rect(0, 12, 32, 8, @moonapp.Rgba::solid(126, 162, 68))
  frame.fill_rect(0, 15, 32, 5, @moonapp.Rgba::solid(154, 190, 88))
  frame.fill_rect(20, 3, 7, 7, @moonapp.Rgba::solid(243, 199, 102))
  frame.fill_rect(5, 9, 12, 4, @moonapp.Rgba::solid(57, 76, 40))
  frame.fill_rect(6, 8, 10, 1, @moonapp.Rgba::solid(110, 144, 61))
  let cols = 16
  let rows = 10
  let channels : Array[Json] = []
  for row in 0..<rows {
    for col in 0..<cols {
      let pixel = frame.get(col * 2, row * 2)
      channels.push(Json::number(pixel.r.to_double()))
      channels.push(Json::number(pixel.g.to_double()))
      channels.push(Json::number(pixel.b.to_double()))
    }
  }
  let out : Json = {
    "cols": Json::number(cols.to_double()),
    "rows": Json::number(rows.to_double()),
    "rgb": Json::array(channels),
  }
  out.stringify()
}
