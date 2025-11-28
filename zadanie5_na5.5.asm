.data
	#prompts
	number_of_rounds: .asciiz "Ile rund chcesz rozegrac?\n"
	number_of_rounds_error: .asciiz "Liczba rund musi wybosic od 1 do 5!\n"
	game_mode: .asciiz "Jaki tryb?:\n1 - czlowiek vs komputer\n2 - komputer vs komputer\n"
	game_mode_error: .asciiz "Podano zly numer!\n"
	prompt_x_move: .asciiz "Na jakim polu chcesz postawic X?:\n"
	prompt_x_move_error_wrong_number: .asciiz "Musisz podac numemr od 1 do 9!\n"
	prompt_x_move_error_not_empty: .asciiz "Pole jest juz zajete!\n"
	winner_x: .asciiz "Koniec gry!\nWygral X\n"
	winner_o: .asciiz "Koniec gry!\nWygral O\n"
	score1: .asciiz "Wynik: "
	score2: .asciiz " - "
	tie_prompt: .asciiz "Remis!\n"
	newline: .asciiz "\n"
	
	#game components
	X: .asciiz "X"
	O: .asciiz "O"
	column: .asciiz "|"
	row: .asciiz "-----"
	board: .ascii "         "
	
	# $s0 - zapisuję liczbę rund to rozegrania
	# $s1 - zapisuje tryb rozgrywki
	# $s2 - zapisuje wynik gracza/komputera
	# $s3 - zapisuje wynik komputer
	
	# $t5 - używany do wczytywania planszy
	# $t6 - uzywany do wczytywania pola
	# $t8, $t9 - używany do iterowania po pętli
	
	minimax_prompt: .asciiz "skonczylem iteracje\n pole i wynik:\n"
	push_prompt: .asciiz "push\n"
	pop_prompt: .asciiz "pop\n"
	adres_powrotny: .asciiz "Moj adres powrotny: "
	zapis: .asciiz "Zapisuje adres powrotny: "
	wczytanie: .asciiz "Wczytalem adres powrotny: "
	minimize_prompt: .asciiz "Jestem minimize\n"
	running_maximize: .asciiz "Odpalam maximize\n"
	maximize_prompt: .asciiz "Jestem maximize\n"
	running_minimize: .asciiz "Odpalam minimize\n"
	return_minimize: .asiiz "Wrocilem do minimize\n"
	return_maximize: .asciiz "Wrocilem do maximize\n"
	
.text
main:	
	get_number_of_rounds:
		li $v0, 4
		la $a0, number_of_rounds
		syscall
		li $v0, 5
		syscall
		move $s0, $v0
		bgt $s0, 0, get_game_mode_greater_than_zero
		li $v0, 4
		la $a0, number_of_rounds_error
		syscall
		j get_number_of_rounds
		get_game_mode_greater_than_zero:
			ble $s0, 5, get_game_mode
			li $v0, 4
			la $a0, number_of_rounds_error
			syscall
			j get_number_of_rounds
	get_game_mode:
		li $v0, 4
		la $a0, game_mode
		syscall
		li $v0, 5
		syscall
		move $s1, $v0
		beq $s1, 1, run_game
		beq $s1, 2, run_game
		li $v0, 4
		la $a0, game_mode_error
		syscall
		j get_game_mode
	run_game:
	jal reset_board
	jal print_board
	jal game_loop
	
game_loop:
	jal x_move
	jal print_board
	jal check_winner
	jal check_tie
	jal o_move
	jal print_board
	jal check_winner
	jal check_tie
	j game_loop
	
