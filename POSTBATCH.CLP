PGM
/* POSTBATCH.CLP - Batch job to post pending journal entries */
/* Calls SAMPLEPOST.RPGLE to perform posting */

DCL VAR(&ERRORSW) TYPE(*LGL)
DCL VAR(&MSG) TYPE(*CHAR) LEN(100)

/* Set up job logging */
CHGJOB LOG(4 00 *SECLVL) LOGCLPGM(*YES)

/* Add library list - assume LEDGERLIB contains the programs */
ADDLIBLE LIB(LEDGERLIB)

/* Start commitment control for transaction integrity */
STRCMTCTL LCKLVL(*CHG) CMTSCOPE(*JOB)

/* Monitor for errors */
MONMSG MSGID(CPF0000) EXEC(GOTO CMDLBL(ERROR))

/* Log start of job */
SNDPGMMSG MSG('POSTBATCH: Starting batch posting of journal entries') +
          TOUSR(*SYSOPR)

/* Call the RPG program to post transactions */
CALL PGM(SAMPLEPOST)

/* Check for errors */
IF COND(%SWITCH(XXXXXX00)) THEN(DO)
    SNDPGMMSG MSG('POSTBATCH: Posting completed successfully') +
              TOUSR(*SYSOPR)
ENDDO
ELSE CMD(DO)
    SNDPGMMSG MSG('POSTBATCH: Posting failed - check job log') +
              TOUSR(*SYSOPR)
    GOTO CMDLBL(ERROR)
ENDDO

GOTO CMDLBL(END)

ERROR:
CHGVAR VAR(&ERRORSW) VALUE('1')
SNDPGMMSG MSGID(CPF9898) MSGF(QCPFMSG) +
          MSGDTA('POSTBATCH: Unexpected error occurred') TOUSR(*SYSOPR)

END:
/* End commitment control */
ENDCMTCTL

ENDPGM