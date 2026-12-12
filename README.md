# k-locale-bcp47

K1301 · 语言标签解析 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

1–255 字节的结构化 BCP 47 标签，规范化语言、文字与地区大小写，检查变体与扩展重复，逐段回退至 und。有限语言与显式文字方向表，单行方向键与读屏顺序。未覆盖祖父标签、注册表有效性、别名映射或混合方向排版。

## 使用与验证

在消费项目运行 `k add kense-labs/k-locale-bcp47` 和 `k lock`，然后在源码中使用 `import locale_bcp47;`。

[实现](locale_bcp47.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

6 种语言前缀与 12 种后缀交叉，独立真值表判定成功、规范化及方向，失败保留旧长度与方向。扩展回退、重复变体、键盘和读屏见端到端。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
