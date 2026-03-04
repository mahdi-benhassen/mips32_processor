# MIPS32 Example Programs
# These programs can be assembled and loaded into the processor for testing

#==============================================================================
# Program 1: Basic Arithmetic Test
# Tests all basic ALU operations
#==============================================================================
    .text
    .globl _start
_start:
    # Initialize registers
    addi $t0, $zero, 5          # $t0 = 5
    addi $t1, $zero, 3          # $t1 = 3

    # R-type arithmetic
    add  $t2, $t0, $t1          # $t2 = 5 + 3 = 8
    sub  $t3, $t0, $t1          # $t3 = 5 - 3 = 2
    and  $t4, $t0, $t1          # $t4 = 5 & 3 = 1
    or   $t5, $t0, $t1          # $t5 = 5 | 3 = 7
    xor  $t6, $t0, $t1          # $t6 = 5 ^ 3 = 6
    nor  $t7, $t0, $t1          # $t7 = ~(5 | 3) = 0xFFFFFFF8

    # I-type arithmetic
    addi $s0, $t0, 10           # $s0 = 5 + 10 = 15
    ori  $s1, $zero, 0xFF       # $s1 = 0xFF
    andi $s2, $s1, 0x0F         # $s2 = 0x0F
    xori $s3, $s1, 0xFF         # $s3 = 0x00
    lui  $s4, 0x1234            # $s4 = 0x12340000

    # Shifts
    sll  $s5, $t0, 2            # $s5 = 5 << 2 = 20
    srl  $s6, $t0, 1            # $s6 = 5 >> 1 = 2
    sra  $s7, $s4, 16           # $s7 = 0x1234 (sign extend)

    # Set less than
    slt  $t8, $t0, $t1          # $t8 = (5 < 3) = 0
    slt  $t9, $t1, $t0          # $t9 = (3 < 5) = 1
    slti $v0, $t0, 10           # $v0 = (5 < 10) = 1
    sltiu $v1, $t0, 2           # $v1 = (5 < 2) unsigned = 0

    # Exit
    addi $v0, $zero, 10         # syscall: exit
    syscall


#==============================================================================
# Program 2: Fibonacci Sequence
# Calculates first 10 Fibonacci numbers
#==============================================================================
    .text
    .globl fibonacci
fibonacci:
    # Initialize
    addi $t0, $zero, 10         # n = 10 (number of terms)
    addi $t1, $zero, 0          # current = 0 (F0)
    addi $t2, $zero, 1          # next = 1 (F1)
    addi $t3, $zero, 0          # counter = 0
    addi $s0, $zero, 0x100      # base address for results

fib_loop:
    # Store current Fibonacci number
    sll  $t4, $t3, 2            # offset = counter * 4
    add  $t4, $s0, $t4          # address = base + offset
    sw   $t1, 0($t4)            # store current

    # Calculate next Fibonacci number
    add  $t5, $t1, $zero        # temp = current
    add  $t1, $t2, $zero        # current = next
    add  $t2, $t5, $t2          # next = temp + next

    # Increment counter and check
    addi $t3, $t3, 1            # counter++
    bne  $t3, $t0, fib_loop     # if counter != n, continue

    # Exit
    addi $v0, $zero, 10
    syscall


#==============================================================================
# Program 3: Factorial Calculation
# Calculates n! iteratively
#==============================================================================
    .text
    .globl factorial
factorial:
    addi $a0, $zero, 5          # n = 5
    addi $v0, $zero, 1          # result = 1
    addi $t0, $zero, 1          # counter = 1

fact_loop:
    # result = result * counter
    mul  $v0, $v0, $t0          # $v0 = $v0 * $t0

    # counter++
    addi $t0, $t0, 1

    # if counter <= n, continue
    slt  $t1, $a0, $t0          # $t1 = (n < counter)
    beq  $t1, $zero, fact_loop  # if n >= counter, continue

    # Store result and exit
    # 5! = 120 = 0x78
    addi $v0, $zero, 10
    syscall


#==============================================================================
# Program 4: Array Sum
# Sums elements of an array
#==============================================================================
    .data
array:
    .word 1, 2, 3, 4, 5, 6, 7, 8, 9, 10

    .text
    .globl array_sum
array_sum:
    la   $t0, array             # $t0 = array base address
    addi $t1, $zero, 10         # $t1 = array size
    add  $t2, $zero, $zero      # $t2 = sum = 0
    add  $t3, $zero, $zero      # $t3 = index = 0

