# Servidor das salas

`sala.js` roda no Cloudflare Workers com Durable Objects (classe `Sala`, armazenamento SQLite). Ele só repassa mensagens entre jogadores; o progresso de cada um fica no próprio aparelho.
