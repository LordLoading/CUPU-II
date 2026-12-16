.segment screen

.equ display 0x20010000
.equ displaySize 256

.text
drawRect:
# $1: x1
# $2: y1
# $3: x2
# $4: y2
# $5: r
# $6: g
# $7: b

# set up stack frame
pshw $ra
pshfp
setfp

    add $8 $1 $z
    li $address loopStart ; set up loop address 
    li $9 display

    loopStart:
        # calc address
        muli $10 $2 displaySize ; addr = y1 * size 
        add $10 $10 $1 ; addr += x 
        muli $10 $10 3 ; addr *= 3
        add $10 $10 $9 ; addr += diplay base addr

        # store stuff
        sb $10 $5 ; store r
        addi $10 $10 1 ; calc g offset
        sb $10 $6 ; store g
        addi $10 $10 1 ; calc b offset
        sb $10 $7 ; store b

        addi $1 $1 1 ; inc x coord

    lte $1 $3 ; if x1 < x2...
    !jal $z $address ; ...loop back to loop start

        add $1 $8 $z ; restore x coord
        addi $2 $2 1 ; inc y coord

    lte $2 $4 ; if y1 < y2...
    !jal $z $address ; ...loop back to loop start

# return
restsp
popfp
popw $ra
jal $z, $ra, 0


drawPixel:
# $1: x
# $2: y
# $3: r
# $4: g
# $5: b

# set up stack frame
pshw $ra
pshfp
setfp

    # calc address
    li $6 display
    muli $7 $2 displaySize
    add $7 $7 $1
    muli $7 $7 3
    add $7 $7 $6

    # store stuff
    sb $7 $3
    addi $7 $7 1
    sb $7 $4
    addi $7 $7 1
    sb $7 $5

# return
restsp
popfp
popw $ra
jal $z, $ra, 0
