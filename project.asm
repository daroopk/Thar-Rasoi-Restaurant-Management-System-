.MODEL SMALL
.STACK 1000H

;------------------------------------------------
;               MACROS
;------------------------------------------------

SHOW MACRO STR
    LEA DX, STR
    MOV AH, 09H
    INT 21H
ENDM

SHOW_CHAR MACRO CHAR
    MOV DL, CHAR
    MOV AH, 02H
    INT 21H
ENDM

;------------------------------------------------
;                  DATA SEGMENT
;------------------------------------------------
.DATA
; --- MOVED TO TOP TO FIX ERROR 471/501 ---
T2  DB 10,13,10,13,'** Thank you for visiting Thar Rasoi! May the flavours of Thar stay with you **$'

; --- File Variables ---
FNAME       DB 'BILL.TXT', 0    
HANDLE      DW ?                
BILL_MSG    DB 13, 10, 'Total Bill Amount: ' 
BILL_MSG_L  EQU $-BILL_MSG      

; --- CALCULATIONS ---
GRAND_TOTAL DW 0    ; Stores sum of all items
TEMP_PRICE  DB 0    ; Stores price of current item

; --- DIGITS ---
DIGIT_H     DB '0'              
DIGIT_T     DB '0'              
DIGIT_U     DB '0'              

; --- LOGO (Aligned 'i') ---
LOGO1 DB 10,13,'   _______ _                      _____                  _ $'
LOGO2 DB 10,13,'  |__   __| |                    |  __ \                (_)$'
LOGO3 DB 10,13,'     | |  | |__   __ _ _ __      | |__) | __ _ ___  ___  _ $'
LOGO4 DB 10,13,'     | |  |  _ \ / _` | "__|     |  _  / / _` / __|/ _ \| |$'
LOGO5 DB 10,13,'     | |  | | | | (_| | |        | | \ \| (_| \__ \ (_) | |$'
LOGO6 DB 10,13,'     |_|  |_| |_|\__,_|_|        |_|  \_\\__,_|___/\___/|_|$'

M1_TAG DB 10,13,10,13,'              **** Welcome to Our Thar Rasoi ****$'
M2     DB 10,13,10,13,'Enter your Choice: $'

; --- MENUS ---
M3  DB 10,13,'      ** 1.Breakfast Menu                    **$'
M4  DB 10,13,'      ** 2.Lunch Menu                        **$'
M5  DB 10,13,'      ** 3.Dinner Menu                       **$'

M8  DB 10,13,10,13,'*** Choice your food from the menu ***$'

;BREAKFAST
M9  DB 10,13,'  ** 1.Aloo Paratha                      60/-                 **$' 
M10 DB 10,13,'  ** 2.Lachha Paratha                    50/-                 **$'
M11 DB 10,13,'  ** 3.Paneer Paratha                    80/-                 **$'
M12 DB 10,13,'  ** 4.Vegetable Sandwich                50/-                 **$'
M13 DB 10,13,'  ** 5.Moong Dal Chilla                  50/-                 **$'
M14 DB 10,13,'  ** 6.Halwa Puri                        60/-                 **$'
M15 DB 10,13,'  ** 7.Lassi                             50/-                 **$'
M16 DB 10,13,'  ** 8.Chai                              50/-                 **$'
M17 DB 10,13,'  ** 9.Coffee                            60/-                 **$'

;LUNCH
M25 DB 10,13,'  ** 1.Roti                              20/-                 **$'
M26 DB 10,13,'  ** 2.Naan                              30/-                 **$'
M27 DB 10,13,'  ** 3.Bajra Roti                        40/-                 **$'
M28 DB 10,13,'  ** 4.Singhre sabzi                     40/-                 **$'
M29 DB 10,13,'  ** 5.Chibher Sabzi                     30/-                 **$'
M30 DB 10,13,'  ** 6.Mix Sabzi                         40/-                 **$'
M31 DB 10,13,'  ** 7.Dal                               40/-                 **$'
M32 DB 10,13,'  ** 8.Plain Rice                        30/-                 **$'
M33 DB 10,13,'  ** 9.Raita                             30/-                 **$'

;DINNER
M18 DB 10,13,'  ** 1.Roti                              20/-                 **$'
M19 DB 10,13,'  ** 2.Naan                              30/-                 **$'
M20 DB 10,13,'  ** 3.Aloo Sabzi                        50/-                 **$'
M21 DB 10,13,'  ** 4.Bhindi Fry                        40/-                 **$'
M22 DB 10,13,'  ** 5.Kofta Sabzi                       50/-                 **$'
M23 DB 10,13,'  ** 6.Paaper                            20/-                 **$'
M34 DB 10,13,'  ** 7.Moong Dal Khichdi                 60/-                 **$'
M35 DB 10,13,'  ** 8.Thari Kuri                        40/-                 **$'
M36 DB 10,13,'  ** 9.Raita                             30/-                 **$'

