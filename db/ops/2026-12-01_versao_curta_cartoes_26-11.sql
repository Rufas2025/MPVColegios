-- Operação pontual (01/12/2026, autorizada por Anderson: "autorizo").
-- Troca a mensagem dos 10 cartões de 26/11 (ainda em AGUARDANDO_APROVACAO) pela versão curta (30 a 45 palavras,
-- pergunta que se responde em uma linha), conforme o diagnóstico de 01/12.
-- Mesma mecânica de 25 e 26/11: save_message_edit, token de aprovação antigo consumido, cartão novo pelo WF-NOTIFY.
-- Travas: só quem está em AGUARDANDO_APROVACAO; pula quem tem versão vigente editada por pessoa
-- (edited_by preenchido e diferente de 'auto-pesquisa:%'). Casa por nome exato.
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

Vi que você passou da coordenação para a direção do Marista Londrina. Parabéns!

Nilson, faz quanto tempo que você assumiu a direção?

Grande abraço,
Rufino$m$),
        ('José Veiga Neto', $m$Fala, José! Tudo bem?

Valeu por ter aceito o meu convite aqui no LinkedIn!

Vi que você chegou à direção da unidade Benfica do GGE depois de passar pela coordenação da própria escola. Bacana!

José, como está a reta final de ano aí na Benfica?

Grande abraço,
Rufino$m$),
        ('Andrei Alves', $m$Fala, Andrei! Tudo bem?

Valeu por ter aceito o meu convite aqui no LinkedIn!

Vi que você foi palestrante da 2ª Conferência Inspire de Educação. Parabéns!

Andrei, como foi a experiência?

Grande abraço,
Rufino$m$),
        ('Fernanda Rodrigues Tomazo', $m$Olá, Fernanda! Tudo bem?

Obrigado por ter aceito o meu convite aqui no LinkedIn!

Vi que você chegou à direção do AVIVA depois de já trabalhar na própria escola. Parabéns!

Fernanda, como está o fim de ano aí no AVIVA?

Grande abraço,
Rufino$m$),
        ('André Braga', $m$Fala, André! Tudo bem?

Valeu por ter aceito o meu convite aqui no LinkedIn!

Vi que você cuida das operações educacionais de várias unidades, com um olhar forte para dados.

André, em quantas unidades vocês estão hoje?

Grande abraço,
Rufino$m$),
        ('Elton Frias Zanoni', $m$Fala, Elton! Tudo bem?

Valeu por ter aceito o meu convite aqui no LinkedIn!

Vi que você está na direção do Colégio Maria Imaculada, em Brasília.

Elton, como estão as rematrículas para 2027 aí?

Grande abraço,
Rufino$m$),
        ('Érika Fernandes', $m$Olá, Érika! Tudo bem?

Obrigado por ter aceito o meu convite aqui no LinkedIn!

Vi que você está na direção pedagógica do Colégio Tableau.

Érika, como está o fechamento do ano letivo aí?

Grande abraço,
Rufino$m$),
        ('Driangie Pascal', $m$Olá, Driangie! Tudo bem?

Obrigado por ter aceito o meu convite aqui no LinkedIn!

Vi que você está à frente do Colégio Los Reyes Del Jardin.

Driangie, de onde veio o nome da escola? Fiquei curioso. Rsrs

Grande abraço,
Rufino$m$),
        ('Sonia Costa', $m$Olá, Sonia! Tudo bem?

Obrigado por ter aceito o meu convite aqui no LinkedIn!

Vi que você está na direção pedagógica.

Sonia, como está o fechamento do ano aí na escola?

Grande abraço,
Rufino$m$),
        ('Tobias Alves', $m$Fala, Tobias! Tudo bem?

Valeu por ter aceito o meu convite aqui no LinkedIn!

Dezembro chegando, imagino que a escola esteja a mil. Rsrs

Tobias, como estão as rematrículas para 2027 aí?

Grande abraço,
Rufino$m$)
    ) AS t(nome, msg)
    LOOP
        v_id := NULL;
        SELECT c.connection_id, c.status INTO v_id, v_st
          FROM rufino_linkedin.connections c
         WHERE c.nome = r.nome;
        IF v_id IS NULL THEN RAISE NOTICE 'PULADO % (nao encontrado)', r.nome; CONTINUE; END IF;
        IF v_st <> 'AGUARDANDO_APROVACAO' THEN RAISE NOTICE 'PULADO % (status %)', r.nome, v_st; CONTINUE; END IF;
        SELECT mv.edited_by INTO v_by FROM rufino_linkedin.message_versions mv
         WHERE mv.connection_id = v_id ORDER BY mv.version DESC LIMIT 1;
        IF v_by IS NOT NULL AND v_by NOT LIKE 'auto-pesquisa:%' THEN
            RAISE NOTICE 'PULADO % (texto editado por %)', r.nome, v_by; CONTINUE;
        END IF;

        UPDATE rufino_linkedin.action_tokens
           SET consumed_at = now()
         WHERE connection_id = v_id AND scope = 'APPROVAL' AND consumed_at IS NULL;

        v_raw := encode(extensions.gen_random_bytes(24), 'hex');
        UPDATE rufino_linkedin.connections
           SET active_edit_token_hash = encode(extensions.digest(v_raw, 'sha256'), 'hex'),
               active_edit_token_expires_at = now() + interval '10 minutes'
         WHERE connection_id = v_id;

        SELECT * INTO v_res FROM rufino_linkedin.save_message_edit(v_raw, r.msg,
            'anderson (via Claude, versao curta, 01/12)', 'MANUAL-VERSAO-CURTA', NULL);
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
 WHERE c.nome IN ('Nilson Douglas Castilho','José Veiga Neto','Andrei Alves','Fernanda Rodrigues Tomazo','André Braga',
                  'Elton Frias Zanoni','Érika Fernandes','Driangie Pascal','Sonia Costa','Tobias Alves')
 ORDER BY c.nome;
COMMIT;
