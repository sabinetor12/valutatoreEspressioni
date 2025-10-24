.data
n1: .word 31
n2: .word 5
aCapo: .string "\n"
stringaDaValutare0: .string "31 +5f"
stringaDaValutare1: .string "31 / 0"
stringaDaValutare2: .string "((1+2)*(3*2))-(1+(1024/3))" #-324 giusto
stringaDaValutare3: .string "((0000-2)*(1024+1024))   / 2" #-2048 giusto
stringaDaValutare4: .string "1+(1+(1+(1+(1+(1+(1+0))))))" #7 giusto
stringaDaValutare5: .string "2*(2*(2*(2*(2*(2*(2*(2*(2*(2*(2*(1024*1024)))))))))))" #overflow giusto
stringaDaValutare6: .string "2147483647+0" #2147483647 giusto
stringaDaValutare7: .string "2147483647+1" #overflow giusto
stringaDaValutare8: .string "(0-2147483647)-1" #-2147483648 giusto
stringaDaValutare9: .string "(0-2147483647)-2" #overflow giusto
errore_overflow: .string "c'è stato overflow"
errore_div: .string "divisione per zero"
errore_stringa: .string "espressione non valida"
.text

main:
    
la a0 stringaDaValutare9
jal string_check
la a0 stringaDaValutare9
jal string_val
mv a0 a1
li a7 1
ecall

j fine

#------------------------------------------------
#input 
#a0 indirizzo stringa
#output
#a0 nuovo indirizzo
#a1 valore calcolato
string_val:
mv t6 a0
lb t0 0(t6)
while_string_val:

caso_numero_val:
    li t1 48
    li t2 58
    blt t0 t1 fine_caso_numero_val
    bge t0 t2 fine_caso_numero_val
    
    mv a0 t6
    addi sp sp -4
    sw ra 0(sp)
    jal string_to_int
    lw ra 0(sp)
    sw a0 0(sp) # salvo il numero nello stack
    mv t6 a1 #nuovo indirizzo
    lb t0 0(t6)
fine_caso_numero_val:
    
caso_operatore_val:
    li t1 42 
    beq t1 t0 operatore_trovato_val
    li t1 43
    beq t1 t0 operatore_trovato_val
    li t1 45 
    beq t1 t0 operatore_trovato_val
    li t1 47
    beq t1 t0 operatore_trovato_val
    j fine_caso_operatore_val
operatore_trovato_val:
    addi sp sp -4
    sw t0 0(sp)
    addi t6 t6 1
    lb t0 0(t6)
fine_caso_operatore_val:
    
caso_spazio_val:
    li t1 32
    bne t1 t0 fine_caso_spazio_val
    addi t6 t6 1
    lb t0 0(t6)
    j caso_spazio_val
fine_caso_spazio_val:
    
caso_aperta_val:
    li t1 40
    bne t0 t1 fine_caso_aperta_val
    
    addi t6 t6 1
    mv a0 t6
    addi sp sp -4
    sw ra 0(sp)
    jal string_val
    lw ra 0(sp)
    mv t6 a0
    lb t0 0(t6)
    sw a1 0(sp) #salvo il val calcolato
    
fine_caso_aperta_val:

caso_calcolo:
    beq t0 zero calcolo_da_eseguire
    li t1 41
    beq t0 t1 calcolo_da_eseguire
    j while_string_val
    
    calcolo_da_eseguire:
    lw t3 8(sp) #primo operando
    lw t4 4(sp) #operatore
    lw t5 0(sp) #secondo operando
    
    li t1 42
    beq t4 t1 moltiplicazione_val
    li t1 43
    beq t4 t1 addizione_val
    li t1 45
    beq t4 t1 sottrazione_val
    li t1 47
    beq t4 t1 divisione_val
    
    addizione_val:
        add t4 t3 t5 #il segno di t5 e sempre +
        blt t3 zero fine_calcolo_val
        bge t4 zero fine_calcolo_val
        j overflow
    moltiplicazione_val:
        addi sp sp -8
        sw ra 0(sp)
        sw t6 4(sp)
        mv a0 t3
        mv a1 t5
        jal mul
        lw ra 0(sp)
        lw t6 4(sp)
        addi sp sp 8
        mv t4 a0
        j fine_calcolo_val
    sottrazione_val:
        sub t4 t3 t5 #il segno di t5 e sempre -
        bge t3 zero fine_calcolo_val
        blt t4 zero fine_calcolo_val
        j overflow    
    divisione_val:
        addi sp sp -8
        sw ra 0(sp)
        sw t6 4(sp) #salva indirizzo
        mv a0 t3
        mv a1 t5
        jal div
        lw ra 0(sp)
        lw t6 4(sp)
        addi sp sp 8
        mv t4 a0
        j fine_calcolo_val
    fine_calcolo_val:
        addi t6 t6 1
        addi sp sp 12
        mv a0 t6
        mv a1 t4
        ret
