# ZKVM-Perf 性能测试指南（中文）

本文档介绍如何在本地或自托管 Runner 上运行 ZKVM-Perf 性能测试，并提供一个一键式脚本帮助你快速发起基准测试。

## 环境要求

在开始前，请确保已经安装并配置好以下组件：

- **Rust nightly**：使用 `rustup` 安装并切换到 nightly 工具链。
- **Succinct SP1 工具链**：执行 `curl -L https://sp1.succinct.xyz | bash` 后运行 `sp1up`。
- **Risc0 工具链**：执行 `curl -L https://risczero.com/install | bash` 后运行 `rzup install`。
- **Python 3**：用于运行辅助脚本。
- **Docker**：所有 prover 运行都依赖 Docker。如果需要 GPU，请额外安装 NVIDIA Container Toolkit 并确认 `nvidia-smi` 可用。

> 提示：仓库根目录下的 `install.sh` 提供了 Rust、SP1、Risc0 的一键安装示例，可根据需要参考或调整。

## 快速开始

1. 确保当前路径位于仓库根目录（包含 `sweep.py` 的位置）。
2. 赋予运行脚本可执行权限（首次使用）：
   ```sh
   chmod +x run_perf_tests.sh
   ```
3. 运行完整 Sweep（默认参数与仓库内的 `sweep.py` 相同）：
   ```sh
   ./run_perf_tests.sh sweep
   ```
   - 默认会以 Risc0 prover、`poseidon` 哈希函数、`shard_sizes=21` 以及预设的程序列表执行。
4. 运行单项基准测试：
   ```sh
   ./run_perf_tests.sh single <program> <prover> <hashfn> <shard_size> <filename> [block_number]
   ```
   例如：
   ```sh
   ./run_perf_tests.sh single fibonacci20k sp1 poseidon 22 benchmark
   ./run_perf_tests.sh single reth sp1 poseidon 22 benchmark 19409768
   ```

## 脚本参数说明

`run_perf_tests.sh` 只是对仓库已有脚本的包装，所有参数最终仍传递给 `sweep.py` 或 `eval.sh`：

- **Sweep 模式**（批量运行）：
  - `./run_perf_tests.sh sweep [--trials N] [--filename NAME] [--programs ...] [--provers ...] [--hashfns ...] [--shard-sizes ...] [--block-1 NUM] [--block-2 NUM]`
  - 除首个 `sweep` 关键词外，其余参数与 `python3 sweep.py` 完全一致，便于直接复用文档或 CI 中的配置。
- **Single 模式**（单次运行）：
  - `./run_perf_tests.sh single <program> <prover> <hashfn> <shard_size> <filename> [block_number]`
  - 内部调用 `bash eval.sh`。当测试 `reth` 系列程序时，需要额外提供 `block_number`（例如 `19409768`）。

## 常见输出与结果位置

- **Sweep 模式**：每个组合的运行进度会打印在终端；结果 CSV 文件以 `--filename` 指定的名称写入仓库根目录。
- **Single 模式**：终端会显示单次运行的日志，结果同样保存为 CSV 文件（文件名为传入的 `filename`）。
- **Docker 镜像下载**：首次运行某些 prover 或程序时会自动拉取镜像，速度取决于网络，建议提前拉取以避免影响计时。

## 故障排查

- 确认 Docker 正常运行：`docker ps`。
- 使用 GPU 时，确保宿主机能运行 `nvidia-smi`，并且 Docker daemon 已启用 NVIDIA runtime。
- 若提示找不到工具链命令，请检查 `~/.bashrc`/`~/.zshrc` 中的 PATH 设置，或重新执行安装脚本并重新登录 Shell。

## 参考

- 自动化工作流入口：GitHub Actions → **Execute ZKVM-Perf (Matrix)**。
- 手动脚本：`sweep.py`（批量）和 `eval.sh`（单次）。
