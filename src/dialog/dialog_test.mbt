// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

///|
test "FileFilter matches case-insensitive extensions and wildcards" {
  let img = @dialog.FileFilter::new("Images", ["png", "jpg"])
  assert_true(img.matches("/tmp/photo.PNG"))
  assert_true(img.matches("C:\\art\\cover.jpg"))
  assert_true(!img.matches("notes.txt"))
  let all = @dialog.FileFilter::new("All", ["*"])
  assert_true(all.matches("Makefile"))
}

///|
test "HeadlessDialog pops FIFO queues, enforces filters and multiple flag" {
  let host = @dialog.HeadlessDialog::new()
  let img = @dialog.FileFilter::new("Images", ["png"])
  host.enqueue_files(["a.txt", "b.PNG", "c.png"])
  let picked = try! @dialog.DialogHost::pick_files(
    host,
    @dialog.FileDialogOptions::new(title="Open", filters=[img], multiple=false),
  )
  assert_eq(picked, ["b.PNG"])

  host.enqueue_save(Some("out.txt"))
  assert_eq(
    try! @dialog.DialogHost::save_file(
      host,
      @dialog.FileDialogOptions::new(title="Save", filters=[img]),
    ),
    None,
  )

  host.enqueue_folder(Some("/workspace/assets"))
  assert_eq(
    try! @dialog.DialogHost::pick_folder(
      host,
      @dialog.FileDialogOptions::new(title="Assets"),
    ),
    Some("/workspace/assets"),
  )

  host.enqueue_choice(@dialog.Yes)
  assert_eq(
    try! @dialog.DialogHost::message(
      host,
      @dialog.MessageDialogOptions::new(
        "Confirm",
        "Proceed?",
        level=@dialog.Warning,
        buttons=@dialog.YesNo,
      ),
    ),
    @dialog.Yes,
  )
  assert_eq(
    try! @dialog.DialogHost::message(
      host,
      @dialog.MessageDialogOptions::new("Empty", "No reply queued"),
    ),
    @dialog.Cancel,
  )
  assert_eq(host.calls().length(), 5)
}
