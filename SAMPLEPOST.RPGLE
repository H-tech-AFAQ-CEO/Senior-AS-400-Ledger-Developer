// Sample Program to Post Transactions and Close Period
// File: SAMPLEPOST.RPGLE

CTL-OPT OPTION(*SRCSTMT : *NODEBUGIO) DFTACTGRP(*NO) ACTGRP(*CALLER)
        ALWNULL(*USRCTL) AUT(*ALL);

// Include prototypes and data structures
/COPY LEDGERPR

// Main procedure
DCL-PROC Main;
  DCL-S PeriodID LIKE(Periods.PERIOD_ID) INZ(1); // Sample Period

  DCL-DS Transaction1 LIKEDS(LedgerTransactions);
  DCL-DS Transaction2 LIKEDS(LedgerTransactions);

  MONITOR;
    // Prepare transactions
    Transaction1.JE_ID = 1001; // Assume from previous
    Transaction1.ACCOUNT_ID = '1000';
    Transaction1.TYPE = 'D';
    Transaction1.AMOUNT = 500.00;

    Transaction2.JE_ID = 1001;
    Transaction2.ACCOUNT_ID = '2000';
    Transaction2.TYPE = 'C';
    Transaction2.AMOUNT = 500.00;

    // Post transactions
    IF PostTransaction(Transaction1);
      DSPly 'Transaction1 posted successfully.';
    ELSE;
      DSPly 'Failed to post Transaction1.';
      RETURN;
    ENDIF;

    IF PostTransaction(Transaction2);
      DSPly 'Transaction2 posted successfully.';
    ELSE;
      DSPly 'Failed to post Transaction2.';
      RETURN;
    ENDIF;

    // Close Period
    IF ClosePeriod(PeriodID);
      DSPly 'Period closed successfully.';
    ELSE;
      DSPly 'Failed to close period.';
    ENDIF;

  ON-ERROR;
    DSPly 'Unexpected error in SAMPLEPOST.';
  ENDMON;
END-PROC;