sum_loop:
    # Calculate element address
    sll  $t4, $t3, 2            # $t4 = index * 4
    add  $t4, $t0, $t4          # $t4 = &array[index]

    # Load and add element
    lw   $t5, 0($t4)            # $t5 = array[index]
    add  $t2, $t2, $t5          # sum += array[index]

    # Increment index and check
    addi $t3, $t3, 1            # index++
    slt  $t4, $t3, $t1          # $t4 = (index < size)
    bne  $t4, $zero, sum_loop   # if index < size, continue

    # Result: sum = 55
    add  $v0, $zero, $t2        # return sum

    addi $v0, $zero, 10
    syscall


#==============================================================================
# Program 5: Bubble Sort
# Sorts an array using bubble sort algorithm
#==============================================================================
    .data
unsorted:
    .word 5, 2, 8, 1, 9, 3, 7, 4, 6, 0

    .text
    .globl bubble_sort
bubble_sort:
    la   $s0, unsorted          # $s0 = array base
    addi $s1, $zero, 10         # $s1 = n (array size)
    addi $s2, $zero, 0          # $s2 = i (outer loop)

outer_loop:
    # Check if outer loop complete
    addi $t0, $s1, -1           # $t0 = n - 1
    slt  $t1, $s2, $t0          # $t1 = (i < n-1)
    beq  $t1, $zero, sort_done  # if i >= n-1, done

    add  $s3, $zero, $zero      # $s3 = j (inner loop)
    sub  $t0, $t0, $s2          # $t0 = n - 1 - i

inner_loop:
    slt  $t1, $s3, $t0          # $t1 = (j < n-1-i)
    beq  $t1, $zero, next_outer # if j >= n-1-i, next outer

    # Load array[j] and array[j+1]
    sll  $t2, $s3, 2            # $t2 = j * 4
    add  $t3, $s0, $t2          # $t3 = &array[j]
    lw   $t4, 0($t3)            # $t4 = array[j]
    lw   $t5, 4($t3)            # $t5 = array[j+1]

    # Compare and swap if needed
    slt  $t6, $t5, $t4          # $t6 = (array[j+1] < array[j])
    beq  $t6, $zero, no_swap    # if not less, no swap

    # Swap
    sw   $t5, 0($t3)            # array[j] = array[j+1]
    sw   $t4, 4($t3)            # array[j+1] = temp

no_swap:
    addi $s3, $s3, 1            # j++
    j    inner_loop

next_outer:
    addi $s2, $s2, 1            # i++
    j    outer_loop

sort_done:
    # Array is now sorted: 0, 1, 2, 3, 4, 5, 6, 7, 8, 9
    addi $v0, $zero, 10
    syscall


#==============================================================================
# Program 6: Function Call Test
# Tests function calls using JAL and JR
#==============================================================================
    .text
    .globl function_test
function_test:
    # Main function
    addi $a0, $zero, 5          # argument 1 = 5
    addi $a1, $zero, 3          # argument 2 = 3

    jal  multiply               # call multiply(5, 3)
    # $v0 = 15

    add  $s0, $zero, $v0        # save result

    addi $a0, $zero, 7
    jal  square                 # call square(7)
    # $v0 = 49

    add  $s1, $zero, $v0        # save result

    addi $v0, $zero, 10
    syscall

# Function: multiply
# Multiplies two integers
# Input: $a0, $a1
# Output: $v0 = $a0 * $a1
multiply:
    add  $v0, $zero, $zero      # result = 0
    add  $t0, $zero, $zero      # counter = 0

mult_loop:
    beq  $t0, $a1, mult_done    # if counter == $a1, done
    add  $v0, $v0, $a0          # result += $a0
    addi $t0, $t0, 1            # counter++
    j    mult_loop

mult_done:
    jr   $ra                    # return

# Function: square
# Calculates x^2
# Input: $a0
# Output: $v0 = $a0 * $a0
square:
    add  $a1, $zero, $a0        # $a1 = $a0
    j    multiply               # tail call to multiply


#==============================================================================
# Program 7: Branch Prediction Test
# Tests various branch scenarios
#==============================================================================
    .text
    .globl branch_test
branch_test:
    # Test BEQ taken
    addi $t0, $zero, 5
    addi $t1, $zero, 5
    beq  $t0, $t1, beq_taken    # should be taken
    addi $s0, $zero, 1          # skipped

