# memory-optimizer

OpenClaw 记忆增强自动化配置。

## 功能

- 全自动化：一键完成所有配置步骤
- 安全可靠：自动备份，可回滚
- 智能检测：根据模型类型自动调整阈值
- 社区验证：基于实际落地反馈实现

## 使用

```bash
# 运行优化
openclaw run memory-optimizer

# 重启服务
openclaw gateway restart

# 回滚（如需要）
openclaw run memory-optimizer --rollback
```

## 验证

发送测试消息：
```
记住：我每周三下午3点有项目周会
```

然后检查 `~/.openclaw/workspace/MEMORY.md` 是否已自动写入。

## License

MIT