; ALERTS & MESSAGES
M55 DB 10,13,10,13,'&& INVALID ENTRY &&$'
M56 DB 10,13,'      **&& Try Again &&$'
M57 DB 10,13,10,13,'Enter your order: $'
M58 DB 10,13,'Quantity: $'
M59 DB 10,13,'Total Bill So Far: $'
MSG_ADDED DB 10,13,'   ++ ITEM ADDED TO BILL ++$' 
M_DONE DB 10,13,'  ** 0. DONE / GENERATE BILL                                  **$'

M60 DB 10,13,10,13,'1.Go Back to Main Menu$'
M61 DB 10,13,'2.EXIT$'
FILE_MSG DB 10,13,' [Bill Generated in BILL.TXT] $'

; MESSAGES
T1  DB 10,13,10,13,'            **** Taste of Thar, Straight from the Rasoi ****$' 

; BORDERS
MR1 DB 10,13,'      **                                     **$'
MR2 DB 10,13,'      *****************************************$'
MR3 DB 10,13,'      **                                     **$'
MR5 DB 10,13,'  **************************************************************$'
SEJ DB 10,13,10,13,' $'

.CODE
MAIN PROC
    MOV AX,@DATA
    MOV DS,AX

    
    
    MOV AH, 06H
    MOV AL, 00H    ; Clear entire screen
    MOV BH, 4fH    ; COLOR WHITE ON BLUE
    MOV CX, 0000H  ; Top Left
    MOV DX, 184FH  ; Bottom Right
    INT 10H

    ; Reset Cursor
    MOV AH, 02H
    MOV BH, 00H
    MOV DX, 0000H
    INT 10H

TOP:
    MOV GRAND_TOTAL, 0  ; Reset bill on Main Menu

    SHOW LOGO1
    SHOW LOGO2
    SHOW LOGO3
    SHOW LOGO4
    SHOW LOGO5
    SHOW LOGO6
    SHOW M1_TAG

    SHOW SEJ
    SHOW MR2
    SHOW MR2
    SHOW MR3   
    SHOW M3     
    SHOW M4     
    SHOW M5     
    SHOW MR1    
    SHOW MR2    
    SHOW MR2    
    SHOW M2     

    MOV AH,1
    INT 21H
    MOV BH,AL
    SUB BH,48 

    CMP BH,1
    JE BREAKFAST_START
    CMP BH,2
    JE LUNCH_START    
    CMP BH,3
    JE DINNER_START   
    JMP INVALID

; =========================================================
;                  BREAKFAST SECTION
; =========================================================
BREAKFAST_START:
    MOV GRAND_TOTAL, 0

BREAKFAST_LOOP:
    SHOW M8
    SHOW SEJ
    SHOW MR5
    SHOW MR5
    SHOW M9 
    SHOW M10
    SHOW M11 
    SHOW M12
    SHOW M13
    SHOW M14
    SHOW M15
    SHOW M16 
    SHOW M17
    SHOW MR5
    SHOW M_DONE
    SHOW MR5
    SHOW M57        

    MOV AH,1
    INT 21H
    MOV BL,AL
    SUB BL,48 

    CMP BL, 0
    JE GENERATE_FINAL_BILL

    CMP BL,1
    JE B_P60
    CMP BL,2
    JE B_P50
    CMP BL,3
    JE B_P80
    CMP BL,4
    JE B_P50
    CMP BL,5
    JE B_P50
    CMP BL,6
    JE B_P60
    CMP BL,7
    JE B_P50
    CMP BL,8
    JE B_P50
    CMP BL,9
    JE B_P60
    JMP INVALID

B_P50: MOV TEMP_PRICE, 50
       JMP CALC_B
B_P60: MOV TEMP_PRICE, 60
       JMP CALC_B
B_P80: MOV TEMP_PRICE, 80
       JMP CALC_B

CALC_B:
    CALL ASK_QTY_AND_ADD
    JMP BREAKFAST_LOOP

; =========================================================
;                  LUNCH SECTION
; =========================================================
LUNCH_START:
    MOV GRAND_TOTAL, 0

LUNCH_LOOP:
    SHOW M8
    SHOW SEJ
    SHOW MR5
    SHOW MR5
    SHOW M25 
    SHOW M26
    SHOW M27 
    SHOW M28 
    SHOW M29 
    SHOW M30 
    SHOW M31 
    SHOW M32 
    SHOW M33
    SHOW MR5
    SHOW M_DONE
    SHOW MR5
    SHOW M57

    MOV AH,1
    INT 21H
    MOV BL,AL
    SUB BL,48 

    CMP BL, 0
    JE GENERATE_FINAL_BILL

    CMP BL,1
    JE L_P20
    CMP BL,2
    JE L_P30
    CMP BL,3
    JE L_P40
    CMP BL,4
    JE L_P40
    CMP BL,5
    JE L_P30
    CMP BL,6
    JE L_P40
    CMP BL,7
    JE L_P40
    CMP BL,8
    JE L_P30
    CMP BL,9
    JE L_P30
    JMP INVALID

L_P20: MOV TEMP_PRICE, 20
       JMP CALC_L
L_P30: MOV TEMP_PRICE, 30
       JMP CALC_L
L_P40: MOV TEMP_PRICE, 40
       JMP CALC_L

