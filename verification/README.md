# 有限域契约验证

- 实现提交 `51a834c8e1ff9c66ffc2ffa6efb26710d1bfcbcc`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为单线程登记并轮询 K 标准库启动的子进程，按扫描顺序交付退出事件，每次消耗一个句柄。超时保留任务及上次输出，关闭时终止并回收剩余直接子进程。未提供操作系统级事件订阅、跨线程消费或严格墙钟顺序。
- [独立判据及枚举](model.k) 生成 32 个观察值，期望为真的有 12 个，为假的有 20 个。
- 输入边界为两个真实 K 子进程的四种退出码组合，分别枚举三次正常或非法等待。按独立已交付集合核对票据、退出码、次数、剩余项、失败保留和关闭失效，允许任意合法退出顺序。端到端另测超时后就绪、异常退出、重复关闭和独立重放。
- 契约文件 SHA-256 为 `f99a84b1c382946ee15199bd1f7858d0a1b596af9410d4698ed102a73a5318b3`。

## 结果

```text
states: 63 generated, 32 distinct, 0 left on queue, depth 2
actions (times enabled): Done=31 Evaluate=31
VERDICT: PASS
states: 65 generated, 33 distinct, 0 left on queue, depth 2
actions (times enabled): Done=32 Evaluate=32
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `out.id = id` 改为 `out.id = 0` 后，第 1 号观察值出现反例。预期 0，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
