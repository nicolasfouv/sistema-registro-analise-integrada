-- !!! ALTERE QUALQUER OCORRENCIA DE NOME_DO_BANCO PARA O NOME DO BANCO DE DADOS !!!
USE mig_auxiliar;

-- Script de comparação para verificar os pontos de atenção da migração de visitas veterinárias

-- =====================================================================================
-- Tabelas Intermediárias
-- =====================================================================================

-- I) aux_visita_origem -> linhas preenchidas da aba Exame físico com o número de cada linha
	-- linha, ID_Animal, chave, Data_Coleta, Observacao
DROP TABLE IF EXISTS aux_visita_origem;
CREATE TABLE aux_visita_origem AS
SELECT x.linha, x.ID_Animal, x.chave, x.Data_Coleta, x.Observacao
FROM (
	-- row_number() OVER () numera as linhas na ordem de importação
	SELECT
		row_number() OVER () AS linha,
		nullif(trim(e.ID_Animal), '') AS ID_Animal,
		trim(LEADING '0' FROM regexp_replace(lower(e.ID_Animal), '[ _]', '')) AS chave, -- código em minúsculas, sem espaços, "_" e zeros do início (trim(LEADING '0' ...)), usado na busca do animal
		nullif(trim(e.`Data coleta`), '') AS Data_Coleta,
		nullif(trim(e.`Observações gerais`), '') AS Observacao,
		-- concat_ws junta as colunas para saber se a linha tem algum dado
		nullif(trim(concat_ws('', e.ID_Animal, e.`Data coleta`, e.`Observações gerais`)), '') IS NOT NULL AS preenchida
	FROM `dados_registro_digital_de_anamnese-exame_físico` e
) x
WHERE x.preenchida = 1;

-- II) aux_visita -> uma linha por visita (linha com Data coleta), com o animal buscado no banco
	-- linha, ID_Animal, chave, Data_Coleta, Observacao, data_valida, ocorrencias, id_animal_vivo, visita_existente
DROP TABLE IF EXISTS aux_visita;
CREATE TABLE aux_visita AS
SELECT
	y.*,
	-- visita_existente = 1 quando o animal já tem visita no banco no mesmo dia (date() ignora a hora)
	-- só é calculada para datas válidas, para não comparar texto fora do padrão com data
	CASE WHEN y.data_valida = 1 THEN EXISTS (
		SELECT 1 FROM NOME_DO_BANCO.visita_veterinaria vv
		WHERE vv.id_animal_vivo = y.id_animal_vivo AND date(vv.data) = y.Data_Coleta
	) ELSE 0 END AS visita_existente
FROM (
	-- y: marca as datas válidas e as repetições e busca o animal:
	-- - data_valida -> 1 quando Data_Coleta está no padrão AAAA-MM-DD
	-- - ocorrencias -> quantas linhas da aba têm o mesmo animal e a mesma data (count(*) OVER (PARTITION BY ...))
	-- - id_animal_vivo -> animal com o mesmo código, comparado sem diferenciar maiúsculas e sem espaços, "_" e zeros do início ("4 LMA" = "04LMA" = "04_LMA"); NULL se não houver
	SELECT
		o.linha,
		o.ID_Animal,
		o.chave,
		o.Data_Coleta,
		o.Observacao,
		o.Data_Coleta REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' AS data_valida,
		count(*) OVER (PARTITION BY o.chave, o.Data_Coleta) AS ocorrencias,
		(
			SELECT min(av.id) FROM NOME_DO_BANCO.animal_vivo av
			WHERE trim(LEADING '0' FROM regexp_replace(lower(av.codigo), '[ _]', '')) COLLATE utf8mb4_unicode_ci = o.chave COLLATE utf8mb4_unicode_ci
		) AS id_animal_vivo
	FROM aux_visita_origem o
	WHERE o.Data_Coleta IS NOT NULL
) y;

-- =====================================================================================
-- Validação
-- =====================================================================================

-- 1) Linhas sem Data coleta
-- Essas linhas não são migradas. Mostra o início das observações para identificar a linha
SELECT o.linha, o.ID_Animal, left(o.Observacao, 80) AS Inicio_Observacao
FROM aux_visita_origem o
WHERE o.Data_Coleta IS NULL;

-- 2) Visitas com Data coleta fora do padrão AAAA-MM-DD
-- Essas visitas não são migradas
SELECT v.linha, v.ID_Animal, v.Data_Coleta
FROM aux_visita v
WHERE v.data_valida = 0;

-- 3) Visitas sem ID_Animal
-- Essas visitas não são migradas
SELECT v.linha, v.Data_Coleta, left(v.Observacao, 80) AS Inicio_Observacao
FROM aux_visita v
WHERE v.ID_Animal IS NULL;

-- 4) Animais não encontrados em animal_vivo
-- As visitas desses animais não são migradas
SELECT v.ID_Animal, count(*) AS Visitas
FROM aux_visita v
WHERE v.ID_Animal IS NOT NULL AND v.id_animal_vivo IS NULL
GROUP BY v.ID_Animal;

-- 5) Visitas repetidas na planilha (mesmo animal e mesma data)
-- Essas visitas não são migradas
SELECT v.ID_Animal, v.Data_Coleta, count(*) AS Linhas
FROM aux_visita v
WHERE v.ID_Animal IS NOT NULL AND v.ocorrencias > 1
GROUP BY v.chave, v.ID_Animal, v.Data_Coleta;

-- 6) Visitas que já existem no banco (mesmo animal e mesmo dia)
-- Essas visitas não são inseridas novamente
SELECT v.ID_Animal, v.Data_Coleta, vv.id AS ID_Visita_Banco, vv.data AS Data_Banco
FROM aux_visita v
INNER JOIN NOME_DO_BANCO.visita_veterinaria vv
	ON vv.id_animal_vivo = v.id_animal_vivo AND date(vv.data) = v.Data_Coleta
WHERE v.data_valida = 1;
