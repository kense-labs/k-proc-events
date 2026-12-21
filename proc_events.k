namespace proc_events;
import std;
import os;

struct Watch { closed: bool = false, ids: i64[>..] = [] }
struct Event { id: i64 = 0, code: i32 = -1 }

inline fn events_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid request"; }
    if rc == 2 { return "empty"; }
    if rc == 3 { return "timeout"; }
    return "process error";
}

inline fn cmd_valid(cmd: const u8[:]) -> bool {
    if cmd.len < 3 || cmd[0] == 0 || cmd[cmd.len - 1] != 0 || cmd[cmd.len - 2] != 0 { return false; }
    for j in 1..cmd.len - 1 { if cmd[j - 1] == 0 && cmd[j] == 0 { return false; } }
    return true;
}

inline fn pending_count(w: Watch&) -> i64 {
    return w.ids.len;
}

inline fn is_closed(w: Watch&) -> bool {
    return w.closed;
}

inline fn is_watching(w: Watch&, ticket: i64) -> bool {
    if ticket <= 0 || w.closed { return false; }
    for id in w.ids { if id == ticket { return true; } }
    return false;
}

inline fn launch(w: Watch&, cmd: const u8[:], ticket: i64&) -> i64 {
    if w.closed || !cmd_valid(cmd) { return 1; }
    let id = proc_spawn_ex(cmd, "", "", true, "", false, false); if id <= 0 { return 4; }
    w.ids.push(id); ticket = id; return 0;
}

// Events are consumed exactly once. For simultaneous readiness use registration order.
inline fn next_exit(w: Watch&, timeout_ms: i64, out: Event&) -> i64 {
    if timeout_ms < 0 || w.closed { return 1; } if w.ids.len == 0 { return 2; }
    let start = clock_ns();
    loop {
        for i in w.ids.len {
            let id = w.ids[i]; let mask = proc_poll(id, 0);
            if mask < 0 { return 4; }
            if (mask & 4) != 0 {
                let status = proc_wait(id); proc_close(id);
                for j in i + 1..w.ids.len { w.ids[j - 1] = w.ids[j]; } w.ids.pop();
                if status < 0 { return 4; } out.id = id; out.code = status; return 0;
            }
        }
        if (clock_ns() - start) / 1000000 >= timeout_ms { return 3; } sleep_ms(1);
    }
}

inline fn shutdown(w: Watch&) -> i64 {
    if w.closed { return -1; } w.closed = true; let count = w.ids.len;
    for id in w.ids { if proc_poll(id, 0) == 0 { proc_kill(id, 9); } }
    for id in w.ids { proc_wait(id); proc_close(id); } w.ids.clear(); return count;
}
