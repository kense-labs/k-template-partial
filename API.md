# 局部模板加载接口草案

建议导入名为 `template_partial`。以下为讨论用伪签名，未承诺 K ABI。

```text
register_partial(reg, name, body) -> bool
find_def(reg, name) -> i64
has_partial(reg, name) -> bool
update_partial(reg, name, body) -> bool
remove_partial(reg, name) -> bool
load_partial(reg, entry_name, max_depth, out) -> i64
render_inline(reg, tpl, max_depth, out) -> i64
partial_diagnostic(rc) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 模板源与变量表，首个夹具使用「为局部模板加载构造最小有效模板源与变量表，调用 load_partial。对照组覆盖空变量、嵌套列表和带引号数据」 |
| 成功 | 返回渲染结果及诊断，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。递归超过预算时停止 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
