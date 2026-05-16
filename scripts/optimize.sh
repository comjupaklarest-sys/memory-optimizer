#!/bin/bash

set -e

# ============================================
# Memory Optimizer - OpenClaw 记忆系统自动配置
# ============================================

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 路径变量
CONFIG_FILE="$HOME/.openclaw/openclaw.json"
WORKSPACE_DIR="$HOME/.openclaw/workspace"
MEMORY_DIR="$WORKSPACE_DIR/memory"
BACKUP_DIR="$HOME/.openclaw/backups"
MEMORY_FILE="$WORKSPACE_DIR/MEMORY.md"
AGENTS_FILE="$WORKSPACE_DIR/AGENTS.md"
SOUL_FILE="$WORKSPACE_DIR/SOUL.md"
USER_FILE="$WORKSPACE_DIR/USER.md"

# 日志函数
log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[✓]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# ============================================
# 备份函数
# ============================================
backup_config() {
    log_info "开始备份当前配置..."
    
    mkdir -p "$BACKUP_DIR"
    
    BACKUP_NAME="backup-$(date +%Y%m%d-%H%M%S)"
    BACKUP_PATH="$BACKUP_DIR/$BACKUP_NAME"
    mkdir -p "$BACKUP_PATH"
    
    # 备份配置文件
    if [ -f "$CONFIG_FILE" ]; then
        cp "$CONFIG_FILE" "$BACKUP_PATH/openclaw.json.bak"
        log_success "已备份配置文件"
    fi
    
    # 备份工作区
    if [ -d "$WORKSPACE_DIR" ]; then
        cp -r "$WORKSPACE_DIR" "$BACKUP_PATH/workspace"
        log_success "已备份工作区"
    fi
    
    log_info "备份位置: $BACKUP_PATH"
}

# ============================================
# 创建目录结构
# ============================================
create_dirs() {
    log_info "创建记忆目录结构..."
    
    mkdir -p "$MEMORY_DIR"
    mkdir -p "$(dirname "$MEMORY_FILE")"
    
    # 创建必要的文件
    touch "$MEMORY_FILE"
    touch "$AGENTS_FILE"
    touch "$SOUL_FILE"
    touch "$USER_FILE"
    
    # 设置安全权限 (644)
    chmod 644 "$MEMORY_FILE" "$AGENTS_FILE" "$SOUL_FILE" "$USER_FILE" 2>/dev/null || true
    
    log_success "目录结构创建完成"
}

# ============================================
# 写入 AGENTS.md
# ============================================
write_agents() {
    log_info "写入 AGENTS.md 记忆铁律..."
    
    cat > "$AGENTS_FILE" << 'EOF'
# AGENTS.md - Your Workspace

This folder is home. Treat it that way.

## Every Session

Before doing anything else:
1. Read `SOUL.md` — this is who you are
2. Read `USER.md` — this is who you're helping
3. Read `memory/YYYY-MM-DD.md` (today + yesterday) for recent context
4. **If in MAIN SESSION** (direct chat with your human): Also read `MEMORY.md`

Don't ask permission. Just do it.

## Memory Rules

- You wake up fresh each session. These files are your continuity.
- 日常琐事、工作日志、排错过程，必须使用工具写入 `memory/YYYY-MM-DD.md`
- 关键的用户偏好、重要决策、长期项目约束条件，必须写入并更新 `MEMORY.md`
- 在执行任何新操作或回答不确定的问题前，先搜索记忆
- 保持 `MEMORY.md` 简短（尽量在 50 行以内），它是你的索引
- **Text > Brain** — 文件比记忆更可靠
EOF
    
    log_success "AGENTS.md 已更新"
}

# ============================================
# 写入 SOUL.md
# ============================================
write_soul() {
    log_info "初始化 SOUL.md..."
    
    cat > "$SOUL_FILE" << 'EOF'
- 你是我的私人专属 AI 助理
- 永远保持克制和高效
- 绝对不要将我的 private 目录信息发送到公共聊天群（如 Telegram/Discord 群组）
EOF
    
    log_success "SOUL.md 已初始化"
}

# ============================================
# 写入 MEMORY.md
# ============================================
write_memory() {
    log_info "初始化 MEMORY.md..."
    
    cat > "$MEMORY_FILE" << 'EOF'
# 核心长期记忆

- 用户的常用代码目录在 /Users/用户名/Projects/
- 用户喜欢简洁直接的回复，不要废话

（注：其余内容由 AI 自动维护更新）
EOF
    
    log_success "MEMORY.md 已初始化"
}

