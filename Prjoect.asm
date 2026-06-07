.model small
.stack 100h

.data
    ; ---- LABELS / HEADINGS ----
    newline     db 0Ah, 0Dh, '$'       ; New line character
    separator   db "================================$"
    appTitle    db "===  UTILITY BILL GENERATOR  ===$"
    gasLabel    db "Enter Gas Units Consumed (1-9): $"
    elecLabel   db "Enter Electricity Units (1-9): $"
    
    ; ---- BILL DISPLAY LABELS ----
    gasRateMsg  db "Gas Rate  : Rs.10 per unit$"
    elecRateMsg db "Elec Rate : Rs.15 per unit (slab)$"
    gasBillMsg  db "Gas Bill  : Rs.$"
    elecBillMsg db "Elec Bill : Rs.$"
    taxMsg      db "Tax (10%) : Rs.$"
    totalMsg    db "TOTAL BILL: Rs.$"
    thankMsg    db "Thank you! Pay before due date.$"
    slabMsg     db "(Slab: 1-3 units @10, 4+ @15)$"
    validErr    db "Invalid! Enter digit 1-9 only.$"

    ; ---- STORED VALUES ----
    gasUnits    db 0        ; will store gas unit digit (number, not ASCII)
    elecUnits   db 0        ; will store electricity unit digit
    gasBill     db 0        ; gas bill amount
    elecBill    db 0        ; electricity bill amount
    totalBill   db 0        ; total = gas + electricity
    taxAmount   db 0        ; 10% tax

; ============================================================
.code

; ============================================================
; PROCEDURE: printNewLine
; PURPOSE  : Print a blank new line (concept from Code 6, 10)
; ============================================================
printNewLine proc
    push ax
    push dx
    mov ah, 09h
    mov dx, offset newline
    int 21h
    pop dx
    pop ax
    ret
printNewLine endp

; ============================================================
; PROCEDURE: printSeparator
; PURPOSE  : Print "===" separator line (concept from Code 11, 25)
; ============================================================
printSeparator proc
    push ax
    push dx
    mov ah, 09h
    mov dx, offset separator
    int 21h
    call printNewLine
    pop dx
    pop ax
    ret
printSeparator endp

; ============================================================
; PROCEDURE: printNumber
; PURPOSE  : Print a multi-digit number stored in bl
;            Divides by 10 repeatedly, pushes remainders on stack,
;            then pops and prints each digit (handles 0-255)
; ============================================================
printNumber proc
    push ax
    push bx
    push cx
    push dx

    mov al, bl          ; move number into al
    xor ah, ah          ; clear ah
    xor cx, cx          ; cx = digit counter

    ; --- Special case: if number is 0, just print '0' ---
    cmp al, 0
    jne extractDigits
    mov ah, 02h
    mov dl, '0'
    int 21h
    jmp doneprint

extractDigits:
    mov bl, 10
digitLoop:
    cmp al, 0
    je printDigits
    xor ah, ah
    div bl              ; al = quotient, ah = remainder
    push ax             ; save remainder (ah) on stack
    inc cx              ; count digits
    jmp digitLoop

printDigits:
    cmp cx, 0
    je doneprint
    pop ax              ; remainder is in ah
    mov dl, ah
    add dl, 48          ; convert to ASCII
    mov ah, 02h
    int 21h
    dec cx
    jmp printDigits

doneprint:
    pop dx
    pop cx
    pop bx
    pop ax
    ret
printNumber endp

; ============================================================
; PROCEDURE: validateInput
; PURPOSE  : Check input is digit 1-9 (Code 20-22: cmp + je/jge)
;            If invalid, print error and jump to end
;            Returns: al = digit value (number, not ASCII)
; ============================================================
validateInput proc
    ; al currently has ASCII character from int 21h
    cmp al, '1'          ; compare with '1' (Code 21: cmp + jl)
    jl  invalidInput     ; if less than '1', invalid
    cmp al, '9'          ; compare with '9' (Code 22: cmp + jge)
    jge validInput       ; if <= '9', valid (we check > '9' below)
    cmp al, '9'
    jle validInput

    invalidInput:
        call printNewLine
        mov ah, 09h
        mov dx, offset validErr
        int 21h
        call printNewLine
        jmp exitProgram   ; jump to end (Code 19: jmp concept)

    validInput:
        sub al, 48        ; convert ASCII to number (Code 9: sub bl,48)
        ret
validateInput endp

; ============================================================
; PROCEDURE: calcGasBill
; PURPOSE  : Gas rate = Rs. 10 per unit
;            Formula: gasUnits * 10
;            Uses mul (Code 52: imul concept) 
; ============================================================
calcGasBill proc
    push ax
    push bx
    mov al, gasUnits     ; load gas units
    mov bl, 10           ; rate = Rs.10 per unit
    mul bl               ; al = gasUnits * 10 (ax = product)
    mov gasBill, al      ; store result
    pop bx
    pop ax
    ret
calcGasBill endp

