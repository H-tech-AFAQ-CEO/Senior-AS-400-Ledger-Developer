# World Ledger Application

## Overview

The World Ledger application is a comprehensive accounting ledger system built on the IBM i (AS/400) platform. It provides functionality for managing journal entries, posting transactions, closing accounting periods, and maintaining audit trails. The system ensures data integrity through commitment control and validation rules.

The application consists of RPGLE programs for business logic, CL batch jobs for automated processing, and SQL-based database operations. It follows modular design with a service program architecture for reusability.

## Database Schema

The database schema includes the following tables, designed for relational integrity and performance on IBM i.

### Tables

#### CHART_OF_ACCOUNTS
Stores chart of accounts information.

**DDL:**
```sql
CREATE TABLE CHART_OF_ACCOUNTS (
    ACCOUNT_ID VARCHAR(10) PRIMARY KEY,
    ACCOUNT_NAME VARCHAR(50) NOT NULL,
    ACCOUNT_TYPE VARCHAR(20)
);
```

#### PERIODS
Manages accounting periods.

**DDL:**
```sql
CREATE TABLE PERIODS (
    PERIOD_ID DECIMAL(10,0) PRIMARY KEY,
    PERIOD_START DATE,
    PERIOD_END DATE,
    STATUS VARCHAR(10) DEFAULT 'OPEN'
);
```

#### JOURNAL_ENTRIES
Holds journal entry headers.

**DDL:**
```sql
CREATE TABLE JOURNAL_ENTRIES (
    JE_ID DECIMAL(10,0) PRIMARY KEY,
    PERIOD_ID DECIMAL(10,0) REFERENCES PERIODS(PERIOD_ID),
    JE_DATE DATE NOT NULL,
    DESCRIPTION VARCHAR(100)
);
```

#### LEDGER_TRANSACTIONS
Stores individual transaction lines linked to journal entries.

**DDL:**
```sql
CREATE TABLE LEDGER_TRANSACTIONS (
    JE_ID DECIMAL(10,0) REFERENCES JOURNAL_ENTRIES(JE_ID),
    ACCOUNT_ID VARCHAR(10) REFERENCES CHART_OF_ACCOUNTS(ACCOUNT_ID),
    TYPE CHAR(1) CHECK (TYPE IN ('D', 'C')),
    AMOUNT DECIMAL(15,2) NOT NULL,
    PRIMARY KEY (JE_ID, ACCOUNT_ID, TYPE)
);
```

#### AUDIT_TRAILS
Logs audit information for compliance and tracking.

**DDL:**
```sql
CREATE TABLE AUDIT_TRAILS (
    AUDIT_ID DECIMAL(10,0) PRIMARY KEY,
    ACTION VARCHAR(50),
    USER_ID VARCHAR(10),
    TIMESTAMP TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    DETAILS VARCHAR(500)
);
```

## RPG Service Programs and Sample Programs

### LEDGERSRV.RPGLE (Service Program)
This is the core service program containing reusable business logic procedures. It uses embedded SQL for database operations and includes error handling with MONITOR blocks.

- **ValidateJournalEntry**: Validates a journal entry by ensuring total debits equal total credits.
- **PostTransaction**: Inserts a transaction record with commitment control for atomicity.
- **ClosePeriod**: Closes an accounting period after verifying all journal entries are posted.
- **LogAudit**: Inserts an audit trail entry for tracking changes.

### LEDGERPR.RPGLE (Prototypes and Data Structures)
This file contains external data structure templates (EXTNAME) for database tables and procedure prototypes for the service program. It serves as a header file included in other programs.

### SAMPLEJE.RPGLE
A sample program demonstrating the creation of a journal entry and its validation. It inserts a JE header and associated transactions, then calls the validation procedure.

### SAMPLEPOST.RPGLE
A sample program showing transaction posting and period closing. It posts individual transactions using the service program and attempts to close the period.

## CL Batch Jobs

### POSTBATCH.CLP
This batch job automates the posting of pending journal entries. It sets up commitment control, calls the SAMPLEPOST program, and logs success or failure messages to the system operator.

Key features:
- Uses STRCMTCTL for transaction integrity.
- Monitors for errors and sends program messages.
- Assumes library LEDGERLIB contains the compiled programs.

### CLOSEBATCH.CLP
This batch job handles the closing of accounting periods. It calls the ClosePeriod procedure directly from the service program and reports the outcome.

Key features:
- Uses CALLPRC to invoke the service program procedure.
- Includes commitment control and error monitoring.
- Accepts a period ID parameter (default 1).

## Unit Test Approach Summary

Unit testing is implemented using the RPGUnit framework, which is the standard for RPG testing on IBM i. Tests focus on individual procedures in the service program.

- **Procedure Testing**: Each exported procedure (ValidateJournalEntry, PostTransaction, etc.) has corresponding test cases.
- **Mocking**: Database interactions are mocked using test data to isolate logic.
- **Coverage**: Aim for high code coverage, including error paths.
- **Integration Tests**: End-to-end tests validate workflows like JE creation to period close.
- **Execution**: Tests are run via CRTTSTPGM and executed in batch or interactively.

## Usage Guides

### Setup
1. **Create Library**: Use CRTLIB LIB(LEDGERLIB) to create the application library.
2. **Compile Programs**:
   - RPGLE programs: CRTBNDRPG PGM(LEDGERLIB/program) SRCFILE(sourcefile)
   - CL programs: CRTCLPGM PGM(LEDGERLIB/program) SRCFILE(sourcefile)
   - Service program: CRTSRVPGM SRVPGM(LEDGERLIB/LEDGERSRV) EXPORT(*ALL)
3. **Create Database**: Execute the DDL statements in an SQL session (STRSQL or RUNSQLSTM).
4. **Authorities**: Grant *USE authority to users on programs and *CHANGE on tables.
5. **Commitment Control**: Ensure journaling is set up for tables if using commitment control.

### Execution
- **Interactive Testing**: Run SAMPLEJE or SAMPLEPOST directly from command line.
- **Batch Processing**:
  - Submit POSTBATCH: SBMJOB CMD(CALL LEDGERLIB/POSTBATCH)
  - Submit CLOSEBATCH: SBMJOB CMD(CALL LEDGERLIB/CLOSEBATCH)
- **Monitoring**: Check job logs with DSPJOBLOG or system messages.

### Maintenance
- **Code Updates**: Modify source files, recompile, and test in a development environment.
- **Database Changes**: Use ALTER TABLE for schema modifications, update EXTNAME references.
- **Backup**: Regularly back up library and data.
- **Troubleshooting**: Use DSPMSG for error messages, debug with STRDBG for RPG programs.
- **Version Control**: Maintain source in a version control system like Git.