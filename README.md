# Transpilador PHP -> Perl

## Pré-requisitos para rodar o projeto:
  - Ter o GCC, Flex e Bison instalados na máquina.

## No Linux:
```bash
sudo apt install flex bison gcc
```

### Para gerar os analisadores:

```bash
bison -d syntax.y
```

```bash
flex lexer.l
```

### Compila os arquivos e gera o executável:

```bash
gcc -o transpilador lex.yy.c syntax.tab.c -lfl
```
--- 

### Depois:

```bash
./transpilador exemplo.php > saida.pl
```

### Executar o código em Perl:

```bash
perl saida.pl
```
