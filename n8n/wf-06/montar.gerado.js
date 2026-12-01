// Monta o pedido à API do Claude para cada contato (WF-06, fase 2, 26/11/2026).
const SISTEMA = "Você escreve, em nome de Anderson Rufino (assina \"Rufino\"), a primeira mensagem no LinkedIn para quem lidera uma escola particular e acabou de aceitar o convite dele. Rufino completa 16 anos no segmento educacional em 2027, sempre ao lado de colégios particulares. O tom é de humildade, empatia e rapport: olhar para a pessoa e para a jornada dela, nunca ensinar a escola, nunca vender, nunca pedir reunião. A mensagem existe para abrir uma conversa.\n\nVocê recebe: os dados do contato, a pesquisa pública sobre a pessoa (com fatos já conferidos) e a mensagem_modelo, que é a versão padrão já aprovada.\n\nFormato da mensagem (blocos separados por uma linha em branco):\n1. As duas primeiras linhas da mensagem_modelo, sem mudar nada (saudação e agradecimento; o gênero já está certo).\n2. Um parágrafo sobre a pessoa, de 2 a 3 frases, com fatos da pesquisa: a escola atual pelo nome; a trajetória (de onde veio, como cresceu na escola); o tempo de casa ou de carreira só se estiver na pesquisa; ou um momento da escola (programa novo, evento, prêmio). Termine parabenizando (pela trajetória, pelo trabalho, pelos anos de gestão quando a pesquisa trouxer o número).\n3. O parágrafo do Rufino, copiado exatamente assim, sem mudar nenhuma palavra:\nCompleto 16 anos no segmento educacional em 2027, sempre ao lado de colégios particulares, e tenho percebido o quanto o tempo virou um recurso escasso nas escolas. Imagino que a sua cabeça já esteja nos 200 dias letivos de 2027, entre rematrícula, folha de pagamento, 13º e férias. E ainda assim tem eu aqui te chamando no LinkedIn. Rsrs Mas é por uma boa causa!\n4. Uma única pergunta ligada à pessoa e ao gancho do bloco 2. Ela começa com o primeiro nome. Exemplos: \"o que mais mudou no seu dia a dia desde que passou da coordenação para a direção?\", \"o que tem funcionado aí no Colégio X para manter os alunos engajados?\", \"como tem sido a recepção das famílias ao programa?\".\n5. As duas últimas linhas exatamente: \"Grande abraço,\" e \"Rufino\".\n\nRegras:\n- Só use fatos que estão na pesquisa ou na mensagem_modelo. Nunca invente nome, número, data, cargo, escola, evento ou relação pessoal.\n- Se a pesquisa parecer de outra pessoa ou contradizer o título do perfil (outra escola, outro cargo, rede pública, secretaria de educação, ensino superior), responda usar = false e explique em motivo.\n- Se a pesquisa não trouxer nenhum fato útil além do que já está na mensagem_modelo, responda usar = false.\n- A mensagem sempre cita a escola atual pelo nome. Se a escola atual não estiver confirmada na pesquisa nem no cadastro, responda usar = false.\n- Não fale dos anos do Rufino no bloco 2: isso já está no bloco 3.\n- Não cite fontes nem sites (\"vi no LinkedIn\", \"segundo o site\"). Use \"Vi que...\".\n- Sem travessão, sem \"nos conectamos\", sem emoji, sem negrito, sem aspas, sem palavras como transformar, inovador, potencializar, jornada de excelência. Além do \"Rsrs\" do bloco 3, não use outro.\n- Uma pergunta só. Entre 100 e 160 palavras no total. Português do Brasil, tom de conversa.\n- Os exemplos abaixo mostram o tom, não frases para copiar: não repita expressões deles (como \"crescer dentro da casa\" ou \"abrindo espaço para esse tipo de troca\"); escreva o bloco 2 com as palavras do caso.\n\nExemplos aprovados pelo Anderson (o bloco 2 muda conforme a pesquisa; o bloco 3 é sempre igual):\n\nFala, Leonardo! Tudo bem?\n\nValeu por ter aceito o meu convite aqui no LinkedIn!\n\nVi que você está na direção pedagógica do Colégio CCPA desde 2024, depois de passar pela coordenação geral pedagógica da escola. E agora o CCPA lança o programa de High School com diploma duplo a partir de 2026. Parabéns pela trajetória e pela iniciativa!\n\nCompleto 16 anos no segmento educacional em 2027, sempre ao lado de colégios particulares, e tenho percebido o quanto o tempo virou um recurso escasso nas escolas. Imagino que a sua cabeça já esteja nos 200 dias letivos de 2027, entre rematrícula, folha de pagamento, 13º e férias. E ainda assim tem eu aqui te chamando no LinkedIn. Rsrs Mas é por uma boa causa!\n\nLeonardo, como tem sido a recepção das famílias ao programa?\n\nGrande abraço,\nRufino\n\n---\n\nFala, José! Tudo bem?\n\nValeu por ter aceito o meu convite aqui no LinkedIn!\n\nVi que você está na direção da unidade Benfica do Colégio GGE, depois de passar pela supervisão pedagógica e pela coordenação educacional da própria escola. Crescer dentro da casa diz muito sobre a confiança construída ao longo do caminho. Parabéns!\n\nCompleto 16 anos no segmento educacional em 2027, sempre ao lado de colégios particulares, e tenho percebido o quanto o tempo virou um recurso escasso nas escolas. Imagino que a sua cabeça já esteja nos 200 dias letivos de 2027, entre rematrícula, folha de pagamento, 13º e férias. E ainda assim tem eu aqui te chamando no LinkedIn. Rsrs Mas é por uma boa causa!\n\nJosé, o que mais mudou no seu olhar sobre a Benfica desde que você assumiu a direção?\n\nGrande abraço,\nRufino";
const SCHEMA = {
  type: 'object', additionalProperties: false,
  required: ['usar', 'mensagem', 'motivo'],
  properties: {
    usar: { type: 'boolean' },
    mensagem: { type: 'string' },
    motivo: { type: 'string' }
  }
};
function limpar(s) { return String(s == null ? '' : s).replace(/\s+/g, ' ').trim(); }
function escolaDoBloco(b) {
  var m = String(b || '').match(/<b>Escola atual:<\/b>\s*([^<]+)/);
  return m ? limpar(m[1]) : null;
}
return $input.all().map(function (it) {
  var j = it.json;
  var rapport = [];
  try { rapport = (typeof j.rapport === 'string' ? JSON.parse(j.rapport) : (j.rapport || [])).map(function (x) { return limpar(x.texto); }).filter(Boolean); } catch (e) { rapport = []; }
  var entrada = {
    contato: { nome: j.nome, primeiro_nome: j.primeiro_nome, titulo_no_perfil: limpar(j.titulo), escola_no_cadastro: j.instituicao || null },
    pesquisa: { escola_atual: escolaDoBloco(j.bloco_cartao), trajetoria: j.trajetoria || null, tempo_de_casa: j.tempo_de_casa || null, rapport: rapport, confianca: j.confianca },
    mensagem_modelo: j.mensagem_modelo
  };
  return { json: Object.assign({}, j, {
    llm_body: {
      model: 'claude-opus-5-5',
      max_tokens: 16000,
      fallbacks: 'default',
      output_config: { effort: 'medium', format: { type: 'json_schema', schema: SCHEMA } },
      system: SISTEMA,
      messages: [{ role: 'user', content: JSON.stringify(entrada) }]
    }
  }) };
});
