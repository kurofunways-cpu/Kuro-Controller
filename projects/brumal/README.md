# Brumal

RPG de ação 3D offline para celular, com toque na tela e controle. Mundo, personagens, nomes e músicas são originais.

![Combate na Caldeira Rubra](tela.png)

São 203 criaturas com bestiário 3D, 66 roupas, 52 acessórios e 57 armas, cada uma com combo, postura e golpe especial próprios. Inimigos fortes têm armadura que quebra com golpe pesado, aparo ou arma pesada. Não existe barra de energia: a esquiva e o especial têm um tempo de espera, mostrado no botão.

O jogo funciona sem internet. Com internet, dá para criar uma sala com código e jogar junto, e o botão Atualizar baixa a versão nova desta pasta (`versao.json` diz qual é).

Para jogar, baixe `Brumal.apk` nesta pasta e instale no Android 7 ou mais novo.

- `src/` é o jogo (JavaScript e Three.js). `node build.mjs` gera `dist/brumal.html`, um arquivo só, sem internet.
- `android/` é o aplicativo: tela cheia, ponte do controle, vibração e save. `android/montar.sh` gera o APK.
- `servidor/` é a sala com código (Cloudflare Workers), que só repassa mensagens entre jogadores.
- `testes/` joga sozinho para conferir combate, caminhos, missões, toque e controle (`node build.mjs --debug` antes).

Montar tudo no Ubuntu:

```
sudo apt install aapt zipalign apksigner dalvik-exchange libandroid-23-java android-sdk-platform-23
npm ci
npm run apk
```

Sem uma chave própria, o APK sai com assinatura de teste. Para atualizar um jogo já instalado, use sempre a mesma chave:
`android/montar.sh dist/brumal.apk minha-chave.jks senha`. Nunca envie a chave para este repositório, que é público.
