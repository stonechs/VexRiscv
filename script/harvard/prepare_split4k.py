from pathlib import Path
import sys
data=Path(sys.argv[1]).read_bytes()
out=Path(sys.argv[2]);out.mkdir(exist_ok=True)
assert len(data)<=12288
for prefix,part,size in [('i',data[:8192],8192),('d',data[8192:],4096)]:
 part=part.ljust(size,b'\0')
 for i in range(4):
  (out/f'{prefix}{i}.hex').write_text(''.join(f'{x:02x}\n' for x in part[i::4]))
