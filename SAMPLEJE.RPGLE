// Sample Program to Create and Validate Journal Entry
// File: SAMPLEJE.RPGLE

CTL-OPT OPTION(*SRCSTMT : *NODEBUGIO) DFTACTGRP(*NO) ACTGRP(*CALLER)
        ALWNULL(*USRCTL) AUT(*ALL);

// Include prototypes and data structures
/COPY LEDGERPR

// Main procedure
DCL-PROC Main;
  DCL-S JE_ID LIKE(JournalEntries.JE_ID) INZ(1001); // Sample JE ID
  DCL-S PeriodID LIKE(Periods.PERIOD_ID) INZ(1); // Sample Period
  DCL-S JE_Date DATE INZ(D'2023-10-01');
  DCL-S Description VARCHAR(100) INZ('Sample Journal Entry');

  DCL-DS Transaction1 LIKEDS(LedgerTransactions);
  DCL-DS Transaction2 LIKEDS(LedgerTransactions);

  MONITOR;
    // Insert Journal Entry
    EXEC SQL
      INSERT INTO JOURNAL_ENTRIES (JE_ID, PERIOD_ID, JE_DATE, DESCRIPTION)
      VALUES (:JE_ID, :PeriodID, :JE_Date, :Description);

    IF SQLCODE <> 0;
      DSPly 'Error inserting Journal Entry: ' + %CHAR(SQLCODE);
      RETURN;
    ENDIF;

    // Prepare transactions
    Transaction1.JE_ID = JE_ID;
    Transaction1.ACCOUNT_ID = '1000'; // Debit account
    Transaction1.TYPE = 'D';
    Transaction1.AMOUNT = 500.00;

    Transaction2.JE_ID = JE_ID;
    Transaction2.ACCOUNT_ID = '2000'; // Credit account
    Transaction2.TYPE = 'C';
    Transaction2.AMOUNT = 500.00;

    // Insert transactions
    EXEC SQL
      INSERT INTO LEDGER_TRANSACTIONS
      VALUES (:Transaction1);

    IF SQLCODE <> 0;
      DSPly 'Error inserting Transaction1: ' + %CHAR(SQLCODE);
      RETURN;
    ENDIF;

    EXEC SQL
      INSERT INTO LEDGER_TRANSACTIONS
      VALUES (:Transaction2);

    IF SQLCODE <> 0;
      DSPly 'Error inserting Transaction2: ' + %CHAR(SQLCODE);
      RETURN;
    ENDIF;

    // Validate Journal Entry
    IF ValidateJournalEntry(JE_ID);
      DSPly 'Journal Entry validated successfully.';
    ELSE;
      DSPly 'Journal Entry validation failed.';
    ENDIF;

  ON-ERROR;
    DSPly 'Unexpected error in SAMPLEJE.';
  ENDMON;
END-PROC;