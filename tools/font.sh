set -eu
chars=$(mktemp)
cat *.gd >"$chars"
python3 - "$chars" <<'PY'
import sys
with open(sys.argv[1],'a') as f:
 f.write(''.join(chr(n) for n in range(32,127)))
 for n in range(0x4e00,0xa000):
  try: chr(n).encode('big5')
  except UnicodeEncodeError: continue
  f.write(chr(n))
PY
pyftsubset /usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc --font-number=3 --text-file="$chars" --output-file=art/Days.otf
