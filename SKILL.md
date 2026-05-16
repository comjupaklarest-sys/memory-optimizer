---
name: memory-optimizer
description: 自动配置 OpenClaw 记忆系统。基于社区最佳实践实现，一键完成所有配置，自动备份可回滚。
metadata: {"openclaw":{"emoji":"🧠","requires":{"bins":["jq","bash"]}}}
---

# Memory Optimizer - OpenClaw 记忆增强自动化配置

一键自动配置 OpenClaw 记忆系统，基于社区最佳实践实现。

## 功能特性

- ✅ **全自动化**：一键完成所有配置步骤
- ✅ **安全可靠**：自动备份，支持回滚
- ✅ **智能检测**：根据模型类型自动调整阈值
- ✅ **权限安全**：遵循最小权限原则
- ✅ **验证检查**：自动检查配置正确性

## 执行步骤

### 第一步：备份当前配置

- 检查现有配置文件
- 创建备份目录 `~/.openclaw/backups/`
- 备份 openclaw.json 和工作区文件

### 第二步：创建记忆骨架结构

- 创建 `~/.openclaw/workspace/memory/` 目录
- 创建必要的 Markdown 文件：
  - MEMORY.md - 长期记忆核心
  - AGENTS.md - 行为规范与记忆铁律
  - SOUL.md - 人格定义与边界
  - USER.md - 用户画像

### 第三步：配置预压缩记忆刷新

- 根据模型类型设置阈值：
  - 大窗口模型 (Claude 3.5/GPT-4o)：softThresholdTokens: 40000
  - 小窗口本地模型：softThresholdTokens: 4000
- 修改配置文件启用记忆刷新功能

### 第四步：注入记忆管理铁律

- 写入规范化的 AGENTS.md 内容
- 配置会话启动时自动加载记忆的流程
- 设置记忆写入规则和检索习惯

### 第五步：初始化核心记忆文件

- 创建 SOUL.md 人格定义
- 初始化 MEMORY.md 长期记忆索引
- 设置文件权限为安全模式 (644)

### 第六步：配置混合搜索优化

- 检查 OpenClaw 版本支持
- 配置 QMD 混合搜索权重 (70% 向量 + 30% 关键词)

### 第七步：验证与重启

- 验证所有配置文件正确性
- 提示用户重启 OpenClaw Gateway

## 使用方法

```bash
# 运行优化
openclaw run memory-optimizer

# 重启服务
openclaw gateway restart
```

## 回滚方法

如果需要恢复配置：

```bash
openclaw run memory-optimizer --rollback
```

## 验证测试

完成配置后，发送测试消息：

```
记住：我每周三下午3点有项目周会
```

然后检查 `~/.openclaw/workspace/MEMORY.md` 是否已自动写入。

## 技术细节

- 适用版本：≥2026.1.0
- 需要权限：文件读写、配置修改
- 执行时间：1-2 分钟
- 备份位置：`~/.openclaw/backups/`

## 安全说明

- 自动创建配置备份，可随时回滚
- 不会覆盖已存在的个性化配置（会合并）
- 权限设置遵循最小权限原则
- 所有操作均有日志记录
