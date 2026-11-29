# Islands — recomeço independente

## V1 (2026-11-29)

Projeto iniciado do zero por solicitação do usuário. Não reutiliza código, interface, requisitos nem configurações do Islands anterior. Não apaga nem modifica o projeto antigo, seu catálogo ou seu Loader.

Objetivo: recuperar a árvore destruindo o bloco imediatamente abaixo dela, repor o mesmo bloco na posição original e plantar de volta a muda. Segundo o relato do usuário, destruir a base devolve a árvore. Essa mecânica ainda não foi testada nesta V1.

HUD mínimo monocromático, 256 x 206, botão minimizar/restaurar e X que cancela a atividade, libera input e destrói o HUD. Marcar árvore e base, nome exato das Tools de bloco e muda, iniciar/parar, status. V1 trabalha uma árvore marcada manualmente por ciclo, sem movimentação automática nem câmera forçada. Equipar a ferramenta de quebra antes de iniciar; permanecer próximo, fora do bloco selecionado, e com as faces acessíveis à câmera. Não presume IDs, remotes ou slots. Usa a interface normal de ferramentas e entrada de mouse quando disponível.

Ordem: confirmar árvore/base e face vizinha; quebrar apenas a base selecionada; confirmar remoção da base e árvore; equipar bloco pelo nome informado, recolocar e confirmar tipo, dimensões e posição; equipar muda pelo nome informado, plantar e procurar novo objeto compatível. Não repetir colocação/plantio após envio incerto. Parar em falhas, cancelamento ou troca de personagem. Se uma falha ocorrer após a quebra, o usuário pode precisar repor manualmente a base ou muda.

Limitações: sem confirmação de compatibilidade com inventário/hotbar, nomes reais, estrutura de modelos, entrada virtual ou mecânica de recompensa de Islands. A confirmação da muda depende do nome replicado corresponder ao da árvore ou Tool. Seleção automática de espécies e rotas ainda não implementadas. Revisão estática apenas; não compilado nem executado no Delta. Próximo teste: uma árvore em área segura e autorizada; verificar seleção, quebra/recompensa, reposição, plantio, cancelar, minimizar e X.

Código completo arquivado em V1.lua. Commit 0889c4e3d30e6640da0affbe31bf8fdbf62a2b9d, blob b78f97282c4a32ba285e6a0cf811169bc76a0a25. Leitura de retorno idêntica confirmada.
