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
    # clalc previous ball pixel pos
    ftoi $1 $6 
    ftoi $2 $7
    # push color and float pos of the ball...
    pshb $3
    pshb $4
    pshb $5
    pshw $6
    pshw $7
    # ...and set background color
    li $3 0
    li $4 0
    li $5 0
    # replace old ball pixel with background
    li $address screen.drawPixel
    jal $ra $address 0
    # get velocity
    ldaw $8 xVel
    ldaw $9 yVel
    # restore ball position
    popw $7
    popw $6
    # restore color
    popb $5
    popb $4
    popb $3
    # move ball
    fadd $6 $6 $8
    fadd $7 $7 $9
    # store new pos
    staw x $6
    staw y $7
    # convert to pixel coords
    ftoi $1 $6
    ftoi $2 $7
    # draw pixel (at this point all the function params are loaded into the correct regs)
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
.float 3.1

yVel:
.float 1.5
