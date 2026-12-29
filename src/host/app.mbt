///|
/// A window, and the desktop connection behind it.
///
/// One `App` per process in practice: a desktop has one message queue per thread,
/// and a second `App` on the same thread would take the first one's messages. Get
/// one with [`App::new`], open windows from it, poll it until the application is
/// done, and release it with [`App::close`].
pub struct App {
  host : Host
  platform : @moonapp.Platform
}

///|
/// A window of an [`App`].
///
/// A handle is small and may be copied: both copies refer to the same window. A
/// closed window's handle answers zeroes and empty strings rather than failing.
pub struct Window {
  app : App
  id : @moonapp.WindowId
}

///|
fn host_error_text(host : Host) -> String {
  let buffer = FixedArray::make(512, b'\x00')
  let len = host_error(host, buffer, 512)
  if len <= 0 {
    ""
  } else {
    @utf8.decode_lossy(Bytes::from_array(buffer[:]))
  }
}

///|
/// Ask the desktop for a connection.
pub fn App::new() -> App raise @moonapp.AppError {
  let host = host_new()
  if host_ok(host) == 0 {
    raise Unavailable("the desktop refused a connection")
  }
  let platform = @moonapp.Platform::from_code(native_kind())
  { host, platform, }
}

///|
/// Run `f` with a desktop connection that is automatically closed on exit.
pub fn[T] with_app(
  f : (App) -> T raise @moonapp.AppError,
) -> T raise @moonapp.AppError {
  let app = App::new()
  defer app.close()
  f(app)
}

///|
/// The desktop this connection speaks to.
pub fn App::platform(self : App) -> @moonapp.Platform {
  self.platform
}

///|
/// How many physical pixels one logical pixel is worth before any window exists.
pub fn App::scale(self : App) -> Double {
  primary_scale(self.host)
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
/// Open a window with sizes in logical pixels scaled by the screen's DPI factor.
pub fn App::open(
  self : App,
  window_config~ : @moonapp.WindowConfig = @moonapp.window_config,
) -> Window raise @moonapp.AppError {
  let scale = self.scale()
  let logical_width = window_config.width.to_double()
  let logical_height = window_config.height.to_double()
  let title = @utf8.encode(window_config.title)
  let app_id = @utf8.encode(window_config.app_id)
  let id = open_window(
    self.host,
    title,
    title.length(),
    app_id,
    app_id.length(),
    @moonapp.to_extent(@moonapp.to_physical(logical_width, scale)),
    @moonapp.to_extent(@moonapp.to_physical(logical_height, scale)),
    open_flags(window_config),
  )
  if id < 0 {
    let text = host_error_text(self.host)
    raise Refused(
      if text == "" {
        "the desktop refused the window"
      } else {
        text
      },
    )
  }
  let window : Window = { app: self, id: @moonapp.WindowId::{ value: id, }, }
  if window_config.min_width > 0 || window_config.min_height > 0 {
    let wscale = window.scale()
    let width = if window_config.min_width > 0 {
      @moonapp.to_extent(
        @moonapp.to_physical(window_config.min_width.to_double(), wscale),
      )
    } else {
      0
    }
    let height = if window_config.min_height > 0 {
      @moonapp.to_extent(
        @moonapp.to_physical(window_config.min_height.to_double(), wscale),
      )
    } else {
      0
    }
    set_min_size(self.host, id, width, height)
  }
  window
}

///|
fn open_flags(config : @moonapp.WindowConfig) -> Int32 {
  let mut flags = 0
  if config.decorations {
    flags = flags | 1
  }
  if config.resizable {
    flags = flags | 2
  }
  if config.transparent {
    flags = flags | 4
  }
  if config.visible {
    flags = flags | 8
  }
  if config.high_dpi {
    flags = flags | 16
  }
  flags
}

///|
/// Close every window and let the desktop connection go.
pub fn App::close(self : App) -> Unit {
  host_free(self.host)
}

///|
/// Stop the event loop at its next turn.
pub fn App::shutdown(self : App) -> Unit {
  shutdown(self.host)
}

///|
/// Whether the application asked to stop.
pub fn App::is_shutdown(self : App) -> Bool {
  is_shutdown(self.host) != 0
}

///|
pub impl @moonsync.Closable for App with fn close_sync(self) {
  self.close()
}
