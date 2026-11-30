.segment main
.text
li $31 0x88888888
divi $30 $31 0x2
ldaw $29 word
ldah $28 word
stab target_address $30
li $29 jump_point
jal $0 $29 0
hlt
jump_point:
hlt

.data
word:
.word 0x22222222
target_address:
