.segment main
.text
eq $0 $0
!ori $1 $0 1
neq $0 $0
!ori $2 $0 2
ori $3 $0 0xffff
uori $4 $0 0xffff
li $31 0x88888888
divi $30 $31 0x2
ldaw $29 word
ldah $28 word
stab target_address $30

li $28 loop_start
li $27 loop_end
li $26 20
loop_start:
eq $25 $26
!jal $0 $27 0
addi $25 $25 1
jal $0 $28 0
loop_end:

li $29 jump_point
jal $0 $29 0
hlt
jump_point:
jral $0 $0 -4
hlt

.data
word:
.word 0x22222222
target_address:
