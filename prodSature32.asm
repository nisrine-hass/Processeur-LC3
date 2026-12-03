; paramètres :
; R2 : partie haute de A (A1)
; R3 : partie basse de A (A0)
; R4 : partie haute de B (B1)
; R5 : partie basse de B (B0)
;
; valeur de retour :
; R0 : 16 bits de poids fort du produit A*B
; R1 : 16 bits de poids faible du produit A*B
;
; représentation :
; A = A1 * 2^16 + A0
; B = B1 * 2^16 + B0
;
; développement :
; A*B = (A1*B1)*2^32
;     + (A1*B0)*2^16
;     + (A0*B1)*2^16
;     + (A0*B0)

.ORIG x3000
            LEA R6, stbot

main:       LD R2, A1
            LD R3, A0
            LD R4, B1
            LD R5, B0

            JSR prod32

exit:       BR exit


prod32:     ADD R6, R6, -5
            STR R2, R6, 0
            STR R3, R6, 1
            STR R4, R6, 2
            STR R5, R6, 3
            STR R7, R6, 4      ; sauvegarde des registres (prologue)

            AND R0, R0, 0      ; initialisation de la partie haute du résultat
            AND R1, R1, 0      ; initialisation de la partie basse du résultat


            AND R2, R2, R2     ; test si A1 = 0
                               ; si A1 = 0 alors (A1*B1)*2^32 et (A1*B0)*2^16 sont nuls
            BRz test3

            AND R4, R4, R4     ; test si B1 ≠ 0
                               ; si A1 ≠ 0 et B1 ≠ 0 alors débordement certain
            BRz test2

            BR debordement
            

            ; test du débordement pour le terme (A1*B0)*2^16
            ; ici on sait que B1 = 0
test2:      AND R2, R2, R2
            BRz additionne4    ; si A1 = 0, il ne reste que A0*B0
            AND R5, R5, R5
            BRz finish         ; si B0 = 0, le produit est nul

            BSB R2, R2
            BSB R5, R5

            ADD R5, R2, R5
            ADD R5, R5, -15    ; si la somme des indices dépasse 15,
                               ; le produit dépasse 31 bits → débordement
            BRp debordement

            BR additionne2     ; ajout du terme (A1*B0)*2^16


            ; ici A1 = 0
            ; on teste maintenant le terme (A0*B1)*2^16
test3:      AND R4, R4, R4
            BRz additionne4    ; si B1 = 0, seul A0*B0 contribue au produit
            AND R3, R3, R3
            BRz null           ; si A0 = 0, tous les termes sont nuls

            BSB R4, R4         ; indice du bit de poids fort de B1
            BSB R3, R3         ; indice du bit de poids fort de A0

            ADD R5, R4, R3
            ADD R5, R5, -15    ; test de dépassement pour (A0*B1)*2^16
            BRp debordement

            BR additionne3     ; ajout du terme (A0*B1)*2^16


            ; calcul du terme (A0*B0)
additionne4:
            LDR R2, R6, 1      ; R2 ← A0
            BRz finish         ; si A0 = 0, rien à ajouter

            LDR R3, R6, 3      ; R3 ← B0
            BRz finish         ; si B0 = 0, rien à ajouter

            AND R5, R5, 0      ; registre intermédiaire à 0

loop4:
            AND R4, R3, 1      ; extraction du bit de poids faible de B0
            BRz SkipADD        ; si le bit vaut 0, on n’ajoute pas A0

            ADD R7, R1, R2     ; tentative d’addition
            NOT R4, R1
            ADD R4, R4, 1
            ADD R7, R1, R7
            BRn addR0          ; détection d’un dépassement

            ADD R7, R1, R2
            NOT R4, R2
            ADD R4, R4, 1
            ADD R7, R2, R7
            BRn addR0


addR0:      ADD R0, R0, 1       ; propagation du dépassement
            ADD R1, R1, R2      ; addition dans la partie basse

SkipADD:    ADD R0, R0, R5
            ADD R5, R5, R5      ; décalage de l’accumulateur intermédiaire
            AND R2, R2, R2
            BRzp decalerG
            ADD R5, R5, 1       ; récupération des bits perdus


; décalage gauche de A0
decalerG:   ADD R2, R2, R2


; décalage droit logique de B0
decalageD:  AND R4, R4, 0
            ADD R4, R4, 15
            BR rotationG

neg:        ADD R3, R3, R3
            ADD R3, R3, 1
            BR decre

rotationG:  AND R3, R3, R3
            BRn neg
            ADD R3, R3, R3
decre:      ADD R4, R4, -1
            BRnp rotationG

            LD R4, masque1
            AND R3, R3, R4     ; test si B0 est devenu nul

            BRnp loop4

            BR finish


            ; ajout du terme (A1*B0)*2^16
additionne2:
            LDR R2, R6, 0      ; R2 ← A1
            BRz additionne4
            LDR R3, R6, 3      ; R3 ← B0
            BRz additionne4

            BR add


            ; ajout du terme (A0*B1)*2^16
additionne3:
            LDR R2, R6, 1      ; R2 ← A0
            BRz additionne4
            LDR R3, R6, 2      ; R3 ← B1
            BRz additionne4


add:        AND R4, R3, 1       ; extraction du bit de poids faible
            BRz skipadd2

testdebor:  ADD R5, R0, R2      ; tentative d’addition
            NOT R4, R0
            ADD R4, R4, 1
            ADD R4, R4, R5
            BRn debordement

            NOT R4, R2
            ADD R4, R4, 1
            ADD R4, R4, R5
            BRn debordement

            ADD R0, R0, R2      ; addition sans dépassement

skipadd2:   ADD R2, R2, R2      ; décalage gauche de l’opérande gauche


; décalage droit logique de l’opérande droit
decalageD1: AND R4, R4, 0
            ADD R4, R4, 15
            BR rotationG1

neg1:       ADD R3, R3, R3
            ADD R3, R3, 1
            BR decre1

rotationG1: AND R3, R3, R3
            BRn neg1
            ADD R3, R3, R3
decre1:     ADD R4, R4, -1
            BRnp rotationG1

            LD R4, masque1
            AND R3, R3, R4     ; test de fin de boucle

            BRnp add

            BR additionne4


debordement:
            LD R0, masque2
            LD R1, masque2     ; saturation : tous les bits à 1

            BR finish

null:       AND R0, R0, 0
            AND R1, R1, 0


finish:
            LDR R5, R6, 3
            LDR R4, R6, 2
            LDR R3, R6, 1
            LDR R2, R6, 0
            ADD R6, R6, 4      ; restauration des registres (épilogue)

            RET


masque2:    .FILL xFFFF
masque1:    .FILL x7FFF
A1:         .FILL x1000
A0:         .FILL xFFFF
B1:         .FILL x0000
B0:         .FILL x0003

sttop:      .BLKW x50
stbot:

.END