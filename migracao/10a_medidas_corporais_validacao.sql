-- !!! ALTERE QUALQUER OCORRENCIA DE NOME_DO_BANCO PARA O NOME DO BANCO DE DADOS !!!
USE mig_auxiliar;

-- Script de comparação para verificar os pontos de atenção da migração de medidas corporais de animais vivos

-- =====================================================================================
-- Tabelas Intermediárias
-- =====================================================================================

-- I) aux_medida_origem -> cópia da aba com o número de cada linha
	-- linha, (colunas da aba)
DROP TABLE IF EXISTS aux_medida_origem;
CREATE TABLE aux_medida_origem AS
-- row_number() OVER () numera as linhas na ordem e m.* seleciona todas as colunas da tabela m
SELECT row_number() OVER () AS linha, m.*
FROM `dados_registro_digital_de_anamnese-medidas_corporais_(cm)` m;

-- II) aux_medida_animal -> uma linha por linha preenchida da aba, com o animal e a primeira visita buscados no banco
	-- linha, ID_Animal, chave, ocorrencias, id_animal_vivo, id_visita_veterinaria
DROP TABLE IF EXISTS aux_medida_animal;
CREATE TABLE aux_medida_animal AS
SELECT
	y.*,
	(
		-- id_visita_veterinaria -> a visita mais antiga do animal no banco (ORDER BY data, id ... LIMIT 1); NULL se o animal não tiver visita
		SELECT vv.id FROM NOME_DO_BANCO.visita_veterinaria vv
		WHERE vv.id_animal_vivo = y.id_animal_vivo
		ORDER BY vv.data, vv.id
		LIMIT 1
	) AS id_visita_veterinaria
FROM (
	-- y: conta as repetições e busca o animal:
	-- - ocorrencias -> quantas linhas da aba têm o mesmo animal (count(*) OVER (PARTITION BY ...))
	-- - id_animal_vivo -> animal com o mesmo código, comparado sem diferenciar maiúsculas e sem espaços, "_" e zeros do início ("4 LMA" = "04LMA" = "04_LMA"); NULL se não houver
	SELECT
		o.linha,
		nullif(trim(o.ID_Animal), '') AS ID_Animal,
		trim(LEADING '0' FROM regexp_replace(lower(o.ID_Animal), '[ _]', '')) AS chave, -- código em minúsculas, sem espaços, "_" e zeros do início (trim(LEADING '0' ...)), usado na busca do animal
		count(*) OVER (PARTITION BY trim(LEADING '0' FROM regexp_replace(lower(o.ID_Animal), '[ _]', ''))) AS ocorrencias,
		(
			SELECT min(av.id) FROM NOME_DO_BANCO.animal_vivo av
			WHERE trim(LEADING '0' FROM regexp_replace(lower(av.codigo), '[ _]', '')) COLLATE utf8mb4_unicode_ci = trim(LEADING '0' FROM regexp_replace(lower(o.ID_Animal), '[ _]', '')) COLLATE utf8mb4_unicode_ci
		) AS id_animal_vivo
	FROM aux_medida_origem o
	-- concat_ws junta as colunas para descartar linhas totalmente vazias
	WHERE nullif(trim(concat_ws('', o.ID_Animal, o.`Comp.cabeça corpo`, o.`Comp. cauda`, o.`Altura escapular`, o.`Circunferência pescoço`, o.`Cincunferência tórax`)), '') IS NOT NULL
) y;

-- III) aux_medida -> uma linha por célula de medida preenchida, com o tipo de medida buscado no banco
	-- linha, tipo, valor, valor_valido, id_tipo_medida_corporal, medida_existente
DROP TABLE IF EXISTS aux_medida;
CREATE TABLE aux_medida AS
SELECT
	c.linha,
	c.tipo, -- descrição do tipo de medida correspondente à coluna
	c.valor,
	c.valor REGEXP '^[0-9]+([.,][0-9]+)?$' AS valor_valido, -- 1 quando o valor é um número (com ponto ou vírgula decimal)
	t.id AS id_tipo_medida_corporal,
	-- medida_existente = 1 quando a primeira visita do animal já tem uma medida desse tipo no banco
	EXISTS (
		SELECT 1 FROM NOME_DO_BANCO.medida_corporal_veterinario mc
		WHERE mc.id_visita_veterinaria = a.id_visita_veterinaria AND mc.id_tipo_medida_corporal = t.id
	) AS medida_existente
