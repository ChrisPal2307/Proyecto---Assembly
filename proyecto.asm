
.model small
.data
desp db ?
len dw ? 
esCifrado db ?
cadena db 35 dup(?)
msg1 db 'Bienvenido al programa $'
msg2 db 10, 13, '1. Cifrar texto $'
msg3 db 10, 13, '2. Descifrar texto $'
msg4 db 10, 13, '3. Salir $'    
msg5 db 10, 13, 'Error, ingrese un maximo de 35 caracteres $' 
msg7 db 10, 13, 'Texto resultante: $'
msg8 db 10, 13, 'Ingrese el texto a cifrar: $'
msg9 db 10, 13, 'Ingrese el numero de desplazamiento (1-5): $'
msg10 db 10, 13, 'Error, ingrese un desplazamiento valido $'
msg11 db 10, 13, 'Seleccione una opcion(1-3): $'
msg12 db 10, 13, 'Por favor, seleccione una opcion valida $'
msg13 db 10, 13, 'Ingrese el texto a descifrar: $'
.stack
.code
.startup


mov ax,0000h
mov bx,0000h
mov cx,0000h
mov dx,0000h
mov si, 0

mov ah, 09h
    lea dx, msg1
    int 21h 
      
mostrarOpciones: 
    mov ah, 09h
    lea dx, msg2
    int 21h
    mov ah, 09h
    lea dx, msg3
    int 21h
    mov ah, 09h
    lea dx, msg4
    int 21h
    
ValidarOpcion:
    mov ah, 09h
    lea dx, msg11
    int 21h
    
    ; Leer la opción del usuario
    mov ah, 01h
    int 21h
    
    ; Validar la opción ingresada
    cmp al, '1'
    je ingresarTextoACifrar
    cmp al, '2'
    je ingresarTextoADescifrar
    cmp al, '3'
    je finalizar
    

    ; Si no es válida, mostrar error y repetir
    mov ah, 09h
    lea dx, msg12
    int 21h
   
    
    jmp ValidarOpcion
    
ingresarTextoADescifrar:
    mov ah, 09h
    lea dx, msg13
    int 21h
    mov esCifrado, 0
    jmp inicializarCadena  

ingresarTextoACifrar:
    mov ah, 09h
    lea dx, msg8
    int 21h
    mov esCifrado, 1
    jmp inicializarCadena 
        
inicializarCadena:
    mov ah, 01h
    int 21h
    cmp al, 0Dh
    jz solicitudDesplazamiento
    mov cadena[si], al
    add si, 1
    cmp si, 35
    jz solicitudDesplazamiento 
    jmp inicializarCadena
    

solicitudDesplazamiento:
    mov cadena[si], '$'
    mov len, si
    mov si, 0
    add len, 1
    
    mov ah, 09h
    lea dx, msg9
    int 21h
    
    mov ah, 01h
    int 21h
    
    ; Validar que sea un dígito entre 1-5
    cmp al, '1'
    jb error_desplazamiento   ; Si es menor que '1'
    cmp al, '5'
    ja error_desplazamiento   ; Si es mayor que '5'
    
    ; Conversión de ASCII a valor numérico y almacenar
    sub al, 30h              ; Convertir ASCII a número
    mov desp, al             ; Guardar en variable desplazamiento
    
    ; Mensaje de confirmación
    mov ah, 09h
    lea dx, msg7             
    int 21h
    cmp esCifrado, 1
    jz cifradoDeCadena
    jnz descifradoDeCadena
    
    
descifradoDeCadena:
    add si, 1
    cmp si, len
    jz imprimirTextoD  
    mov al, cadena[si]
    jmp DescifradoCaracter

DescifradoCaracter:
    cmp al, 'A'
    jb descifradoDeCadena    ;si no es letra, continua con el siguiente

    cmp al, 'Z'
    ja verificarMinusculasD
    
    sub al, 'A'
    sub al, desp
    cmp al, 0
    JB modularMayusculaD
    
    add al, 'A'
    mov cadena[si], al
    jmp descifradoDeCadena
    
modularMayusculaD:
    add al, 26
    add al, 'A'
    mov cadena[si], al
    jmp descifradoDeCadena
    
verificarMinusculasD:
    cmp al, 'a'
    jb descifradoDeCadena

    cmp al, 'z'
    ja descifradoDeCadena
    
    sub al, 'a'
    sub al, desp
    
    cmp al, 0
    JB modularMinusculaD
    
    add al, 'a'
    mov cadena[si], al
    jmp descifradoDeCadena
    
modularMinusculaD:
    add al, 26
    add al, 'a'
    mov cadena[si], al
    jmp descifradoDeCadena
    
    
imprimirTextoD:
    mov ah, 09h         ; Función imprimir cadena
    lea dx, cadena      ; DX = dirección de la cadena
    int 21h
    
    mov ah, 02h
    mov dl, 10          
    int 21h
    mov dl, 13
    int 21h
    mov si, 0
    
    jmp mostrarOpciones
    
    
    
cifradoDeCadena:
    add si, 1
    cmp si, len
    jz imprimirTexto  
    mov al, cadena[si]
    jmp cifradoCaracter
    
cifradoCaracter:
    cmp al, 'A'
    jb cifradoDeCadena

    cmp al, 'Z'
    ja verificarMinusculas
    
    sub al, 'A'
    add al, desp
    cmp al, 25
    JA modularMayuscula
    
    add al, 'A'
    mov cadena[si], al

    jmp cifradoDeCadena 
     

modularMayuscula:
    sub al, 26
    add al, 'A'
    mov cadena[si], al
    jmp cifradoDeCadena
    
verificarMinusculas:
    cmp al, 'a'
    jb cifradoDeCadena

    cmp al, 'z'
    ja cifradoDeCadena
    
    sub al, 'a'
    add al, desp
    
    cmp al, 25
    JA modularMinuscula
    
    add al, 'a'
    mov cadena[si], al
    jmp cifradoDeCadena

modularMinuscula:
    sub al, 26
    add al, 'a'
    mov cadena[si], al
    jmp cifradoDeCadena
   

error_desplazamiento:
    mov ah, 09h
    lea dx, msg10
    int 21h
    jmp solicitudDesplazamiento
    
imprimirTexto:
    mov ah, 09h         ; Función imprimir cadena
    lea dx, cadena      ; DX = dirección de la cadena
    int 21h
    
    mov ah, 02h
    mov dl, 10          
    int 21h
    mov dl, 13
    int 21h
    mov si, 0
    
    jmp mostrarOpciones
     

finalizar:
    .exit
    end
    

