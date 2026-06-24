//! Scancode to character mapping.
//! Selectable layout via build flag -Dkeymap=us|uk|de|fr

const config = @import("config");

pub const Layout = enum { us, uk, de, fr };

pub fn scancodeToChar(code: u16, shift: bool) ?u8 {
    // US QWERTY baseline — other layouts extend/override
    return switch (code) {
        2  => if (shift) '!' else '1',
        3  => if (shift) '@' else '2',
        4  => if (shift) '#' else '3',
        5  => if (shift) '$' else '4',
        6  => if (shift) '%' else '5',
        7  => if (shift) '^' else '6',
        8  => if (shift) '&' else '7',
        9  => if (shift) '*' else '8',
        10 => if (shift) '(' else '9',
        11 => if (shift) ')' else '0',
        16 => if (shift) 'Q' else 'q',
        17 => if (shift) 'W' else 'w',
        18 => if (shift) 'E' else 'e',
        19 => if (shift) 'R' else 'r',
        20 => if (shift) 'T' else 't',
        21 => if (shift) 'Y' else 'y',
        22 => if (shift) 'U' else 'u',
        23 => if (shift) 'I' else 'i',
        24 => if (shift) 'O' else 'o',
        25 => if (shift) 'P' else 'p',
        30 => if (shift) 'A' else 'a',
        31 => if (shift) 'S' else 's',
        32 => if (shift) 'D' else 'd',
        33 => if (shift) 'F' else 'f',
        34 => if (shift) 'G' else 'g',
        35 => if (shift) 'H' else 'h',
        36 => if (shift) 'J' else 'j',
        37 => if (shift) 'K' else 'k',
        38 => if (shift) 'L' else 'l',
        44 => if (shift) 'Z' else 'z',
        45 => if (shift) 'X' else 'x',
        46 => if (shift) 'C' else 'c',
        47 => if (shift) 'V' else 'v',
        48 => if (shift) 'B' else 'b',
        49 => if (shift) 'N' else 'n',
        50 => if (shift) 'M' else 'm',
        57 => ' ',
        28 => '\n',
        14 => 8,  // backspace
        else => null,
    };
}
