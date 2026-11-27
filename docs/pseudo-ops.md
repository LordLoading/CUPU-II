# Pseudo Ops

Pseudo ops are assembler conveniences that expand into one or more real instructions before normal parsing. They are not hardware instructions.

Pseudo-op names are case-sensitive. Operands may be separated by commas or whitespace. Prefix a pseudo op with `!` to apply the conditional bit to every instruction it generates:

```asm
!pshw $1
```

## Special registers

These register numbers have assembler-defined roles used by the pseudo ops below. They are not reserved by the CPU.

| Register | Alias | Role |
|----------|-------|------|
| `$31` | `sp` | stack pointer |
| `$30` | `fp` | frame pointer |
| `$29` | `address` | scratch address register |
| `$28` | `ra` | link/return address register |

See [Special Registers](../README.md#special-registers) in the README for more detail.

## Immediate and address

| Pseudo op | Operands | Expands to | Description |
|-----------|----------|------------|-------------|
| `li` | `target, imm` | `lui target, hi(imm)`<br>`uori target, target, lo(imm)` | Load a 32-bit immediate into a register. |
| `la` | `target, imm` | `lui target, hi(imm)`<br>`uori target, target, lo(imm)` | Load an address. Same expansion as `li`, but intended for label/address operands. |

For a numeric `imm`, the preprocessor splits the value into its upper and lower 16-bit halves. For a label or constant, the label is left in both instructions and the linker relocations patch the upper and lower halves.

## Register operations

| Pseudo op | Operands | Expands to | Description |
|-----------|----------|------------|-------------|
| `mv` | `target, src` | `addi target, src, 0` | Copy a register. |
| `neg` | `target, src` | `sub target, $0, src` | Two's-complement negate. |
| `fneg` | `target, src` | `fsub target, $0, src` | Floating-point negate (`0.0 - src`). |
| `nop` | | `add $0, $0, $0` | Do nothing. |
| `ret` | | `jal $0, $28, 0` | Return through the `$28` link register. |

## Stack

`sp` (`$31`) is used implicitly. Push stores at the current `sp` and then subtracts the size; pop adds the size and then loads.

| Pseudo op | Operands | Expands to | Description |
|-----------|----------|------------|-------------|
| `pshb` | `data` | `sb $31, data`<br>`subi $31, $31, 1` | Push a byte. |
| `pshh` | `data` | `sh $31, data`<br>`subi $31, $31, 2` | Push a halfword. |
| `pshw` | `data` | `sw $31, data`<br>`subi $31, $31, 4` | Push a word. |
| `popb` | `target` | `addi $31, $31, 1`<br>`lb target, $31` | Pop a byte. |
| `poph` | `target` | `addi $31, $31, 2`<br>`lh target, $31` | Pop a halfword. |
| `popw` | `target` | `addi $31, $31, 4`<br>`lw target, $31` | Pop a word. |

## Frame pointer

`sp` (`$31`) and `fp` (`$30`) are used implicitly.

| Pseudo op | Operands | Expands to | Description |
|-----------|----------|------------|-------------|
| `pshfp` | | `sw $31, $30`<br>`subi $31, $31, 4` | Push the current frame pointer. |
| `popfp` | | `addi $31, $31, 4`<br>`lw $30, $31` | Pop the saved frame pointer. |
| `setfp` | | `addi $30, $31, 0` | Set `fp = sp`. |
| `restsp` | | `addi $31, $30, 0` | Restore `sp = fp`. |
| `allocframe` | `size` | `subi $31, $31, size` | Reserve `size` bytes for locals. |
| `freeframe` | `size` | `addi $31, $31, size` | Release `size` bytes of locals. |

`allocframe` and `freeframe` use a 16-bit immediate; large frame sizes need a different sequence.

## Absolute load/store

These use `$29` as a scratch address register. `$29` is clobbered by every pseudo op in this section.

| Pseudo op | Operands | Expands to | Description |
|-----------|----------|------------|-------------|
| `ldab` | `target, imm` | `lui $29, hi(imm)`<br>`uori $29, $29, lo(imm)`<br>`lb target, $29` | Load a byte from an absolute address. |
| `ldah` | `target, imm` | `lui $29, hi(imm)`<br>`uori $29, $29, lo(imm)`<br>`lh target, $29` | Load a halfword from an absolute address. |
| `ldaw` | `target, imm` | `lui $29, hi(imm)`<br>`uori $29, $29, lo(imm)`<br>`lw target, $29` | Load a word from an absolute address. |
| `stab` | `imm, data` | `lui $29, hi(imm)`<br>`uori $29, $29, lo(imm)`<br>`sb $29, data` | Store a byte at an absolute address. |
| `stah` | `imm, data` | `lui $29, hi(imm)`<br>`uori $29, $29, lo(imm)`<br>`sh $29, data` | Store a halfword at an absolute address. |
| `staw` | `imm, data` | `lui $29, hi(imm)`<br>`uori $29, $29, lo(imm)`<br>`sw $29, data` | Store a word at an absolute address. |

Numeric `imm` values are split into upper and lower halves. Labels and constants are handled through linker relocations.

## Notes

- Put labels on their own line. A label followed by a pseudo op on the same line is currently passed through without expanding the pseudo op.
- A conditional pseudo op applies `!` to every generated instruction.
- `li` and `la` have the same expansion; use `la` when the operand is an address/label for readability.
