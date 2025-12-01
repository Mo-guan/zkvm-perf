#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR=$(cd -- "$(dirname "${BASH_SOURCE[0]}")" && pwd)
cd "$SCRIPT_DIR"

print_usage() {
  cat <<'USAGE'
用法：
  ./run_perf_tests.sh sweep [sweep.py 参数...]
  ./run_perf_tests.sh single <program> <prover> <hashfn> <shard_size> <filename> [block_number]

说明：
  - sweep 模式：直接把后续参数转交给 python3 sweep.py。
  - single 模式：调用 bash eval.sh 运行单个基准测试；如为 reth 系列需额外提供 block_number。

示例：
  ./run_perf_tests.sh sweep --trials 3 --provers sp1 risc0 --programs loop10k loop100k
  ./run_perf_tests.sh single fibonacci20k sp1 poseidon 22 benchmark
  ./run_perf_tests.sh single reth sp1 poseidon 22 benchmark 19409768
USAGE
}

require_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "缺少依赖：$1。请先安装并确认其在 PATH 中。" >&2
    exit 1
  fi
}

if [[ $# -lt 1 || "$1" == "-h" || "$1" == "--help" ]]; then
  print_usage
  exit 0
fi

MODE="$1"
shift

require_cmd python3
require_cmd bash
require_cmd docker

case "$MODE" in
  sweep)
    echo "[提示] 正在运行 sweep，使用 python3 sweep.py $*"
    python3 sweep.py "$@"
    ;;
  single)
    if [[ $# -lt 5 ]]; then
      echo "single 模式缺少必要参数。" >&2
      print_usage
      exit 1
    fi
    PROGRAM="$1"
    PROVER="$2"
    HASHFN="$3"
    SHARD_SIZE="$4"
    FILENAME="$5"
    BLOCK_NUMBER="${6-}"
    echo "[提示] 正在运行单项基准测试：$PROGRAM $PROVER $HASHFN $SHARD_SIZE $FILENAME $BLOCK_NUMBER"
    if [[ -n "$BLOCK_NUMBER" ]]; then
      bash eval.sh "$PROGRAM" "$PROVER" "$HASHFN" "$SHARD_SIZE" "$FILENAME" "$BLOCK_NUMBER"
    else
      bash eval.sh "$PROGRAM" "$PROVER" "$HASHFN" "$SHARD_SIZE" "$FILENAME"
    fi
    ;;
  *)
    echo "未知模式：$MODE" >&2
    print_usage
    exit 1
    ;;
esac
