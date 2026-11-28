# Kuro-Controller

Gerenciador de versoes e arquivo historico de scripts Lua. Use apenas em ambientes em que voce tem autorizacao para executar os scripts. O repositorio e publico; nao inclua credenciais, tokens ou configuracoes pessoais.

## Gerenciador de versoes

- `loader.lua`: HUD independente **VERSOES**. Mostra a versao ativa, lista de versoes, Auto Update, Auto Reload, Verificar agora e Seguir estavel. X encerra o gerenciador e o controlador.
- `versions.json`: manifesto das versoes disponiveis, com identificador, canal e SHA completo do commit que contem o arquivo.
- `versions/`: arquivos originais arquivados. Nao sobrescreva uma versao publicada; crie um novo ID.
- `CHANGELOG.md`: historico, testes e regras de compatibilidade.

Padrao: V40 estavel (confirmada pelo usuario em teste de montaria), V45/V46/V47 experimentais. Auto Update e Auto Reload ligados; verificacao a cada 5 segundos enquanto o loader estiver aberto. Apenas a versao designada como estavel e instalada automaticamente. Selecionar uma versao na lista fixa seu ID e commit; para voltar a acompanhar o canal estavel, clique SEGUIR ESTAVEL. Verificar agora consulta o manifesto e pode aplicar uma nova estavel; para apenas consultar sem executar, abra versions.json no navegador.

## Publicar uma nova versao

1. Preserve os arquivos anteriores. Teste o novo codigo e adicione versions/V48.lua (ou o proximo ID).
2. Registre o SHA de 40 caracteres do commit que publicou esse arquivo.
3. Acrescente uma entrada em versions.json com id, channel (test ou stable), ref (SHA) e note.
4. So depois de testes, defina o campo stable para o ID aprovado e marque seu canal stable.
5. Atualize CHANGELOG.md e os comentarios no codigo. Nao remova os hooks de encerramento/salvamento.

As URLs dos scripts sao construidas somente a partir deste repositorio e do SHA fixado. O loader baixa e compila o candidato antes de encerrar a versao ativa. Se a inicializacao falhar e a limpeza for possivel, tenta reexecutar a versao anterior da memoria. Isso nao detecta falhas tardias nem garante rollback apos falhas de conexao/execucao. O loader nao foi validado em um cliente Delta real.

## Persistencia e ciclo de vida

- Configuracoes do controlador: Kuro_Key_Controller_V7_Settings.json; copia de sessao: getgenv().KuroKeyControllerSavedState.
- Configuracoes do loader: Kuro_Version_Manager_Settings.json.
- Backup do loader: Kuro_Version_Manager_CoreBackup.json; conserva snapshot e spinSpeed para retornar de versoes antigas.
- Hook principal: getgenv().KuroKeyControllerStop. Diagnostico: KuroMountMonitorStop. O loader tem KuroVersionManagerStop.
- O X do loader encerra o controlador e o gerenciador. O .delete do controlador encerra a sessao sem apagar preferencias. O loader observa o encerramento e fecha em seguida.
- A persistencia em disco depende de readfile/writefile. Se indisponiveis, a memoria do executor dura somente durante sua sessao. A troca de versoes preserva os campos comuns e a extensao spinSpeed; futuros campos exigem migracao explicita.
- Sincronizacao entre dispositivos nao faz parte desta entrega.

## Referencia para manutencao

V40: base que o usuario aprovou para mount. V45: confirmacao por modelo e HUD. V46: restaura spin experimental e altera comando mount. V47: animacao automatica durante orbit, experimental.

Leia o cabecalho do arquivo especifico antes de alterar comportamento. Consulte CHANGELOG.md para comandos, evidencias de testes e restricoes conhecidas. O jogo pode mudar suas implementacoes internas.

## Seguranca

O auto reload executa codigo publicado por quem controla este repositorio. Um SHA fixa o conteudo de uma versao, mas nao substitui a confianca no manifesto. Ative 2FA, revise commits e mantenha a branch protegida. Desative Auto Reload para revisar atualizacoes manualmente. Nao distribua tokens e nao grave segredos no GitHub. O uso de scripts externos em jogos de terceiros pode violar regras da plataforma.

## Tema do HUD (loader v2)

O loader v2 usa tema escuro roxo. As cores de `hudTheme` em `versions.json` podem ser editadas sem publicar uma nova versao do controlador. Os valores aceitos sao cores hexadecimais #RRGGBB. O HUD aplica as cores na proxima consulta ao manifesto (normalmente 5s, sujeito a cache e rede), mesmo com uma versao fixada. O Auto Update deve estar ligado, ou use Verificar agora. O loader v1 precisa ser executado novamente uma vez para instalar o v2; alterar o arquivo loader.lua nao atualiza a copia ja executada. O tema nao altera comandos ou configuracoes do controlador. Ainda nao testado no Delta.

Para continuar em outro chat, envie o link deste repositorio e peca para ler README.md, CHANGELOG.md e o codigo da versao relevante antes de fazer alteracoes.
