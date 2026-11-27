
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SORT-TRANSACTIONS.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.

           SELECT INPUT-FILE
               ASSIGN TO "test-data/TRANSACTIONS.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-INPUT-STATUS.

           SELECT SORTED-FILE
               ASSIGN TO "output/SORTED-TRANSACTIONS.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-OUTPUT-STATUS.

           SELECT ERROR-FILE
               ASSIGN TO "output/ERROR-FILE.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-ERROR-STATUS.

           SELECT SORT-WORK
               ASSIGN TO "SORT-WORK".

       DATA DIVISION.
       FILE SECTION.

       FD INPUT-FILE
           RECORD IS VARYING IN SIZE
           FROM 1 TO 60 CHARACTERS
           DEPENDING ON WS-INPUT-LENGTH.
       01 INPUT-RECORD PIC X(60).

       SD SORT-WORK.
       01 SORT-RECORD.
          05 SORT-TYPE PIC X.
          05 SORT-STOCK-NUMBER PIC X(7).
          05 SORT-ORIGINAL-LENGTH PIC 99.
          05 SORT-DATA PIC X(60).

       FD SORTED-FILE
           RECORD IS VARYING IN SIZE
           FROM 1 TO 60 CHARACTERS
           DEPENDING ON WS-OUTPUT-LENGTH.
       01 OUTPUT-RECORD PIC X(60).

       FD ERROR-FILE
           RECORD IS VARYING IN SIZE
           FROM 1 TO 60 CHARACTERS
           DEPENDING ON WS-ERROR-LENGTH.
       01 ERROR-RECORD PIC X(60).

       WORKING-STORAGE SECTION.

       01 WS-INPUT-STATUS PIC XX.
       01 WS-OUTPUT-STATUS PIC XX.
       01 WS-ERROR-STATUS PIC XX.

       01 WS-INPUT-LENGTH PIC 99.
       01 WS-OUTPUT-LENGTH PIC 99.
       01 WS-ERROR-LENGTH PIC 99.

       01 WS-RECORD-COUNT PIC 9(3) VALUE ZERO.
       01 WS-OUTPUT-COUNT PIC 9(3) VALUE ZERO.
       01 WS-ERROR-COUNT PIC 9(3) VALUE ZERO.

       01 WS-TRANSACTION-TYPE PIC X.
       01 WS-EXPECTED-LENGTH PIC 99.
       01 WS-VALID-RECORD PIC X VALUE "N".

       01 WS-STOCK-NUMBER PIC X(7).
       01 WS-CHECKDIGIT-RESULT PIC X.
       01 WS-SUPPLIER-NUMBER PIC X(4).

       PROCEDURE DIVISION.

           DISPLAY "NEWTRONICS TRANSACTION VALIDATION"
           DISPLAY "--------------------------------"

           OPEN INPUT INPUT-FILE

           IF WS-INPUT-STATUS NOT = "00"
               DISPLAY "INPUT OPEN ERROR: "
                   WS-INPUT-STATUS
               STOP RUN
           END-IF

           OPEN OUTPUT ERROR-FILE

           IF WS-ERROR-STATUS NOT = "00"
               DISPLAY "ERROR FILE OPEN ERROR: "
                   WS-ERROR-STATUS
               CLOSE INPUT-FILE
               STOP RUN
           END-IF

           SORT SORT-WORK
               ON ASCENDING KEY SORT-TYPE
                               SORT-STOCK-NUMBER
               INPUT PROCEDURE READ-TRANSACTIONS
               OUTPUT PROCEDURE WRITE-TRANSACTIONS

           CLOSE INPUT-FILE
           CLOSE ERROR-FILE

           DISPLAY "--------------------------------"
           DISPLAY "TOTAL INPUT RECORDS: "
               WS-RECORD-COUNT
           DISPLAY "VALID OUTPUT RECORDS: "
               WS-OUTPUT-COUNT
           DISPLAY "INVALID ERROR RECORDS: "
               WS-ERROR-COUNT
           DISPLAY "VALIDATION AND SORTING COMPLETED"

           STOP RUN.

       READ-TRANSACTIONS.

           PERFORM UNTIL WS-INPUT-STATUS = "10"

               READ INPUT-FILE
                   AT END
                       CONTINUE
                   NOT AT END
                       PERFORM VALIDATE-TRANSACTION
               END-READ

           END-PERFORM.

       VALIDATE-TRANSACTION.

           ADD 1 TO WS-RECORD-COUNT

           MOVE "N" TO WS-VALID-RECORD
           MOVE ZERO TO WS-EXPECTED-LENGTH
           MOVE SPACES TO WS-STOCK-NUMBER
           MOVE SPACES TO WS-SUPPLIER-NUMBER

           IF WS-INPUT-LENGTH >= 1

               MOVE INPUT-RECORD(1:1)
                   TO WS-TRANSACTION-TYPE

               IF WS-TRANSACTION-TYPE IS NUMERIC
                   AND WS-TRANSACTION-TYPE >= "1"
                   AND WS-TRANSACTION-TYPE <= "7"

                   PERFORM CHECK-RECORD-LENGTH

               END-IF

           END-IF

           IF WS-VALID-RECORD = "Y"
               PERFORM RELEASE-VALID-RECORD
           ELSE
               PERFORM WRITE-ERROR-RECORD
           END-IF.

       CHECK-RECORD-LENGTH.

           EVALUATE WS-TRANSACTION-TYPE
               WHEN "1"
                   MOVE 8 TO WS-EXPECTED-LENGTH
               WHEN "2"
                   MOVE 31 TO WS-EXPECTED-LENGTH
               WHEN "3"
                   MOVE 11 TO WS-EXPECTED-LENGTH
               WHEN "4"
                   MOVE 13 TO WS-EXPECTED-LENGTH
               WHEN "5"
                   MOVE 14 TO WS-EXPECTED-LENGTH
               WHEN "6"
                   MOVE 5 TO WS-EXPECTED-LENGTH
               WHEN "7"
                   MOVE 60 TO WS-EXPECTED-LENGTH
           END-EVALUATE

           IF WS-INPUT-LENGTH = WS-EXPECTED-LENGTH

               MOVE "Y" TO WS-VALID-RECORD

               IF WS-TRANSACTION-TYPE >= "1"
                   AND WS-TRANSACTION-TYPE <= "5"

                   PERFORM VALIDATE-STOCK-NUMBER

               END-IF

               IF WS-VALID-RECORD = "Y"
                   PERFORM VALIDATE-SUPPLIER-NUMBER
               END-IF

               IF WS-VALID-RECORD = "Y"
                   PERFORM VALIDATE-NUMERIC-FIELDS
               END-IF

           END-IF.

       VALIDATE-STOCK-NUMBER.

           MOVE INPUT-RECORD(2:7)
               TO WS-STOCK-NUMBER

           MOVE "N" TO WS-CHECKDIGIT-RESULT

           IF WS-STOCK-NUMBER IS NUMERIC

               CALL "CHECKDIGIT" USING
                   WS-STOCK-NUMBER
                   WS-CHECKDIGIT-RESULT

               IF WS-CHECKDIGIT-RESULT NOT = "Y"
                   MOVE "N" TO WS-VALID-RECORD
               END-IF

           ELSE
               MOVE "N" TO WS-VALID-RECORD
           END-IF.

       VALIDATE-SUPPLIER-NUMBER.

           EVALUATE WS-TRANSACTION-TYPE

               WHEN "2"
                   MOVE INPUT-RECORD(28:4)
                       TO WS-SUPPLIER-NUMBER

               WHEN "6"
                   MOVE INPUT-RECORD(2:4)
                       TO WS-SUPPLIER-NUMBER

               WHEN "7"
                   MOVE INPUT-RECORD(2:4)
                       TO WS-SUPPLIER-NUMBER

               WHEN OTHER
                   CONTINUE

           END-EVALUATE

           IF WS-TRANSACTION-TYPE = "2"
               OR WS-TRANSACTION-TYPE = "6"
               OR WS-TRANSACTION-TYPE = "7"

               IF WS-SUPPLIER-NUMBER = SPACES
                   MOVE "N" TO WS-VALID-RECORD
               END-IF

           END-IF.

       VALIDATE-NUMERIC-FIELDS.

           EVALUATE WS-TRANSACTION-TYPE

               WHEN "2"

                   IF INPUT-RECORD(9:5) IS NOT NUMERIC
                       MOVE "N" TO WS-VALID-RECORD
                   END-IF

                   IF WS-VALID-RECORD = "Y"
                       IF INPUT-RECORD(14:6)
                           IS NOT NUMERIC
                           MOVE "N" TO WS-VALID-RECORD
                       END-IF
                   END-IF

                   IF WS-VALID-RECORD = "Y"
                       IF INPUT-RECORD(20:3)
                           IS NOT NUMERIC
                           MOVE "N" TO WS-VALID-RECORD
                       END-IF
                   END-IF

                   IF WS-VALID-RECORD = "Y"
                       IF INPUT-RECORD(23:5)
                           IS NOT NUMERIC
                           MOVE "N" TO WS-VALID-RECORD
                       END-IF
                   END-IF

                   IF WS-VALID-RECORD = "Y"
                       IF INPUT-RECORD(9:5) NOT = "00000"
                           MOVE "N" TO WS-VALID-RECORD
                       END-IF
                   END-IF

                   IF WS-VALID-RECORD = "Y"
                       IF INPUT-RECORD(14:6)
                           NOT = "000000"
                           MOVE "N" TO WS-VALID-RECORD
                       END-IF
                   END-IF

                   IF WS-VALID-RECORD = "Y"
                       IF INPUT-RECORD(20:3) NOT = "000"
                           MOVE "N" TO WS-VALID-RECORD
                       END-IF
                   END-IF

                   IF WS-VALID-RECORD = "Y"
                       IF INPUT-RECORD(23:5) NOT = "00000"
                           MOVE "N" TO WS-VALID-RECORD
                       END-IF
                   END-IF

               WHEN "3"

                   IF INPUT-RECORD(9:3) IS NOT NUMERIC
                       MOVE "N" TO WS-VALID-RECORD
                   END-IF

               WHEN "4"

                   IF INPUT-RECORD(9:5) IS NOT NUMERIC
                       MOVE "N" TO WS-VALID-RECORD
                   END-IF

               WHEN "5"

                   IF INPUT-RECORD(9:6) IS NOT NUMERIC
                       MOVE "N" TO WS-VALID-RECORD
                   END-IF

           END-EVALUATE.

       RELEASE-VALID-RECORD.

           MOVE SPACES TO SORT-RECORD

           MOVE WS-TRANSACTION-TYPE TO SORT-TYPE

           MOVE WS-INPUT-LENGTH
               TO SORT-ORIGINAL-LENGTH

           MOVE INPUT-RECORD TO SORT-DATA

           MOVE SPACES TO SORT-STOCK-NUMBER

           IF WS-TRANSACTION-TYPE >= "1"
               AND WS-TRANSACTION-TYPE <= "5"

               MOVE WS-STOCK-NUMBER
                   TO SORT-STOCK-NUMBER

           END-IF

           RELEASE SORT-RECORD.

       WRITE-ERROR-RECORD.

           MOVE INPUT-RECORD TO ERROR-RECORD

           IF WS-INPUT-LENGTH = ZERO
               MOVE 1 TO WS-ERROR-LENGTH
               MOVE SPACE TO ERROR-RECORD
           ELSE
               MOVE WS-INPUT-LENGTH TO WS-ERROR-LENGTH
           END-IF

           WRITE ERROR-RECORD

           ADD 1 TO WS-ERROR-COUNT.

       WRITE-TRANSACTIONS.

           OPEN OUTPUT SORTED-FILE

           IF WS-OUTPUT-STATUS NOT = "00"
               DISPLAY "OUTPUT OPEN ERROR: "
                   WS-OUTPUT-STATUS
               EXIT PARAGRAPH
           END-IF

           PERFORM FOREVER

               RETURN SORT-WORK
                   AT END
                       EXIT PERFORM
                   NOT AT END

                       MOVE SORT-DATA TO OUTPUT-RECORD

                       MOVE SORT-ORIGINAL-LENGTH
                           TO WS-OUTPUT-LENGTH

                       WRITE OUTPUT-RECORD

                       ADD 1 TO WS-OUTPUT-COUNT

               END-RETURN

           END-PERFORM

           CLOSE SORTED-FILE.
