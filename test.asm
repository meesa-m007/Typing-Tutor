.MODEL SMALL
.STACK 100H

.DATA
    ; ---------- Screen / Menu text ----------
    titleMsg       DB 'TYPE PRO - COAL EDITION',0DH,0AH
                DB '=================================',0DH,0AH,'$'

    menuMsg     DB 0DH,0AH,'Select Difficulty Level:',0DH,0AH
                DB '1. Easy   (Simple sentences)',0DH,0AH
                DB '2. Medium (Complex sentences)',0DH,0AH
                DB '3. Hard   (Random characters)',0DH,0AH
                DB 0DH,0AH,'Enter choice (1-3): $'

    invalidMsg  DB 0DH,0AH,'Invalid choice, defaulting to Easy.',0DH,0AH,'$'

    ; ---------- Practice snippets (must end with '$') ----------
    ; Easy
    sEasy1      DB 'The cat is on the mat.$'
    sEasy2      DB 'Time is money.$'
    sEasy3      DB 'Keep it simple.$'

    ; Medium
    sMed1       DB 'Persistence is the key to success.$'
    sMed2       DB 'Knowledge is power in this era.$'
    sMed3       DB 'Complexity demands patience.$'

    ; Hard (Randomized appearance)
    sHard1      DB 'DVSH OIJE AHHSSC VEFYUBX$'
    sHard2      DB 'QWERTYUIOP ASDFGH JKLZX C$'
    sHard3      DB 'TYPING PRACTICE IS GREAT NOW$'

    promptType  DB 0DH,0AH,0DH,0AH,'Now type it EXACTLY as shown, then press Enter:',0DH,0AH,'$'

    ; ---------- Buffered input ----------
    inputBuf    DB 51
                DB ?
                DB 51 DUP('$')

    ; ---------- Result labels ----------
    resultsHdr  DB 0DH,0AH,0DH,0AH,'------ PERFORMANCE SUMMARY ------',0DH,0AH,'$'
    charMsg     DB 'Characters Typed : $'
    corrMsg     DB 'Correct Chars    : $'
    errMsg      DB 'Errors           : $'
    accMsg      DB 'Accuracy         : $'
    pctSign     DB ' %',0DH,0AH,'$'
    timeMsg     DB 'Time Taken       : $'
    secSign     DB ' sec(s)',0DH,0AH,'$'
    wpmMsg      DB 'Speed            : $'
    wpmSign     DB ' WPM (approx)',0DH,0AH,'$'
    newline     DB 0DH,0AH,'$'

    againMsg    DB 0DH,0AH,'Try again? (Y/N): $'
    byeMsg      DB 0DH,0AH,0DH,0AH,'Thanks for playing!$'

    choice      DB ?
    startTicks  DW ?
    endTicks    DW ?
    elapsedSec  DW 0
    correctCnt  DW 0
    errorCnt    DW 0
    totalChars  DW 0
    accuracyPct DW 0
    wpmVal      DW 0
    numBuf      DB 7 DUP('$')

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

RESTART:
    MOV AH, 00H
    MOV AL, 03H
    INT 10H

    LEA DX, titleMsg
    MOV AH, 09H
    INT 21H

    LEA DX, menuMsg
    MOV AH, 09H
    INT 21H

    MOV AH, 01H
    INT 21H
    MOV choice, AL

    ; Reset counters
    MOV correctCnt, 0
    MOV errorCnt, 0
    MOV totalChars, 0

    ; Start Timer
    MOV AH, 00H
    INT 1AH
    MOV startTicks, DX

    LEA DX, promptType
    MOV AH, 09H
    INT 21H

    ; Select snippet based on choice (simplified to 1 snippet per level for now)
    CMP choice, '2'
    JE SHOW_MED
    CMP choice, '3'
    JE SHOW_HARD
    ; Default Easy
    LEA DX, sEasy1
    JMP DISPLAY_SNIP

SHOW_MED:
    LEA DX, sMed1
    JMP DISPLAY_SNIP
SHOW_HARD:
    LEA DX, sHard1

DISPLAY_SNIP:
    MOV AH, 09H
    INT 21H
    LEA DX, newline
    MOV AH, 09H
    INT 21H

    ; Buffered input
    LEA DX, inputBuf
    MOV AH, 0AH
    INT 21H

    ; Stop Timer
    MOV AH, 00H
    INT 1AH
    MOV endTicks, DX

    ; Calculate time
    MOV AX, endTicks
    SUB AX, startTicks
    MOV BX, 18
    XOR DX, DX
    DIV BX
    MOV elapsedSec, AX
    CMP elapsedSec, 0
    JNE TIME_OK
    MOV elapsedSec, 1
TIME_OK:

    ; Point SI to chosen string
    CMP choice, '2'
    JE POINT_MED
    CMP choice, '3'
    JE POINT_HARD
    LEA SI, sEasy1
    JMP DO_COMPARE
POINT_MED:
    LEA SI, sMed1
    JMP DO_COMPARE
POINT_HARD:
    LEA SI, sHard1

