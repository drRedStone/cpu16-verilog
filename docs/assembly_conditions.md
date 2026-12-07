
| cond | Команда | Базовое слово | Условие |
|---|---|---:|---|
| 0x0 | BNV Rt | E000 | Никогда |
| 0x1 | JMP Rt | E100 | Всегда |
| 0x2 | BLTU Rt | E200 | A < B без знака |
| 0x3 | BLEU Rt | E300 | A ≤ B без знака |
| 0x4 | BGTU Rt | E400 | A > B без знака |
| 0x5 | BGEU Rt | E500 | A ≥ B без знака |
| 0x6 | BLT Rt | E600 | A < B со знаком |
| 0x7 | BLE Rt | E700 | A ≤ B со знаком |
| 0x8 | BGT Rt | E800 | A > B со знаком |
| 0x9 | BGE Rt | E900 | A ≥ B со знаком |
| 0xA | BEQ Rt | EA00 | A == B |
| 0xB | BNE Rt | EB00 | A != B |

