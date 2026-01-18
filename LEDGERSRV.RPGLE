// Ledger Service Program
// File: LEDGERSRV.RPGLE

CTL-OPT NOMAIN OPTION(*SRCSTMT : *NODEBUGIO) DFTACTGRP(*NO) ACTGRP(*CALLER)
        ALWNULL(*USRCTL) AUT(*ALL) COMMIT(*CHG);

// Include prototypes and data structures
/COPY LEDGERPR

// Global variables if needed
DCL-S ErrorMessage VARCHAR(500);

// Procedure: ValidateJournalEntry
DCL-PROC ValidateJournalEntry EXPORT;
  DCL-PI *N IND;
    JournalEntryID LIKE(JournalEntries.JE_ID);
  END-PI;

  DCL-S TotalDebits PACKED(15:2);
  DCL-S TotalCredits PACKED(15:2);

  MONITOR;
    EXEC SQL
      SELECT SUM(CASE WHEN TYPE = 'D' THEN AMOUNT ELSE 0 END),
             SUM(CASE WHEN TYPE = 'C' THEN AMOUNT ELSE 0 END)
      INTO :TotalDebits, :TotalCredits
      FROM LEDGER_TRANSACTIONS
      WHERE JE_ID = :JournalEntryID;

    IF SQLCODE <> 0;
      ErrorMessage = 'SQL Error in ValidateJournalEntry: ' + %CHAR(SQLCODE);
      RETURN *OFF;
    ENDIF;

    RETURN (TotalDebits = TotalCredits);
  ON-ERROR;
    ErrorMessage = 'Unexpected error in ValidateJournalEntry';
    RETURN *OFF;
  ENDMON;
END-PROC;

// Procedure: PostTransaction
DCL-PROC PostTransaction EXPORT;
  DCL-PI *N IND;
    TransactionData LIKEDS(LedgerTransactions);
  END-PI;

  MONITOR;
    EXEC SQL COMMIT; // Start transaction if needed, but assuming autocommit off

    EXEC SQL
      INSERT INTO LEDGER_TRANSACTIONS
      VALUES (:TransactionData);

    IF SQLCODE = 0;
      EXEC SQL COMMIT;
      RETURN *ON;
    ELSE;
      EXEC SQL ROLLBACK;
      ErrorMessage = 'SQL Error in PostTransaction: ' + %CHAR(SQLCODE);
      RETURN *OFF;
    ENDIF;
  ON-ERROR;
    EXEC SQL ROLLBACK;
    ErrorMessage = 'Unexpected error in PostTransaction';
    RETURN *OFF;
  ENDMON;
END-PROC;

// Procedure: ClosePeriod
DCL-PROC ClosePeriod EXPORT;
  DCL-PI *N IND;
    PeriodID LIKE(Periods.PERIOD_ID);
  END-PI;

  MONITOR;
    // Assume check if all JEs are validated and posted
    EXEC SQL
      UPDATE PERIODS
      SET STATUS = 'CLOSED'
      WHERE PERIOD_ID = :PeriodID
        AND STATUS = 'OPEN'
        AND NOT EXISTS (
          SELECT 1 FROM JOURNAL_ENTRIES JE
          WHERE JE.PERIOD_ID = PERIODS.PERIOD_ID
            AND NOT EXISTS (
              SELECT 1 FROM LEDGER_TRANSACTIONS LT
              WHERE LT.JE_ID = JE.JE_ID
            )
        );

    IF SQLCODE = 0 AND SQLER3 > 0; // Rows updated
      EXEC SQL COMMIT;
      RETURN *ON;
    ELSE;
      EXEC SQL ROLLBACK;
      ErrorMessage = 'SQL Error or no rows updated in ClosePeriod: ' + %CHAR(SQLCODE);
      RETURN *OFF;
    ENDIF;
  ON-ERROR;
    EXEC SQL ROLLBACK;
    ErrorMessage = 'Unexpected error in ClosePeriod';
    RETURN *OFF;
  ENDMON;
END-PROC;

// Procedure: LogAudit
DCL-PROC LogAudit EXPORT;
  DCL-PI *N IND;
    AuditData LIKEDS(AuditTrails);
  END-PI;

  MONITOR;
    EXEC SQL
      INSERT INTO AUDIT_TRAILS
      VALUES (:AuditData);

    IF SQLCODE <> 0;
      ErrorMessage = 'SQL Error in LogAudit: ' + %CHAR(SQLCODE);
      RETURN *OFF;
    ENDIF;

    RETURN *ON;
  ON-ERROR;
    ErrorMessage = 'Unexpected error in LogAudit';
    RETURN *OFF;
  ENDMON;
END-PROC;