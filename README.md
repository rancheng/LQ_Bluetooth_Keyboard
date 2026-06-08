# 单键键盘时间戳监听工具

这是一个用于监听自定义单键键盘事件，并记录按键与触发时间戳的工具仓库。

## 项目背景

当前仓库主要用于：

- 监听设备发送的 `6` 和 `Enter` 按键
- 实时输出按键事件
- 将事件和时间戳写入日志文件

## 硬件信息

当前已验证的设备信息：

- 设备类型：USB HID Keyboard
- Vendor ID：`0x514c`
- Product ID：`0x4155`
- 关键键值：
  - `6` -> HID usage `0x23`
  - `Enter` -> HID usage `0x28`

## 目录结构

```bash
.
├── README.md
├── requirements.txt
├── listen_single_key.py
├── bin/
│   ├── start_key_listener.sh
│   └── check_key_logger.sh
├── examples/
│   ├── run_logger_once.sh
│   ├── record_keys_for_10s.sh
│   └── logs/
├── docs/
│   └── troubleshooting.md
├── 键盘功能定义软件/
└── 说明书V03-2.pdf
```

## 快速开始

### 1. 安装依赖

```bash
python3 -m pip install -r requirements.txt
```

### 2. 启动监听

```bash
./bin/start_key_listener.sh
```

默认日志文件：

```bash
examples/logs/key_timestamps.log
```

### 3. 指定日志文件

```bash
./bin/start_key_listener.sh ./my_keys.log
```

## 快速自检

如果你想知道脚本是否正常工作，可以运行自检脚本：

```bash
./bin/check_key_logger.sh
```

它会：

1. 启动监听
2. 自动模拟一次 `6` 和 `Enter` 事件
3. 输出日志结果
4. 自动退出

## 示例：录制 10 秒

```bash
./examples/record_keys_for_10s.sh
```

如果想指定时长和日志文件：

```bash
./examples/record_keys_for_10s.sh 20 ./examples/logs/demo.log
```

## 输出格式

默认日志为 JSON Lines，每行一个事件，例如：

```json
{"event": "listener_started", "keys": ["6", "enter"], "time": "2026-06-04T10:11:13.471+00:00", "log": "examples/logs/key_timestamps.log"}
{"event": "down", "key": "6", "time": "2026-06-04T10:11:14.120+00:00", "perf_counter_ns": 123456789000}
{"event": "up", "key": "6", "time": "2026-06-04T10:11:14.290+00:00", "perf_counter_ns": 123456796000, "hold_ms": 70.0}
```

字段说明：

- `event`：事件类型
- `key`：按键名称
- `time`：ISO 时间戳
- `perf_counter_ns`：高精度时间戳
- `hold_ms`：按下持续时长（部分事件包含）

## 排障

如果遇到问题，请查看：

```bash
docs/troubleshooting.md
```

## 备注

当前版本优先保证“简单可用”和“快速落地”，不是设备级精确区分方案。  
如果你后续需要“只监听这一把物理设备”，我可以再给你补一个更底层的 HID 版本。