#------------------------------------------------
#input
#a0 stringa da controllare
string_check:
li t0 0 #annullo i registri, senno da problemi in string_val
li t1 0
li t2 0
li t3 0
li t4 0
li t5 0
li t6 0
mv t6 a0
lb t0 0(t6)
mv t5 zero #t5 serve a memorizzare il tipo precedente
#t5 = 0 inizio
#t5 = 1 numero
#t5 = 2 operazione
#t5 = 3 "("
#t5 = 4 ")"

while_string_check:
    
caso_numero_check:
li t1 48
li t2 58
blt t0 t1 fine_caso_numero_check
bge t0 t2 fine_caso_numero_check

li t1 1
beq t5 t1 stringa_non_valida #se viene dopo numero(senza casoNumeroLungo da problemi)
li t1 4
beq t1 t5 stringa_non_valida #se viene dopo ")"

caso_numero_lungo:
li t1 48
li t2 58    
blt t0 t1 while_string_check
bge t0 t2 while_string_check #brutta ripetizione neccesaria

addi t6 t6 1
lb t0 0(t6)
li t5 1
j caso_numero_lungo
fine_caso_numero_check:
    
caso_operatore_check:
    li t1 42 
    beq t1 t0 operatore_trovato_check
    li t1 43
    beq t1 t0 operatore_trovato_check
    li t1 45 
    beq t1 t0 operatore_trovato_check
    li t1 47
    beq t1 t0 operatore_trovato_check
    j fine_caso_operatore_check
operatore_trovato_check:
    beq t5 zero stringa_non_valida #se viene all' inizio
    li t1 2
    beq t5 t1 stringa_non_valida #se viene dopo un altra operazione
    li t1 3
    beq t5 t1 stringa_non_valida # se viene dopo "("
    
    addi t6 t6 1
    lb t0 0(t6)
    li t5 2
    addi t3 t3 1 #conta gli operatori
    j while_string_check
fine_caso_operatore_check:
    
caso_aperta_check:
    li t1 40   
    bne t1 t0 fine_caso_aperta_check
    
    li t1 1
    beq t5 t1 stringa_non_valida #se prima numero
    li t1 4
    beq t5 t1 stringa_non_valida #se prima chiusa
    
    
    addi t6 t6 1
    lb t0 0(t6)
    li t5 3
    addi t4 t4 1 #conta le parentesi
    j while_string_check
    fine_caso_aperta_check:

caso_chiusa_check:
    li t1 41 
    bne t1 t0 fine_caso_chiusa_check 
    
    li t1 3
    beq t5 t1 stringa_non_valida
    li t1 2
    beq t5 t1 stringa_non_valida
    beq t5 zero stringa_non_valida
    
    addi t6 t6 1
    lb t0 0(t6)
    li t5 4
    addi t4 t4 1 #conta le parentesi
    j while_string_check
    fine_caso_chiusa_check:
        
caso_spazio_check:
    li t1 32
    bne t1 t0 fine_caso_spazio_check
    addi t6 t6 1
    lb t0 0(t6)
    j caso_spazio_check
    fine_caso_spazio_check:

caso_char_non_valido_check:
    li t1 58
    bge t0 t1 stringa_non_valida
    
    li t1 1
    li t2 39
    blt t0 t1 fine_caso_char_non_valido_check
    blt t0 t2 stringa_non_valida
    
    li t1 44
    beq t1 t0 stringa_non_valida
    li t1 45
    beq t1 t0 stringa_non_valida
    li t1 46
    beq t1 t0 stringa_non_valida
    
fine_caso_char_non_valido_check:

