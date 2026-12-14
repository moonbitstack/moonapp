// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

///|
test "MemoryTray manages spec, toggles check items in submenus, and queues events" {
  let tray = @tray.MemoryTray::new()
  try! @tray.TrayHost::set_tooltip(tray, "MoonApp")
  try! @tray.TrayHost::set_title(tray, "MA")
  try! @tray.TrayHost::set_visible(tray, true)
  try! @tray.TrayHost::set_menu(tray, [
    @tray.MenuItem::action("open", "Open"),
    @tray.MenuItem::separator(),
    @tray.MenuItem::submenu("prefs", "Preferences", [
      @tray.MenuItem::check("auto", "Auto-start", checked=false),
      @tray.MenuItem::action("locked", "Locked", enabled=false),
    ]),
  ])
  assert_eq(tray.spec().tooltip, "MoonApp")
  assert_true(tray.trigger_menu("auto"))
  assert_true(!tray.trigger_menu("locked"))
  assert_true(!tray.trigger_menu("prefs"))
  assert_eq(
    tray.find_item("auto").map(fn(item) { item.kind }),
    Some(@tray.Check(true)),
  )
  tray.trigger_activate()
  tray.trigger_context_menu()
  assert_eq(@tray.TrayHost::poll_event(tray), Some(@tray.MenuClicked("auto")))
  assert_eq(@tray.TrayHost::poll_event(tray), Some(@tray.Activated))
  assert_eq(@tray.TrayHost::poll_event(tray), Some(@tray.ContextMenu))
  assert_eq(@tray.TrayHost::poll_event(tray), None)
}
