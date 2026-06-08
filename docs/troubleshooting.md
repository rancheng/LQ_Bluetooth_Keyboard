# Troubleshooting

## 1. 启动后没有看到按键日志

常见原因：

- 还没有按 `6` 或 `Enter`
- 当前终端不是活动窗口，但 `pynput` 通常仍然能监听
- macOS 没有授予 `输入监控 / Input Monitoring` 权限

建议：

- 先运行 `bin/check_key_logger.sh`，看是否能自动写入测试记录
- 如果模拟事件成功，但你手动按键没有记录，检查是否按错了键
- 如果模拟事件也失败，通常是依赖或系统权限问题

## 2. macOS 权限问题

在较新版本 macOS 上，如果要监听全局键盘事件，可能需要：

- `系统设置 -> 隐私与安全性 -> 输入监控`
- 把运行这个脚本的终端应用加进去
- 重启终端后再试

如果你是在 IDE 里运行 Python，也可能需要把对应 IDE 加进去。

## 3. `pynput` 安装失败

推荐使用项目自带环境安装：

```bash
python3 -m pip install -r requirements.txt
```

如果系统 Python 权限受限，可以使用 venv：

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

## 4. 只想监听特定设备

当前默认版本是全局监听键盘事件，适合“单键模拟键盘”的使用场景。

如果你需要按设备区分，需要改用更底层的 macOS HID 监听方式。

## 5. 日志找不到

默认日志目录是：

```bash
examples/logs/
```

你可以自定义日志路径：

```bash
./bin/start_key_listener.sh ./my_keys.log
```