fine_stringa:
    bne t0 zero while_string_check
    beq t5 zero stringa_non_valida
    addi t3 t3 -1
    slli t3 t3 1 # *2
    bne t3 t4 stringa_non_valida
    ret
    
stringa_non_valida:
    la a0 errore_stringa 
 li a7 4
 ecall
  li a7 10
    ecall
    
#input 
#a0 puntatore
#output
#a0 nuovo puntatore
#a1 1 se è un numero
is_number:

#-----------------------------------------------
#input
#a0 puntatore inizio numero
#output
#a0 numero
#a1 puntatore a fine numero
#info
#restituisce solo numeri positivi, perchè nelle stringhe non ci sono num tipo: -234 ma c'è 0-234
string_to_int:

mv t0 a0
li t3 0 #sara il ris
addi sp sp -4
sw ra 0(sp)

inizio_switch_string_to_int:

lb t1 0(t0)
li t2 48
beq t1 t2 numero_successivo_trovato
li t2 49
beq t1 t2 numero_successivo_trovato
li t2 50
beq t1 t2 numero_successivo_trovato
li t2 51
beq t1 t2 numero_successivo_trovato
li t2 52
beq t1 t2 numero_successivo_trovato
li t2 53
beq t1 t2 numero_successivo_trovato
li t2 54
beq t1 t2 numero_successivo_trovato
li t2 55
beq t1 t2 numero_successivo_trovato
li t2 56
beq t1 t2 numero_successivo_trovato
li t2 57
beq t1 t2 numero_successivo_trovato
li t2 58
beq t1 t2 numero_successivo_trovato
mv a0 t3
mv a1 t0
lw t3 0(sp)
lw ra 0(sp)
addi sp sp 4
ret
numero_successivo_trovato:
addi t2 t2 -48
mv a0 t3
li a1 10
addi sp sp -8
sw t0 0(sp)
sw t2 4(sp)

jal mul

lw t0 0(sp)
lw t2 4(sp)
addi sp sp 8
mv t3 a0
add t3 t3 t2
addi t0 t0 1
j inizio_switch_string_to_int

#-------------------------------------------------
#input
#a0 dividendo
#a1 divisore
#output
#a0 risultato
div:
li t0 0 #annullo i registri, senno da problemi in string_val
li t1 0
li t2 0
li t3 0
li t4 0
li t5 0
li t6 0
mv t0 a1 #divisore
#t1 resto sx
mv t2 a0 #resto dx
li t3 0 #val di controllo sul segno
beq t0 zero div_con_zero
bge t2 zero dividendo_positivo
sub t2 zero t2
addi t3 t3 1
dividendo_positivo:
bge t0 zero divisore_positivo
sub t0 zero t0
addi t3 t3 1
divisore_positivo:
addi sp sp -12
sw t0 0(sp) #salvo dividendo nello stack
sw t3 4(sp) 
sw ra 8(sp)

mv a0 t1
mv a1 t2
li a2 0
jal shift_sinistro_div #primo shift sinistro
lw t0 0(sp)
mv t1 a0
mv t2 a1

li t3 32 #numero di cicli
inizio_ciclo_div:
sub t1 t1 t0
bge t1 zero restosx_positivo
add t1 t1 t0
mv a0 t1
mv a1 t2
li a2 0
jal shift_sinistro_div #primo shift sinistro
lw t0 0(sp)
mv t1 a0
mv t2 a1
j fine_controllo_segno_restosx
restosx_positivo:
mv a0 t1
mv a1 t2
li a2 1
jal shift_sinistro_div #primo shift sinistro
lw t0 0(sp)
mv t1 a0
mv t2 a1

fine_controllo_segno_restosx:
addi t3 t3 -1
bne t3 zero inizio_ciclo_div

lw t3 4(sp)
li t4 1
bne t3 t4 fine_controllo_segno_quoziente
sub t2 zero t2
fine_controllo_segno_quoziente:
lw ra 8(sp) 
addi sp sp 12
srai t1 t1 1 #inutile perch? il resto non serve
mv a0 t2
ret

