class SemanticError(Exception): pass

CONST = 0
CALC  = 1
MOV   = 2
IF    = 3

EXT  = 0
MAR  = 1
RCON = 2
RJMP = 3
R    = 4
RES  = 5
A    = 6
B    = 7

OR  = 1
ADD = 2
XOR = 3
AND = 5
ZER = 6

FALSE = 0
TRUE  = 1
EQZ   = 2
NEZ   = 3
LTZ   = 4
GEZ   = 5
LEZ   = 6
GTZ   = 7

instructions = {
    "const": CONST,
    "calc" : CALC,
    "mov"  : MOV,
    "if"   : IF,
}

calc = {
    "or" : OR,
    "add": ADD,
    "xor": XOR,
    "and": AND,
    "zer": ZER,
}

mov = {   
    "ext" : EXT,
    "mar" : MAR,
    "rcon": RCON,
    "rjmp": RJMP,
    "r"   : R,
    "res" : RES,
    "a"   : A,
    "b"   : B,
    "cf"  : A
}

if_ = {
    "false": FALSE,
    "true" : TRUE,
    "eqz"  : EQZ,
    "nez"  : NEZ,
    "ltz"  : LTZ,
    "gez"  : GEZ, 
    "lez"  : LEZ,
    "gtz"  : GTZ
}

def compile(code: str):
    code = [line.split(";")[0].split() for line in code.lower().splitlines()]
    bin_code = []
    k = 0

    for i in range(len(code)):
        bin_inst = 0
        inst = code[i]
        if not inst: continue

        if inst[0] == "const" and len(inst) == 2:
            try: num = int(inst[1])
            except ValueError: raise SyntaxError(f"это не число а - проблема в строке {i+1}")
            if num < 0:  raise ValueError(f"значение операнда - проблема в строке {i+1}, не бывает отрицательных чисел")
            if num > 63: raise ValueError(f"значение операнда слишком большое в строке {i+1}, физически не хватает битов")
            bin_inst = num
                
        elif inst[0] == "calc" and len(inst) == 2:
            if inst[1] in calc: bin_inst = calc[inst[1]]
            else: raise SyntaxError(f"операция - проблема в строке {i+1}")

        elif inst[0] == "mov" and len(inst) == 3: 

            if inst[1] == 'a' or inst[1] == 'b':  raise SemanticError(f"читать из этого регистра - проблема в строке {i+1}")
            if inst[2] == 'res' or inst[2] == "cf": raise SemanticError(f"писать в этот регистр - проблема в строке {i+1}")

            if inst[1] in mov and inst[2] in mov: bin_inst = (mov[inst[1]]<<3) + mov[inst[2]]
            else: raise SyntaxError(f"операнд инструкции - проблема в строке {i+1}")

        elif inst[0] == "if" and len(inst) == 2:
            if inst[1] in if_: bin_inst = if_[inst[1]]
            else: raise SyntaxError(f"условие - проблема в строке {i+1}")

        else: raise SyntaxError(f"инструкция - проблема в строке {i+1}")

        bin_inst += (instructions[inst[0]]<<6)
        bin_code.append(bin_inst)

        k+=1 
        if k>256: raise MemoryError("не хватает памяти для инструкций")

    return [k, bin_code + [0 for _ in range(256-k)]]

def trace(binary_code, tics = 100, manual = False):
    reg_file = {
        EXT : [0 for _ in range(256)],
        MAR : 0,
        RCON: 0,
        RJMP: 0,
        R   : 0,
        RES : 0,
        A   : 0,
        B   : 0
    }

    print(f"{'такт':>4} {'mar':>4} {'rcon':>5} {'rjmp':>5} {'r':>4} {'res':>4} {'a':>4} {'b':>4}")
    i = 0
    
    while i<256 and tics:
        if manual: input()
        comm = binary_code[i]
        inst = comm>>6
        arg1 = (comm&56) >>3 # старшие биты, источник
        arg2 = comm&7 # младшие биты, приемник или условие или опкод

        if inst == CONST:
            reg_file[A] = comm

        elif inst == CALC:
            if   arg2 ==  OR: reg_file[RES] = reg_file[A] | reg_file[B]
            elif arg2 == ADD: reg_file[RES] = reg_file[A] + reg_file[B]
            elif arg2 == XOR: reg_file[RES] = reg_file[A] ^ reg_file[B]
            elif arg2 == AND: reg_file[RES] = reg_file[A] & reg_file[B]
            elif arg2 == ZER: reg_file[RES] = 0

        # mov
        elif inst == MOV:
            if arg1 == RES: src = reg_file[RES]&255
            elif arg1 == A: src = reg_file[RES]>>8
            elif arg1 == EXT: src = reg_file[EXT][reg_file[MAR]]
            else: src = reg_file[arg1]

            if arg2 == EXT: reg_file[EXT][reg_file[MAR]] = src
            else: reg_file[arg2] = src
        
        # if
        elif inst == IF:
            cond = (arg2==TRUE) + (arg2==EQZ)*(reg_file[RCON]==0) + (arg2==NEZ)*(reg_file[RCON]!=0) + (arg2==LTZ)*(reg_file[RCON] <0) + (arg2==GEZ)*(reg_file[RCON]>=0) + (arg2==LEZ)*(reg_file[RCON]<=0) + (arg2==GTZ)*(reg_file[RCON] >0)
            if cond:
                i = reg_file[RJMP]
                tics -= 1
                continue

        else: raise SemanticError("это как? неадекватная инструкция")
        i+=1
        tics-=1
        
        print(f"{i:>4} {reg_file[MAR]:>4} {reg_file[RCON]:>5} {reg_file[RJMP]:>5} {reg_file[R]:>4} {reg_file[RES]:>4} {reg_file[A]:>4} {reg_file[B]:>4} {bin(comm):>4}")


    return reg_file[EXT]