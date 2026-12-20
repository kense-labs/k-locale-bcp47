# k-locale-bcp47

K1301 · 语言标签解析 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

1–255 字节的结构化 BCP 47 标签，规范化语言、文字与地区大小写，检查变体与扩展重复，逐段回退至 und。有限语言与显式文字方向表，单行方向键与读屏顺序。未覆盖祖父标签、注册表有效性、别名映射或混合方向排版。

## 架构与安装

公开接口与实现位于 [`locale_bcp47.k`](locale_bcp47.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import locale_bcp47;`：

```sh
k add kense-labs/k-locale-bcp47 --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](locale_bcp47.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：6 种语言前缀与 12 种后缀交叉，独立真值表判定成功、规范化及方向，失败保留旧长度与方向。扩展回退、重复变体、键盘和读屏见端到端。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
