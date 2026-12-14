[org 0x100]

jmp start

state: db 0
mode: db 1
period: dw 0
lastTick: dw 0
seed: dw 0
best: dw 0
scoreVar: dw 0
length: dw 0
fruitlocation: dw 0
dir: dw 1
turn1: dw 0
turn2: dw 0


titleText: db 'S N A K E',0
pointsText: db 'SCORE',0
bestText: db 'BEST',0
paceText: db 'SPEED',0
slowText: db 'SLOW',0
normalText: db 'NORMAL',0
fastText: db 'FAST',0
modes: dw slowText,normalText,fastText
footer: db 'ARROWS / WASD   Move      P   Pause      R   Reset      ESC   Quit',0
readyText: db 'S N A K E',0
pausedText: db 'P A U S E D',0
lostText: db 'G A M E   O V E R',0
wonText: db 'B O A R D   C L E A R',0
headings: dw readyText,0,pausedText,lostText,wonText
selectText: db '1 Slow      2 Normal      3 Fast',0
startText: db '[ SPACE TO PLAY ]',0
resumeText: db '[ SPACE TO RESUME ]',0
againText: db '[ SPACE TO RETRY ]',0
hintText: db 'Eat the diamond. Avoid the walls.',0
pauseHint: db 'Use arrows or WASD to steer.',0
finalText: db 'Final score',0

board: times 1760 db 0
location: times 1560 dw 0
frame: times 2000 dw 0

ticks:
push es
mov ax,0x40
mov es,ax
mov dx,[es:0x6c]
pop es
ret

readTurn:
mov dx,1
cmp ah,0x4d
je enqueue
cmp al,'d'
je enqueue
mov dx,-1
cmp ah,0x4b
je enqueue
cmp al,'a'
je enqueue
mov dx,-80
cmp ah,0x48
je enqueue
cmp al,'w'
je enqueue
mov dx,80
cmp ah,0x50
je enqueue
cmp al,'s'
je enqueue
ret

enqueue:
mov bx,turn1
mov ax,[dir]
cmp word[bx],0
je validate
mov ax,[bx]
mov bx,turn2
cmp word[bx],0
jne ignore

validate:
cmp ax,dx
je ignore
neg ax
cmp ax,dx
je ignore
mov [bx],dx

ignore:
ret

reset:
push ds
pop es
mov byte[state],0
mov word[scoreVar],0
mov word[dir],1
mov word[turn1],0
mov word[turn2],0
mov di,board
mov cx,1760
mov al,1
rep stosb
mov di,board+81
mov bx,20
xor ax,ax

clearRow:
mov cx,78
rep stosb
add di,2
dec bx
jnz clearRow
mov word[length],4
mov di,location
mov bx,920
mov cx,4

initialBody:
mov byte[board+bx],2
mov ax,bx
stosw
dec bx
loop initialBody
call generateFruit

speed:
mov ax,[scoreVar]
xor dx,dx
mov bx,5
div bx
jmp adjustSpeed

startingSpeed:
xor ax,ax

adjustSpeed:
xor bx,bx
mov bl,[mode]
add ax,bx
mov bx,5
sub bx,ax
cmp bx,2
jge setPeriod
mov bx,2

setPeriod:
mov [period],bx
ret

moveSnake:
push ds
pop es
mov ax,[turn1]
or ax,ax
jz straight
mov [dir],ax
mov ax,[turn2]
mov [turn1],ax
mov word[turn2],0

straight:
mov bx,[location]
add bx,[dir]
mov cx,[length]
mov si,cx
shl si,1
sub si,2
mov di,[location+si]
cmp bx,[fruitlocation]
je grow
cmp bx,di
je vacate
cmp byte[board+bx],0
jne crashed

vacate:
mov byte[board+di],0
dec cx
jmp shiftBody

grow:
inc word[length]
inc word[scoreVar]
mov ax,[scoreVar]
cmp ax,[best]
jbe shiftBody
mov [best],ax

shiftBody:
mov si,cx
shl si,1
add si,location-2
mov di,si
add di,2
std
rep movsw
cld
mov [location],bx
mov byte[board+bx],2
cmp bx,[fruitlocation]
jne moved
call speed
cmp word[length],1560
je victory
call generateFruit

moved:
ret

crashed:
mov byte[state],3
ret

victory:
mov byte[state],4
mov word[fruitlocation],0
ret

generateFruit:
mov ax,[seed]
mov bx,25173
mul bx
add ax,13849
mov [seed],ax
mov bx,1560
sub bx,[length]
mul bx
mov bx,80

findCell:
inc bx
cmp byte[board+bx],0
jne findCell
sub dx,1
jnc findCell
mov [fruitlocation],bx
ret

printBorders:
mov ax,0xb800
mov es,ax
mov di,320
mov ax,0x6620
mov cx,80
rep stosw
mov cx,20

