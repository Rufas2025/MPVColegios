-- Correção (03/12/2026, pedido do Anderson): saudação masculina em mulheres.
-- Héllen Fernanda Rocha (título neutro "Direção Escolar"; "Héllen" fora da lista e terminado em consoante),
-- Lisamar Delazeri (cartão de antes da correção de 25/11) e Fanny Freitas ("Fala" com "Obrigado").
-- Troca só a saudação e o agradecimento: "Fala," -> "Olá," e "Valeu por ter aceito" -> "Obrigado por ter aceito".
-- O resto do texto fica igual. Cartão volta para aprovação.
BEGIN;
SET LOCAL ROLE n8n_rufino_linkedin_owner_dev;
DO $op$
DECLARE
    r      record;
    v_body text;
    v_new  text;
    v_raw  text;
    v_res  record;
BEGIN
    FOR r IN SELECT c.connection_id, c.nome, c.status FROM rufino_linkedin.connections c
              WHERE c.nome IN ('Héllen Fernanda Rocha', 'Lisamar Delazeri', 'Fanny Freitas')
    LOOP
        IF r.status NOT IN ('AGUARDANDO_APROVACAO', 'PRONTO_PARA_ENVIO') THEN
            RAISE NOTICE 'PULADO % (status %)', r.nome, r.status; CONTINUE;
        END IF;
        SELECT m.message_body INTO v_body FROM rufino_linkedin.message_versions m
         WHERE m.connection_id = r.connection_id ORDER BY m.version DESC LIMIT 1;
        v_new := regexp_replace(v_body, '^Fala, ', 'Olá, ');
        v_new := replace(v_new, 'Valeu por ter aceito', 'Obrigado por ter aceito');
        IF v_new = v_body THEN RAISE NOTICE 'PULADO % (nada a trocar)', r.nome; CONTINUE; END IF;

        UPDATE rufino_linkedin.action_tokens SET consumed_at = now()
         WHERE connection_id = r.connection_id AND consumed_at IS NULL;
        IF r.status = 'PRONTO_PARA_ENVIO' THEN
            PERFORM t.status FROM rufino_linkedin.transition_connection_status(
                r.connection_id, 'PRONTO_PARA_ENVIO', 'AGUARDANDO_APROVACAO', 'anderson (via Claude, 03/12)',
                'correcao de saudacao por genero', 'MANUAL-GENERO', NULL) t;
        END IF;
        v_raw := encode(extensions.gen_random_bytes(24), 'hex');
        UPDATE rufino_linkedin.connections
           SET active_edit_token_hash = encode(extensions.digest(v_raw, 'sha256'), 'hex'),
               active_edit_token_expires_at = now() + interval '10 minutes'
         WHERE connection_id = r.connection_id;
        SELECT * INTO v_res FROM rufino_linkedin.save_message_edit(v_raw, v_new,
            'anderson (via Claude, saudacao por genero, 03/12)', 'MANUAL-GENERO', NULL);
        RAISE NOTICE 'CORRIGIDO % (versao %)', r.nome, v_res.version;
    END LOOP;
END
$op$;
SELECT c.nome, c.status, split_part(mv.message_body, E'\n', 1) AS saudacao, split_part(mv.message_body, E'\n', 3) AS agradecimento,
       (SELECT count(*) FROM rufino_linkedin.notification_jobs n WHERE n.connection_id = c.connection_id AND n.status = 'PENDING') AS cartoes_na_fila
  FROM rufino_linkedin.connections c
  JOIN LATERAL (SELECT m.message_body FROM rufino_linkedin.message_versions m
                 WHERE m.connection_id = c.connection_id ORDER BY m.version DESC LIMIT 1) mv ON true
 WHERE c.nome IN ('Héllen Fernanda Rocha', 'Lisamar Delazeri', 'Fanny Freitas');
COMMIT;
