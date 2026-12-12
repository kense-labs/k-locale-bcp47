# 有限域契约验证

- 实现提交 `5d7a74ac389a28abc9bfe92e7962989ec3bf5b04`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为1–255 字节的结构化 BCP 47 标签，规范化语言、文字与地区大小写，检查变体与扩展重复，逐段回退至 und。有限语言与显式文字方向表，单行方向键与读屏顺序。未覆盖祖父标签、注册表有效性、别名映射或混合方向排版。
- [独立判据及枚举](model.k) 生成 72 个观察值，期望为真的有 18 个，为假的有 54 个。
- 输入边界为6 种语言前缀与 12 种后缀交叉，独立真值表判定成功、规范化及方向，失败保留旧长度与方向。扩展回退、重复变体、键盘和读屏见端到端。
- 契约文件 SHA-256 为 `ae8e080f9a9822e7401b953a3098d6c1f2b15556189493a75c212a90294d2139`。

## 结果

```text
states: 143 generated, 72 distinct, 0 left on queue, depth 2
actions (times enabled): Done=71 Evaluate=71
VERDICT: PASS
states: 145 generated, 73 distinct, 0 left on queue, depth 2
actions (times enabled): Done=72 Evaluate=72
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `lang.len < 2` 改为 `lang.len <= 2` 后，第 0 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
