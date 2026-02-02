# bg-remover

智能图片背景移除工具，支持上传图片后自动去除背景，生成透明背景的 PNG 图片。适用于证件照、产品图、头像等各种场景。

![Python](https://img.shields.io/badge/python-3.8+-blue.svg)
![License](https://img.shields.io/badge/license-MIT-green.svg)
![GitHub](https://img.shields.io/badge/github-wyq09%2Fbg--remover-brightgreen.svg)

## 功能特性

- 自动识别并去除图片背景
- 生成带透明通道的 PNG 图片
- 支持多种输入格式（JPG、PNG、WebP 等）
- 支持批量处理
- 多种 AI 模型可选
- 边缘优化（Alpha Matting）
- 完全本地处理，保护隐私

## 安装

### 前置要求

- Python 3.8 或更高版本

### 安装依赖

```bash
# CPU 版本（推荐）
pip install rembg

# GPU 加速版本（需要 CUDA）
pip install rembg[gpu]

# 命令行工具
pip install rembg-cli
```

## 使用方法

### 命令行使用

```bash
# 基本用法
rembg i input.jpg output.png

# 处理整个文件夹
rembg p input_folder/ output_folder/

# 使用不同模型
rembg i input.jpg output.png -m u2netp   # 轻量级模型
rembg i input.jpg output.png -m u2net    # 标准模型（默认）
rembg i input.jpg output.png -m silueta  # 人像专用

# 边缘优化
rembg i input.jpg output.png -a
```

### Python 代码使用

```python
from rembg import remove

# 读取图片
with open('input.jpg', 'rb') as f:
    input_data = f.read()

# 去除背景
output_data = remove(input_data)

# 保存结果
with open('output.png', 'wb') as f:
    f.write(output_data)
```

### 使用 Alpha Matting 优化边缘

```python
from rembg import remove, new_session

# 创建带边缘优化的会话
session = new_session(
    'u2net',
    alpha_matting=True,
    alpha_matting_foreground_threshold=240,
    alpha_matting_background_threshold=10,
    alpha_matting_erode_size=10
)

# 使用会话处理
with open('input.jpg', 'rb') as f:
    output_data = remove(f.read(), session=session)

with open('output.png', 'wb') as f:
    f.write(output_data)
```

## 可用模型

| 模型 | 说明 | 适用场景 |
|------|------|----------|
| `u2net` | 通用模型（默认） | 大多数场景 |
| `u2netp` | 轻量级模型 | 速度优先 |
| `u2net_human_seg` | 人像分割 | 人物照片 |
| `silueta` | 人像专用模型 | 人像优化 |
| `isnet-general-use` | 新通用模型 | 高质量需求 |

## 使用场景

- 证件照制作：去除原背景，方便更换背景色
- 电商产品图：产品展示、白底图制作
- 社交媒体：头像、朋友圈图片处理
- 设计素材：为设计提供透明背景素材
- 批量处理：大量图片自动化处理

## Claude Code Skill 使用

本项目也是一个 Claude Code Skill，可以直接在 Claude Code 中使用：

```
/bg-remover 去除这张图片的背景
/bg-remover 抠图
/bg-remover 移除背景
```

## 配置 Skill

1. 将本仓库克隆到 Claude Code 的 skills 目录：
```bash
cd ~/.claude/skills
git clone https://github.com/wyq09/bg-remover.git
```

2. 重启 Claude Code 即可使用

## 常见问题

### Q: 处理速度慢怎么办？
A: 可以尝试使用轻量级模型 `u2netp`，或安装 GPU 版本加速。

### Q: 边缘效果不好怎么办？
A: 启用 Alpha Matting 可以获得更好的边缘效果。

### Q: 内存不足怎么办？
A: 使用轻量级模型 `u2netp`，或缩小图片尺寸后再处理。

### Q: 识别不准确怎么办？
A: 尝试不同的模型，根据图片类型选择合适的模型。

## 注意事项

1. 输入图片分辨率越高，抠图效果越好
2. 复杂背景可能需要手动后期调整
3. 对于精细物体（如头发），建议使用 Alpha Matting 优化
4. 首次运行会自动下载 AI 模型（约 176MB）

## 许可证

本项目采用 MIT 许可证 - 详见 [LICENSE](LICENSE) 文件

## 作者

wuyiqun

## 链接

- [GitHub 仓库](https://github.com/wyq09/bg-remover)
- [rembg 官方文档](https://github.com/danielgatis/rembg)

## 贡献

欢迎提交 Issue 和 Pull Request！

---

Made with ❤️ by [wuyiqun](https://github.com/wyq09)