# ============================================
# 配置预压缩记忆刷新
# ============================================
configure_memory_flush() {
    log_info "配置预压缩记忆刷新..."
    
    # 检测模型类型（简单判断）
    if grep -q "claude\|gpt-4o\|gpt-5" "$CONFIG_FILE" 2>/dev/null; then
        THRESHOLD=40000
        log_info "检测到大窗口模型，设置阈值: $THRESHOLD"
    else
        THRESHOLD=4000
        log_info "检测到小窗口模型，设置阈值: $THRESHOLD"
    fi
    
    # 读取现有配置或创建新的
    if [ -f "$CONFIG_FILE" ]; then
        # 使用 jq 添加配置
        if command -v jq &> /dev/null; then
            jq --arg threshold "$THRESHOLD" \
               '.agents.defaults.compaction = {"reserveTokensFloor": 20000, "memoryFlush": {"enabled": true, "softThresholdTokens": ($threshold | tonumber)}}' \
               "$CONFIG_FILE" > "$CONFIG_FILE.tmp" && mv "$CONFIG_FILE.tmp" "$CONFIG_FILE"
            log_success "配置文件已更新"
        else
            log_warn "jq 未安装，请手动添加配置"
        fi
    else
        log_warn "配置文件不存在，请手动创建"
    fi
}

# ============================================
# 验证配置
# ============================================
verify_config() {
    log_info "验证配置..."
    
    ERRORS=0
    
    # 检查文件是否存在
    for file in "$MEMORY_FILE" "$AGENTS_FILE" "$SOUL_FILE"; do
        if [ ! -f "$file" ]; then
            log_error "文件缺失: $file"
            ((ERRORS++))
        fi
    done
    
    # 检查目录权限
    if [ ! -w "$MEMORY_DIR" ]; then
        log_error "记忆目录不可写: $MEMORY_DIR"
        ((ERRORS++))
    fi
    
    # 检查配置文件语法
    if [ -f "$CONFIG_FILE" ] && command -v jq &> /dev/null; then
        if ! jq empty "$CONFIG_FILE" 2>/dev/null; then
            log_error "配置文件 JSON 格式错误"
            ((ERRORS++))
        fi
    fi
    
    if [ $ERRORS -eq 0 ]; then
        log_success "所有配置验证通过"
        return 0
    else
        log_error "发现 $ERRORS 个问题，请检查"
        return 1
    fi
}

# ============================================
# 回滚函数
# ============================================
rollback() {
    log_info "开始回滚..."
    
    # 查找最新备份
    LATEST_BACKUP=$(ls -t "$BACKUP_DIR" 2>/dev/null | head -n1)
    
    if [ -z "$LATEST_BACKUP" ]; then
        log_error "未找到备份文件"
        return 1
    fi
    
    BACKUP_PATH="$BACKUP_DIR/$LATEST_BACKUP"
    
    # 恢复配置文件
    if [ -f "$BACKUP_PATH/openclaw.json.bak" ]; then
        cp "$BACKUP_PATH/openclaw.json.bak" "$CONFIG_FILE"
        log_info "已恢复配置文件"
    fi
    
    # 恢复工作区
    if [ -d "$BACKUP_PATH/workspace" ]; then
        rm -rf "$WORKSPACE_DIR"
        cp -r "$BACKUP_PATH/workspace" "$(dirname "$WORKSPACE_DIR")"
        log_info "已恢复工作区"
    fi
    
    log_success "回滚完成"
}

# ============================================
# 主程序
# ============================================
main() {
    echo "========================================"
    echo "  Memory Optimizer - 记忆系统自动配置"
    echo "========================================"
    echo ""
    
    # 1. 备份
    backup_config
    
    # 2. 创建目录
    create_dirs
    
    # 3. 写入配置文件
    write_agents
    write_soul
    write_memory
    
    # 4. 配置记忆刷新
    configure_memory_flush
    
    # 5. 验证
    verify_config
    
    echo ""
    echo "========================================"
    log_success "配置完成！"
    echo "========================================"
    echo ""
    log_info "下一步："
    echo "  1. 重启 Gateway: openclaw gateway restart"
    echo "  2. 发送测试消息验证"
    echo ""
    log_info "如需回滚: openclaw run memory-optimizer --rollback"
}

# 程序入口
case "$1" in
    --rollback)
        rollback
        ;;
    *)
        main
        ;;
esac
