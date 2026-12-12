import std;
import os;
fn main() {
    var s = str(""); arg(1, s); if s[..] == "slow" { sleep_ms(5000); } if s[..] == "fail" { exit(29); }
}
