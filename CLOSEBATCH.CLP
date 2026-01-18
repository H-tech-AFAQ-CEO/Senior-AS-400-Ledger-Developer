PGM
/* CLOSEBATCH.CLP - Batch job to close accounting periods */
/* Calls ClosePeriod procedure from LEDGERSRV service program */

DCL VAR(&ERRORSW) TYPE(*LGL)
DCL VAR(&MSG) TYPE(*CHAR) LEN(100)
DCL VAR(&PERIODID) TYPE(*DEC) LEN(10 0) VALUE(1) /* Period to close */
DCL VAR(&RTN) TYPE(*LGL)

/* Set up job logging */
CHGJOB LOG(4 00 *SECLVL) LOGCLPGM(*YES)

/* Add library list - assume LEDGERLIB contains the programs */
ADDLIBLE LIB(LEDGERLIB)

/* Start commitment control for transaction integrity */
STRCMTCTL LCKLVL(*CHG) CMTSCOPE(*JOB)

/* Monitor for errors */
MONMSG MSGID(CPF0000) EXEC(GOTO CMDLBL(ERROR))

/* Log start of job */
SNDPGMMSG MSG('CLOSEBATCH: Starting batch closing of period') +
          TOUSR(*SYSOPR)

/* Call the ClosePeriod procedure */
CALLPRC PRC(ClosePeriod) SRVPGM(LEDGERSRV) PARM(&PERIODID) RTNVAL(&RTN)

/* Check return value */
IF COND(&RTN *EQ '1') THEN(DO)
    SNDPGMMSG MSG('CLOSEBATCH: Period closed successfully') +
              TOUSR(*SYSOPR)
ENDDO
ELSE CMD(DO)
    SNDPGMMSG MSG('CLOSEBATCH: Failed to close period - check job log') +
              TOUSR(*SYSOPR)
    GOTO CMDLBL(ERROR)
ENDDO

GOTO CMDLBL(END)

ERROR:
CHGVAR VAR(&ERRORSW) VALUE('1')
SNDPGMMSG MSGID(CPF9898) MSGF(QCPFMSG) +
          MSGDTA('CLOSEBATCH: Unexpected error occurred') TOUSR(*SYSOPR)

END:
/* End commitment control */
ENDCMTCTL

ENDPGM