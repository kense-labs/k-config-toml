# 有限域契约验证

- 实现提交 `20c01e8e524a519a349e28a8fa415dbd50434f41`，工具 `k v0.2.2-1-gad64ed9-dirty (runtime 2f7840622c2e)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为TOML 单层表、裸键、字符串、布尔及十进制整数子集。最多 128 项，保留行号和层号，整层提交，不解码反斜线转义。
- [独立判据及枚举](model.k) 生成 64 个观察值，期望为真的有 56 个，为假的有 8 个。
- 输入边界为8 个键的所有二元组合，同层重复诊断及跨层回滚。
- 契约文件 SHA-256 为 `1615ea4617150f79e78acc6708a6f66f1506071a8dbf61832fab6d0c00e483bd`。

## 结果

```text
states: 127 generated, 64 distinct, 0 left on queue, depth 2
actions (times enabled): Done=63 Evaluate=63
VERDICT: PASS
states: 129 generated, 65 distinct, 0 left on queue, depth 2
actions (times enabled): Done=64 Evaluate=64
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `        if id >= 0 && next.items[id].layer == layer { return false; }` 改为 `        if id >= 0 && next.items[id].layer > layer { return false; }` 后，第 0 号观察值出现反例。预期 0，实际 1，后置条件 1。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
