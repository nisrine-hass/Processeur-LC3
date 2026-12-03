        .ORIG x3000

loop
        LDR R3, R1, #0
        STR R3, R2, #0
        BRz end

        ADD R1, R1, #1
        ADD R2, R2, #1
        BR loop

end
        HALT
        .END