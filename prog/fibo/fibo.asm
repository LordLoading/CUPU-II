.segment main
.text
li $1 1
li $31 loop
loop:
add $2 $2 $1
addi $3 $3 1
staw result $1
staw fibNum $3
add $1 $2 $1
addi $3 $3 1
staw result $2
staw fibNum $3
jal $0 $31 0

.data
result:
.word 0

fibNum:
.word 0
