.ORIG x3000                     ;; R0 = résultat / R1 = x / R2 = y
        LD R1, a
        LD R2, b
        AND R0, R0, 0           ;; Initialisation du résultat à 0

        JSR sature              ;; Appel à une sous-routine de prédiction de débordement
        BRzp deborde            ;; Si la prédiction indique un risque ou un débordement,
                                ;; on force directement la saturation

        ADD R3, R5, 1           ;; Initialisation d’un compteur dérivé de l’indice MSB de R2
                                ;; (ce compteur ne correspond pas exactement à 16 itérations)

loop:   ADD R0, R0, R0          ;; Décalage à gauche du résultat partiel (multiplication par 2)
        AND R2, R2, R2          ;; Mise à jour des indicateurs NZP selon R2
        BRzp shift              ;; Si R2 est positif ou nul, on ne fait pas l’addition

        ADD R0, R0, R1          ;; Addition conditionnelle de R1 au résultat partiel

shift:  ADD R2, R2, R2          ;; Décalage à gauche de R2 (évolution du multiplicateur)
        ADD R3, R3, -1          ;; Décrémentation du compteur
        BRnp loop               ;; Retour dans la boucle tant que le compteur n’est pas nul

deborde:
        ADD R0, R0, xFFFF       ;; Forçage du résultat à la valeur maximale (0xFFFF)

finish: BR finish               ;; Boucle infinie de fin de programme

sature: BSB R4, R1              ;; R4 <- indice du bit de poids fort de R1
        BSB R5, R2              ;; R5 <- indice du bit de poids fort de R2
        
        ADD R3, R4, R5          ;; Somme des indices des bits de poids fort
        ADD R3, R3, -15         ;; Comparaison à 15 :
                                ;; R3 < 0  : pas de débordement certain
                                ;; R3 = 0  : cas limite (incertitude)
                                ;; R3 > 0  : débordement certain

        RET

a:      .FILL 3
b:      .FILL 2

cpt:    .FILL 16

.END