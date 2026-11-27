
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEWTRONICS.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.

           SELECT STOCK-MASTER
               ASSIGN TO
                   "test-data/master-test/TESTSTOCK.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS STOCK-NUMBER
                   OF STOCK-RECORD
               ALTERNATE RECORD KEY IS SUPPLIER-NUMBER
                   OF STOCK-RECORD
                   WITH DUPLICATES
               FILE STATUS IS WS-STOCK-STATUS.

           SELECT SUPPLIER-MASTER
               ASSIGN TO
                   "test-data/master-test/TESTSUPPLIER.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS SUPPLIER-KEY
               FILE STATUS IS WS-SUPPLIER-STATUS.

           SELECT TRANSACTION-FILE
               ASSIGN TO "output/SORTED-TRANSACTIONS.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-INPUT-STATUS.

           SELECT STOCK-ARCHIVE
               ASSIGN TO
                   "test-data/archive-test/STOCK-ARCHIVE.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-ARCHIVE-STATUS.

           SELECT PROCESSING-ERROR-FILE
               ASSIGN TO "output/PROCESSING-ERRORS.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-ERROR-STATUS.

       DATA DIVISION.
       FILE SECTION.

       FD STOCK-MASTER.
       COPY "STOCK-RECORD.cpy".

       FD SUPPLIER-MASTER.
       01 SUPPLIER-FILE-RECORD.
          05 SUPPLIER-KEY PIC X(4).
          05 SUPPLIER-NAME PIC X(20).
          05 SUPPLIER-ADDRESS PIC X(40).

       FD TRANSACTION-FILE
           RECORD IS VARYING IN SIZE
           FROM 1 TO 60 CHARACTERS
           DEPENDING ON WS-INPUT-LENGTH.
       01 INPUT-RECORD PIC X(60).

       FD STOCK-ARCHIVE.
       01 ARCHIVE-RECORD PIC X(30).

       FD PROCESSING-ERROR-FILE
           RECORD IS VARYING IN SIZE
           FROM 1 TO 60 CHARACTERS
           DEPENDING ON WS-ERROR-LENGTH.
       01 ERROR-RECORD PIC X(60).

       WORKING-STORAGE SECTION.

       01 WS-STOCK-STATUS PIC XX.
       01 WS-SUPPLIER-STATUS PIC XX.
       01 WS-INPUT-STATUS PIC XX.
       01 WS-ARCHIVE-STATUS PIC XX.
       01 WS-ERROR-STATUS PIC XX.

       01 WS-INPUT-LENGTH PIC 99.
       01 WS-ERROR-LENGTH PIC 99.

       01 WS-TRANSACTION-TYPE PIC X.
       01 WS-STOCK-KEY PIC 9(7).
       01 WS-PRICE-VALUE PIC 9(6).
       01 WS-SUPPLIER-KEY PIC X(4).
       01 WS-SUPPLIER-USED PIC X VALUE "N".

       01 WS-INPUT-COUNT PIC 9(4) VALUE ZERO.
       01 WS-SUCCESS-COUNT PIC 9(4) VALUE ZERO.
       01 WS-ERROR-COUNT PIC 9(4) VALUE ZERO.

       PROCEDURE DIVISION.

       MAIN-PROCESS.

           DISPLAY "======================================"
           DISPLAY "   NEWTRONICS FILE MAINTENANCE SYSTEM"
           DISPLAY "======================================"

           OPEN I-O STOCK-MASTER

           IF WS-STOCK-STATUS NOT = "00"
               DISPLAY "STOCK MASTER OPEN ERROR: "
                   WS-STOCK-STATUS
               STOP RUN
           END-IF

           OPEN I-O SUPPLIER-MASTER

           IF WS-SUPPLIER-STATUS NOT = "00"
               DISPLAY "SUPPLIER MASTER OPEN ERROR: "
                   WS-SUPPLIER-STATUS
               CLOSE STOCK-MASTER
               STOP RUN
           END-IF

           OPEN INPUT TRANSACTION-FILE

           IF WS-INPUT-STATUS NOT = "00"
               DISPLAY "TRANSACTION FILE OPEN ERROR: "
                   WS-INPUT-STATUS
               CLOSE STOCK-MASTER
               CLOSE SUPPLIER-MASTER
               STOP RUN
           END-IF

           OPEN EXTEND STOCK-ARCHIVE

           IF WS-ARCHIVE-STATUS NOT = "00"
               DISPLAY "ARCHIVE OPEN ERROR: "
                   WS-ARCHIVE-STATUS
               CLOSE TRANSACTION-FILE
               CLOSE STOCK-MASTER
               CLOSE SUPPLIER-MASTER
               STOP RUN
           END-IF

           OPEN OUTPUT PROCESSING-ERROR-FILE

           IF WS-ERROR-STATUS NOT = "00"
               DISPLAY "ERROR FILE OPEN ERROR: "
                   WS-ERROR-STATUS
               CLOSE STOCK-ARCHIVE
               CLOSE TRANSACTION-FILE
               CLOSE STOCK-MASTER
               CLOSE SUPPLIER-MASTER
               STOP RUN
           END-IF

           DISPLAY "ALL FILES OPENED SUCCESSFULLY"
           DISPLAY "--------------------------------------"

           PERFORM UNTIL WS-INPUT-STATUS = "10"

               READ TRANSACTION-FILE
                   AT END
                       CONTINUE
                   NOT AT END
                       ADD 1 TO WS-INPUT-COUNT
                       PERFORM PROCESS-TRANSACTION
               END-READ

           END-PERFORM

           CLOSE TRANSACTION-FILE
           CLOSE STOCK-ARCHIVE
           CLOSE PROCESSING-ERROR-FILE
           CLOSE STOCK-MASTER
           CLOSE SUPPLIER-MASTER

           DISPLAY "--------------------------------------"
           DISPLAY "TRANSACTION PROCESSING COMPLETED"
           DISPLAY "TOTAL TRANSACTIONS: "
               WS-INPUT-COUNT
           DISPLAY "SUCCESSFUL TRANSACTIONS: "
               WS-SUCCESS-COUNT
           DISPLAY "PROCESSING ERRORS: "
               WS-ERROR-COUNT
           DISPLAY "ALL FILES CLOSED"

           STOP RUN.

       PROCESS-TRANSACTION.

           MOVE INPUT-RECORD(1:1)
               TO WS-TRANSACTION-TYPE

           EVALUATE WS-TRANSACTION-TYPE

               WHEN "1"
                   PERFORM DELETE-STOCK

               WHEN "2"
                   PERFORM INSERT-STOCK

               WHEN "3"
                   PERFORM ADJUST-REORDER-LEVEL

               WHEN "4"
                   PERFORM ADJUST-REORDER-QTY

               WHEN "5"
                   PERFORM ADJUST-PRICE

               WHEN "6"
                   PERFORM DELETE-SUPPLIER

               WHEN "7"
                   PERFORM INSERT-SUPPLIER

               WHEN OTHER
                   PERFORM WRITE-PROCESSING-ERROR

           END-EVALUATE.

       DELETE-STOCK.

           MOVE INPUT-RECORD(2:7)
               TO WS-STOCK-KEY

           MOVE WS-STOCK-KEY
               TO STOCK-NUMBER

           READ STOCK-MASTER

           IF WS-STOCK-STATUS = "00"

               IF QTY-IN-STOCK = ZERO

                   MOVE STOCK-RECORD
                       TO ARCHIVE-RECORD

                   WRITE ARCHIVE-RECORD

                   IF WS-ARCHIVE-STATUS = "00"

                       DELETE STOCK-MASTER RECORD

                       IF WS-STOCK-STATUS = "00"
                           ADD 1 TO WS-SUCCESS-COUNT
                           DISPLAY "STOCK DELETED: "
                               WS-STOCK-KEY
                       ELSE
                           PERFORM WRITE-PROCESSING-ERROR
                       END-IF

                   ELSE
                       PERFORM WRITE-PROCESSING-ERROR
                   END-IF

               ELSE
                   PERFORM WRITE-PROCESSING-ERROR
               END-IF

           ELSE
               PERFORM WRITE-PROCESSING-ERROR
           END-IF.

       INSERT-STOCK.

           MOVE INPUT-RECORD(2:7)
               TO WS-STOCK-KEY

           MOVE WS-STOCK-KEY
               TO STOCK-NUMBER

           READ STOCK-MASTER

           IF WS-STOCK-STATUS = "23"

               MOVE INPUT-RECORD(28:4)
                   TO WS-SUPPLIER-KEY

               MOVE WS-SUPPLIER-KEY
                   TO SUPPLIER-KEY

               READ SUPPLIER-MASTER

               IF WS-SUPPLIER-STATUS = "00"

                   MOVE INPUT-RECORD(2:7)
                       TO STOCK-NUMBER
                   MOVE INPUT-RECORD(9:5)
                       TO QTY-IN-STOCK
                   MOVE INPUT-RECORD(14:6)
                       TO STOCK-PRICE
                   MOVE INPUT-RECORD(20:3)
                       TO REORDER-LEVEL
                   MOVE INPUT-RECORD(23:5)
                       TO REORDER-QTY
                   MOVE INPUT-RECORD(28:4)
                       TO SUPPLIER-NUMBER

                   WRITE STOCK-RECORD

                   IF WS-STOCK-STATUS = "00"
                       ADD 1 TO WS-SUCCESS-COUNT
                       DISPLAY "STOCK INSERTED: "
                           WS-STOCK-KEY
                   ELSE
                       PERFORM WRITE-PROCESSING-ERROR
                   END-IF

               ELSE
                   PERFORM WRITE-PROCESSING-ERROR
               END-IF

           ELSE
               PERFORM WRITE-PROCESSING-ERROR
           END-IF.

       ADJUST-REORDER-LEVEL.

           MOVE INPUT-RECORD(2:7)
               TO WS-STOCK-KEY

           MOVE WS-STOCK-KEY
               TO STOCK-NUMBER

           READ STOCK-MASTER

           IF WS-STOCK-STATUS = "00"

               MOVE INPUT-RECORD(9:3)
                   TO REORDER-LEVEL

               REWRITE STOCK-RECORD

               IF WS-STOCK-STATUS = "00"
                   ADD 1 TO WS-SUCCESS-COUNT
                   DISPLAY "REORDER LEVEL ADJUSTED: "
                       WS-STOCK-KEY
               ELSE
                   PERFORM WRITE-PROCESSING-ERROR
               END-IF

           ELSE
               PERFORM WRITE-PROCESSING-ERROR
           END-IF.

       ADJUST-REORDER-QTY.

           MOVE INPUT-RECORD(2:7)
               TO WS-STOCK-KEY

           MOVE WS-STOCK-KEY
               TO STOCK-NUMBER

           READ STOCK-MASTER

           IF WS-STOCK-STATUS = "00"

               MOVE INPUT-RECORD(9:5)
                   TO REORDER-QTY

               REWRITE STOCK-RECORD

               IF WS-STOCK-STATUS = "00"
                   ADD 1 TO WS-SUCCESS-COUNT
                   DISPLAY "REORDER QUANTITY ADJUSTED: "
                       WS-STOCK-KEY
               ELSE
                   PERFORM WRITE-PROCESSING-ERROR
               END-IF

           ELSE
               PERFORM WRITE-PROCESSING-ERROR
           END-IF.

       ADJUST-PRICE.

           MOVE INPUT-RECORD(2:7)
               TO WS-STOCK-KEY

           MOVE WS-STOCK-KEY
               TO STOCK-NUMBER

           READ STOCK-MASTER

           IF WS-STOCK-STATUS = "00"

               MOVE INPUT-RECORD(9:6)
                   TO WS-PRICE-VALUE

               COMPUTE STOCK-PRICE =
                   WS-PRICE-VALUE / 100

               REWRITE STOCK-RECORD

               IF WS-STOCK-STATUS = "00"
                   ADD 1 TO WS-SUCCESS-COUNT
                   DISPLAY "PRICE ADJUSTED: "
                       WS-STOCK-KEY
               ELSE
                   PERFORM WRITE-PROCESSING-ERROR
               END-IF

           ELSE
               PERFORM WRITE-PROCESSING-ERROR
           END-IF.

       DELETE-SUPPLIER.

           MOVE INPUT-RECORD(2:4)
               TO WS-SUPPLIER-KEY

           MOVE WS-SUPPLIER-KEY
               TO SUPPLIER-KEY

           READ SUPPLIER-MASTER

           IF WS-SUPPLIER-STATUS = "00"

               MOVE "N" TO WS-SUPPLIER-USED

               MOVE WS-SUPPLIER-KEY
                   TO SUPPLIER-NUMBER

               START STOCK-MASTER
                   KEY IS EQUAL TO SUPPLIER-NUMBER
                   OF STOCK-RECORD

               IF WS-STOCK-STATUS = "00"

                   READ STOCK-MASTER NEXT RECORD

                   PERFORM UNTIL
                       WS-STOCK-STATUS NOT = "00"
                       OR SUPPLIER-NUMBER
                           OF STOCK-RECORD
                           NOT = WS-SUPPLIER-KEY

                       MOVE "Y" TO WS-SUPPLIER-USED

                       READ STOCK-MASTER NEXT RECORD

                   END-PERFORM

               END-IF

               IF WS-SUPPLIER-USED = "N"

                   DELETE SUPPLIER-MASTER RECORD

                   IF WS-SUPPLIER-STATUS = "00"
                       ADD 1 TO WS-SUCCESS-COUNT
                       DISPLAY "SUPPLIER DELETED: "
                           WS-SUPPLIER-KEY
                   ELSE
                       PERFORM WRITE-PROCESSING-ERROR
                   END-IF

               ELSE
                   PERFORM WRITE-PROCESSING-ERROR
               END-IF

           ELSE
               PERFORM WRITE-PROCESSING-ERROR
           END-IF.

       INSERT-SUPPLIER.

           MOVE INPUT-RECORD(2:4)
               TO WS-SUPPLIER-KEY

           MOVE WS-SUPPLIER-KEY
               TO SUPPLIER-KEY

           READ SUPPLIER-MASTER

           IF WS-SUPPLIER-STATUS = "23"

               MOVE WS-SUPPLIER-KEY
                   TO SUPPLIER-KEY

               MOVE INPUT-RECORD(6:20)
                   TO SUPPLIER-NAME

               MOVE INPUT-RECORD(26:35)
                   TO SUPPLIER-ADDRESS

               WRITE SUPPLIER-FILE-RECORD

               IF WS-SUPPLIER-STATUS = "00"
                   ADD 1 TO WS-SUCCESS-COUNT
                   DISPLAY "SUPPLIER INSERTED: "
                       WS-SUPPLIER-KEY
               ELSE
                   PERFORM WRITE-PROCESSING-ERROR
               END-IF

           ELSE
               PERFORM WRITE-PROCESSING-ERROR
           END-IF.

       WRITE-PROCESSING-ERROR.

           MOVE INPUT-RECORD TO ERROR-RECORD
           MOVE WS-INPUT-LENGTH TO WS-ERROR-LENGTH

           WRITE ERROR-RECORD

           ADD 1 TO WS-ERROR-COUNT

           DISPLAY "TRANSACTION REJECTED: "
               WS-TRANSACTION-TYPE.
