        .ORIG x3000

        ADD R0, R1, #0

loop
        LDR R3, R0, #0
        BRz notfound

        ADD R4, R3, #0
        NOT R4, R4
        ADD R4, R4, #1
        ADD R4, R4, R2
        BRz found

        ADD R0, R0, #1
        BR loop

found
        HALT

notfound
        AND R0, R0, #0
        HALT

        .END