-- Correção (01/12/2026): a pesquisa pública colocou Nilson Douglas Castilho na direção do Colégio Marista Londrina
-- (cadastro desatualizado em site agregador + matérias antigas). O perfil dele (print do Anderson) mostra o
-- Colégio Premier: assessor pedagógico (jul/2024), coordenador educacional Anos Finais e Ensino Médio (nov/2024 até hoje)
-- e coordenador do Núcleo de Direção Pedagógica (ago/2026 até hoje).
-- Volta o cartão para aprovação com o texto corrigido e apaga a pesquisa errada.
BEGIN;
SET LOCAL ROLE n8n_rufino_linkedin_owner_dev;
DO $op$
DECLARE
    v_id  uuid;
    v_st  text;
    v_raw text;
    v_res record;
BEGIN
    SELECT c.connection_id, c.status INTO v_id, v_st FROM rufino_linkedin.connections c
     WHERE c.nome = 'Nilson Douglas Castilho';
    IF v_id IS NULL THEN RAISE EXCEPTION 'Nilson nao encontrado'; END IF;
    IF v_st NOT IN ('PRONTO_PARA_ENVIO', 'AGUARDANDO_APROVACAO') THEN
        RAISE EXCEPTION 'Nilson em status % (ja marcado como enviado?): nada alterado', v_st;
    END IF;

    UPDATE rufino_linkedin.action_tokens SET consumed_at = now()
     WHERE connection_id = v_id AND consumed_at IS NULL;

    IF v_st = 'PRONTO_PARA_ENVIO' THEN
        PERFORM t.status FROM rufino_linkedin.transition_connection_status(
            v_id, 'PRONTO_PARA_ENVIO', 'AGUARDANDO_APROVACAO', 'anderson (via Claude, 01/12)',
            'correcao: pesquisa publica errou a escola (Marista); perfil mostra Colegio Premier', 'MANUAL-CORRECAO', NULL) t;
    END IF;

    v_raw := encode(extensions.gen_random_bytes(24), 'hex');
    UPDATE rufino_linkedin.connections
       SET active_edit_token_hash = encode(extensions.digest(v_raw, 'sha256'), 'hex'),
           active_edit_token_expires_at = now() + interval '10 minutes'
     WHERE connection_id = v_id;

    SELECT * INTO v_res FROM rufino_linkedin.save_message_edit(v_raw, $m$Fala, Nilson! Tudo bem?

Valeu por ter aceito o meu convite aqui no LinkedIn!

Vi que você está no Colégio Premier há uns dois anos e meio: começou na assessoria pedagógica, assumiu a coordenação educacional dos Anos Finais e do Ensino Médio e, desde agosto, também coordena o Núcleo de Direção Pedagógica. Uma bela caminhada no Premier. Parabéns!

Completo 16 anos no segmento educacional em 2027, sempre ao lado de colégios particulares, e tenho percebido o quanto o tempo virou um recurso escasso nas escolas. Imagino que a sua cabeça já esteja nos 200 dias letivos de 2027, entre rematrícula, folha de pagamento, 13º e férias. E ainda assim tem eu aqui te chamando no LinkedIn. Rsrs Mas é por uma boa causa!

Nilson, como tem sido somar o Núcleo de Direção Pedagógica à coordenação dos Anos Finais e do Ensino Médio?

Grande abraço,
Rufino$m$, 'anderson (via Claude, correcao pelo perfil, 01/12)', 'MANUAL-CORRECAO', NULL);

    PERFORM rufino_linkedin.delete_contact_research(v_id);
    RAISE NOTICE 'Nilson corrigido: versao %', v_res.version;
END
$op$;
SELECT c.nome, c.status, mv.version, mv.edited_by,
       (SELECT count(*) FROM rufino_linkedin.notification_jobs n WHERE n.connection_id = c.connection_id AND n.status = 'PENDING') AS cartoes_na_fila,
       (SELECT count(*) FROM rufino_linkedin.get_contact_research(c.connection_id, 90)) AS pesquisas
  FROM rufino_linkedin.connections c
  JOIN LATERAL (SELECT m.version, m.edited_by FROM rufino_linkedin.message_versions m
                 WHERE m.connection_id = c.connection_id ORDER BY m.version DESC LIMIT 1) mv ON true
 WHERE c.nome = 'Nilson Douglas Castilho';
COMMIT;
