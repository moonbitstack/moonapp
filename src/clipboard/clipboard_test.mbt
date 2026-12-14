// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

///|
test "MemoryClipboard reads, writes, records history, and clears" {
  let cb = @clipboard.MemoryClipboard::new(initial="seed")
  assert_eq(try! @clipboard.Clipboard::read_text(cb), "seed")
  assert_eq(cb.current(), @clipboard.Text("seed"))

  try! @clipboard.Clipboard::write_text(cb, "hello")
  assert_eq(try! @clipboard.Clipboard::read_text(cb), "hello")

  try! @clipboard.Clipboard::write_data(cb, @clipboard.Html("<b>hi</b>"))
  assert_eq(try! @clipboard.Clipboard::read_text(cb), "<b>hi</b>")

  let raw = b"\x01\x02\x03"
  try! @clipboard.Clipboard::write_data(
    cb,
    @clipboard.Bytes(mime="application/octet-stream", data=raw),
  )
  assert_eq(try! @clipboard.Clipboard::read_text(cb), "")
  assert_eq(
    try! @clipboard.Clipboard::read_data(cb),
    @clipboard.Bytes(mime="application/octet-stream", data=raw),
  )

  try! @clipboard.Clipboard::clear(cb)
  assert_eq(try! @clipboard.Clipboard::read_data(cb), @clipboard.Empty)
  assert_eq(cb.history().length(), 4)
  cb.clear_history()
  assert_eq(cb.history().length(), 0)
}
