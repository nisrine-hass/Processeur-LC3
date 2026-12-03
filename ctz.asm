        .ORIG x3000

ctz:
        ADD R2, R1, #-1      ; R2 = x - 1
        XOR R3, R1, R2       ; R3 = x XOR (x - 1)
        POPCNT R0, R3        ; R0 = POPCNT(R3)
        ADD R0, R0, #-1      ; R0 = POPCNT(...) - 1
        RET

        .END