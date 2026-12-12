# k-distributed-quorum

K0784 · 法定人数判断 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

对单一日志位置统计本任期已确认的不同投票成员。新旧配置并存时两侧均须严格多数，未列入投票配置的学习者不计票。advance 仅推进本任期且高于已提交位置的条目。每侧最多 128 人、至多 4096 个确认，投票成员名单和日志真实性由调用方保证。不实现网络、持久化或完整 Raft。

## 使用与验证

在消费项目运行 `k add kense-labs/k-distributed-quorum` 和 `k lock`，然后在源码中使用 `import distributed_quorum;`。

[实现](distributed_quorum.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

1–4 人当前配置、五个节点的全部 32 种响应组合、稳定或联合配置、过期任期、旧位置和重复消息。按固定多数阈值独立比对计数和失败原值。另测分区、换届、学习者、重复配置与旧任期提交拒绝。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
