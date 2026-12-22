# 有限域契约验证

- 实现提交 `1e3b87f77b174ad33327b3b80b4e23a28592ef84`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为处理器核心亲和性掩码管理器，校验非空且所有置位核心均在线，拒绝离线/越界核心并统计绑定核心数。
- [独立判据及枚举](model.k) 生成 50 个观察值，期望为真的有 27 个，为假的有 23 个。
- 输入边界为在线核心数 2..4 与目标亲和掩码 0..15 的全组合，验证空掩码与离线位拒绝及绑定核心计数精确性。
- 契约文件 SHA-256 为 `47c58ca37ae57f034bb2a0384cc13834bdaabe6a5d85538c44c5bb789333ff33`。

## 结果

```text
states: 99 generated, 50 distinct, 0 left on queue, depth 2
actions (times enabled): Done=49 Evaluate=49
VERDICT: PASS
states: 101 generated, 51 distinct, 0 left on queue, depth 2
actions (times enabled): Done=50 Evaluate=50
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if req_mask == 0 || (req_mask & (~valid_mask)) != 0` 改为 `if req_mask == 0` 后，第 4 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
