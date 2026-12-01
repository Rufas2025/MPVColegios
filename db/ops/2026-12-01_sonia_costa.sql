-- Operação pontual (01/12/2026, pedido do Anderson com o contexto dado por ele):
-- Sonia Costa está na Fundação Bradesco há mais de 30 anos, mais de 20 na direção, na matriz (Osasco, SP).
-- Troca o cartão (AGUARDANDO_APROVACAO) por texto com esse contexto. Fatos: Anderson + perfil (Osasco, Diretor Pedagógico Educacional).
BEGIN;
SET LOCAL ROLE n8n_rufino_linkedin_owner_dev;
DO $op$
DECLARE
    v_id  uuid;
    v_st  text;
    v_raw text;
    v_res record;
BEGIN
    SELECT c.connection_id, c.status INTO v_id, v_st FROM rufino_linkedin.connections c WHERE c.nome = 'Sonia Costa';
    IF v_id IS NULL THEN RAISE EXCEPTION 'Sonia nao encontrada'; END IF;
    IF v_st NOT IN ('AGUARDANDO_APROVACAO', 'PRONTO_PARA_ENVIO') THEN
        RAISE EXCEPTION 'Sonia em status %: nada alterado', v_st;
    END IF;
    UPDATE rufino_linkedin.action_tokens SET consumed_at = now() WHERE connection_id = v_id AND consumed_at IS NULL;
    IF v_st = 'PRONTO_PARA_ENVIO' THEN
        PERFORM t.status FROM rufino_linkedin.transition_connection_status(
            v_id, 'PRONTO_PARA_ENVIO', 'AGUARDANDO_APROVACAO', 'anderson (via Claude, 01/12)',
            'texto novo com o contexto da Fundacao Bradesco', 'MANUAL-CONTEXTO', NULL) t;
    END IF;
    v_raw := encode(extensions.gen_random_bytes(24), 'hex');
    UPDATE rufino_linkedin.connections
       SET active_edit_token_hash = encode(extensions.digest(v_raw, 'sha256'), 'hex'),
           active_edit_token_expires_at = now() + interval '10 minutes'
     WHERE connection_id = v_id;
    SELECT * INTO v_res FROM rufino_linkedin.save_message_edit(v_raw, $m$Olá, Sonia! Tudo bem?

Obrigado por ter aceito o meu convite aqui no LinkedIn!

Vi que você está na Fundação Bradesco há mais de 30 anos, mais de 20 deles na direção, e lá na matriz, em Osasco. Que trajetória! Parabéns por tudo o que você construiu por aí.

Completo 16 anos no segmento educacional em 2027, sempre ao lado das escolas. Ou seja, ainda estou na metade da sua história, e mesmo assim já vivi coisas incríveis e aprendi muito. Imagino você, há mais de 30 anos na Fundação Bradesco, quanta coisa já viu mudar na educação. Rsrs

E tenho percebido o quanto o tempo virou um recurso escasso nas escolas: os 200 dias letivos de 2027 para organizar, equipe, folha de pagamento, 13º e férias. E ainda assim tem eu aqui te chamando no LinkedIn. Mas é por uma boa causa!

Sonia, o que mais mudou na educação ao longo desses mais de 30 anos de Fundação Bradesco?

Grande abraço,
Rufino$m$, 'anderson (via Claude, contexto do Anderson, 01/12)', 'MANUAL-CONTEXTO', NULL);
    RAISE NOTICE 'Sonia: versao %', v_res.version;
END
$op$;
SELECT c.nome, c.status, mv.version, mv.edited_by,
       (SELECT count(*) FROM rufino_linkedin.notification_jobs n WHERE n.connection_id = c.connection_id AND n.status = 'PENDING') AS cartoes_na_fila
  FROM rufino_linkedin.connections c
  JOIN LATERAL (SELECT m.version, m.edited_by FROM rufino_linkedin.message_versions m
                 WHERE m.connection_id = c.connection_id ORDER BY m.version DESC LIMIT 1) mv ON true
 WHERE c.nome = 'Sonia Costa';
COMMIT;
