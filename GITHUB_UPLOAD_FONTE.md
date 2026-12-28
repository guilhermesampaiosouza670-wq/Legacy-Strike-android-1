# Enviar a fonte e gerar o APK

## 1. Colocar a fonte no repositório

1. Baixe o arquivo `ECOS_DE_SANTA_BRUMA_SOURCE.tar.gz) na conversa.
2. Abra este repositório no GitHub.
3. Use **Add file → Upload files**.
4. Envie o arquivo com o nome exato `ecos-de-santa-bruma-source.tar.gz`.
5. Faça o commit diretamente na branch `main`.

O arquivo está compactado e inclui a pasta do projeto Unity. Não extraia nem renomeie antes de enviar.

## 2. Conferir validação

Depois do commit, abra **Actions → Static project validation**. O workflow extrai a fonte e executa `Tools/validate_project.py`.

## 3. Configurar a licença Unity

Antes da compilação Android, adicione estes Actions secrets em **Settings → Secrets and variables → Actions → New repository secret**:

- `UNITY_LICENSE`: conteúdo do arquivo de licença serializada obtido pelo procedimento oficial do GameCI.
- `UNITY_EMAIL`: e-mail da conta Unity usada para ativar a licença, se o fluxo de licença selecionado exigir.
- `UNITY_PASSWORD`: senha da conta Unity, se o fluxo de licença selecionado exigir.

Use os secrets apenas no GitHub. Não cole senha, arquivo de licença ou tokens aqui no chat. Siga o procedimento oficial do GameCI para escolher o método de ativação aplicável à sua licença.

## 4. Executar Android Build

Abra **Actions → Build Android APK → Run workflow**. O job tenta gerar as nove cenas, executar a auditoria estrutural e compilar o APK ARM64.

Se concluir, o APK ficará em **Actions → execução concluída → Artifacts**. A primeira compilação pode falhar por licença, versão de editor, pacote ou erro de código; nesse caso, o log do job identifica o primeiro problema a corrigir.

## Limite importante

O pipeline está configurado, mas ainda não foi possível compilar dentro desta sessão. A fonte só passa a estar no repositório depois do passo 1. Não há APK aprovado enquanto o workflow Unity não concluir com sucesso e o jogo não for testado em dispositivo.