x_move:
	beq $s1, 1, player_move
	j computer_move
	computer_move:
		li $s4, 88
		li $t1, 88
		addi $sp, $sp, 4
		sw $ra, 0($sp)
		jal run_minimax
		lw $ra 0($sp)
		subi $sp, $sp, 4
	
		#li $v0, 1
		#syscall
	
		la $t5, board
		add $t5, $t5, $s6
		li $t3, 88
		sb $t3, 0($t5)
		jr $ra
	player_move:
		li $v0, 4
		la $a0, prompt_x_move
		syscall
		li $v0, 5
		syscall
		move $t2, $v0
		x_move_check:
			bge $t2, 1, x_move_second_check
			li $v0, 4
			la $a0, prompt_x_move_error_wrong_number
			syscall
			j x_move
		x_move_second_check:
			ble $t2, 9 check_if_empty
			li $v0, 4
			la $a0, prompt_x_move_error_wrong_number
			syscall
			j x_move
		check_if_empty:
			la $t5, board
			add $t5, $t5, $t2
			subi $t5, $t5, 1
			lb $t6 0($t5) 
			beq $t6, 32, update_board_x_move
			li $v0, 4
			la $a0, prompt_x_move_error_not_empty
			syscall
			j x_move
		update_board_x_move:
			la $t5, board
			add $t5, $t5, $t2
			subi $t5, $t5, 1
			li $t3, 88
			sb $t3, 0($t5)
		jr $ra

o_move:
	li $s4, 79
	li $t1, 79
	addi $sp, $sp, 4
	sw $ra, 0($sp)
	jal run_minimax
	lw $ra 0($sp)
	subi $sp, $sp, 4
	
	#li $v0, 1
	#syscall
	
	la $t5, board
	add $t5, $t5, $s6
	li $t3, 79
	sb $t3, 0($t5)
	jr $ra

print_board:
	la $t5, board
	li $t8, 0
	print_loop_row:
		li $t9, 0
		print_loop_column:
			lb $t6, 0($t5)
			li $v0, 11
			move $a0, $t6
			syscall
			addi $t5, $t5, 1
			addi $t9, $t9, 1
			bgt $t9, 2, exit_print_loop_column
			li $v0, 4
			la $a0, column
			syscall
			j print_loop_column
		exit_print_loop_column:
			li $v0, 4
			la $a0, newline
			syscall
			addi $t8, $t8, 1
			bgt $t8, 2, exit_print_loop_row
			li $v0, 4
			la $a0, row
			syscall
			li $v0, 4
			la $a0, newline
			syscall
			j print_loop_row
	exit_print_loop_row:
		li $v0, 4
		la $0, newline
		syscall
		jr $ra
		
check_winner:
	#check rows
	la $t5, board
	li $t9, 0
	row_loop:
		lb $t6, 0($t5)
		lb $t7, 1($t5)
		lb $t8, 2($t5)
		#check if similiar symbols 
		bne $t6, $t7, next_row
		bne $t7, $t8, next_row
		#check whos the winner
		beq $t6, 88, x_winner
		beq $t6, 79, o_winner
		next_row:
			addi $t5, $t5, 3
			addi $t9, $t9, 1
			blt $t9, 3, row_loop
	#check columns
	la $t5, board
	li $t9, 0
	column_loop:
		lb $t6, 0($t5)
		lb $t7, 3($t5)
		lb $t8, 6($t5)
		#check if similiar symbols 
		bne $t6, $t7, next_column
		bne $t7, $t8, next_column
		#check whos the winner
		beq $t6, 88, x_winner
		beq $t6, 79, o_winner
		next_column:
			addi $t5, $t5, 1
			addi $t9, $t9, 1
			blt $t9, 3, column_loop
	#check diagonal
	la $t5, board
	lb $t6, 0($t5)
	lb $t7, 4($t5)
	lb $t8, 8($t5)
	#check if similiar symbols
	bne $t6, $t7, next_diagonal
	bne $t7, $t8, next_diagonal
	#check whos the winner
	beq $t6, 88, x_winner
	beq $t6, 79 o_winner
	next_diagonal:
	lb $t6, 2($t5)
	lb $t7, 4($t5)
	lb $t8, 6($t5)
	#check if similiar symbols
	bne $t6, $t7, no_winner
	bne $t7, $t8, no_winner
	#check whos the winner
	beq $t6, 88, x_winner
	beq $t6, 79, o_winner
	no_winner:
		jr $ra

x_winner:
	li $v0, 4
	la $a0, winner_x
	syscall
	addi $s2, $s2, 1
	j print_score
	
o_winner:
	li $v0, 4
	la $a0, winner_o
	syscall
	addi $s3, $s3, 1
	j print_score
	
