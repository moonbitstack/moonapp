// Copyright 2026 Leo Cheng
// SPDX-License-Identifier: Apache-2.0

///|
/// Clamp a pixel extent to at least `1` physical pixel.
pub fn clamp_pixel_extent(
  v : Int32,
) -> Int32 where {
  proof_ensure: r => r >= 1,
} {
  if v < 1 {
    1
  } else {
    v
  }
}

///|
/// Compute a verified frame byte offset inside `[0, total_bytes]`.
pub fn frame_byte_offset(
  row_base : Int32,
  col_bytes : Int32,
  total_bytes : Int32,
) -> Int32 where {
  proof_require: total_bytes >= 0 &&
  row_base >= 0 &&
  col_bytes >= 0 &&
  row_base <= total_bytes &&
  col_bytes <= total_bytes - row_base,
  proof_ensure: r => r >= 0 && r <= total_bytes,
} {
  row_base + col_bytes
}

///|
/// Clip a non-negative `[start, start + span)` interval into `[0, bound]`, returning the clipped length.
pub fn clip_span(
  start : Int32,
  span : Int32,
  bound : Int32,
) -> Int32 where {
  proof_require: start >= 0 &&
  span >= 0 &&
  bound >= 0 &&
  start <= 1073741823 &&
  span <= 1073741823,
  proof_ensure: r => r >= 0 && r <= bound,
} {
  if start >= bound {
    0
  } else {
    let avail = bound - start
    if span <= avail {
      span
    } else {
      avail
    }
  }
}

///|
/// Clamp an 8-bit colour channel into `[0, 255]`.
pub fn clamp_channel(
  v : Int32,
) -> Int32 where {
  proof_ensure: r => r >= 0 && r <= 255,
} {
  if v < 0 {
    0
  } else if v > 255 {
    255
  } else {
    v
  }
}

///|
/// Monotonic integer-scaled pixel conversion (`a <= b` and `scale > 0` implies `a*scale <= b*scale`).
pub fn logical_to_physical_monotone(
  a : Int32,
  b : Int32,
  scale : Int32,
) -> Bool where {
  proof_require: a >= 0 && b >= a && scale > 0 && b <= 32767 && scale <= 1024,
  proof_ensure: r => r == true,
} {
  a * scale <= b * scale
}

///|
/// Premultiplied 8-bit channel `(c * a + 127) / 255` never exceeds `a`.
pub fn premultiply_alpha_bounded(
  c : Int32,
  a : Int32,
) -> Int32 where {
  proof_require: c >= 0 && c <= 255 && a >= 0 && a <= 255,
  proof_ensure: r => r >= 0 && r <= a,
} {
  (c * a + 127) / 255
}

///|
/// Premultiplying any channel by zero alpha always yields zero.
pub fn premultiply_zero_alpha(
  c : Int32,
) -> Int32 where {
  proof_require: c >= 0 && c <= 255,
  proof_ensure: r => r == 0,
} {
  (c * 0 + 127) / 255
}

///|
/// Premultiplying any channel by opaque alpha (`255`) preserves the channel exactly.
pub fn premultiply_full_alpha(
  c : Int32,
) -> Int32 where {
  proof_require: c >= 0 && c <= 255,
  proof_ensure: r => r == c,
} {
  (c * 255 + 127) / 255
}

///|
/// Clamp a scaled IME candidate-window coordinate so it is always non-negative.
pub fn ime_scaled_coord_non_negative(
  coord : Int32,
  scale_num : Int32,
) -> Int32 where {
  proof_require: scale_num >= 1 &&
  scale_num <= 8 &&
  coord >= -100000 &&
  coord <= 100000,
  proof_ensure: r => r >= 0,
} {
  let v = coord * scale_num
  if v < 0 {
    0
  } else {
    v
  }
}

///|
/// Drain count for a bounded event channel is within `[0, queued]` and `[0, max_batch]`.
pub fn channel_drain_bounded(
  queued : Int32,
  max_batch : Int32,
) -> Int32 where {
  proof_require: queued >= 0 && max_batch >= 0,
  proof_ensure: r => r >= 0 && r <= queued && r <= max_batch,
} {
  if queued < max_batch {
    queued
  } else {
    max_batch
  }
}

///|
/// Ring-buffer write index wraps strictly inside `[0, cap)`.
pub fn queue_next_index(
  head : Int32,
  count : Int32,
  cap : Int32,
) -> Int32 where {
  proof_require: cap >= 1 &&
  head >= 0 &&
  head < cap &&
  count >= 0 &&
  count < cap &&
  cap <= 1000000,
  proof_ensure: r => r >= 0 && r < cap,
} {
  let sum = head + count
  if sum >= cap {
    sum - cap
  } else {
    sum
  }
}

///|
/// Clamp a window dimension into `[lo, hi]`.
pub fn clamp_dimension_range(
  v : Int32,
  lo : Int32,
  hi : Int32,
) -> Int32 where {
  proof_require: lo >= 1 && hi >= lo,
  proof_ensure: r => r >= lo && r <= hi,
} {
  if v < lo {
    lo
  } else if v > hi {
    hi
  } else {
    v
  }
}