DO_COMPARE:
    LEA DI, inputBuf
    MOV CL, [DI+1]
    MOV CH, 0
    MOV totalChars, CX
    LEA DI, inputBuf+2

COMPARE_LOOP:
    CMP CX, 0
    JE COMPARE_DONE
    MOV AL, [SI]
    CMP AL, '$'
    JE EXTRA_CHAR
    MOV BL, [DI]
    CMP AL, BL
    JNE MISMATCH
    INC correctCnt
    JMP CONT_CMP
MISMATCH:
    INC errorCnt
    JMP CONT_CMP
EXTRA_CHAR:
    INC errorCnt
CONT_CMP:
    INC SI
    INC DI
    DEC CX
    JMP COMPARE_LOOP
COMPARE_DONE:

    ; Accuracy
    MOV AX, correctCnt
    MOV BX, 100
    MUL BX
    MOV BX, totalChars
    CMP BX, 0
    JNE ACC_DIV
    MOV BX, 1
ACC_DIV:
    DIV BX
    MOV accuracyPct, AX

    ; WPM
    MOV AX, totalChars
    MOV BX, 12
    MUL BX
    MOV BX, elapsedSec
    DIV BX
    MOV wpmVal, AX

    ; Print results
    LEA DX, resultsHdr
    MOV AH, 09H
    INT 21H

    ; --- Print Stats ---
    ; Characters Typed
    LEA DX, charMsg
    MOV AH, 09H
    INT 21H
    MOV AX, totalChars
    CALL NUM_TO_STR
    LEA DX, numBuf
    MOV AH, 09H
    INT 21H
    LEA DX, newline
    MOV AH, 09H
    INT 21H

    ; Correct Chars
    LEA DX, corrMsg
    MOV AH, 09H
    INT 21H
    MOV AX, correctCnt
    CALL NUM_TO_STR
    LEA DX, numBuf
    MOV AH, 09H
    INT 21H
    LEA DX, newline
    MOV AH, 09H
    INT 21H

    ; Errors
    LEA DX, errMsg
    MOV AH, 09H
    INT 21H
    MOV AX, errorCnt
    CALL NUM_TO_STR
    LEA DX, numBuf
    MOV AH, 09H
    INT 21H
    LEA DX, newline
    MOV AH, 09H
    INT 21H

    ; Accuracy
    LEA DX, accMsg
    MOV AH, 09H
    INT 21H
    MOV AX, accuracyPct
    CALL NUM_TO_STR
    LEA DX, numBuf
    MOV AH, 09H
    INT 21H
    LEA DX, pctSign
    MOV AH, 09H
    INT 21H
    LEA DX, newline
    MOV AH, 09H
    INT 21H

    ; Time Taken
    LEA DX, timeMsg
    MOV AH, 09H
    INT 21H
    MOV AX, elapsedSec
    CALL NUM_TO_STR
    LEA DX, numBuf
    MOV AH, 09H
    INT 21H
    LEA DX, secSign
    MOV AH, 09H
    INT 21H

    ; Speed (WPM)
    LEA DX, wpmMsg
    MOV AH, 09H
    INT 21H
    MOV AX, wpmVal
    CALL NUM_TO_STR
    LEA DX, numBuf
    MOV AH, 09H
    INT 21H
    LEA DX, wpmSign
    MOV AH, 09H
    INT 21H

    ; ---------- Ask to try again ----------
    LEA DX, againMsg
    MOV AH, 09H
    INT 21H
    MOV AH, 01H
    INT 21H
    CMP AL, 'Y'
    JE DO_RESTART
    CMP AL, 'y'
    JE DO_RESTART
    JMP PROG_EXIT

DO_RESTART:
    JMP RESTART

PROG_EXIT:
    ; ---------- Exit ----------
    LEA DX, byeMsg
    MOV AH, 09H
    INT 21H

    MOV AH, 4CH
    INT 21H
MAIN ENDP

; ============================================================
;  NUM_TO_STR: converts an unsigned word value in AX into a
;  '$'-terminated decimal ASCII string stored in numBuf.
;  Demonstrates arithmetic (DIV/MOD) + string/memory manipulation.
; ============================================================
NUM_TO_STR PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH DI

    LEA DI, numBuf
    MOV CX, 0
    MOV BX, 10

    CMP AX, 0
    JNE CONVERT_LOOP
    MOV BYTE PTR [DI], '0'
    INC DI
    JMP CONVERT_DONE

CONVERT_LOOP:
    CMP AX, 0
    JE PRINT_DIGITS
    XOR DX, DX
    DIV BX              ; AX = AX/10, DX = remainder (digit)
    PUSH DX
    INC CX
    JMP CONVERT_LOOP

PRINT_DIGITS:
    CMP CX, 0
    JE CONVERT_DONE
    POP DX
    ADD DL, '0'
    MOV [DI], DL
    INC DI
    DEC CX
    JMP PRINT_DIGITS

CONVERT_DONE:
    MOV BYTE PTR [DI], '$'

    POP DI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
NUM_TO_STR ENDP
END MAIN