check_tie:
	la $t5, board
	li $t9, 0
	check_tie_loop:
		lb $t6, 0($t5)
		beq $t6, 32, no_tie
		addi $t5, $t5, 1
		addi $t9, $t9, 1
		blt $t9, 9, check_tie_loop
		j tie
	no_tie:
		jr $ra
	tie:
		li $v0, 4
		la $a0, tie_prompt
		syscall
		j print_score
	
print_score:
	li $v0, 4
	la $a0, score1
	syscall
	li $v0, 1
	move $a0, $s2
	syscall
	li $v0, 4
	la $a0, score2
	syscall
	li $v0, 1
	move $a0, $s3
	syscall
	li $v0, 4
	la $a0, newline
	syscall
	subi $s0, $s0, 1
	bgt $s0, 0, run_game
	j end_game
	
reset_board:
	la $t5, board
	li $t6, 32
	sb $t6, 0($t5)
	sb $t6, 1($t5)
	sb $t6, 2($t5)
	sb $t6, 3($t5)
	sb $t6, 4($t5)
	sb $t6, 5($t5)
	sb $t6, 6($t5)
	sb $t6, 7($t5)
	sb $t6, 8($t5)
	jr $ra
	
end_game:
	li $v0, 10
	syscall
	
# MINIMAX

# $s4 = 88 - szukanie ruchu dla X
# $s4 = 79 - szukanie ruchu dla O
# $s5 - adres planszy
# $s6 - optymalny ruch
# $s7 - optymalny wynik

# $t0 - głębokość
# $t1 - symbol do postawienia
# $t6 - bit pola
# $t3 - aktualny wynik

run_minimax:

	#li $v0, 4
	#la $a0, adres_powrotny
	#syscall
	#li $v0, 1
	#move $a0, $ra
	#syscall
	#li $v0, 4
	#la $a0, newline
	#syscall
	
	#li $v0, 4
	#la $a0, zapis
	#syscall
	#li $v0, 1
	#move $a0, $ra
	#syscall
	#li $v0, 4
	#la $a0, newline
	#syscall
	
	addi $sp, $sp, 4
	sw $ra 0($sp)
	jal minimax_empty_board
	la $s5, board
	li $t0, 0	# startowa głebkość to 0
	li $s6, 0	# startowe optyamlne pole to 0
	li $s7, -100	# startowy optymalny wynik to -100
	li $t9, 0
	run_minimax_loop:
		lb $t6, 0($s5)
		bne $t6, 32, minimax_next_square
		sb $t1, 0($s5)
		#jal print_board
		li $t3, -99 # przyjmujemy że -99 to NULL
		jal minimax_check_winner
		bne $t3, -99, minimax_evaluate
		jal minimax_check_tie
		bne $t3, -99, minimax_evaluate
		jal minimax_push
		jal minimax_change_symbol
		
		#li $v0, 4
		#la $a0, running_minimize
		#syscall
		
		jal minimize
		
		#li $v0, 5
		#syscall
		
		jal minimax_pop
		j minimax_evaluate
		minimax_evaluate:
			li $t8, 32
			sb $t8, 0($s5)
			bgt $t3, $s7, minimax_update_score
			j minimax_next_square
			minimax_update_score:
				move $s7, $t3
				move $s6, $t9
				j minimax_next_square
		minimax_next_square:
			addi $t9, $t9, 1
			addi $s5, $s5, 1
			blt $t9, 9, run_minimax_loop
			lw $ra 0($sp)
			sw $zero 0($sp)
			subi $sp, $sp, 4
			jr $ra

