name = "moonbitstack/moonapp"

version = "0.4.1"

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
  "winit",
  "tao",
  "glfw",
]

description = "Native windows and an event loop for desktop hosts: open a window, pump input, put an RGBA frame on screen."

source = "src"

import {
  "moonbitstack/moonsurf@0.2.1",
  "moonbitstack/moonrgba@0.3.0",
  "moonbitstack/moonmath@0.5.0",
  "moonbitstack/moonsync@0.3.1",
}