#input
#a0 resto sx
#a1 resto dx
#a2 valore di restodx0
#output
#a0 nuovo resto sx
#a1 nuovo resto dx
shift_sinistro_div:
mv t0 a0
mv t1 a1
mv t2 a2
bge t1 zero restodx_positivo
slli t0 t0 1
slli t1 t1 1
addi t0 t0 1
add t1 t1 t2
mv a0 t0
mv a1 t1
ret 
restodx_positivo:
slli t0 t0 1
slli t1 t1 1
add t1 t1 t2
mv a0 t0
mv a1 t1
ret 
    
    
#-------------------------------------------------------
#input
#a0 moltiplicatore
#a1 moltiplicando
#output
#a0 risultato
mul:
li t0 0 #annullo i registri, senno da problemi in string_val
li t1 0
li t2 0
li t3 0
li t4 0
li t5 0
li t6 0

mv s0 a0
mv s1 a1

mv t0 a0 #moltiplicatore che diventera il risultato
mv t1 a1 #moltiplicando

beq t0 zero mul_con_0
beq t1 zero mul_con_0

#gestione segno
bge t0 zero fine_controlli_segno_moltiplicatore
sub t0 zero t0
sub t1 zero t1
fine_controlli_segno_moltiplicatore:
    
li t5 32
li t6 32
andi t3 t0 1
addi sp sp -8
sw t1 0(sp)
sw t3 4(sp)#se moltiplicatore disp al ris somma moltiplicando
slli t3 t3 1 #sarebbe il primo shit a sx
li t2 0 #prodottosx

inizio_ciclo:
    
    li t4 1 #variabile per i controlli
    blt t3 t4 fine_controlli_bit # t3 = 00 
    li t4 3
    bge t3 t4 fine_controlli_bit # t3 = 11
    li t4 2
    
    beq t3 t4 sottrazione #t3 = 10 vero sottrae
    add t2 t2 t1    #t3 = 01 addizione
    j fine_controlli_bit
    
    sottrazione:
        sub t2 t2 t1
        
    fine_controlli_bit:
        beq t5 t6 salto_shift_prima_volta
        mv a0 t2
        mv a1 t0
        addi sp sp -12
        sw t5 0(sp)
        sw t1 4(sp)
        sw ra 8(sp)
        jal shift_destro_mul
        lw t5 0(sp)
        lw t1 4(sp)
        lw ra 8(sp)
        addi sp sp 12
        mv t2 a0
        mv t0 a1
     
        salto_shift_prima_volta:
        andi t3 t0 3 #prende i 2 bit meno significativi
    addi t5 t5 -1
    
    bne t5 zero inizio_ciclo

    #controlli overflow
    li t3 -1
    bge t0 zero caso_positivo_overflow_mul
        bne t2 t3 overflow 
        j fine_controlli_overflow_mul
    caso_positivo_overflow_mul:
        bne t2 zero overflow
    fine_controlli_overflow_mul:
        
    #somma finale
    lw t3 0(sp) #moltiplicando
    lw t4 4(sp)
    addi sp sp 8
 
    beq t4 zero fine_mul
        bge t3 zero caso_positivo_somma_finale_mul
            add t0 t0 t3
            #add t0 t0 t3
            j fine_mul
        caso_positivo_somma_finale_mul:
            add t0 t0 t3
    fine_mul:
    mv a0 t0
    ret
    
mul_con_0:
    li t0 0
    li a7 1
    mv a0 t0
    ret

#input 
#a0 prodottosx
#a1 prodottodx
#output
#a0 nuovo prodotto sx
#a1 nuovo prodotto dx

shift_destro_mul:
li t0 0 #annullo i registri, senno da problemi in string_val
li t1 0
li t2 0
li t3 0
li t4 0
li t5 0
li t6 0
mv t0 a0
mv t1 a1

srli t1 t1 1 #importante

andi t2 t0 1
beq t2 zero primo_bit_zero 
li t3 1
slli t3 t3 31 
add t1 t1 t3
#se il bit meno sign di prodottosx è 1 lo aggiungo
#al bit più significativo di prodottodx
    primo_bit_zero:
    srai t0 t0 1
    mv a0 t0
    mv a1 t1
    ret
    
    
overflow:
 la a0 errore_overflow
 li a7 4
 ecall
 nop
 nop
 nop
 nop
 nop
 nop
  li a7 10
    ecall
div_con_zero:
     la a0 errore_div
 li a7 4
 ecall
  li a7 10
    ecall
fine:
    nop