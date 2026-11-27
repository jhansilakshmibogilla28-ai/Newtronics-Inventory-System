
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHECKDIGIT.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

       01 WS-SUM          PIC 9(4) VALUE ZERO.
       01 WS-REMAINDER    PIC 9(2) VALUE ZERO.
       01 WS-CHECK-DIGIT  PIC 99 VALUE ZERO.
       01 WS-INPUT-DIGIT  PIC 9 VALUE ZERO.
       01 WS-INDEX        PIC 9 VALUE ZERO.
       01 WS-DIGIT        PIC 9 VALUE ZERO.

       LINKAGE SECTION.

       01 LK-STOCK-NUMBER PIC X(7).
       01 LK-VALID-FLAG   PIC X.

       PROCEDURE DIVISION USING
           LK-STOCK-NUMBER
           LK-VALID-FLAG.

           MOVE "N" TO LK-VALID-FLAG
           MOVE ZERO TO WS-SUM

           IF LK-STOCK-NUMBER IS NOT NUMERIC
               GOBACK
           END-IF

           PERFORM VARYING WS-INDEX FROM 1 BY 1
               UNTIL WS-INDEX > 6

               COMPUTE WS-DIGIT =
                   FUNCTION NUMVAL(
                       LK-STOCK-NUMBER(WS-INDEX:1))

               COMPUTE WS-SUM =
                   WS-SUM + WS-DIGIT * (8 - WS-INDEX)

           END-PERFORM

           COMPUTE WS-REMAINDER =
               FUNCTION MOD(WS-SUM, 11)

           COMPUTE WS-CHECK-DIGIT =
               11 - WS-REMAINDER

           IF WS-CHECK-DIGIT > 9
               GOBACK
           END-IF

           MOVE LK-STOCK-NUMBER(7:1)
               TO WS-INPUT-DIGIT

           IF WS-INPUT-DIGIT = WS-CHECK-DIGIT
               MOVE "Y" TO LK-VALID-FLAG
           END-IF

           GOBACK.
