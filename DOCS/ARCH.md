# CSE221 MIPS Processor — Phase 2 + Bonus Architecture Spec (`ARCH.md`)

> **Single Source of Truth for all 5 team members & AI assistants.**  
> All VHDL modules MUST follow the hierarchy, bit widths, encodings, and conventions below so everything integrates cleanly in `Mips.vhd` and `Main_module.vhd`.

---

## 1. Module Hierarchy

```text
Main_module.vhd  (Top-Level Entity — exact PDF port names required for TA grading)
├── Mips.vhd     (Pure structural wiring: connects control + datapath)
│   ├── control.vhd
│   └── datapath.vhd (PC, PC+4 Adder, Branch Adder, Sign-extend, Shifts, Muxes)
│       ├── RegisterFile.vhd   (Phase 1)
│       ├── ALU.vhd            (Phase 1 + N, C, V flags)
│       ├── ALUControl.vhd     (2-bit ALUOp + 6-bit Funct -> 4-bit ALUoperation)
│       └── BranchControl.vhd  (3-bit Branch + N, Z, C, V -> PCSrc)
├── InstructionMemory.vhd      (Read-Only ROM, combinational read, word-aligned)
└── DataMemory.vhd             (RAM, combinational read, rising_edge write, word-aligned)
```

---

## 2. Exact Required Top-Level Entity (`Main_module.vhd`)

```vhdl
entity Main_module is
    port (
        CLK       : in  std_logic;
        RST       : in  std_logic;
        Writedata : out std_logic_vector(31 downto 0);
        dataadr   : out std_logic_vector(31 downto 0);
        memwrite  : out std_logic
    );
end entity Main_module;
```
- `dataadr` = ALU result (`Address` sent to `DataMemory`).
- `Writedata` = `Read data 2` (`Write data` sent to `DataMemory`).
- `memwrite` = `MemWrite` control signal.

---

## 3. Standard Signal Bit Widths & Mux Encodings

| Signal | Width | Encoding |
| :--- | :--- | :--- |
| **`RegDst`** | `std_logic_vector(1 downto 0)` | `"00"` = `instr(20 downto 16)` (`rt`), `"01"` = `instr(15 downto 11)` (`rd`), `"10"` = `"11111"` (`$31 / $ra`) |
| **`Jump`** | `std_logic_vector(1 downto 0)` | `"00"` = Branch Mux, `"01"` = `JumpAddr`, `"10"` = `Read data 1` (`$rs`), `"11"` = `DataMem Read data` |
| **`Branch`** | `std_logic_vector(2 downto 0)` | `"000"` = None, `"001"` = `beq`, `"010"` = `bne`, `"011"` = `blt`, `"100"` = `bge`, `"101"` = `ble`, `"110"` = `bgt` |
| **`MemRead`** | `std_logic` | `'1'` = read `DataMemory`, `'0'` = disabled |
| **`MemtoReg`** | `std_logic_vector(1 downto 0)` | `"00"` = `ALU result`, `"01"` = `DataMem Read data`, `"10"` = `PC + 4` |
| **`ALUOp`** | `std_logic_vector(1 downto 0)` | `"00"` = ADD (`lw, sw, addi, lwr, jm, jalm`), `"01"` = SUB (`bxx`), `"10"` = R-type (`funct`) |
| **`MemWrite`** | `std_logic` | `'1'` = write `DataMemory` on `rising_edge(CLK)` |
| **`ALUSrc`** | `std_logic` | `'0'` = `Read data 2` (`$rt`), `'1'` = `SignExt(instr(15 downto 0))` |
| **`RegWrite`** | `std_logic` | `'1'` = write `RegisterFile` on `rising_edge(CLK)` |
| **`ALUoperation`** | `std_logic_vector(3 downto 0)` | `"0000"`=AND, `"0001"`=OR, `"0010"`=ADD, `"0110"`=SUB, `"1100"`=NOR, `"0111"`=SLT |

---

## 4. Phase 1 Module Extensions (`RegisterFile` & `ALU`)

