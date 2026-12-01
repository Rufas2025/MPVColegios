-- Operação pontual (01/12/2026, autorizada por Anderson: "autorizo", segundo lote).
-- 1) Descarta os dois reitores (ensino superior, fora do público): AGUARDANDO_APROVACAO -> DESCARTADO,
--    token de aprovação consumido, pesquisa pública apagada (regra de 25/11).
-- 2) Troca os 9 cartões de 20 a 22/11 (modelo v1 longo) pelo formato com rapport de 01/12.
-- Travas: só AGUARDANDO_APROVACAO; pula quem tem texto editado por pessoa.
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
    FOR r IN SELECT c.connection_id, c.nome FROM rufino_linkedin.connections c
              WHERE c.nome IN ('João Henrique Nogueira','Renato César Campos Silva') AND c.status = 'AGUARDANDO_APROVACAO'
    LOOP
        UPDATE rufino_linkedin.action_tokens SET consumed_at = now()
         WHERE connection_id = r.connection_id AND consumed_at IS NULL;
        PERFORM t.status FROM rufino_linkedin.transition_connection_status(
            r.connection_id, 'AGUARDANDO_APROVACAO', 'DESCARTADO', 'anderson (via Claude, 01/12)',
            'reitor: ensino superior, fora do publico', 'MANUAL-SEGUNDO-LOTE', NULL) t;
        PERFORM rufino_linkedin.delete_contact_research(r.connection_id);
        RAISE NOTICE 'DESCARTADO %', r.nome;
    END LOOP;

    FOR r IN SELECT * FROM (VALUES
        ('Rodrigo Borghetti', $m$Fala, Rodrigo! Tudo bem?

Valeu por ter aceito o meu convite aqui no LinkedIn, e desculpa a demora para te escrever!

Vi que você assumiu a direção geral do Colégio Chaminade, e ainda com um doutorado em Psicologia pela USP na bagagem. Parabéns pela posse e pela trajetória!

Completo 16 anos no segmento educacional em 2027, sempre ao lado de colégios particulares, e tenho percebido o quanto o tempo virou um recurso escasso nas escolas. Imagino que a sua cabeça já esteja nos 200 dias letivos de 2027, entre rematrícula, folha de pagamento, 13º e férias. E ainda assim tem eu aqui te chamando no LinkedIn. Rsrs Mas é por uma boa causa!

Rodrigo, o que mais tem chamado a sua atenção desde que assumiu a direção geral do Chaminade?

Grande abraço,
Rufino$m$),
        ('Sérgio Pires', $m$Fala, Sérgio! Tudo bem?

Valeu por ter aceito o meu convite aqui no LinkedIn, e desculpa a demora para te escrever!

Vi que você está na direção geral dos Colégios Resgate e São Lázaro, cuidando do pedagógico e do administrativo ao mesmo tempo. Não é pouca coisa. Parabéns pelo trabalho!

Estou há 15 anos no segmento educacional, completo 16 em 2027, e o que mais tenho percebido nas escolas é como o tempo ficou escasso. Dezembro então... rematrícula, folha, 13º, férias e os 200 dias letivos de 2027 para encaixar. E no meio de tudo isso ainda tem eu aqui te chamando no LinkedIn. Rsrs Prometo que é por uma boa causa!

Sérgio, como tem sido equilibrar o pedagógico e o administrativo de duas escolas ao mesmo tempo?

Grande abraço,
Rufino$m$),
        ('Maycon Andrade', $m$Fala, Maycon! Tudo bem?

Valeu por ter aceito o meu convite aqui no LinkedIn, e desculpa a demora para te escrever!

Vi que você está na vice-direção administrativa do Colégio Marista Patos de Minas, com MBA em Gestão de Projetos e Metodologias Ágeis. Uma combinação que faz muita diferença no administrativo de uma escola. Parabéns!

Completo 16 anos no segmento educacional em 2027, sempre ao lado de colégios particulares, e tenho percebido o quanto o tempo virou um recurso escasso nas escolas. Imagino que a sua cabeça já esteja nos 200 dias letivos de 2027, entre rematrícula, folha de pagamento, 13º e férias. E ainda assim tem eu aqui te chamando no LinkedIn. Rsrs Mas é por uma boa causa!

Maycon, como tem sido levar a gestão de projetos para o dia a dia administrativo do Marista?

Grande abraço,
Rufino$m$),
        ('Bruno Calderaro', $m$Fala, Bruno! Tudo bem?

Valeu por ter aceito o meu convite aqui no LinkedIn, e desculpa a demora para te escrever!

Vi que você está na direção geral da Escola Salesiana INSA Oratório Cruzeiro, da Rede Salesiana de Escolas. Imagino o tamanho da responsabilidade. Parabéns pelo trabalho!

Estou há 15 anos no segmento educacional, completo 16 em 2027, e o que mais tenho percebido nas escolas é como o tempo ficou escasso. Dezembro então... rematrícula, folha, 13º, férias e os 200 dias letivos de 2027 para encaixar. E no meio de tudo isso ainda tem eu aqui te chamando no LinkedIn. Rsrs Prometo que é por uma boa causa!

Bruno, o que tem funcionado aí no INSA para manter a rematrícula em alta?

Grande abraço,
Rufino$m$),
        ('Wendel Albuquerque Freire', $m$Fala, Wendel! Tudo bem?

Valeu por ter aceito o meu convite aqui no LinkedIn, e desculpa a demora para te escrever!

Vi que a sua trajetória passa pela direção no La Salle e pela equipe diretiva do Colégio Andrews, com um olhar forte para inovação e tecnologia educacional. Baita caminhada!

Completo 16 anos no segmento educacional em 2027, sempre ao lado de colégios particulares, e tenho percebido o quanto o tempo virou um recurso escasso nas escolas. Imagino que a sua cabeça já esteja nos 200 dias letivos de 2027, entre rematrícula, folha de pagamento, 13º e férias. E ainda assim tem eu aqui te chamando no LinkedIn. Rsrs Mas é por uma boa causa!

Wendel, onde você tem visto a tecnologia fazer mais diferença no dia a dia da escola?

Grande abraço,
Rufino$m$),
        ('Filipe Alves', $m$Fala, Filipe! Tudo bem?

Valeu por ter aceito o meu convite aqui no LinkedIn, e desculpa a demora para te escrever!

Vi que você está na direção escolar com foco em expansão de matrículas e satisfação das famílias. Dois temas que andam juntos e tiram o sono de muita escola. Rsrs Parabéns pelo trabalho!

Estou há 15 anos no segmento educacional, completo 16 em 2027, e o que mais tenho percebido nas escolas é como o tempo ficou escasso. Dezembro então... rematrícula, folha, 13º, férias e os 200 dias letivos de 2027 para encaixar. E no meio de tudo isso ainda tem eu aqui te chamando no LinkedIn. Rsrs Prometo que é por uma boa causa!

Filipe, o que tem funcionado melhor para você na expansão de matrículas?

Grande abraço,
Rufino$m$),
        ('Rita Capobianco', $m$Olá, Rita! Tudo bem?

Obrigado por ter aceito o meu convite aqui no LinkedIn, e desculpa a demora para te escrever!

Vi que você está na direção de educação da Saint Lambert Educação Bilíngue, com experiência em educação bilíngue e idiomas. Parabéns pela trajetória!

Completo 16 anos no segmento educacional em 2027, sempre ao lado de colégios particulares, e tenho percebido o quanto o tempo virou um recurso escasso nas escolas. Imagino que a sua cabeça já esteja nos 200 dias letivos de 2027, entre rematrícula, folha de pagamento, 13º e férias. E ainda assim tem eu aqui te chamando no LinkedIn. Rsrs Mas é por uma boa causa!

Rita, o que tem funcionado aí na Saint Lambert para manter os alunos engajados com o bilíngue?

Grande abraço,
Rufino$m$),
        ('Luciana Wiltenburg Sawaya', $m$Olá, Luciana! Tudo bem?

Obrigado por ter aceito o meu convite aqui no LinkedIn, e desculpa a demora para te escrever!

Vi que você está na direção da unidade São Bernardo da Rede Educacional Decisão. Imagino o tamanho da responsabilidade. Parabéns pelo trabalho!

Estou há 15 anos no segmento educacional, completo 16 em 2027, e o que mais tenho percebido nas escolas é como o tempo ficou escasso. Dezembro então... rematrícula, folha, 13º, férias e os 200 dias letivos de 2027 para encaixar. E no meio de tudo isso ainda tem eu aqui te chamando no LinkedIn. Rsrs Prometo que é por uma boa causa!

Luciana, o que tem funcionado aí na unidade São Bernardo para manter os alunos engajados?

Grande abraço,
Rufino$m$),
        ('Jéssica Figueiredo Antunes', $m$Olá, Jéssica! Tudo bem?

Obrigado por ter aceito o meu convite aqui no LinkedIn, e desculpa a demora para te escrever!

Vi que você está à frente da Escola Técnica Cristo Redentor. Cuidar de uma escola técnica é preparar o aluno para a vida e para o trabalho ao mesmo tempo. Parabéns pelo trabalho!

Completo 16 anos no segmento educacional em 2027, sempre ao lado de colégios particulares, e tenho percebido o quanto o tempo virou um recurso escasso nas escolas. Imagino que a sua cabeça já esteja nos 200 dias letivos de 2027, entre rematrícula, folha de pagamento, 13º e férias. E ainda assim tem eu aqui te chamando no LinkedIn. Rsrs Mas é por uma boa causa!

Jéssica, o que tem funcionado aí na Cristo Redentor para manter os alunos engajados?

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
        IF v_by IS NOT NULL AND v_by NOT LIKE 'auto-pesquisa:%' THEN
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
 WHERE c.nome IN ('Rodrigo Borghetti','Sérgio Pires','Maycon Andrade','Bruno Calderaro','Wendel Albuquerque Freire','Filipe Alves','Rita Capobianco','Luciana Wiltenburg Sawaya','Jéssica Figueiredo Antunes','João Henrique Nogueira','Renato César Campos Silva')
 ORDER BY c.status, c.nome;
COMMIT;
