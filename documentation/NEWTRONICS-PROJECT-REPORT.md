# NEWTRONICS INVENTORY FILE MAINTENANCE SYSTEM

## 1. Project Overview

The Newtronics Inventory File Maintenance System is a COBOL-based application developed to maintain stock and supplier master files using transaction records.

The system processes different types of transactions, validates input data, sorts transactions, updates indexed master files and records invalid transactions in error files.

## 2. Technologies Used

- COBOL
- GnuCOBOL 3.2.0
- Visual Studio Code
- macOS
- Git and GitHub

## 3. Project Structure

```text
Newtronics-Inventory-System/
│
├── src/
│   ├── NEWTRONICS.cbl
│   ├── SORT-TRANSACTIONS.cbl
│   └── CHECKDIGIT.cbl
│
├── copybooks/
│   ├── STOCK-RECORD.cpy
│   ├── SUPPLIER-RECORD.cpy
│   └── TRANSACTION-RECORD.cpy
│
├── input/
├── output/
├── test-data/
├── screenshots/
├── documentation/
└── README.md
```

## 4. Main Features

- Stock master file maintenance.
- Supplier master file maintenance.
- Transaction sorting and validation.
- Stock number check digit validation.
- Stock record insertion and deletion.
- Reorder level and reorder quantity adjustments.
- Stock price adjustments.
- Supplier insertion and deletion.
- Error transaction reporting.

## 5. Transaction Types

| Type | Description |
|---|---|
| 1 | Delete Stock Record |
| 2 | Insert Stock Record |
| 3 | Adjust Reorder Level |
| 4 | Adjust Reorder Quantity |
| 5 | Adjust Price |
| 6 | Delete Supplier Record |
| 7 | Insert Supplier Record |

## 6. Validation

The system performs validation including:

- Transaction type validation.
- Transaction record length validation.
- Stock number numeric validation.
- Stock number check digit validation.
- Numeric field validation.
- Required supplier number validation.
- Stock and supplier existence checks.
- Business rule validation.

Invalid transactions are written to error files.

## 7. Testing

The application was tested using test master files to avoid modifying original master data.

Testing included:

- Invalid transaction rejection.
- Successful price adjustment.
- Stock master verification.
- Transaction sorting and validation.

### Successful Transaction Test

A Type 5 transaction was processed successfully.

- Stock Number: 1234587
- Updated Price: 36.00
- Total Transactions: 1
- Successful Transactions: 1
- Processing Errors: 0

The updated price was verified in the test stock master file.

### Error Handling Test

An invalid transaction was rejected and recorded in the processing error file.

## 8. Compilation

Compile the transaction sorting program:

```bash
cobc -x -I copybooks -o build/SORT-TRANSACTIONS src/SORT-TRANSACTIONS.cbl src/CHECKDIGIT.cbl
```

Compile the main program:

```bash
cobc -x -I copybooks -o build/NEWTRONICS src/NEWTRONICS.cbl
```

## 9. Execution

Run transaction sorting and validation:

```bash
./build/SORT-TRANSACTIONS
```

Run the main application:

```bash
./build/NEWTRONICS
```

## 10. Conclusion

The Newtronics Inventory File Maintenance System demonstrates the use of COBOL for indexed file handling, sequential file processing, transaction validation, sorting and master file maintenance.

The project provides practical experience in COBOL programming and file management.

---

**Project:** Newtronics Inventory File Maintenance System  
**Language:** COBOL  
**Compiler:** GnuCOBOL 3.2.0