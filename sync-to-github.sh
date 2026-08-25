#!/bin/bash
# =============================================================================
# 知识库数据同步到 GitHub Pages 脚本
# =============================================================================
# 用途：每天将最新的 dashboardData.json 推送到 GitHub Pages 仓库
# 运行环境：macOS（本地电脑）
# 调度方式：cron 定时任务或 DuMate 定时任务
# =============================================================================

set -euo pipefail

# 配置变量
VAULT_ROOT="/Users/chenpengjian/Documents/百度项目管理/baidu"
SCRIPT_DIR="${VAULT_ROOT}/.workbuddy/scripts"
OUTPUT_DIR="${SCRIPT_DIR}/sync_output"
GITHUB_REPO_DIR="${HOME}/github/knowledge-base-dashboard"  # 用户需要自行克隆
DASHBOARD_JSON="${OUTPUT_DIR}/dashboardData.json"

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

log() {
    echo -e "${BLUE}[$(date '+%Y-%m-%d %H:%M:%S')]${NC} $1"
}

warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

# 检查必要命令
check_dependencies() {
    log "检查依赖..."
    
    if ! command -v git &> /dev/null; then
        error "未安装 git，请先安装: brew install git"
        exit 1
    fi
    
    if [ ! -d "${GITHUB_REPO_DIR}/.git" ]; then
        error "GitHub 仓库目录不存在: ${GITHUB_REPO_DIR}"
        echo "请先执行以下操作："
        echo "  1. 在 GitHub 创建仓库 knowledge-base-dashboard"
        echo "  2. 克隆到本地: git clone https://github.com/<你的用户名>/knowledge-base-dashboard.git ${GITHUB_REPO_DIR}"
        exit 1
    fi
    
    success "依赖检查通过"
}

# 生成最新的 dashboardData.json
generate_data() {
    log "生成最新的知识库数据..."
    
    # 运行现有的 sync_vault_data.py 脚本
    if [ -f "${SCRIPT_DIR}/sync_vault_data.py" ]; then
        python3 "${SCRIPT_DIR}/sync_vault_data.py"
    else
        error "同步脚本不存在: ${SCRIPT_DIR}/sync_vault_data.py"
        exit 1
    fi
    
    if [ ! -f "${DASHBOARD_JSON}" ]; then
        error "数据文件未生成: ${DASHBOARD_JSON}"
        exit 1
    fi
    
    success "数据生成完成: $(ls -lh ${DASHBOARD_JSON} | awk '{print $5}')"
}

# 推送到 GitHub
push_to_github() {
    log "推送到 GitHub..."
    
    cd "${GITHUB_REPO_DIR}"
    
    # 复制最新数据到仓库目录
    cp "${DASHBOARD_JSON}" "${GITHUB_REPO_DIR}/dashboardData.json"
    
    # 检查是否有变更
    if git diff --quiet dashboardData.json; then
        warn "数据无变更，跳过推送"
        return 0
    fi
    
    # 提交并推送
    git add dashboardData.json
    git commit -m "auto-sync: 更新知识库看板数据 $(date '+%Y-%m-%d %H:%M:%S')"
    
    if git push origin main; then
        success "推送成功！GitHub Pages 将在 1-2 分钟后自动更新"
    else
        error "推送失败，请检查 GitHub 凭据"
        exit 1
    fi
}

# 主函数
main() {
    log "========================================"
    log "知识库数据同步到 GitHub Pages"
    log "========================================"
    
    check_dependencies
    generate_data
    push_to_github
    
    log "========================================"
    success "同步完成！"
    log "GitHub Pages URL: https://<你的用户名>.github.io/knowledge-base-dashboard/dashboardData.json"
    log "========================================"
}

main "$@"
