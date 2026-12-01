-- Operação pontual (01/12/2026, pedida e autorizada por Anderson: "vamos excluir essas sugestões ... e fazer essa atualização").
-- Anderson rejeitou a versão curta: volta a mensagem com contexto e rapport (jornada da pessoa, os 15 anos dele,
-- completando 16 em 2027, o tempo escasso nas escolas, "ainda assim tem eu aqui ... por uma boa causa", pergunta final).
-- Troca os 10 cartões de 26/11 (substitui a versão curta de 01/12). Mesma mecânica: save_message_edit, token antigo consumido.
-- Travas: só AGUARDANDO_APROVACAO; pula quem tem versão vigente editada por pessoa, exceto a versão curta de hoje.
BEGIN;
SET LOCAL ROLE n8n_rufino_linkedin_owner_dev;
DO $op$
DECLARE
    r      record;
    v_id   uuid;
    v_st   text;
    v_by   text;
    v_raw  text;
    v_res  record;
    v_ok   integer := 0;
BEGIN
    FOR r IN SELECT * FROM (VALUES
        ('Nilson Douglas Castilho', $m$Fala, Nilson! Tudo bem?

Valeu por ter aceito o meu convite aqui no LinkedIn!

Vi que você está na direção do Colégio Marista Londrina, depois de coordenar os Anos Finais e o Ensino Médio da própria escola, com passagem também pelo Colégio Universitário de Londrina. Parabéns pela trajetória!

Completo 16 anos no segmento educacional em 2027, sempre ao lado de colégios particulares, e tenho percebido o quanto o tempo virou um recurso escasso nas escolas. Imagino que a sua cabeça já esteja nos 200 dias letivos de 2027, entre rematrícula, folha de pagamento, 13º e férias. E ainda assim tem eu aqui te chamando no LinkedIn. Rsrs Mas é por uma boa causa!

Nilson, o que mais mudou no seu dia a dia desde que passou da coordenação para a direção?

Grande abraço,
Rufino$m$),
        ('José Veiga Neto', $m$Fala, José! Tudo bem?

Valeu por ter aceito o meu convite aqui no LinkedIn!

Vi que você está na direção da unidade Benfica do Colégio GGE, depois de passar pela supervisão pedagógica e pela coordenação educacional da própria escola. Crescer dentro da casa diz muito sobre a confiança construída ao longo do caminho. Parabéns!

Estou há 15 anos no segmento educacional, completo 16 em 2027, e o que mais tenho percebido nas escolas é como o tempo ficou escasso. Dezembro então... rematrícula, folha, 13º, férias e os 200 dias letivos de 2027 para encaixar. E no meio de tudo isso ainda tem eu aqui te chamando no LinkedIn. Rsrs Prometo que é por uma boa causa!

José, o que mais mudou no seu olhar sobre a Benfica desde que você assumiu a direção?

Grande abraço,
Rufino$m$),
        ('Andrei Alves', $m$Fala, Andrei! Tudo bem?

Valeu por ter aceito o meu convite aqui no LinkedIn!

Vi que você está à frente do Colégio Inspire, em São José dos Campos, e foi palestrante da 2ª Conferência Inspire de Educação em 2026. Bacana ver a escola abrindo espaço para esse tipo de troca. Parabéns!

Completo 16 anos no segmento educacional em 2027, sempre ao lado de colégios particulares, e tenho percebido o quanto o tempo virou um recurso escasso nas escolas. Imagino que a sua cabeça já esteja nos 200 dias letivos de 2027, entre rematrícula, folha de pagamento, 13º e férias. E ainda assim tem eu aqui te chamando no LinkedIn. Rsrs Mas é por uma boa causa!

Andrei, como tem sido levar os debates da conferência para o dia a dia da escola?

Grande abraço,
Rufino$m$),
        ('Fernanda Rodrigues Tomazo', $m$Olá, Fernanda! Tudo bem?

Obrigado por ter aceito o meu convite aqui no LinkedIn!

Vi que você está na direção do AVIVA Desenvolvimento Infantil, depois de já ter atuado na própria escola antes de assumir o cargo. Quem cresce dentro da casa enxerga a escola de um jeito diferente. Parabéns pela trajetória!

Estou há 15 anos no segmento educacional, completo 16 em 2027, e o que mais tenho percebido nas escolas é como o tempo ficou escasso. Dezembro então... rematrícula, folha, 13º, férias e os 200 dias letivos de 2027 para encaixar. E no meio de tudo isso ainda tem eu aqui te chamando no LinkedIn. Rsrs Prometo que é por uma boa causa!

Fernanda, o que mais mudou para você desde que assumiu a direção do AVIVA?

Grande abraço,
Rufino$m$),
        ('André Braga', $m$Fala, André! Tudo bem?

Valeu por ter aceito o meu convite aqui no LinkedIn!

Vi que você soma mais de 20 anos na gestão educacional e hoje cuida das operações educacionais de várias unidades, com um olhar forte para dados e indicadores. Parabéns por essa caminhada! Imagina quanta coisa mudou na educação nesses 20 anos.

Completo 16 anos no segmento educacional em 2027, sempre ao lado de colégios particulares, e tenho percebido o quanto o tempo virou um recurso escasso nas escolas. Imagino que a sua cabeça já esteja nos 200 dias letivos de 2027, entre rematrícula, folha de pagamento, 13º e férias. E ainda assim tem eu aqui te chamando no LinkedIn. Rsrs Mas é por uma boa causa!

André, como tem sido levar o uso de dados para o dia a dia das unidades?

Grande abraço,
Rufino$m$),
        ('Elton Frias Zanoni', $m$Fala, Elton! Tudo bem?

Valeu por ter aceito o meu convite aqui no LinkedIn!

Vi que você está na direção do Colégio Maria Imaculada, em Brasília. Imagino o tamanho da responsabilidade. Parabéns pelo trabalho!

Estou há 15 anos no segmento educacional, completo 16 em 2027, e o que mais tenho percebido nas escolas é como o tempo ficou escasso. Dezembro então... rematrícula, folha, 13º, férias e os 200 dias letivos de 2027 para encaixar. E no meio de tudo isso ainda tem eu aqui te chamando no LinkedIn. Rsrs Prometo que é por uma boa causa!

Elton, o que tem funcionado aí no Maria Imaculada para manter a rematrícula em alta?

Grande abraço,
Rufino$m$),
        ('Érika Fernandes', $m$Olá, Érika! Tudo bem?

Obrigado por ter aceito o meu convite aqui no LinkedIn!

Vi que você está na direção pedagógica do Colégio Tableau. Cuidar do pedagógico de uma escola é carregar um pedaço grande da história de cada aluno. Parabéns pelo trabalho!

Completo 16 anos no segmento educacional em 2027, sempre ao lado de colégios particulares, e tenho percebido o quanto o tempo virou um recurso escasso nas escolas. Imagino que a sua cabeça já esteja nos 200 dias letivos de 2027, entre rematrícula, folha de pagamento, 13º e férias. E ainda assim tem eu aqui te chamando no LinkedIn. Rsrs Mas é por uma boa causa!

Érika, o que tem funcionado aí no Tableau para manter os alunos engajados?

Grande abraço,
Rufino$m$),
        ('Driangie Pascal', $m$Olá, Driangie! Tudo bem?

Obrigado por ter aceito o meu convite aqui no LinkedIn!

Vi que você está à frente do Colégio Los Reyes Del Jardin. Fiquei curioso com o nome da escola, deve ter uma história bonita por trás. Rsrs Parabéns pelo trabalho!

Estou há 15 anos no segmento educacional, completo 16 em 2027, e o que mais tenho percebido nas escolas é como o tempo ficou escasso. Dezembro então... rematrícula, folha, 13º, férias e os 200 dias letivos de 2027 para encaixar. E no meio de tudo isso ainda tem eu aqui te chamando no LinkedIn. Rsrs Prometo que é por uma boa causa!

Driangie, o que tem funcionado aí no Los Reyes Del Jardin para equilibrar o pedagógico com os números da escola?

Grande abraço,
Rufino$m$),
        ('Sonia Costa', $m$Olá, Sonia! Tudo bem?

Obrigado por ter aceito o meu convite aqui no LinkedIn!

Vi que você está na direção pedagógica e educacional. Cuidar do pedagógico de uma escola é carregar um pedaço grande da história de cada aluno. Parabéns pelo trabalho!

Estou há 15 anos no segmento educacional, completo 16 em 2027, e o que mais tenho percebido nas escolas é como o tempo ficou escasso. Dezembro então... rematrícula, folha, 13º, férias e os 200 dias letivos de 2027 para encaixar. E no meio de tudo isso ainda tem eu aqui te chamando no LinkedIn. Rsrs Prometo que é por uma boa causa!

Sonia, o que tem funcionado aí para manter os alunos engajados?

Grande abraço,
Rufino$m$),
        ('Tobias Alves', $m$Fala, Tobias! Tudo bem?

Valeu por ter aceito o meu convite aqui no LinkedIn!

Vi que você está na direção escolar. Estar à frente de uma escola hoje é cuidar de muita coisa ao mesmo tempo. Parabéns pelo trabalho!

Completo 16 anos no segmento educacional em 2027, sempre ao lado de colégios particulares, e tenho percebido o quanto o tempo virou um recurso escasso nas escolas. Imagino que a sua cabeça já esteja nos 200 dias letivos de 2027, entre rematrícula, folha de pagamento, 13º e férias. E ainda assim tem eu aqui te chamando no LinkedIn. Rsrs Mas é por uma boa causa!

Tobias, o que tem funcionado aí para equilibrar o pedagógico com os números da escola?

Grande abraço,
Rufino$m$)
    ) AS t(nome, msg)
    LOOP
        v_id := NULL;
        SELECT c.connection_id, c.status INTO v_id, v_st FROM rufino_linkedin.connections c WHERE c.nome = r.nome;
        IF v_id IS NULL THEN RAISE NOTICE 'PULADO % (nao encontrado)', r.nome; CONTINUE; END IF;
        IF v_st <> 'AGUARDANDO_APROVACAO' THEN RAISE NOTICE 'PULADO % (status %)', r.nome, v_st; CONTINUE; END IF;
        SELECT mv.edited_by INTO v_by FROM rufino_linkedin.message_versions mv
         WHERE mv.connection_id = v_id ORDER BY mv.version DESC LIMIT 1;
        IF v_by IS NOT NULL AND v_by NOT LIKE 'auto-pesquisa:%' AND v_by <> 'anderson (via Claude, versao curta, 01/12)' THEN
            RAISE NOTICE 'PULADO % (texto editado por %)', r.nome, v_by; CONTINUE;
        END IF;
        UPDATE rufino_linkedin.action_tokens SET consumed_at = now()
         WHERE connection_id = v_id AND scope = 'APPROVAL' AND consumed_at IS NULL;
        v_raw := encode(extensions.gen_random_bytes(24), 'hex');
        UPDATE rufino_linkedin.connections
           SET active_edit_token_hash = encode(extensions.digest(v_raw, 'sha256'), 'hex'),
               active_edit_token_expires_at = now() + interval '10 minutes'
         WHERE connection_id = v_id;
        SELECT * INTO v_res FROM rufino_linkedin.save_message_edit(v_raw, r.msg,
            'anderson (via Claude, rapport, 01/12)', 'MANUAL-RAPPORT', NULL);
        v_ok := v_ok + 1;
    END LOOP;
    RAISE NOTICE '% contatos atualizados', v_ok;
END
$op$;
SELECT c.nome, c.status, mv.version, mv.edited_by,
       array_length(regexp_split_to_array(trim(mv.message_body), '\s+'), 1) AS palavras,
       (SELECT count(*) FROM rufino_linkedin.notification_jobs n WHERE n.connection_id = c.connection_id AND n.status = 'PENDING') AS cartoes_na_fila
  FROM rufino_linkedin.connections c
  JOIN LATERAL (SELECT m.version, m.edited_by, m.message_body FROM rufino_linkedin.message_versions m
                 WHERE m.connection_id = c.connection_id ORDER BY m.version DESC LIMIT 1) mv ON true
 WHERE c.nome IN ('Nilson Douglas Castilho','José Veiga Neto','Andrei Alves','Fernanda Rodrigues Tomazo','André Braga','Elton Frias Zanoni','Érika Fernandes','Driangie Pascal','Sonia Costa','Tobias Alves')
 ORDER BY c.nome;
COMMIT;
