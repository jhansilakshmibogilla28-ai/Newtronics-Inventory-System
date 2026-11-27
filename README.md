# Newtronics Inventory File Maintenance System

A COBOL-based stock and supplier file maintenance application developed using GnuCOBOL 3.2.0.

## Project Overview

The Newtronics Inventory File Maintenance System processes stock and supplier maintenance transactions. It validates and sorts transaction records, updates indexed master files, and records invalid transactions in error files.

## Technologies Used

- COBOL
- GnuCOBOL 3.2.0
- Visual Studio Code
- macOS
- Git and GitHub

## Main Features

- Stock master file maintenance
- Supplier master file maintenance
- Transaction sorting and validation
- Stock number check digit validation
- Stock insertion and deletion
- Reorder level and reorder quantity adjustments
- Stock price adjustments
- Supplier insertion and deletion
- Error transaction reporting

## Transaction Types

| Type | Description |
|---|---|
| 1 | Delete Stock Record |
| 2 | Insert Stock Record |
| 3 | Adjust Reorder Level |
| 4 | Adjust Reorder Quantity |
| 5 | Adjust Price |
| 6 | Delete Supplier Record |
| 7 | Insert Supplier Record |

## Project Structure

```text
Newtronics-Inventory-System/
├── src/
│   ├── NEWTRONICS.cbl
│   ├── SORT-TRANSACTIONS.cbl
│   └── CHECKDIGIT.cbl
├── copybooks/
├── screenshots/
├── documentation/
├── input/
├── output/
├── test-data/
└── README.md
```

## Compilation

Compile the transaction sorting program:

```bash
cobc -x -I copybooks -o build/SORT-TRANSACTIONS src/SORT-TRANSACTIONS.cbl src/CHECKDIGIT.cbl
```

Compile the main program:

```bash
cobc -x -I copybooks -o build/NEWTRONICS src/NEWTRONICS.cbl
```

## Execution

```bash
./build/SORT-TRANSACTIONS
./build/NEWTRONICS
```

## Testing

The application was tested using test master files to protect the original master data.

A successful Type 5 price adjustment was verified:

- Stock Number: 1234587
- Updated Price: 36.00
- Successful Transactions: 1
- Processing Errors: 0

Invalid transaction rejection was also tested.

## Screenshots

Project screenshots are available in the [`screenshots`](screenshots/) folder.

## Documentation

For the detailed project report, see [NEWTRONICS-PROJECT-REPORT.md](documentation/NEWTRONICS-PROJECT-REPORT.md).

## Conclusion

This project demonstrates COBOL indexed file handling, sequential file processing, transaction validation, sorting, and stock and supplier master file maintenance.

**Language:** COBOL  
**Compiler:** GnuCOBOL 3.2.0