maximize:
	#li $v0, 4
	#la $a0, maximize_prompt
	#syscall

	#li $v0, 4
	#la $a0, adres_powrotny
	#syscall
	#li $v0, 1
	#move $a0, $ra
	#syscall
	#li $v0, 4
	#la $a0, newline
	#syscall
	
	#li $v0, 4
	#la $a0, zapis
	#syscall
	#li $v0, 1
	#move $a0, $ra
	#syscall
	#li $v0, 4
	#la $a0, newline
	#syscall
	
	addi $sp, $sp, 4
	sw $ra, 0($sp)
	la $s5, board
	li $s7, -100
	li $t9, 0
	addi $t0, $t0, 1
	maximize_loop:
		lb $t6, 0($s5)
		bne $t6, 32 maximize_next_square
		sb $t1, 0($s5)
		#jal print_board
		li $t3, -99 # przyjmujemy że -99 to NULL
		jal minimax_check_winner
		bne $t3, -99, maximize_evaluate
		jal minimax_check_tie
		bne $t3, -99 maximize_evaluate
		jal minimax_push
		jal minimax_change_symbol
		
		#li $v0, 4
		#la $a0, running_minimize
		#syscall
		
		jal minimize
		
		#li $v0, 4
		#la $a0, return_maximize
		#syscall
		
		jal minimax_pop
		j maximize_evaluate
		maximize_evaluate:
			li $t8, 32
			sb $t8 0($s5)
			bgt $t3, $s7, maximize_update_score
			j maximize_next_square
			maximize_update_score:
				move $s7, $t3
				j maximize_next_square
		maximize_next_square:
			addi $t9, $t9, 1
			addi $s5, $s5, 1
			blt $t9, 9, maximize_loop
			move $t3, $s7
			lw $ra, 0($sp)
			sw $zero, 0($sp)
			subi $sp, $sp, 4
			
			#li $v0, 4
			#la $a0, wczytanie
			#syscall
			#li $v0, 1
			#move $a0, $ra
			#syscall
			#li $v0, 4
			#la $a0, newline
			#syscall
			
			jr $ra

minimize:

	#li $v0, 4
	#la $a0, minimize_prompt
	#syscall

	#li $v0, 4
	#la $a0, adres_powrotny
	#syscall
	#li $v0, 1
	#move $a0, $ra
	#syscall
	#li $v0, 4
	#la $a0, newline
	#syscall
	
	#li $v0, 4
	#la $a0, zapis
	#syscall
	#li $v0, 1
	#move $a0, $ra
	#syscall
	#li $v0, 4
	#la $a0, newline
	#syscall
		
	addi $sp, $sp, 4
	sw $ra, 0($sp)
	la $s5, board
	li $s7, 100
	li $t9, 0
	minimize_loop:
		lb $t6, 0($s5)
		bne $t6, 32 minimize_next_square
		sb $t1, 0($s5)
		#jal print_board
		li $t3, 99 # przyjmujemy że wartośc 99 to NULL
		jal minimax_check_winner
		bne $t3, 99 minimize_evaluate
		jal minimax_check_tie
		bne $t3, 99 minimize_evaluate
		jal minimax_push
		jal minimax_change_symbol
		
		#li $v0, 4
		#la $a0, running_maximize
		#syscall
		
		jal maximize
		
		#li $v0, 4
		#la $a0, return_minimize
		#syscall
		
		jal minimax_pop
		j minimize_evaluate
		minimize_evaluate:
			li $t8, 32
			sb $t8, 0($s5)
			blt $t3, $s7, minimize_update_score
			j minimize_next_square
			minimize_update_score:
				move $s7, $t3
				j minimize_next_square
		minimize_next_square:
			addi $t9, $t9, 1
			addi $s5, $s5, 1
			blt $t9, 9, minimize_loop
			move $t3, $s7
			lw $ra, 0($sp)
			sw $zero, 0($sp)
			subi $sp, $sp, 4
			
			#li $v0, 4
			#la $a0, wczytanie
			#syscall
			#li $v0, 1
			#move $a0, $ra
			#syscall
			#li $v0, 4
			#la $a0, newline
			#syscall
			
			jr $ra

minimax_push:
	#li $v0, 4
	#la $a0, push_prompt
	#syscall
	# kolejnośc wstawiania:
	addi $sp, $sp, 4
	sw $t9, 0($sp)	# numer iteracji
	addi $sp, $sp, 4
	sw $s5, 0($sp)	# adres iteracji
	addi $sp, $sp, 4
	sw $s7, 0($sp)	# optymalny wynik
	addi $sp, $sp, 4
	sw $t1, 0($sp)	# symbol do postawienia
	addi $sp, $sp, 4
	sw $t0, 0($sp)	# głębokość
	jr $ra
