# CI 工作流

`github-workflow-ci.yml` 为 GitHub Actions 工作流定义（后端 `mvn package`、前端 `vue-tsc` + `vite build`、生成物一致性检查）。

由于自动化推送所用的 GitHub App 凭据没有 `workflows` 权限，无法直接写入 `.github/workflows/`。
**启用方式（仓库 owner 执行一次）：**

```bash
mkdir -p .github/workflows && cp ci/github-workflow-ci.yml .github/workflows/ci.yml
git add .github && git commit -m "ci: 启用 GitHub Actions 工作流" && git push
```

启用后，后续对 `ci/github-workflow-ci.yml` 的修改需同步复制到 `.github/workflows/ci.yml`。