beq_taken:
    addi $s0, $zero, 1          # $s0 = 1 (executed)

    # Test BEQ not taken
    addi $t0, $zero, 5
    addi $t1, $zero, 3
    beq  $t0, $t1, beq_skip     # should not be taken
    addi $s1, $zero, 2          # $s1 = 2 (executed)

beq_skip:

    # Test BNE taken
    bne  $t0, $t1, bne_taken    # should be taken (5 != 3)
    addi $s2, $zero, 3          # skipped

bne_taken:
    addi $s2, $zero, 3          # $s2 = 3 (executed)

    # Test BGTZ
    addi $t0, $zero, 5
    bgtz $t0, bgtz_taken        # should be taken (5 > 0)
    addi $s3, $zero, 4          # skipped

bgtz_taken:
    addi $s3, $zero, 4          # $s3 = 4 (executed)

    # Test BLEZ
    addi $t0, $zero, -1
    blez $t0, blez_taken        # should be taken (-1 <= 0)
    addi $s4, $zero, 5          # skipped

blez_taken:
    addi $s4, $zero, 5          # $s4 = 5 (executed)

    # Test nested branches
    addi $t0, $zero, 10
    beq  $t0, $t0, outer_branch # always taken

outer_branch:
    beq  $t0, $t0, inner_branch # always taken

inner_branch:
    addi $s5, $zero, 6          # $s5 = 6

    addi $v0, $zero, 10
    syscall


#==============================================================================
# Program 8: Memory Access Patterns
# Tests various memory access patterns
#==============================================================================
    .data
    .align 2
mem_data:
    .space 256                  # 64 words of space

    .text
    .globl memory_test
memory_test:
    la   $s0, mem_data          # base address

    # Sequential word stores
    addi $t0, $zero, 0          # index
    addi $t1, $zero, 16         # count
    addi $t2, $zero, 0          # value

seq_write:
    sll  $t3, $t0, 2            # offset = index * 4
    add  $t3, $s0, $t3          # address
    sw   $t2, 0($t3)            # store
    addi $t2, $t2, 1            # value++
    addi $t0, $t0, 1            # index++
    slt  $t4, $t0, $t1          # index < count?
    bne  $t4, $zero, seq_write

    # Sequential word loads and sum
    add  $t5, $zero, $zero      # sum = 0
    addi $t0, $zero, 0          # index = 0

seq_read:
    sll  $t3, $t0, 2
    add  $t3, $s0, $t3
    lw   $t6, 0($t3)            # load
    add  $t5, $t5, $t6          # sum += loaded value
    addi $t0, $t0, 1
    slt  $t4, $t0, $t1
    bne  $t4, $zero, seq_read

    # $t5 = sum of 0 to 15 = 120

    # Byte access test
    addi $t0, $zero, 0x12345678
    sw   $t0, 0($s0)            # store word
    lb   $t1, 0($s0)            # load byte (little endian: 0x78)
    lb   $t2, 1($s0)            # load byte (0x56)
    lbu  $t3, 0($s0)            # load byte unsigned (0x78)

    # Halfword access
    lh   $t4, 0($s0)            # load halfword (0x5678)
    lhu  $t5, 0($s0)            # load halfword unsigned
    sh   $t5, 64($s0)           # store halfword

    addi $v0, $zero, 10
    syscall


#==============================================================================
# Expected Results Summary
#==============================================================================
#
# Program 1 (Basic Arithmetic):
#   $t2 = 8, $t3 = 2, $t4 = 1, $t5 = 7, $t6 = 6
#   $s0 = 15, $s1 = 0xFF, $s2 = 0x0F, $s5 = 20, $s6 = 2
#
# Program 2 (Fibonacci):
#   Memory[0x100] = 0
#   Memory[0x104] = 1
#   Memory[0x108] = 1
#   Memory[0x10C] = 2
#   Memory[0x110] = 3
#   ... (continues with Fibonacci sequence)
#
# Program 3 (Factorial):
#   $v0 = 120 (5!)
#
# Program 4 (Array Sum):
#   $v0 = 55
#
# Program 5 (Bubble Sort):
#   Array becomes: 0, 1, 2, 3, 4, 5, 6, 7, 8, 9
#
# Program 6 (Function Call):
#   $s0 = 15 (5 * 3)
#   $s1 = 49 (7 * 7)
#
# Program 7 (Branch Test):
#   $s0 = 1, $s1 = 2, $s2 = 3, $s3 = 4, $s4 = 5, $s5 = 6
#
# Program 8 (Memory Test):
#   Sum of 0-15 = 120
#   Byte loads return correct sign-extended values
