class LenthError(Exception):
    def __init__(self, line, num, val):
        super().__init__(
            f"Инструкция в строке {line} хуйня - неверное количество токенов, ожидается {num}, а получено {val}"
        )
class ConditionError(Exception):
    def __init__(self, line, val):
        super().__init__(
            f"Предикат в строке {line} хуйня - нет предиката {val}"
        )
class RegisterError(Exception):
    def __init__(self, line, val):
        super().__init__(
            f"Регистр в строке {line} хуйня - нет регистра{val}, ожидается R0...15"
        )
class InvalidImmediateError(Exception):
    def __init__(self, line):
        super().__init__(
            f"Значение в строке {line} хуйня - ожидается число 0...1023"
        )
class ImmediateRangeError(Exception):
    def __init__(self, line, val):
        super().__init__(
            f"Значение в строке {line} хуйня - ожидается число 0...1023, а получено {val}" 
        )

class InstructionMemError(Exception):
    def __init__(self, val):
        super().__init__(
            f"Недостаточно памяти инструкций, ожидается не более 255 инструкций, получено {val}"
        )


inst ={ 
    "add"  : 0b0000_0000_0000_0000,
    "sub"  : 0b0001_0000_0000_0000,
    "shl"  : 0b0010_0000_0000_0000,
    "shr"  : 0b0011_0000_0000_0000,
    "or"   : 0b0100_0000_0000_0000,
    "and"  : 0b0101_0000_0000_0000,
    "xor"  : 0b0110_0000_0000_0000,
    "not"  : 0b0111_0000_0000_0000,

    "li"   : 0b1000_0000_0000_0000,

    "ld"   : 0b1100_0000_0000_0000,
    "st"   : 0b1101_0000_0000_0000,
    
    "bnv"  : 0b1110_0000_0000_0000,
    "jmp"  : 0b1110_0001_0000_0000,
    "bltu" : 0b1110_0010_0000_0000,
    "bleu" : 0b1110_0011_0000_0000,
    "bgtu" : 0b1110_0100_0000_0000,
    "bgeu" : 0b1110_0101_0000_0000,
    "blt"  : 0b1110_0110_0000_0000,
    "ble"  : 0b1110_0111_0000_0000,
    "bgt"  : 0b1110_1000_0000_0000,
    "bge"  : 0b1110_1001_0000_0000,
    "beq"  : 0b1110_1010_0000_0000,
    "bne"  : 0b1110_1011_0000_0000,

    "print": 0b1111_0000_0000_0000}

bialu = ("add", "sub", "or", "and", "xor")
singalu = ("shl", "shr", "not")
comp = ("bnv", "jmp", "bltu", "bleu", "bgtu", "bgeu", "blt", "ble", "bgt", "bge", "beq", "bne")
ram = ("ld", "st")

regs = {
   "r0" : 0,
   "r1" : 1,
   "r2" : 2,
   "r3" : 3,
   "r4" : 4,
   "r5" : 5,
   "r6" : 6,
   "r7" : 7,
   "r8" : 8,
   "r9" : 9,
   "r10": 10,
   "r11": 11,
   "r12": 12,
   "r13": 13,
   "r14": 14,
   "r15": 15}

def parse_command(command :str, num :int):
    tokens = command.split(";")[0].lower().split()
    if not tokens: return None
    lt = len(tokens)
    if lt < 2: raise LenthError(num,"не меньше 2", lt)

    if tokens[0] in bialu:
       if not lt==4: raise LenthError(num, 4, lt)
       if not (tokens[1] in regs and tokens[2] in regs and tokens[3] in regs): raise RegisterError(num, tokens[1:])
       
       return inst[tokens[0]] + (regs[tokens[1]]<<8) + (regs[tokens[2]]<<4) + regs[tokens[3]]

    elif tokens[0] in singalu:
        if not lt==3: raise LenthError(num, 3, lt)
        if not (tokens[1] in regs and tokens[2] in regs): raise RegisterError(num, tokens[1:])

        return inst[tokens[0]] + (regs[tokens[1]]<<8) + regs[tokens[2]]
        
    elif tokens[0] in comp:
       if not lt==2: raise LenthError(num,2, lt)
       if not tokens[1] in regs: raise RegisterError(num, tokens[1])

       return inst[tokens[0]] + regs[tokens[1]]

    elif tokens[0] in ram:
        if not lt==3: raise LenthError(num,3, lt)
        if not (tokens[1] in regs and tokens[2] in regs): raise RegisterError(num, tokens[1:])

        return inst[tokens[0]] + (regs[tokens[1]]<<8) + regs[tokens[2]]
    
    elif tokens[0] == "li":
        if not lt==3: raise LenthError(num,3, lt)
        if not tokens[1] in regs: raise RegisterError(num, tokens[1])
        try: N = int(tokens[2])
        except ValueError: raise InvalidImmediateError(num)
        if not 0 <= N <= 1023: raise ImmediateRangeError(num, N)

        return inst[tokens[0]] + (regs[tokens[1]]<<10) + N

    elif tokens[0] == "print":
        if lt!=2: raise LenthError(num, 2, lt)
        if not tokens[1] in regs: raise RegisterError(num, tokens[1])

        return inst[tokens[0]] + regs[tokens[1]]

    else: raise RuntimeError(f"в строке {num} хуйня")

def compil(file : str):
    machine_code = []
    c = 1
    with open(file, 'r') as file:
        for line in file:
            mw = parse_command(line, c)
            if not mw is None: machine_code.append(mw)
            c+=1
    if len(machine_code)>255: raise InstructionMemError(len(machine_code))
    return machine_code

