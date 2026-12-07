# CPU16

A simple 16-bit processor written in Verilog, with a Python assembler and an I/O interface for loading instructions and displaying 16-bit values.

## Architecture

- **Instruction memory** holds 256 words of 16 bits each (512 bytes).
- **Data memory** holds another 256 words of 16 bits each (512 bytes).
- **I/O interface** lets an external controller load instruction words, enable execution, and read the value written by the `PRINT` instruction.

## Assemble an example

Run these commands from the repository root.

```sh
cd python
python3 -B -c 'from compiler16b import compil; print(compil("fib.2ass"))'
```

This prints the assembled machine words as a list of decimal integers.

## Project layout

- [`src/`](src/) contains the Verilog sources.
- [`tb/`](tb/) contains testbenches for the ALU, memory, and register file.
- [`python/`](python/) contains the assembler and example programs.
- [`docs/`](docs/) covers the [instruction set](docs/assembly_commands.md), [branch conditions](docs/assembly_conditions.md), and [TM1638 keypad layout](docs/tm1638-keypad.md).

## Status

USB UART input and TM1638 display output were tested on a Tang Nano 20K using a separate test bitstream. Integration with the CPU is in progress.
