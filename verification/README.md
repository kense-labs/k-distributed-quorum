# 有限域契约验证

- 实现提交 `3a600ef7609cb286342cb9dd162e582a8e4cca21`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为对单一日志位置统计本任期已确认的不同投票成员。新旧配置并存时两侧均须严格多数，未列入投票配置的学习者不计票。advance 仅推进本任期且高于已提交位置的条目。每侧最多 128 人、至多 4096 个确认，投票成员名单和日志真实性由调用方保证。不实现网络、持久化或完整 Raft。
- [独立判据及枚举](model.k) 生成 768 个观察值，期望为真的有 240 个，为假的有 528 个。
- 输入边界为1–4 人当前配置、五个节点的全部 32 种响应组合、稳定或联合配置、过期任期、旧位置和重复消息。按固定多数阈值独立比对计数和失败原值。另测分区、换届、学习者、重复配置与旧任期提交拒绝。
- 契约文件 SHA-256 为 `06052ae7e287309920545d95407fedd2b79c60bec105eff8c658ed2b9e25f1a8`。

## 结果

```text
states: 1535 generated, 768 distinct, 0 left on queue, depth 2
actions (times enabled): Done=767 Evaluate=767
VERDICT: PASS
states: 1537 generated, 769 distinct, 0 left on queue, depth 2
actions (times enabled): Done=768 Evaluate=768
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `a * 2 <= current.len` 改为 `a * 2 < current.len` 后，第 198 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
