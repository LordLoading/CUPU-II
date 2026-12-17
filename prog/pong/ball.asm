.segment ball

.text
tick:
# $3: r
# $4: g
# $5: b

# set up stack frame
pshw $ra
pshfp
setfp
    # load ball coords
    ldaw $6 x
    ldaw $7 y
    ftoi $1 $6 
    ftoi $2 $7
    pshb $1
    pshb $2
    ldaw $8 xVel
    ldaw $9 yVel
    li $10 255.0
    li $11 -1.0

    fadd $6 $6 $8
    fgt $6 $z
    !flt $6 $10
    li $address xBounceEnd  
    !jal $z $address 0
        fmul $8 $8 $11
        staw xVel $8
        fadd $6 $6 $8
    xBounceEnd:

    fadd $7 $7 $9
    fgt $7 $z
    !flt $7 $10
    li $address yBounceEnd  
    !jal $z $address 0
        fmul $9 $9 $11
        staw yVel $9
        fadd $7 $7 $9
    yBounceEnd:

    ftoi $1 $6 
    ftoi $2 $7
    staw x $6
    staw y $7
    # clalc previous ball pixel pos
    li $address screen.drawPixel
    jal $ra $address 0
    
    popb $2
    popb $1
    mv $3 $z
    mv $4 $z
    mv $5 $z
    li $address screen.drawPixel
    jal $ra $address 0

# return
restsp
popfp
popw $ra
jal $z, $ra, 0


.data
# static vars for the ball
x:
.float 127.0

y:
.float 127.0

xVel:
.float 3.3

yVel:
.float 0.53
