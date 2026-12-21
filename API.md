# 进程就绪通知接口

导入名为 `proc_events`。

## 公开类型与函数

- `struct Watch { closed: bool = false, ids: i64[>..] = [] }`
- `struct Event { id: i64 = 0, code: i32 = -1 }`
- `events_diagnostic(rc: i64) -> const u8[:]` — 将返回码映射为错误诊断描述。
- `cmd_valid(cmd: const u8[:]) -> bool` — 校验双 NUL 结尾的命令参数缓冲区。
- `pending_count(w: Watch&) -> i64` — 返回当前等待退出的受监控子进程数量。
- `is_closed(w: Watch&) -> bool` — 判断监控器是否已关闭。
- `is_watching(w: Watch&, ticket: i64) -> bool` — 判断指定句柄是否仍在监控列表中。
- `launch(w: Watch&, cmd: const u8[:], ticket: i64&) -> i64` — 启动子进程并纳入退出事件监控。
- `next_exit(w: Watch&, timeout_ms: i64, out: Event&) -> i64` — 在指定超时内等待并消费下一条子进程退出事件。
- `shutdown(w: Watch&) -> i64` — 终止并回收所有尚未退出的受监控子进程，关闭监控器。

| 契约 | 含义 |
| --- | --- |
| 输入 | 进程描述与事件，首个夹具使用「为进程就绪通知构造最小有效进程描述与事件，调用 next_exit。对照组覆盖正常退出和超时子进程」 |
| 成功 | 返回进程状态快照，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。禁止重复回收或泄漏描述符 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
