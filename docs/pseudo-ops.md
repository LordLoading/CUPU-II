# Pseudo Ops

Pseudo ops are assembler conveniences that expand into one or more real instructions before normal parsing. They are not hardware instructions: the CPU never sees a pseudo op, only the instructions it expands to.

## Syntax

```
!mnemonic operand, operand
```

- Pseudo-op names are **case-sensitive**.
- Prefix a pseudo op with `!` to apply the conditional bit to every instruction it generates:

  ```asm
  !pshw $1
  ```

- Operands may be separated by commas, whitespace, or both:

  ```asm
  addi $1, $0, 5
  addi $1 $0 5
  ```

- Put labels on their own line. A label followed by a pseudo op on the same line is currently passed through without expanding the pseudo op.

## Registers

The CPU has 32 general-purpose registers (`$0`-`$31`), all 5 bits wide. `$0` is hardwired to zero.

The assembler also accepts these aliases anywhere a register operand is expected. The `$` prefix is required, e.g. `$sp`, not `sp`:

| Register | Alias      | Purpose                                                        |
|----------|------------|----------------------------------------------------------------|
| `$0`     | `$z`       | zero register (always 0)                                       |
| `$31`    | `$sp`      | stack pointer                                                  |
| `$30`    | `$fp`      | frame pointer                                                  |
| `$29`    | `$address` | scratch address register, clobbered by absolute load/store ops |
| `$28`    | `$ra`      | link/return address register used by `ret`                     |

These roles are **not hardware-defined**. The CPU does not reserve or special-case these registers; they are an assembler convention used by the pseudo ops below. Regular instructions can use them like any other register.

## Immediate and address

| Pseudo op | Operands      | Expands to                                                                 | Description |
|-----------|---------------|----------------------------------------------------------------------------|-------------|
| `li`      | `target, imm` | `lui target, hi(imm)`<br>`uori target, target, lo(imm)`                     | Load a 32-bit immediate into a register. |
| `la`      | `target, imm` | `lui target, hi(imm)`<br>`uori target, target, lo(imm)`                     | Load an address. Same expansion as `li`, but intended for label/address operands. |

For a numeric `imm`, the preprocessor splits the value into its upper and lower 16-bit halves. For a label or constant, the label is left in both instructions and the linker relocations patch the upper and lower halves.

```asm
li $1, 0x12345678   # lui $1, 0x1234
                    # uori $1, $1, 0x5678
```

## Register operations

| Pseudo op | Operands      | Expands to              | Description |
|-----------|---------------|-------------------------|-------------|
| `mv`      | `target, src` | `addi target, src, 0`   | Copy a register. |
| `neg`     | `target, src` | `sub target, $0, src`   | Two's-complement negate. |
| `fneg`    | `target, src` | `fsub target, $0, src`  | Floating-point negate (`0.0 - src`). |
| `nop`     |               | `add $0, $0, $0`        | Do nothing. |
| `ret`     |               | `jal $0, $ra, 0`        | Return through the `$ra` link register. |

## Stack

`$sp` (`$31`) is used implicitly. Push subtracts the size from `$sp` and then stores at the new `$sp`; pop loads from `$sp` and then adds the size.

| Pseudo op | Operands | Expands to                              | Description |
|-----------|----------|-----------------------------------------|-------------|
| `pshb`    | `data`   | `subi $sp, $sp, 1`<br>`sb $sp, data`    | Push a byte. |
| `pshh`    | `data`   | `subi $sp, $sp, 2`<br>`sh $sp, data`    | Push a halfword. |
| `pshw`    | `data`   | `subi $sp, $sp, 4`<br>`sw $sp, data`    | Push a word. |
| `popb`    | `target` | `lb target, $sp`<br>`addi $sp, $sp, 1`  | Pop a byte. |
| `poph`    | `target` | `lh target, $sp`<br>`addi $sp, $sp, 2`  | Pop a halfword. |
| `popw`    | `target` | `lw target, $sp`<br>`addi $sp, $sp, 4`  | Pop a word. |

```asm
pshw $1      # subi $sp, $sp, 4 ; sw $sp, $1
popw $1      # lw $1, $sp ; addi $sp, $sp, 4
```

## Frame pointer

`$sp` (`$31`) and `$fp` (`$30`) are used implicitly.

| Pseudo op    | Operands | Expands to                              | Description |
|--------------|----------|-----------------------------------------|-------------|
| `pshfp`      |          | `subi $sp, $sp, 4`<br>`sw $sp, $fp`     | Push the current frame pointer. |
| `popfp`      |          | `lw $fp, $sp`<br>`addi $sp, $sp, 4`     | Pop the saved frame pointer. |
| `setfp`      |          | `addi $fp, $sp, 0`                      | Set `fp = sp`. |
| `restsp`     |          | `addi $sp, $fp, 0`                      | Restore `sp = fp`. |
| `allocframe` | `size`   | `subi $sp, $sp, size`                   | Reserve `size` bytes for locals. |
| `freeframe`  | `size`   | `addi $sp, $sp, size`                   | Release `size` bytes of locals. |

`allocframe` and `freeframe` use a 16-bit immediate; large frame sizes need a different sequence.

## Absolute load/store

These use `$address` (`$29`) as a scratch address register. `$29` is clobbered by every pseudo op in this section.

| Pseudo op | Operands      | Expands to                                                                                  | Description |
|-----------|---------------|---------------------------------------------------------------------------------------------|-------------|
| `ldab`    | `target, imm` | `lui $address, hi(imm)`<br>`uori $address, $address, lo(imm)`<br>`lb target, $address`       | Load a byte from an absolute address. |
| `ldah`    | `target, imm` | `lui $address, hi(imm)`<br>`uori $address, $address, lo(imm)`<br>`lh target, $address`       | Load a halfword from an absolute address. |
| `ldaw`    | `target, imm` | `lui $address, hi(imm)`<br>`uori $address, $address, lo(imm)`<br>`lw target, $address`       | Load a word from an absolute address. |
| `stab`    | `imm, data`   | `lui $address, hi(imm)`<br>`uori $address, $address, lo(imm)`<br>`sb $address, data`         | Store a byte at an absolute address. |
| `stah`    | `imm, data`   | `lui $address, hi(imm)`<br>`uori $address, $address, lo(imm)`<br>`sh $address, data`         | Store a halfword at an absolute address. |
| `staw`    | `imm, data`   | `lui $address, hi(imm)`<br>`uori $address, $address, lo(imm)`<br>`sw $address, data`         | Store a word at an absolute address. |

Numeric `imm` values are split into upper and lower halves. Labels and constants are handled through linker relocations.

```asm
ldaw $1, 0x1000   # lui $address, 0x0 ; uori $address, $address, 0x1000 ; lw $1, $address
```

## Limitations

- A conditional pseudo op applies `!` to every generated instruction.
- `li` and `la` have the same expansion; use `la` when the operand is an address/label for readability.
- The stack and frame pseudo ops assume `$sp`/`$fp` are set up by the caller; there is no automatic prologue.
- `allocframe`/`freeframe` only accept a 16-bit immediate.
- Pseudo ops are expanded before labels are resolved, so a label on the same line is not supported.