FROM (
	-- Cada SELECT do UNION ALL lê uma coluna de medida e devolve (linha, tipo de medida, valor)
	SELECT o.linha, 'Comprimento cabeça-corpo' AS tipo, trim(o.`Comp.cabeça corpo`) AS valor FROM aux_medida_origem o
	UNION ALL
	SELECT o.linha, 'Comprimento da cauda vertebral', trim(o.`Comp. cauda`) FROM aux_medida_origem o
	UNION ALL
	SELECT o.linha, 'Altura na cernelha (ombro frontal)', trim(o.`Altura escapular`) FROM aux_medida_origem o
	UNION ALL
	SELECT o.linha, 'Circunferência do pescoço', trim(o.`Circunferência pescoço`) FROM aux_medida_origem o
	UNION ALL
	SELECT o.linha, 'Circunferência torácica', trim(o.`Cincunferência tórax`) FROM aux_medida_origem o
) c
-- só as linhas preenchidas da aba (as de aux_medida_animal)
INNER JOIN aux_medida_animal a
	ON a.linha = c.linha
-- O tipo é buscado em tipo_medida_corporal_veterinario pela descrição; sem correspondência, id_tipo_medida_corporal fica NULL
LEFT JOIN NOME_DO_BANCO.tipo_medida_corporal_veterinario t
	ON t.descricao COLLATE utf8mb4_unicode_ci = c.tipo COLLATE utf8mb4_unicode_ci
WHERE nullif(c.valor, '') IS NOT NULL;

-- =====================================================================================
-- Validação
-- =====================================================================================

-- 1) Linhas com medidas e sem ID_Animal
-- Essas medidas não são migradas
SELECT a.linha, count(m.linha) AS Medidas
FROM aux_medida_animal a
LEFT JOIN aux_medida m
	ON m.linha = a.linha
WHERE a.ID_Animal IS NULL
GROUP BY a.linha;

-- 2) Animais não encontrados em animal_vivo
-- As medidas desses animais não são migradas
SELECT a.ID_Animal
FROM aux_medida_animal a
WHERE a.ID_Animal IS NOT NULL AND a.id_animal_vivo IS NULL;

-- 3) Animais sem visita veterinária cadastrada
-- As medidas desses animais não são migradas
SELECT a.ID_Animal
FROM aux_medida_animal a
WHERE a.id_animal_vivo IS NOT NULL AND a.id_visita_veterinaria IS NULL;

-- 4) Animais repetidos na planilha
-- As medidas desses animais não são migradas
SELECT a.ID_Animal, count(*) AS Linhas
FROM aux_medida_animal a
WHERE a.ID_Animal IS NOT NULL AND a.ocorrencias > 1
GROUP BY a.chave, a.ID_Animal;

-- 5) Animais sem nenhuma medida preenchida
-- Nenhuma medida é gerada para esses animais
SELECT a.ID_Animal
FROM aux_medida_animal a
WHERE NOT EXISTS (
	SELECT 1 FROM aux_medida m
	WHERE m.linha = a.linha
);

-- 6) Valores que não são números
-- Essas medidas não são migradas
SELECT a.ID_Animal, m.tipo AS Tipo_Medida, m.valor AS Valor_Planilha
FROM aux_medida m
INNER JOIN aux_medida_animal a
	ON a.linha = m.linha
WHERE m.valor_valido = 0;

-- 7) Tipos de medida não cadastrados em tipo_medida_corporal_veterinario
-- As medidas desses tipos não são migradas
SELECT m.tipo AS Tipo_Medida, count(*) AS Medidas
FROM aux_medida m
WHERE m.id_tipo_medida_corporal IS NULL
GROUP BY m.tipo;

-- 8) Medidas já cadastradas na primeira visita do animal (mesmo tipo)
-- Essas medidas não são inseridas novamente
SELECT a.ID_Animal, m.tipo AS Tipo_Medida, m.valor AS Valor_Planilha, mc.valor AS Valor_Banco
FROM aux_medida m
INNER JOIN aux_medida_animal a
	ON a.linha = m.linha
INNER JOIN NOME_DO_BANCO.medida_corporal_veterinario mc
	ON mc.id_visita_veterinaria = a.id_visita_veterinaria AND mc.id_tipo_medida_corporal = m.id_tipo_medida_corporal;
