
        .ORIG x3000

clz:
        AND R0, R0, 0        ; (compteur)
        ADD R2, R1, 0        ; copie de x dans R2

clz_loop:
        BRn clz_done         ; si bit 15 = 1, fin (plus de zéros en tête)

        ADD R2, R2, R2       ; décalage à gauche de la valeur
        ADD R0, R0, 1        ; incrémentation du compteur

        BRnzp clz_loop       ; boucle

clz_done:
        RET

        .END