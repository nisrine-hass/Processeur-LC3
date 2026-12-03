
.ORIG x3000

        LEA R6, stbot

main:   LD  R1, nbr1
        LD  R2, nbr2
        JSR prediction
exit:   BR  exit


prediction:
        ADD R6, R6, -2
        STR R1, R6, 0
        STR R2, R6, 1          ;  sauvegarde de R1 et R2

        AND R0, R0, 0
        ADD R0, R0, -1         ; R0 <- -1 : valeur par défaut
                               ; (pas de débordement)

        AND R1, R1, R1         ; Test si R1 == 0
        BRz finish             ; Si R1 = 0, produit nul => pas de débordement
        AND R2, R2, R2         ; Test si R2 == 0
        BRz finish             ; Si R2 = 0, produit nul => pas de débordement

        BSB R1, R1             ; R1 <- indice du bit 1 de poids fort de R1
        BSB R2, R2             ; R2 <- indice du bit 1 de poids fort de R2

        ADD R0, R1, R2         ; R0 <- i1 + i2 (somme des indices MSB)

        ADD R0, R0, -15        ; R0 <- (i1 + i2) - 15
                               ; R0 < 0 : pas de débordement (certain)
                               ; R0 = 0 : incertitude (risque)
                               ; R0 > 0 : débordement à coup sûr

finish:
        LDR R2, R6, 1
        LDR R1, R6, 0          ; restauration de R1 et R2
        ADD R6, R6, 2
        RET

nbr1:   .FILL xFFFF
nbr2:   .FILL x0001

sttop:  .BLKW x10
stbot:

.END