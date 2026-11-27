# Newtronics Inventory Management System

A COBOL-based stock and supplier file maintenance system developed using GnuCOBOL.

## Project Overview

This project processes stock and supplier maintenance transactions using COBOL. It validates and sorts transactions before applying updates to indexed master files.

## Features

- Transaction validation and sorting
- Stock number check-digit validation
- Stock record insertion and deletion
- Supplier record insertion and deletion
- Reorder level and quantity adjustments
- Stock price adjustments
- Stock deletion archive
- Error handling

## Transaction Types

| Type | Operation |
|---|---|
| 1 | Delete Stock Record |
| 2 | Insert Stock Record |
| 3 | Adjust Reorder Level |
| 4 | Adjust Reorder Quantity |
| 5 | Adjust Stock Price |
| 6 | Delete Supplier Record |
| 7 | Insert Supplier Record |

## Technologies Used

- COBOL
- GnuCOBOL 3.2.0
- macOS
- Visual Studio Code
- Git and GitHub

## Project Structure

- `src/` – COBOL source programs
- `copybooks/` – Record definitions
- `documentation/` – Project documentation
- `README.md` – Project description

## Compilation

Compile the transaction sorter:

```bash
cobc -x -I copybooks -o build/SORT-TRANSACTIONS src/SORT-TRANSACTIONS.cbl src/CHECKDIGIT.cbl
```

Compile the main program:

```bash
cobc -x -I copybooks -o build/NEWTRONICS src/NEWTRONICS.cbl
```

## Execution

Run the sorter first:

```bash
./build/SORT-TRANSACTIONS
```

Verify the sorted transactions before running:

```bash
./build/NEWTRONICS
```

## Testing

The project was developed using separate test master files. Check-digit validation, stock deletion and archiving, price adjustment, supplier deletion, supplier insertion and missing-supplier rejection were exercised during development.

## Author

Developed as a COBOL File Maintenance Project.