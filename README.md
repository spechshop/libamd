# libamd

Biblioteca estática de detecção de atendimento automatizado para Linux x86-64
com AVX2 e FMA. A API C recebe PCM16LE mono a 8 kHz em blocos de 160 amostras
(20 ms). Um modelo pode ser compartilhado entre sessões independentes.

## Compilar com musl

Com o toolchain musl no `PATH` e Python 3, `patch`, `make` e Binutils disponíveis:

```sh
make CC=x86_64-linux-musl-gcc CXX=x86_64-linux-musl-g++ AR=x86_64-linux-musl-ar all example check
```

A biblioteca fica em `build/x86_64-linux-musl/libamd_embedded.a`, e o exemplo
C fica em `build/x86_64-linux-musl/example`. Para usar o toolchain padrão do
host, rode `make all example check`. Os resultados ficam separados pelo alvo
do compilador.

## Uso da biblioteca

Compile o consumidor com os [headers públicos](amd-native-final/include) e
faça o link da biblioteca estática com o linker C++ do mesmo toolchain.
Para inicializar o modelo embutido, use
`amd_model_create(".", "model/model.ort", NULL, &model)`. Esses nomes selecionam
recursos gravados em memória somente leitura no binário.

```sh
build/x86_64-linux-musl/example . model/model.ort - < entrada.pcm16le
```

Para integrar o fluxo de áudio, consulte o [contrato da ABI C](amd-native-final/RELATORIO.md).
Crie o modelo fora do caminho crítico e uma sessão por chamada. Sinalize os
blocos gerados por PLC por meio da [API de entrada](amd-native-final/include/amd_native_plc.h).

## Origem do build

O [pacote original](amd-native-final/README.md) preserva fontes, banco
fonético, pesos, artefatos e manifesto SHA-256 do perfil `53762aede5c8`.
`make verify` confere os arquivos aprovados. A etapa em `amd-embedded/` gera
uma biblioteca derivada que carrega os mesmos bytes direto da memória. Em
musl, o núcleo também é recompilado a partir dos fontes congelados, com os
parâmetros da receita aprovada.

O psampler pode usar essa biblioteca por meio da ABI C. Para o SPC, o ponto
de entrada de build é `amd-embedded/build.py`, com `amd-native-final` como
diretório do pacote e `--cc`, `--cxx` e `--ar` para indicar o toolchain.

Os avisos do pacote original estão em [licenças](amd-native-final/licencas).
Os arquivos de build reaproveitados do psampler acompanham a
[licença original](amd-embedded/LICENSE).