; ============================================================
; PROCEDURE: calcElecBill (SLAB SYSTEM)
; PURPOSE  : Slab 1: units 1-3  => Rs.10 per unit
;            Slab 2: units 4-9  => Rs.15 per unit
;            Uses cmp + jl (Code 21) for slab decision
; ============================================================
calcElecBill proc
    push ax
    push bx
    mov al, elecUnits    ; load electricity units
    cmp al, 4            ; compare with 4 (slab boundary)
    jl  slab1            ; if units < 4, use slab 1 rate

    slab2:               ; units >= 4, rate = 15
        mov bl, 15
        mul bl           ; al = units * 15
        mov elecBill, al
        jmp doneElec

    slab1:               ; units 1-3, rate = 10
        mov bl, 10
        mul bl           ; al = units * 10
        mov elecBill, al

    doneElec:
    pop bx
    pop ax
    ret
calcElecBill endp

; ============================================================
; PROCEDURE: calcTotal
; PURPOSE  : totalBill = gasBill + elecBill (Code 8,9: add)
;            taxAmount = totalBill / 10  (10% tax)
; ============================================================
calcTotal proc
    push ax
    push bx
    push dx

    ; total = gas + electricity
    mov al, gasBill
    add al, elecBill     ; (Code 8 concept: add bl, cl)
    mov totalBill, al

    ; tax = total / 10  (approx 10%)
    xor ah, ah           ; clear ah before div (prevents garbage in division)
    mov bl, 10
    div bl               ; al = quotient (tax), ah = remainder
    mov taxAmount, al

    ; add tax to total
    mov al, totalBill
    add al, taxAmount
    mov totalBill, al

    pop dx
    pop bx
    pop ax
    ret
calcTotal endp

; ============================================================
; PROCEDURE: printBillSummary
; PURPOSE  : Display complete formatted receipt
;            Uses ah=09h (Code 11,25) to print strings
;            Uses printNumber procedure to display values
; ============================================================
printBillSummary proc
    call printNewLine
    call printSeparator

    ; Print title
    mov ah, 09h
    mov dx, offset appTitle
    int 21h
    call printNewLine
    call printSeparator

    ; Print rates info
    mov ah, 09h
    mov dx, offset gasRateMsg
    int 21h
    call printNewLine

    mov ah, 09h
    mov dx, offset elecRateMsg
    int 21h
    call printNewLine

    mov ah, 09h
    mov dx, offset slabMsg
    int 21h
    call printNewLine
    call printSeparator

    ; ---- GAS BILL ----
    mov ah, 09h
    mov dx, offset gasBillMsg
    int 21h
    mov bl, gasBill      ; load gasBill into bl for printNumber
    call printNumber
    call printNewLine

    ; ---- ELECTRICITY BILL ----
    mov ah, 09h
    mov dx, offset elecBillMsg
    int 21h
    mov bl, elecBill
    call printNumber
    call printNewLine

    ; ---- TAX ----
    mov ah, 09h
    mov dx, offset taxMsg
    int 21h
    mov bl, taxAmount
    call printNumber
    call printNewLine
    call printSeparator

    ; ---- TOTAL ----
    mov ah, 09h
    mov dx, offset totalMsg
    int 21h
    mov bl, totalBill
    call printNumber
    call printNewLine
    call printSeparator

    ; ---- THANK YOU ----
    mov ah, 09h
    mov dx, offset thankMsg
    int 21h
    call printNewLine
    call printSeparator

    ret
printBillSummary endp

; ============================================================
; MAIN PROCEDURE
; ============================================================
main proc
    ; Setup data segment (Code 11, 20: mov ax,@data / mov ds,ax)
    mov ax, @data
    mov ds, ax

    ; ----- STEP 1: Show welcome / title -----
    call printNewLine
    call printSeparator
    mov ah, 09h
    mov dx, offset appTitle
    int 21h
    call printNewLine
    call printSeparator

    ; ----- STEP 2: Input Gas Units -----
    call printNewLine
    mov ah, 09h
    mov dx, offset gasLabel
    int 21h

    mov ah, 01h          ; read character (Code 3: mov ah,01h / int 21h)
    int 21h
    call validateInput   ; validate input (Code 20-22 concept)
    mov gasUnits, al     ; store gas units

    ; ----- STEP 3: Input Electricity Units -----
    call printNewLine
    mov ah, 09h
    mov dx, offset elecLabel
    int 21h

    mov ah, 01h          ; read character
    int 21h
    call validateInput
    mov elecUnits, al    ; store electricity units

    ; ----- STEP 4: Calculate Bills -----
    call calcGasBill     ; calculate gas bill
    call calcElecBill    ; calculate electricity bill (with slab)
    call calcTotal       ; calculate total + tax

    ; ----- STEP 5: Display Bill Summary -----
    call printBillSummary

    exitProgram:
    ; Exit program (Code 1: mov ah,4ch / int 21h)
    mov ah, 4ch
    int 21h

main endp
end main
; ============================================================
; END OF PROGRAM
; ============================================================
