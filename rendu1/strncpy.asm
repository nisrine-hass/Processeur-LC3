        .ORIG x3000

        BRz end

loop
        LDR R3, R1, #0
        STR R3, R2, #0
        BRz end

        ADD R1, R1, #1
        ADD R2, R2, #1
        ADD R0, R0, #-1
        BRp loop

end
        HALT
        .END