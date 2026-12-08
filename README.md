# DevOps demo（Python 版）

一个用于 DevOps 课程的最小可运行项目：写代码 → 静态检查 → 单元测试 → 构建镜像 → 推 GHCR → 部署到 Kubernetes → 自写测试工具验收 → 全自动流水线。

## 接口

| 路径 | 说明 |
| --- | --- |
| `GET /` | 返回欢迎信息和版本 |
| `GET /healthz` | 健康检查，K8s 探针使用 |
| `GET /version` | 返回当前版本（来自环境变量 `APP_VERSION`） |
| `GET /api/add?a=1&b=2` | 返回两数之和；参数非法时返回 400 |

## 文件说明

```
app.py                      业务代码（Flask）
requirements.txt            运行时依赖
requirements-dev.txt        开发与测试依赖
pytest.ini                  pytest 配置
tests/test_unit.py          单元测试（不依赖网络）
tests/test_e2e.py           黑盒验收测试（依赖 BASE_URL）
Dockerfile                  多阶段构建、非 root 用户
.dockerignore               构建上下文排除项
k8s/configmap.yaml          版本配置
k8s/deployment.yaml         2 副本 Deployment + 探针 + 资源限制
k8s/service.yaml            NodePort 30080
.github/workflows/ci.yml    PR / push 触发：lint + 单测 + 覆盖率
.github/workflows/cd.yml    push main 触发：构建推镜像 + kind 部署 + e2e
Makefile                    常用命令（Linux/macOS 环境）
```

## 本地快速开始（Ubuntu 虚拟机里执行）

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements-dev.txt
pytest tests/test_unit.py --cov=app --cov-report=term-missing --cov-fail-under=60
python app.py
# 另开一个终端
curl http://127.0.0.1:8000/healthz
```

## 注意事项

1. **GitHub 仓库名必须用小写字母**（GHCR 镜像名不允许大写）。
2. 仓库建为 **public**，这样 GitHub Actions 分钟数和 CodeQL 扫描免费。
3. CD 流水线使用 `GITHUB_TOKEN` 推 GHCR，需要在 workflow 里保留 `permissions: packages: write`。
4. 镜像标签用 commit SHA，**不要用 latest**，否则 K8s 节点可能一直用缓存里的旧镜像。
5. 自写验收工具通过 `BASE_URL` 和 `EXPECTED_VERSION` 两个环境变量接收目标地址和期望版本。
