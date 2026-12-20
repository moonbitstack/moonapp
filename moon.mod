name = "moonbitstack/moonapp"

version = "0.3.3"

readme = "README.md"

repository = "https://github.com/moonbitstack/moonapp"

license = "Apache-2.0"

keywords = [
  "window",
  "windowing",
  "event-loop",
  "event",
  "native",
  "desktop",
  "win32",
  "cocoa",
  "appkit",
  "wayland",
  "x11",
  "clipboard",
  "ime",
  "input-method",
  "hidpi",
  "frame",
  "rgba",
  "gui",
  "host",
  "moonapp",
]

description = "Native windows and an event loop for desktop hosts: open a window, pump input, put an RGBA frame on screen."

source = "src"

import {
  "moonbitstack/moonsurf@0.1.4",
  "moonbitstack/moonrgba@0.2.3",
  "moonbitstack/moonmath@0.4.1",
  "moonbitstack/moonsync@0.2.0",
}
