import std;
import proc_events from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
import os;
fn main() {
    let cmds = ["k\x00run\x00tests/child.k\x00\x00", "k\x00run\x00tests/child.k\x00--\x00fail\x00\x00"];
    var k = 0; for mask in 4 { for steps in 8 {
        var w = proc_events::Watch { .. }; var ids: i64[2] = [0, 0]; var seen: bool[2] = [false, false];
        for i in 2 { assert(proc_events::cmd_valid(cmds[(mask >> i) & 1]) && proc_events::launch(w, cmds[(mask >> i) & 1], ids[i]) == 0); }
        var count = 0; var ok = true; var want = false; var actual = false;
        for j in 3 {
            let valid = ((steps >> j) & 1) == 1; want = valid && count < 2;
            var e = proc_events::Event { .. }; let rc = proc_events::next_exit(w, if valid { 5000 } else { -1 }, e);
            actual = rc == 0; if want != actual { ok = false; }
            if actual {
                let index = if e.id == ids[0] { 0 } else { 1 };
                if seen[index] || e.id != ids[index] || e.code != 29 * ((mask >> index) & 1) || proc_events::is_watching(w, e.id) || proc_poll(e.id, 0) != -1 { ok = false; }
                seen[index] = true; count += 1;
            } else if e.id != 0 || rc != (if valid { 2 } else { 1 }) { ok = false; }
            if proc_events::pending_count(w) != 2 - count { ok = false; }
        }
        let n = proc_events::shutdown(w);
        law(k, want, actual, ok && proc_events::is_closed(w) && n == 2 - count && proc_poll(ids[0], 0) == -1 && proc_poll(ids[1], 0) == -1); k += 1;
    } }
}
