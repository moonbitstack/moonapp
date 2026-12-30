///|
/// Layout-independent hardware physical key aligned with W3C `KeyboardEvent.code`.
///
/// Unlike a layout-mapped character, a `PhysicalKey` identifies the physical
/// switch on a US ANSI reference keyboard so game controls and shortcuts stay
/// bound to the same finger positions across QWERTY, Dvorak, and AZERTY.
#derive(Debug, Eq)
pub(all) enum PhysicalKey {
  Key(Key)
  Unidentified(Int32)
}

///|
/// Wrap a standard `Key` position as a `PhysicalKey`.
pub fn PhysicalKey::from_key(key : Key) -> PhysicalKey {
  match key {
    Unknown(code) => Unidentified(code)
    other => Key(other)
  }
}

///|
/// Return the underlying `Key` when this physical key is recognized.
pub fn PhysicalKey::to_key(self : PhysicalKey) -> Key? {
  match self {
    Key(key) => Some(key)
    Unidentified(_) => None
  }
}

///|
/// Map a Linux evdev hardware scancode (`linux/input-event-codes.h`) to a
/// layout-independent `PhysicalKey`.
pub fn PhysicalKey::from_evdev(code : Int32) -> PhysicalKey {
  let key : Key? = match code {
    1 => Some(Escape)
    2 => Some(Digit1)
    3 => Some(Digit2)
    4 => Some(Digit3)
    5 => Some(Digit4)
    6 => Some(Digit5)
    7 => Some(Digit6)
    8 => Some(Digit7)
    9 => Some(Digit8)
    10 => Some(Digit9)
    11 => Some(Digit0)
    12 => Some(Minus)
    13 => Some(Equal)
    14 => Some(Backspace)
    15 => Some(Tab)
    16 => Some(Q)
    17 => Some(W)
    18 => Some(E)
    19 => Some(R)
    20 => Some(T)
    21 => Some(Y)
    22 => Some(U)
    23 => Some(I)
    24 => Some(O)
    25 => Some(P)
    26 => Some(BracketLeft)
    27 => Some(BracketRight)
    28 => Some(Enter)
    29 => Some(ControlLeft)
    30 => Some(A)
    31 => Some(S)
    32 => Some(D)
    33 => Some(F)
    34 => Some(G)
    35 => Some(H)
    36 => Some(J)
    37 => Some(K)
    38 => Some(L)
    39 => Some(Semicolon)
    40 => Some(Quote)
    41 => Some(Backquote)
    42 => Some(ShiftLeft)
    43 => Some(Backslash)
    44 => Some(Z)
    45 => Some(X)
    46 => Some(C)
    47 => Some(V)
    48 => Some(B)
    49 => Some(N)
    50 => Some(M)
    51 => Some(Comma)
    52 => Some(Period)
    53 => Some(Slash)
    54 => Some(ShiftRight)
    55 => Some(NumpadMultiply)
    56 => Some(AltLeft)
    57 => Some(Space)
    58 => Some(CapsLock)
    59 => Some(F1)
    60 => Some(F2)
    61 => Some(F3)
    62 => Some(F4)
    63 => Some(F5)
    64 => Some(F6)
    65 => Some(F7)
    66 => Some(F8)
    67 => Some(F9)
    68 => Some(F10)
    69 => Some(NumLock)
    70 => Some(ScrollLock)
    71 => Some(Numpad7)
    72 => Some(Numpad8)
    73 => Some(Numpad9)
    74 => Some(NumpadSubtract)
    75 => Some(Numpad4)
    76 => Some(Numpad5)
    77 => Some(Numpad6)
    78 => Some(NumpadAdd)
    79 => Some(Numpad1)
    80 => Some(Numpad2)
    81 => Some(Numpad3)
    82 => Some(Numpad0)
    83 => Some(NumpadDecimal)
    87 => Some(F11)
    88 => Some(F12)
    96 => Some(NumpadEnter)
    97 => Some(ControlRight)
    98 => Some(NumpadDivide)
    100 => Some(AltRight)
    102 => Some(Home)
    103 => Some(Up)
    104 => Some(PageUp)
    105 => Some(Left)
    106 => Some(Right)
    107 => Some(End)
    108 => Some(Down)
    109 => Some(PageDown)
    110 => Some(Insert)
    111 => Some(Delete)
    119 => Some(Pause)
    125 => Some(MetaLeft)
    126 => Some(MetaRight)
    127 => Some(ContextMenu)
    _ => None
  }
  match key {
    Some(k) => Key(k)
    None => Unidentified(code)
  }
}

///|
/// Return the W3C `KeyboardEvent.code` string for this physical key.
pub fn PhysicalKey::code(self : PhysicalKey) -> String {
  match self {
    Unidentified(_) => ""
    Key(key) =>
      match key {
        Unknown(_) => ""
        A => "KeyA"
        B => "KeyB"
        C => "KeyC"
        D => "KeyD"
        E => "KeyE"
        F => "KeyF"
        G => "KeyG"
        H => "KeyH"
        I => "KeyI"
        J => "KeyJ"
        K => "KeyK"
        L => "KeyL"
        M => "KeyM"
        N => "KeyN"
        O => "KeyO"
        P => "KeyP"
        Q => "KeyQ"
        R => "KeyR"
        S => "KeyS"
        T => "KeyT"
        U => "KeyU"
        V => "KeyV"
        W => "KeyW"
        X => "KeyX"
        Y => "KeyY"
        Z => "KeyZ"
        Digit0 => "Digit0"
        Digit1 => "Digit1"
        Digit2 => "Digit2"
        Digit3 => "Digit3"
        Digit4 => "Digit4"
        Digit5 => "Digit5"
        Digit6 => "Digit6"
        Digit7 => "Digit7"
        Digit8 => "Digit8"
        Digit9 => "Digit9"
        Minus => "Minus"
        Equal => "Equal"
        BracketLeft => "BracketLeft"
        BracketRight => "BracketRight"
        Backslash => "Backslash"
        Semicolon => "Semicolon"
        Quote => "Quote"
        Backquote => "Backquote"
        Comma => "Comma"
        Period => "Period"
        Slash => "Slash"
        Left => "ArrowLeft"
        Right => "ArrowRight"
        Up => "ArrowUp"
        Down => "ArrowDown"
        ShiftLeft => "ShiftLeft"
        ShiftRight => "ShiftRight"
        ControlLeft => "ControlLeft"
        ControlRight => "ControlRight"
        AltLeft => "AltLeft"
        AltRight => "AltRight"
        MetaLeft => "MetaLeft"
        MetaRight => "MetaRight"
        NumpadAdd => "NumpadAdd"
        NumpadSubtract => "NumpadSubtract"
        NumpadMultiply => "NumpadMultiply"
        NumpadDivide => "NumpadDivide"
        NumpadDecimal => "NumpadDecimal"
        other => other.name()
      }
  }
}
