      .ORIG x3000

reverse:
        AND R0, R0, 0          ; R0 = 0 (résultat)
        AND R2, R2, 0
        ADD R2, R2, 16         ; compteur = 16 bits

loop:
        ADD R0, R0, R0         ; décalage gauche du résultat

        AND R3, R1, 1          ; extraction du bit de poids faible de R1
        ADD R0, R0, R3         ;  ajout du bit extrait au résultat

        ADD R1, R1, R1         ;  décalage gauche de R1 

        ADD R2, R2, -1         ;   décrémentation du compteur
        BRp loop               ;    boucle tant que compteur > 0

        RET

        .END