sideBorders:
mov word[es:di],ax
mov word[es:di+158],ax
add di,160
loop sideBorders
mov cx,80
rep stosw
push ds
pop es
ret

draw:
push ds
pop es
mov di,frame
mov ax,0x0020
mov cx,2000
rep stosw
mov di,frame+6
mov si,titleText
mov ah,0x06
call putString
mov di,frame+40
mov si,pointsText
mov ah,0x06
call putString
add di,4
mov ax,[scoreVar]
call number
mov di,frame+74
mov si,bestText
mov ah,0x06
call putString
add di,4
mov ax,[best]
call number
mov di,frame+106
mov si,paceText
mov ah,0x06
call putString
add di,4
xor bx,bx
mov bl,[mode]
shl bx,1
mov si,[modes+bx]
mov ah,0x06
call putString
mov di,frame+138
mov cx,6
sub cx,[period]
mov ax,0x06db

meter:
stosw
inc di
inc di
loop meter
mov di,frame+3854
mov si,footer
mov ah,0x06
call putString

call printSnake
call printFruit
cmp byte[state],1
je display
call panel

display:
mov ax,0xb800
mov es,ax
mov si,frame
mov di,0
mov cx,160
rep movsw
mov si,frame+482
mov di,482
mov dx,20

displayRow:
mov cx,78
rep movsw
add si,4
add di,4
dec dx
jnz displayRow
mov si,frame+3840
mov di,3840
mov cx,80
rep movsw
push ds
pop es
ret

printSnake:
mov si,location
mov cx,[length]
mov ah,0x06
mov al,'+'

printingLoop:
mov di,[si]
shl di,1
mov word[frame+320+di],ax
mov al,'*'
add si,2
loop printingLoop
ret

printFruit:
mov di,[fruitlocation]
cmp di,0
je noFruit
shl di,1
mov word[frame+320+di],0x0604

noFruit:
ret

panel:
mov di,frame+1314
mov dx,10

panelRow:
mov ax,0x0020
cmp dx,10
je accent
cmp dx,1
jne fillPanel

accent:
mov ax,0x06cd

fillPanel:
mov cx,46
rep stosw
add di,68
dec dx
jnz panelRow
xor bx,bx
mov bl,[state]
shl bx,1
mov si,[headings+bx]
mov di,frame+1680
mov ah,0x06
call centered
cmp byte[state],2
je pausePanel
mov di,frame+2288
mov si,selectText
mov ah,0x06
call putString
cmp byte[state],0
je welcome
mov di,frame+1984
mov si,finalText
mov ah,0x06
call putString
add di,4
mov ax,[scoreVar]
call number
mov si,againText
jmp prompt

welcome:
mov di,frame+1966
mov si,hintText
mov ah,0x06
call putString
mov si,startText
jmp prompt

pausePanel:
mov di,frame+1972
mov si,pauseHint
mov ah,0x06
call putString
mov si,resumeText

prompt:
mov di,frame+2640
mov ah,0x06

centered:
mov bx,si
sub di,frame

measure:
cmp byte[bx],0
je centerDone
dec di
inc bx
jmp measure

centerDone:
inc di
and di,0xfffe
add di,frame

putString:
putChar:
lodsb
or al,al
jz printed
stosw
jmp putChar

printed:
ret

number:
xor cx,cx
mov bx,10

digits:
xor dx,dx
div bx
push dx
inc cx
or ax,ax
jnz digits

printDigit:
pop ax
add al,'0'
mov ah,0x06
stosw
loop printDigit
ret

start:
cld
push cs
pop ds
mov ax,3
int 0x10
mov ah,1
mov cx,0x2000
int 0x10
mov ax,0x1010
mov bx,0x14
mov dh,63
mov ch,32
mov cl,0
int 0x10
call printBorders
call ticks
mov [seed],dx
call reset

redraw:
call draw
call ticks
mov [lastTick],dx

poll:
mov ah,1
int 0x16
jz checkTime
xor ah,ah
int 0x16
cmp al,27
je quit
cmp al,'A'
jb controls
or al,0x20

controls:
cmp al,'r'
je restart
cmp al,'p'
je toggle
cmp al,' '
je toggle
cmp al,13
je toggle
cmp byte[state],1
je steer
cmp byte[state],2
je checkTime
sub al,'1'
cmp al,2
ja checkTime
mov [mode],al
call startingSpeed
jmp redraw

restart:
call reset
jmp redraw

toggle:
cmp byte[state],1
jne resume
mov byte[state],2
jmp redraw

resume:
cmp byte[state],3
jb beginRound
call reset

beginRound:
mov byte[state],1
jmp redraw

quit:
mov ax,3
int 0x10
mov ax,0x4c00
int 0x21

steer:
call readTurn

checkTime:
cmp byte[state],1
jne idle
call ticks
sub dx,[lastTick]
cmp dx,[period]
jb idle
call moveSnake
jmp redraw

idle:
sti
hlt
jmp poll
