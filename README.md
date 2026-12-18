# AI 维护演练仓库

这是一个私有演练仓库，用来验证 **DSH 能否在维护者审查下，通过分支和 Pull Request 维护自己的 GitHub 仓库**。它不是生产项目，首版也不授予 AI 直接修改 `main`、合并 PR 或发布内容的权限。

## 工作方式

- DSH 读取任务、在 `ai/<任务>-<日期>` 分支上做最小改动并运行验证。
- DSH 推送分支并创建 PR，在 PR 中说明改动、验证证据、AI 辅助方式和残余风险。
- 仓库维护者审查 PR，由维护者本人决定是否合并。AI 不执行合并、不直接推送 `main`。
- `main` 由规则集保护：需要 PR，且 `verify` 检查通过；禁止强制推送和删除。

## 维护入口

- [`AGENTS.md`](AGENTS.md)：AI 代理在本仓库中的工作规则和禁止事项。
- [`MAINTENANCE.md`](MAINTENANCE.md)：一次维护任务从取证到开 PR 的步骤。
- [`scripts/verify.ps1`](scripts/verify.ps1)：维护者在本地和 CI 共用的最小门禁。
- [`.github/workflows/verify.yml`](.github/workflows/verify.yml)：在 PR 和 `main` 推送时运行 `verify`。

## 验证

需要 PowerShell 7 或更高版本：

```powershell
pwsh -NoProfile -File ./scripts/verify.ps1
```

脚本退出码为 0 才表示基础门禁通过。它检查必需文件、UTF-8 可读性、合并冲突标记和常见凭据格式，不等同于完整的安全审计。

## 当前阶段

首版是接入试点。先完成一次文档类任务，确认 DSH 能正确读取规则、创建分支、通过检查并打开供人工审查的 PR；稳定后再按同样流程接入真实项目。
