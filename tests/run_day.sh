#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 1 ]; then
  echo "Usage: $0 <day-number> (e.g. 01 or 25)"
  exit 1
fi

DAY=$(printf "%02d" "$((10#$1))")
ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

echo "Checking practise/Day${DAY}.hs with -Wall -Werror..."
ghc -Wall -Werror -fno-code -dynamic "${ROOT_DIR}/practise/Day${DAY}.hs"

echo "Running tests/TestDay${DAY}.hs..."
runghc -Wall -Werror -i"${ROOT_DIR}/practise" -i"${ROOT_DIR}/tests" "${ROOT_DIR}/tests/TestDay${DAY}.hs"