- **`RegisterFile.vhd`**: Keep exact Phase 1 ports (`read_sel1`, `read_sel2`, `write_sel`, `write_ena`, `clk`, `write_data`, `data1`, `data2`). `$0` remains hardwired to `0x00000000`; writes occur on `rising_edge(clk)`.
- **`ALU.vhd`**: Keep `data1`, `data2`, `aluop`, `dataout`, `zflag`, and add 3 flag outputs for `BranchControl`:
  - `nflag : out std_logic` (MSB of `dataout`, i.e., `dataout(31)`)
  - `cflag : out std_logic` (Carry-out from 33-bit addition/subtraction)
  - `vflag : out std_logic` (Signed 2's-complement overflow: `c_in(31) xor c_out(31)`, or `(a_sign = b_eff_sign) and (res_sign /= a_sign)`)

---

## 5. Control Unit Specification (`control.vhd`)

**Inputs:** `opcode <= instr(31 downto 26)`, `funct <= instr(5 downto 0)` *(needed to distinguish R-type `lwr` and `jalr` from arithmetic R-type).*

| Instruction | Opcode `[31–26]` | Funct `[5–0]` | `RegDst` | `Jump` | `Branch` | `MemRead` | `MemtoReg` | `ALUOp` | `MemWrite` | `ALUSrc` | `RegWrite` |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **R-type** (`add,sub,and,or,slt,nor`) | `000000` | `funct` | `01` | `00` | `000` | `0` | `00` | `10` | `0` | `0` | `1` |
| **`addi`** | `001000` | `------` | `00` | `00` | `000` | `0` | `00` | `00` | `0` | `1` | `1` |
| **`lw`** | `100011` | `------` | `00` | `00` | `000` | `1` | `01` | `00` | `0` | `1` | `1` |
| **`sw`** | `101011` | `------` | `00` | `00` | `000` | `0` | `00` | `00` | `1` | `1` | `0` |
| **`lwr`** *(Bonus)* | `000000` | `101100` | `01` | `00` | `000` | `1` | `01` | `00` | `0` | `0` | `1` |
| **`beq`** | `000100` | `------` | `00` | `00` | `001` | `0` | `00` | `01` | `0` | `0` | `0` |
| **`bne`** *(Bonus)* | `000101` | `------` | `00` | `00` | `010` | `0` | `00` | `01` | `0` | `0` | `0` |
| **`blt`** *(Bonus)* | `010000` | `------` | `00` | `00` | `011` | `0` | `00` | `01` | `0` | `0` | `0` |
| **`bge`** *(Bonus)* | `010001` | `------` | `00` | `00` | `100` | `0` | `00` | `01` | `0` | `0` | `0` |
| **`ble`** *(Bonus)* | `000110` | `------` | `00` | `00` | `101` | `0` | `00` | `01` | `0` | `0` | `0` |
| **`bgt`** *(Bonus)* | `000111` | `------` | `00` | `00` | `110` | `0` | `00` | `01` | `0` | `0` | `0` |
| **`j`** | `000010` | `------` | `00` | `01` | `000` | `0` | `00` | `00` | `0` | `0` | `0` |
| **`jm`** *(Bonus)* | `010010` | `------` | `00` | `11` | `000` | `1` | `00` | `00` | `0` | `1` | `0` |
| **`jalm`** *(Bonus)* | `010011` | `------` | `10` | `11` | `000` | `1` | `10` | `00` | `0` | `1` | `1` |
| **`jalr`** *(Bonus)* | `000000` | `001001` | `01` | `10` | `000` | `0` | `10` | `00` | `0` | `0` | `1` |

*(Note: Don't-cares are written as `0` in VHDL `case` defaults to avoid `X`/`U` propagation in simulation.)*

---

## 6. `ALUControl.vhd` & `BranchControl.vhd`

### `ALUControl`
- `ALUOp = "00"` $\rightarrow$ `"0010"` (ADD)
- `ALUOp = "01"` $\rightarrow$ `"0110"` (SUB)
- `ALUOp = "10"`:
  - `100000` $\rightarrow$ `"0010"` (`add`)
  - `100010` $\rightarrow$ `"0110"` (`sub`)
  - `100100` $\rightarrow$ `"0000"` (`and`)
  - `100101` $\rightarrow$ `"0001"` (`or`)
  - `101010` $\rightarrow$ `"0111"` (`slt`)
  - `100111` $\rightarrow$ `"1100"` (`nor`)

### `BranchControl`
Takes `Branch (2 downto 0)` and `N, Z, C, V` from `ALU`, outputs `PCSrc`:
- `"000"`: `'0'`
- `"001"` (`beq`): `Z`
- `"010"` (`bne`): `not Z`
- `"011"` (`blt`): `V xor N`
- `"100"` (`bge`): `not (V xor N)`
- `"101"` (`ble`): `(V xor N) or Z`
- `"110"` (`bgt`): `not ((V xor N) or Z)`

---

## 7. Memory & Timing Conventions

- **PC (`datapath.vhd`)**: 32-bit register updated on `rising_edge(clk)`. On `RST = '1'`, `PC <= x"00000000"`.
- **`InstructionMemory.vhd`**:
  - Combinational (asynchronous) read: `instr <= rom(to_integer(unsigned(pc(7 downto 2))))`.
  - Byte-addressed input `pc` is divided by 4 by slicing `(7 downto 2)` (supports up to 64 instructions; widen slice if needed).
- **`DataMemory.vhd`**:
  - Synchronous write on `rising_edge(clk)` when `MemWrite = '1'`.
  - Combinational read when `MemRead = '1'` (else `x"00000000"`).
  - Word-aligned using `Address(7 downto 2)` (e.g., byte address `84` (`0x54`) maps to word index `21`).

---

## 8. Verification Checklist

1. **Official Phase 2 Test Case (`1_CSE221_Major_Task_students.pdf`, Page 4):**
   - Execute the 18-instruction program (`addi`, `or`, `and`, `add`, `beq`, `slt`, `sub`, `sw`, `lw`, `j`).
   - **Pass condition:** Final `sw $2, 84($0)` asserts `memwrite = '1'`, `dataadr = x"00000054"` (`84`), and `Writedata = x"00000007"` (`7`).
2. **Bonus Test Cases:**
   - Verify `lwr`, `bne`, `blt`, `bge`, `ble`, `bgt` (including negative/overflow edge cases), `jm`, `jalm` (verify `$ra = PC+4`), and `jalr` (verify `$rd = PC+4`).
3. **Simulation Safety:**
   - All clocked testbenches MUST bound the clock process with a finite `for` loop followed by `wait;` (matching Lab 4's GHDL convention) so simulations terminate cleanly and prevent runaway `.vcd`/`.ghw` files.
