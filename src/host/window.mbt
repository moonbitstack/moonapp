///|
/// The number of this window, which is what the event loop reports with it.
pub fn Window::id(self : Window) -> @moonapp.WindowId {
  self.id
}

///|
/// Whether this window is still on the desktop.
pub fn Window::is_open(self : Window) -> Bool {
  window_is_open(self.app.host, self.id.value) != 0
}

///|
/// Close the window.
pub fn Window::close(self : Window) -> Unit {
  close_window(self.app.host, self.id.value)
}

///|
/// Run `f` with an open window that is automatically closed on exit.
pub fn[T] with_window(
  app : App,
  window_config~ : @moonapp.WindowConfig = @moonapp.window_config,
  f : (Window) -> T raise @moonapp.AppError,
) -> T raise @moonapp.AppError {
  let window = app.open(window_config~)
  defer window.close()
  f(window)
}

///|
/// Change what the title bar says.
pub fn Window::set_title(self : Window, title : String) -> Unit {
  let bytes = @utf8.encode(title)
  set_title(self.app.host, self.id.value, bytes, bytes.length())
}

///|
/// Ask for a client area of `width` by `height` logical pixels.
pub fn Window::resize(self : Window, width : Int32, height : Int32) -> Unit {
  let scale = self.scale()
  set_size(
    self.app.host,
    self.id.value,
    @moonapp.to_extent(@moonapp.to_physical(width.to_double(), scale)),
    @moonapp.to_extent(@moonapp.to_physical(height.to_double(), scale)),
  )
}

///|
/// The client area in physical pixels, which is the size a frame has to be.
pub fn Window::size(self : Window) -> (Int32, Int32) {
  (
    width_of(self.app.host, self.id.value),
    height_of(self.app.host, self.id.value),
  )
}

///|
/// How many physical pixels one logical pixel is worth on this window's screen.
pub fn Window::scale(self : Window) -> Double {
  scale_of(self.app.host, self.id.value)
}

///|
/// Put a frame on screen. A frame of another size is clipped to what fits.
pub fn Window::present(self : Window, frame : @moonapp.Frame) -> Unit {
  if frame.is_empty() {
    return
  }
  let premultiplied = match self.app.platform {
    @moonapp.Platform::Macos | @moonapp.Platform::Wayland => true
    _ => false
  }
  let bgra = frame.to_host_order(premultiply=premultiplied)
  let _ = present(
    self.app.host,
    self.id.value,
    bgra,
    frame.width,
    frame.height,
    frame.width * 4,
  )
}

///|
/// Read what the window shows back as a frame.
pub fn Window::read_back(
  self : Window,
) -> @moonapp.Frame raise @moonapp.AppError {
  let host = self.app.host
  let id = self.id.value
  let need = read_back(host, id, FixedArray::make(0, b'\x00'), 0)
  if need <= 0 {
    raise Unavailable("this desktop does not let a window read itself back")
  }
  let buffer = FixedArray::make(need, b'\x00')
  if read_back(host, id, buffer, need) != need {
    raise Malformed("the read-back buffer is not the size of the window")
  }
  let (width, height) = self.size()
  @moonapp.Frame::from_host_order(width, height, width * 4, buffer)
}

///|
/// What is on the desktop's clipboard, as text.
pub fn Window::clipboard(self : Window) -> String raise @moonapp.AppError {
  let host = self.app.host
  let need = clipboard_get(host, FixedArray::make(0, b'\x00'), 0)
  if need <= 0 {
    return ""
  }
  let buffer = FixedArray::make(need, b'\x00')
  let got = clipboard_get(host, buffer, need)
  if got < 0 {
    raise Refused("the clipboard would not give its text")
  }
  @utf8.decode_lossy(Bytes::from_array(buffer[:got]))
}

///|
/// Put text on the desktop's clipboard, replacing what was there.
pub fn Window::set_clipboard(self : Window, text : String) -> Unit {
  let bytes = @utf8.encode(text)
  clipboard_set(self.app.host, bytes, bytes.length())
}

///|
/// Tell the desktop whether this window accepts composed text.
pub fn Window::set_ime_allowed(self : Window, allowed : Bool) -> Unit {
  set_ime_allowed(self.app.host, self.id.value, if allowed { 1 } else { 0 })
}

///|
/// Where the caret is, in physical pixels, for IME candidate window placement.
pub fn Window::set_ime_area(
  self : Window,
  x : Int32,
  y : Int32,
  width : Int32,
  height : Int32,
) -> Unit {
  set_ime_area(self.app.host, self.id.value, x, y, width, height)
}

///|
/// What the pointer looks like over this window.
pub fn Window::set_cursor(self : Window, cursor : @moonapp.Cursor) -> Unit {
  set_cursor(self.app.host, self.id.value, cursor_code(cursor))
}

///|
fn cursor_code(cursor : @moonapp.Cursor) -> Int32 {
  match cursor {
    Default => 0
    Pointer => 1
    Text => 2
    Crosshair => 3
    Move => 4
    NotAllowed => 5
    Wait => 6
    Progress => 7
    Help => 8
    ResizeNS => 9
    ResizeEW => 10
    ResizeNESW => 11
    ResizeNWSE => 12
    Grab => 13
    Grabbing => 14
    Zoom => 15
    Cell => 16
    AllScroll => 17
    ColResize => 18
    RowResize => 19
    Hidden => 20
  }
}

///|
/// The native objects behind the window, for a GPU surface to attach to.
pub fn Window::surface(self : Window) -> @moonapp.Surface {
  let host = self.app.host
  let kind = match self.app.platform {
    @moonapp.Platform::Windows => @moonapp.SurfaceKind::Win32
    @moonapp.Platform::Macos => @moonapp.SurfaceKind::Cocoa
    @moonapp.Platform::X11 => @moonapp.SurfaceKind::X11
    @moonapp.Platform::Wayland => @moonapp.SurfaceKind::Wayland
    @moonapp.Platform::Other => @moonapp.SurfaceKind::None
  }
  {
    kind,
    first: native_display(host),
    second: native_window(host, self.id.value),
  }
}

///|
/// Zero-FFI surface handle bridging this native window to `moonwgpu`/`moongfx`.
pub fn Window::surface_handle(self : Window) -> @spec.SurfaceHandle {
  self.surface().to_surface_handle()
}

///|
pub impl @moonsync.Closable for Window with fn close_sync(self) {
  self.close()
}
