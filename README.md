# Utility Bill Generator (8086 Assembly Language)

## Project Overview
The Utility Bill Generator is a console-based application developed using 8086 Assembly Language for the DOS environment. The program calculates Gas and Electricity bills based on user-provided consumption units, applies a slab-based pricing system for electricity charges, adds a 10% tax, and generates a formatted bill summary.

This project demonstrates fundamental Assembly Language programming concepts, including input/output operations, procedures, conditional branching, arithmetic operations, loops, and modular programming.

## Features

- Accepts Gas Units Consumed from the user.
- Accepts Electricity Units Consumed from the user.
- Validates user input (only digits 1–9 are allowed).
- Calculates Gas Bill using a fixed rate of Rs. 10 per unit.
- Calculates Electricity Bill using a slab system:
  - 1–3 units: Rs. 10 per unit
  - 4–9 units: Rs. 15 per unit
- Applies 10% tax on the total utility charges.
- Displays a well-formatted utility bill receipt.
- Provides error handling for invalid inputs.

## Technologies Used

- Language: 8086 Assembly Language
- Assembler: MASM / TASM
- Platform: DOS Environment
- Interrupt Services: DOS Interrupt `INT 21H`

## Project Structure

| Procedure | Description |
|------------|-------------|
| `printNewLine` | Prints a new line on the console |
| `printSeparator` | Displays separator lines for formatting |
| `printNumber` | Prints multi-digit numeric values |
| `validateInput` | Validates user input (digits 1–9 only) |
| `calcGasBill` | Calculates gas charges |
| `calcElecBill` | Calculates electricity charges using slab rates |
| `calcTotal` | Computes tax and final payable amount |
| `printBillSummary` | Displays the complete bill receipt |
| `main` | Controls overall program execution |

## Billing Rules

### Gas Billing

```
Gas Bill = Gas Units × Rs. 10
```

### Electricity Billing

| Units Consumed | Rate |
|----------------|-------|
| 1–3 Units | Rs. 10 per unit |
| 4–9 Units | Rs. 15 per unit |

### Tax Calculation

```
Tax = 10% of (Gas Bill + Electricity Bill)
```

### Total Bill

```
Total Bill = Gas Bill + Electricity Bill + Tax
```

## How to Run

### Using TASM

1. Assemble the source code:

   ```
   tasm Project.asm
   ```

2. Link the object file:

   ```
   tlink Project.obj
   ```

3. Execute the program:

   ```
   Project.exe
   ```

### Using DOSBox

1. Install DOSBox.
2. Mount the project directory:

   ```
   mount c c:\assembly_project
   c:
   ```

3. Assemble and link the program using TASM/MASM.
4. Run:

   ```
   Project.exe
   ```

## Sample Execution

```
================================
=== UTILITY BILL GENERATOR ===
================================

Enter Gas Units Consumed (1-9): 5
Enter Electricity Units (1-9): 4

================================
Gas Rate  : Rs.10 per unit
Elec Rate : Rs.15 per unit (slab)
(Slab: 1-3 units @10, 4+ @15)

Gas Bill  : Rs.50
Elec Bill : Rs.60
Tax (10%) : Rs.11
================================
TOTAL BILL: Rs.121
================================
Thank you! Pay before due date.
================================
```

## Learning Outcomes

This project demonstrates:

- DOS Interrupts (`INT 21H`)
- Procedure Creation and Invocation
- Input and Output Operations
- Conditional Statements and Branching
- Arithmetic Operations (`ADD`, `MUL`, `DIV`)
- Data Validation Techniques
- Stack Operations (`PUSH` and `POP`)
- Modular Programming Design
- Bill Calculation Logic Implementation

## Limitations

- Accepts only single-digit inputs (1–9).
- Designed specifically for the DOS environment.
- Supports only predefined billing rates.
- Tax percentage is fixed at 10%.

## Future Enhancements

- Support for multi-digit unit inputs.
- Dynamic tariff configuration.
- Due date and bill generation date support.
- File-based bill storage and retrieval.
- Enhanced user interface with menu-driven options.

## Author
- **Safiullah Sanai**
- **Abdul Manan**

Course: Assembly Language Programming  
Project: Utility Bill Generator  
Institution: Sukkur IBA University

## License

This project is developed for educational and academic purposes only.