CALC_L:
    CALL ASK_QTY_AND_ADD
    JMP LUNCH_LOOP

; =========================================================
;                  DINNER SECTION
; =========================================================
DINNER_START:
    MOV GRAND_TOTAL, 0

DINNER_LOOP:
    SHOW M8
    SHOW SEJ
    SHOW MR5
    SHOW MR5
    SHOW M18 
    SHOW M19
    SHOW M20 
    SHOW M21 
    SHOW M22 
    SHOW M23 
    SHOW M34 
    SHOW M35 
    SHOW M36
    SHOW MR5
    SHOW M_DONE
    SHOW MR5
    SHOW M57

    MOV AH,1
    INT 21H
    MOV BL,AL
    SUB BL,48 

    CMP BL, 0
    JE GENERATE_FINAL_BILL

    CMP BL,1
    JE D_P20
    CMP BL,2
    JE D_P30
    CMP BL,3
    JE D_P50
    CMP BL,4
    JE D_P40
    CMP BL,5
    JE D_P50
    CMP BL,6
    JE D_P20
    CMP BL,7
    JE D_P60
    CMP BL,8
    JE D_P40
    CMP BL,9
    JE D_P30
    JMP INVALID

D_P20: MOV TEMP_PRICE, 20
       JMP CALC_D
D_P30: MOV TEMP_PRICE, 30
       JMP CALC_D
D_P40: MOV TEMP_PRICE, 40
       JMP CALC_D
D_P50: MOV TEMP_PRICE, 50
       JMP CALC_D
D_P60: MOV TEMP_PRICE, 60
       JMP CALC_D

CALC_D:
    CALL ASK_QTY_AND_ADD
    JMP DINNER_LOOP

; =========================================================
;             COMMON PROCEDURES
; =========================================================

ASK_QTY_AND_ADD PROC
    SHOW M58        ; "Quantity: "
    MOV AH,1
    INT 21H
    SUB AL,48       ; AL = Qty
    XOR AH,AH       

    MOV BL, TEMP_PRICE
    MUL BL          ; AX = Qty * Price
    ADD GRAND_TOTAL, AX

    SHOW MSG_ADDED
    RET
ASK_QTY_AND_ADD ENDP

GENERATE_FINAL_BILL:
    MOV AX, GRAND_TOTAL
    CALL PRINT_TOTAL    
    CALL GENERATE_FILE  
    JMP POST_BILL_MENU

POST_BILL_MENU:
    SHOW M60    ; "1. Go Back"
    SHOW M61    ; "2. Exit"
    SHOW M2     ; "Enter choice"

    MOV AH,1
    INT 21H
    SUB AL,48

    CMP AL,1
    JE TOP      
    CMP AL,2
    JE EXIT     
    
    SHOW M55
    JMP POST_BILL_MENU 

INVALID:
    SHOW M55
    SHOW M56
    JMP TOP

; ---------------------------------------------------------
; PROCEDURE: PRINT_TOTAL
; ---------------------------------------------------------
PRINT_TOTAL PROC
    MOV DX,0
    MOV BX,100
    DIV BX           
    MOV SI,AX        
    ADD AL, 48
    MOV DIGIT_H, AL  

    MOV AX,DX        
    MOV DX,0
    MOV BX,10
    DIV BX           
    
    MOV CH,AL
    MOV CL,DL
    
    ADD AL, 48
    MOV DIGIT_T, AL  
    
    MOV AL, CL
    ADD AL, 48
    MOV DIGIT_U, AL  

    SHOW M59         ; "Total Bill So Far: "
    
    CMP SI,0
    JE PRINT_TENS
    SHOW_CHAR DIGIT_H
PRINT_TENS:
    SHOW_CHAR DIGIT_T
    SHOW_CHAR DIGIT_U
    SHOW_CHAR '/'
    SHOW_CHAR '-'
    RET
PRINT_TOTAL ENDP

; ---------------------------------------------------------
; PROCEDURE: GENERATE_FILE
; ---------------------------------------------------------
GENERATE_FILE PROC
    MOV AH, 3CH      
    MOV CX, 0        
    LEA DX, FNAME    
    INT 21H
    JC FILE_ERROR    
    MOV HANDLE, AX   

    MOV AH, 40H      
    MOV BX, HANDLE   
    MOV CX, BILL_MSG_L 
    LEA DX, BILL_MSG 
    INT 21H

    MOV AH, 40H
    MOV BX, HANDLE
    MOV CX, 1        
    LEA DX, DIGIT_H  
    INT 21H
    
    MOV AH, 40H
    MOV BX, HANDLE
    MOV CX, 1
    LEA DX, DIGIT_T  
    INT 21H
    
    MOV AH, 40H
    MOV BX, HANDLE
    MOV CX, 1
    LEA DX, DIGIT_U  
    INT 21H

    MOV AH, 3EH      
    MOV BX, HANDLE   
    INT 21H

    SHOW FILE_MSG    
    RET

FILE_ERROR:
    RET
GENERATE_FILE ENDP

EXIT:
    SHOW T2
    MOV AH,4CH
    INT 21H

END MAIN