minimax_pop:
	#li $v0, 4
	#la $a0, pop_prompt
	#syscall
	#addi $a0, $a0, 1
	# kolejnośc wczytywania:
	lw $t0, 0($sp)	# głębokość
	sw $zero 0($sp)
	subi $sp, $sp, 4
	lw $t1, 0($sp)	# symbol do postawienia
	sw $zero 0($sp)
	subi $sp, $sp, 4
	lw $s7, 0($sp)	# optymalny wynik
	sw $zero 0($sp)
	subi $sp, $sp, 4
	lw $s5, 0($sp)	# adres iteracji
	sw $zero 0($sp)
	subi $sp, $sp, 4
	lw $t9, 0($sp)	# numer iteracji
	sw $zero 0($sp)
	subi $sp, $sp, 4
	jr $ra
	
minimax_check_winner:
	#check rows
	la $t4, board
	li $t8, 0
	minimax_row_loop:
		lb $t5, 0($t4)
		lb $t6, 1($t4)
		lb $t7, 2($t4)
		#check if similiar symbols 
		bne $t5, $t6, minimax_next_row
		bne $t6, $t7, minimax_next_row
		#check whos the winner
		beq $t5, 88, minimax_x_winner
		beq $t5, 79, minimax_o_winner
		minimax_next_row:
			addi $t4, $t4, 3
			addi $t8, $t8, 1
			blt $t8, 3, minimax_row_loop
	#check columns
	la $t4, board
	li $t8, 0
	minimax_column_loop:
		lb $t5, 0($t4)
		lb $t6, 3($t4)
		lb $t7, 6($t4)
		#check if similiar symbols 
		bne $t5, $t6, minimax_next_column
		bne $t6, $t7, minimax_next_column
		#check whos the winner
		beq $t6, 88, minimax_x_winner
		beq $t6, 79, minimax_o_winner
		minimax_next_column:
			addi $t4, $t4, 1
			addi $t8, $t8, 1
			blt $t8, 3, minimax_column_loop
	#check diagonal
	la $t4, board
	lb $t5, 0($t4)
	lb $t6, 4($t4)
	lb $t7, 8($t4)
	#check if similiar symbols
	bne $t5, $t6, minimax_next_diagonal
	bne $t6, $t7, minimax_next_diagonal
	#check whos the winner
	beq $t5, 88, minimax_x_winner
	beq $t5, 79 minimax_o_winner
	minimax_next_diagonal:
	lb $t5, 2($t4)
	lb $t6, 4($t4)
	lb $t7, 6($t4)
	#check if similiar symbols
	bne $t5, $t6, minimax_no_winner
	bne $t6, $t7, minimax_no_winner
	#check whos the winner
	beq $t5, 88, minimax_x_winner
	beq $t5, 79, minimax_o_winner
	minimax_no_winner:
		jr $ra
minimax_x_winner:
	beq $s4, 88, give_ten_points_x
	li $t3, -10
	add $t3, $t3, $t0
	jr $ra
	give_ten_points_x:
		li $t3, 10
		sub $t3, $t3, $t0
		jr $ra
minimax_o_winner:
	beq $s4, 79, give_ten_points_o
	li $t3, -10
	add $t3, $t3, $t0
	jr $ra
	give_ten_points_o:
		li $t3, 10
		sub $t3, $t3, $t0
		jr $ra
minimax_check_tie:
	#check if theres an empty space
	la $t4, board
	li $t8, 0
	minimax_tie_loop:
		lb $t6, 0($t4)
		beq $t6, 32, minimax_no_tie
		addi $t4, $t4, 1
		addi $t8, $t8, 1
		blt $t8, 9, minimax_tie_loop
	li $t3, 0
	jr $ra 
	minimax_no_tie:
		jr $ra
		
minimax_change_symbol:
	beq $t1, 79, o_to_x
	li $t1, 79
	jr $ra
	o_to_x:
		li $t1, 88
		jr $ra

minimax_empty_board:
	la $t4, board
	li $t8, 0
	empty_board_loop:
		lb $t6, 0($t4)
		bne $t6, 32, not_empty
		addi $t4, $t4, 1
		addi $t8, $t8, 1
		blt $t8, 9, empty_board_loop
		li $v0, 30
		syscall
		li $v0, 40
		move $a1, $a0
		li $a0, 0
		syscall
		li $v0, 42
		li $a1, 9
		syscall
		move $s6, $a0
		lw $ra, 0($sp)
		sw $zero, 0($sp)
		subi $sp, $sp, 4
		jr $ra
	not_empty:
		jr $ra
