"""Check the real interrupt entries in the linked Cortex-M23 ELF."""

import re
import struct
import subprocess
import sys

elf = sys.argv[1]
dump = subprocess.check_output(["readelf", "-x", ".vector_table", elf], text=True)
rows = [line.split() for line in dump.splitlines() if line.strip().startswith("0x")]
assert int(rows[0][0], 16) == 0x08000000, "Vector table is outside Flash"
table = b"".join(
    bytes.fromhex(word)
    for row in rows
    for word in row[1:5]
    if re.fullmatch(r"[a-fA-F0-9]{8}", word)
)
symbols = subprocess.check_output(["readelf", "--wide", "--syms", elf], text=True)
for irq, handler in ((0, "DefaultHandler"), (27, "USART0")):
    candidates = [line.split() for line in symbols.splitlines() if line.split()[-1:] == [handler]]
    addresses = {int(fields[1], 16) for fields in candidates if fields[6] != "UND"}
    (address,) = addresses
    (entry,) = struct.unpack_from("<I", table, (16 + irq) * 4)
    assert entry == address | 1, f"IRQ {irq}: {entry:#x} does not point to {handler}"
    print(f"IRQ {irq} points to {handler} ({entry:#x})")
