import std;
import proc_events from "..";
import os;
fn main() {
    let slow = "k\x00run\x00tests/child.k\x00--\x00slow\x00\x00"; let fail = "k\x00run\x00tests/child.k\x00--\x00fail\x00\x00";
    var w = proc_events::Watch { .. }; var e = proc_events::Event { .. }; var a = 0; var b = 0;
    assert(proc_events::cmd_valid(slow) && !proc_events::cmd_valid("bad"));
    assert(proc_events::pending_count(w) == 0 && !proc_events::is_closed(w));
    assert(proc_events::launch(w, slow, a) == 0 && proc_events::is_watching(w, a) && proc_events::events_diagnostic(proc_events::next_exit(w, 5, e)) == "timeout" && e.id == 0 && proc_events::pending_count(w) == 1);
    assert(proc_events::launch(w, fail, b) == 0 && proc_events::next_exit(w, 3000, e) == 0 && e.id == b && e.code == 29 && !proc_events::is_watching(w, b) && proc_poll(b, 0) == -1);
    assert(proc_events::next_exit(w, 0, e) == 3 && e.id == b && proc_events::shutdown(w) == 1 && proc_events::is_closed(w) && proc_poll(a, 0) == -1);
    assert(proc_events::shutdown(w) == -1 && proc_events::launch(w, fail, b) == 1);
    var other = proc_events::Watch { .. }; assert(proc_events::launch(other, fail, b) == 0 && proc_events::next_exit(other, 3000, e) == 0 && e.code == 29);
    assert(proc_events::next_exit(other, 0, e) == 2 && proc_events::shutdown(other) == 0);
    print("E2E OK");
}
