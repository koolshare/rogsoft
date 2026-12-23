# 开发者版 build.py 回归测试

[开发指南](../华硕路由器软件中心开发指南.md) · [多平台规则](../doc/多平台插件打包规则.md)

## 开发者自测

在 rogsoft 根目录运行以下命令。测试使用 Python 标准库，在临时目录初始化示例项目，不联网、不执行插件脚本。`--check` 会检查临时装配结果，退出时清理工作目录和锁。

```sh
python3 -IS tests/test_developer_build.py -v
```

覆盖初始化、四主题示例、图标透明边和 PNG 校验、单目标兼容、多平台覆盖顺序、批量失败时保留原包、规则字段及路径、ELF 头、链接、公共文件写入提示、离线检查、目标范围和构建锁。静态检查不会替代实机验证。

## 维护者对照测试

在 Ubuntu 准备软件中心维护者使用的构建工具及对应版本的插件源码。以下命令从 Git 归档生成独立输入，避免将工作树里的未提交文件放进包中。把 `server` 改成实际的构建工具路径。

```sh
umask 022
server=../asusgo-softcenter-build
samples=$(mktemp -d)
git archive HEAD fakehttp gostun fixit tailscale rog cdn floatip | tar -xf - -C "$samples"
python3 -IS tests/compare_plugin_packages.py \
  --source-root "$samples" --server "$server" --server-python python3.9
```

- 比较工具会先确认六份规则示例与服务器配置一致。六个规则项目用 `--rule`，普通项目 `floatip` 用服务端的 `--prepared`。可分别指定开发者和服务器的 Python 解释器。正式服务器环境变动后应重新核对。
- 可追加 `--published-root DIR`，从只读副本核对正式包。目录结构为 `DIR/<站点>/<模块>/<模块>.tar.gz`、同级 `config.json.js` 及 `DIR/<站点>/softcenter/softcenter/res/icon-<模块>.png`。正式包执行严格字节比较。
- 可追加 `--generic-inputs DIR`，用保留原始权限的通用项目副本复现各平台的输入。目录结构为 `DIR/<站点>/floatip/config.json.js` 和 `DIR/<站点>/floatip/floatip/`。先核对文件内容和版本，再独立构建并打印 `same_as_batch`。副本应可写，以便创建临时目录和构建锁。请始终在本地副本运行。
- `server` 行指用服务器脚本在本地重建的结果，`published` 行指正式分发目录的现有包。除压缩包字节外，还核对路径、文件内容、权限、链接目标、平台标记、版本、MD5 及图标。输出的 MD5 和 SHA-256 对应开发者包。
- 本地运行服务器脚本时，Tailscale 两个符号链接的权限可能来自不同文件系统。仅当差异恰好是这两个链接的 `0755` 和 `0777`，且链接目标、文件清单和图标一致，才单独报告。正式包不豁免任何差异。

## 2.0.0 验证记录

2026-12-23 在 Ubuntu 20.04 验证。插件源码基于 rogsoft `8bc2bea9`。服务端打包器取自构建工具 `7198f5d` 对应的同内容副本，`build.py` 的 SHA-256 为 `d0849e7f1e2f97da49f92bac2e041a564ba51f0a71ab9cf2f625d278d93f416a`。在 Python 3.8.10、3.9.5 和 3.13.13 上各运行 14 项自测及 35 个平台组合。对照服务器脚本使用 Python 3.9.5。没有触发线上构建或发布。

下表统计使用对应输入时，开发者包与构建机现有正式包逐字节相同的数量。每行覆盖 `hnd`、`mtk`、`qca`、`ipq32`、`ipq64`。

| 插件 | 版本 | 正式包一致 | 主要验证点 |
| --- | --- | --- | --- |
| fakehttp | 1.7 | 5/5 | 按平台仅保留一个重命名后的程序 |
| gostun | 1.7 | 5/5 | HND 双 ABI 及单架构变体 |
| fixit | 1.9.7 | 5/5 | 二进制和脚本配对 |
| tailscale | 2.0.21 | 5/5 | 组合程序、相对链接、HND 特例 |
| rog | 5.9.24 | 5/5 | HND 专用程序 |
| cdn | 0.3.1 | 5/5 | 平台监控程序及索引 PNG |
| floatip | 1.0.11 | 5/5 | 通用流程，使用各平台源码副本的原始权限 |

**权限是复现条件之一。** 使用同一份干净 Git 归档批量打包时，31/35 与正式包逐字节相同。另四个是非 HND 的 `floatip`，每包六个文件在构建机上多了组写权限，即 `0775/0664` 与 `0755/0644` 的差别。核对各平台源码后，内容逐文件相同。保留原始权限再打包，35/35 与正式包相同，全部线上图标也与包内文件相同。

用服务器脚本在 Ubuntu 重建时，30/35 与开发者包逐字节相同。其余五个均为 Tailscale。Ubuntu 下服务器脚本记录两个链接为 `0777`，正式包及开发者包记录为 `0755`，链接目标和文件内容相同。另用 `--init` 生成的示例测试五平台专有图标选择，与服务端脚本重建的五个包和图标完全一致。

`--check` 提示 `fixit`、`tailscale` 图标主体偏小，`floatip` 偏大。`fakehttp` 的安装、卸载脚本在 Git 中没有执行位，当前[在线安装器](../softcenter/softcenter/scripts/ks_app_install.sh)会补齐。上述提示未改变样本文件。
