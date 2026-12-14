.segment main

.equ stackBottom 0x0ffffff

.text
# set up stack
li $sp stackBottom
li $fp stackBottom

uori $1 $0 127
uori $2 $0 127
uori $3 $0 137
uori $4 $0 127

uori $5 $0 0x64
uori $6 $0 0x95
uori $7 $0 0xed

li $address screen.drawRect
jal $ra $address 0

hlt
