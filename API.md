# 处理器亲和性接口草案

建议导入名为 `proc_affinity`。以下为讨论用伪签名，未承诺 K ABI。

```text
pin_cpu(aff: AffinitySet&, req_mask: u64, pinned_cores: i64&) -> i64
pin_single_cpu(aff: AffinitySet&, cpu_id: i64) -> i64
reset_affinity(aff: AffinitySet&) -> i64
is_cpu_pinned(aff: AffinitySet&, cpu_id: i64) -> bool
pinned_count(aff: AffinitySet&) -> i64
first_pinned_cpu(aff: AffinitySet&) -> i64
affinity_diagnostic(rc: i64) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 进程描述与事件，首个夹具使用「为处理器亲和性构造最小有效进程描述与事件，调用 pin_cpu。对照组覆盖正常退出和超时子进程」 |
| 成功 | 返回进程状态快照，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。禁止重复回收或泄漏描述符 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
