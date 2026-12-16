.segment main

.equ stackBottom 0x0ffffff

.text
# set up stack
li $sp stackBottom
li $fp stackBottom

# screen.drawRect
# set up rect corner coords
uori $1 $z 127 
uori $2 $z 127 
uori $3 $z 129 
uori $4 $z 129 
# set up color
uori $5 $z 0x64
uori $6 $z 0x95
uori $7 $z 0xed
# jump to function
li $address screen.drawRect
jal $ra $address 0

loop:
    # ball.tick
    # set up ball color
    uori $3 $z 0x64
    uori $4 $z 0x95
    uori $5 $z 0xed
    # jump to function
    li $address ball.tick
    jal $ra $address 0

li $address loop
jal $z $address 0

hlt
