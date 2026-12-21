-- !!! ALTERE QUALQUER OCORRENCIA DE NOME_DO_BANCO PARA O NOME DO BANCO DE DADOS !!!
USE mig_auxiliar;

-- Script de comparação para verificar os pontos de atenção da migração de amostras veterinárias

-- =====================================================================================
-- Tabelas Intermediárias
-- =====================================================================================

-- I) aux_amostra_origem -> cópia da aba com o número de cada linha
	-- linha, (colunas da aba)
DROP TABLE IF EXISTS aux_amostra_origem;
CREATE TABLE aux_amostra_origem AS
-- row_number() OVER () numera as linhas na ordem e a.* seleciona todas as colunas da tabela a
SELECT row_number() OVER () AS linha, a.*
FROM `dados_registro_digital_de_anamnese-amostras_coletadas` a;

-- II) aux_amostra -> uma linha por amostra ("Fecal e Swab" vira duas), com animal, visita, tipo, armazenamento e status buscados no banco
	-- linha, parte, ID_Animal, Nome_Animal, Data_Coleta, Amostra, Tipo, Data_Envio, Armazenamento, Status, Imagem, Observacao,
	-- data_valida, envio_valido, id_animal_vivo, id_visita_veterinaria, id_tipo_amostra, id_armazenamento, id_status
DROP TABLE IF EXISTS aux_amostra;
CREATE TABLE aux_amostra AS
SELECT
	z.*,
	-- id_visita_veterinaria -> visita do animal no mesmo dia da coleta (date() ignora a hora); só para datas válidas
	CASE WHEN z.data_valida = 1 THEN (
		SELECT min(vv.id) FROM NOME_DO_BANCO.visita_veterinaria vv
		WHERE vv.id_animal_vivo = z.id_animal_vivo AND date(vv.data) = z.Data_Coleta
	) END AS id_visita_veterinaria,
	(
		-- id_tipo_amostra -> tipo com a mesma descrição, comparada sem espaços; o collate utf8mb4_unicode_ci ignora acentos e maiúsculas ("Pelo" = "Pêlo")
		SELECT min(t.id) FROM NOME_DO_BANCO.tipo_amostra_veterinaria t
		WHERE replace(t.descricao, ' ', '') COLLATE utf8mb4_unicode_ci = replace(z.Tipo, ' ', '') COLLATE utf8mb4_unicode_ci
	) AS id_tipo_amostra,
	(
		-- id_armazenamento -> armazenamento do envio: armazém com o mesmo nome (sem diferenciar maiúsculas); NULL quando a célula está vazia ou o armazém não é encontrado
		SELECT min(ar.id) FROM NOME_DO_BANCO.armazem ar
		WHERE ar.nome COLLATE utf8mb4_unicode_ci = z.Armazenamento COLLATE utf8mb4_unicode_ci
	) AS id_armazenamento,
	(
		-- id_status -> status do envio: status com o mesmo nome (sem diferenciar maiúsculas); NULL quando a célula está vazia ou o status não é encontrado
		SELECT min(s.id) FROM NOME_DO_BANCO.enum_status_alocacao_amostra_veterinario s
		WHERE s.nome COLLATE utf8mb4_unicode_ci = z.Status COLLATE utf8mb4_unicode_ci
	) AS id_status
FROM (
	-- z: valida as datas e busca o animal:
	-- - data_valida / envio_valido -> 1 quando Data Coleta / Data envio estão no padrão AAAA-MM-DD
	-- - id_animal_vivo -> pelo ID_Animal quando preenchido; senão pelo Nome_Animal, só quando o nome corresponde a exatamente um animal
	-- - código e nome são comparados sem diferenciar maiúsculas e sem os zeros do início (trim(LEADING '0' ...)); no código também sem espaços e "_" ("4 LMA" = "04LMA" = "04_LMA")
	SELECT
		y.*,
		coalesce(y.Data_Coleta REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$', 0) AS data_valida,
		coalesce(y.Data_Envio REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$', 0) AS envio_valido,
		CASE
			WHEN y.ID_Animal IS NOT NULL THEN (
				SELECT min(av.id) FROM NOME_DO_BANCO.animal_vivo av
				WHERE trim(LEADING '0' FROM regexp_replace(lower(av.codigo), '[ _]', '')) COLLATE utf8mb4_unicode_ci
					= trim(LEADING '0' FROM regexp_replace(lower(y.ID_Animal), '[ _]', '')) COLLATE utf8mb4_unicode_ci
			)
			ELSE (
				SELECT CASE WHEN count(*) = 1 THEN min(av.id) END FROM NOME_DO_BANCO.animal_vivo av
				WHERE trim(LEADING '0' FROM lower(trim(av.nome))) COLLATE utf8mb4_unicode_ci
					= trim(LEADING '0' FROM lower(y.Nome_Animal)) COLLATE utf8mb4_unicode_ci
			)
		END AS id_animal_vivo
	FROM (
		-- y: "Fecal e Swab" é cruzado com as partes 1 e 2 e vira as amostras "Fecal Loops" e "Swab"; os demais tipos ficam só com a parte 1
		SELECT
			x.linha,
			p.parte,
			x.ID_Animal,
			x.Nome_Animal,
			x.Data_Coleta,
			x.Amostra,
			CASE
				WHEN replace(x.Amostra, ' ', '') COLLATE utf8mb4_unicode_ci = 'FecaleSwab' COLLATE utf8mb4_unicode_ci
					THEN CASE p.parte WHEN 1 THEN 'Fecal Loops' ELSE 'Swab' END
				ELSE x.Amostra
			END AS Tipo,
			x.Data_Envio,
			x.Armazenamento,
			x.Status,
			x.Imagem,
			x.Observacao
		FROM (
			-- (1)x: lê as colunas da aba sem espaços nas pontas (vazio vira NULL) e descarta as linhas totalmente vazias
			-- - Observacao -> colunas Observação e J juntas, separadas por " - " (concat_ws ignora as vazias)
			SELECT
				o.linha,
				nullif(trim(o.ID_Animal), '') AS ID_Animal,
				nullif(trim(o.Nome_Animal), '') AS Nome_Animal,
				nullif(trim(o.`Data Coleta`), '') AS Data_Coleta,
				nullif(trim(o.Amostra), '') AS Amostra,
				nullif(trim(o.`Data envio`), '') AS Data_Envio,
				nullif(trim(o.Armazenamento), '') AS Armazenamento,
				nullif(trim(o.Status), '') AS Status,
				nullif(trim(o.Imagem), '') AS Imagem,
				nullif(concat_ws(' - ', nullif(trim(o.`Observação`), ''), nullif(trim(o.Coluna_J), '')), '') AS Observacao
			FROM aux_amostra_origem o
			WHERE nullif(trim(concat_ws('', o.ID_Animal, o.Nome_Animal, o.`Data Coleta`, o.Amostra, o.`Data envio`, o.Armazenamento, o.Status, o.Imagem, o.`Observação`, o.Coluna_J)), '') IS NOT NULL
		) x
		-- as partes 1 e 2; a parte 2 só fica para "Fecal e Swab"
		INNER JOIN (SELECT 1 AS parte UNION ALL SELECT 2) p
			ON p.parte = 1 OR replace(x.Amostra, ' ', '') COLLATE utf8mb4_unicode_ci = 'FecaleSwab' COLLATE utf8mb4_unicode_ci
	) y
) z;

-- III) aux_alocacao -> uma linha por visita e tipo de amostra (uma alocação), com as amostras agrupadas
	-- id_visita_veterinaria, id_tipo_amostra, linha, amostras, alocacao_existente
	-- Entram só as amostras com visita e tipo encontrados
DROP TABLE IF EXISTS aux_alocacao;
CREATE TABLE aux_alocacao AS
SELECT
	g.*,
	-- alocacao_existente = 1 quando a visita já tem uma alocação desse tipo no banco
	EXISTS (
		SELECT 1 FROM NOME_DO_BANCO.alocacao_amostra_veterinario al
		WHERE al.id_visita_veterinaria = g.id_visita_veterinaria AND al.id_tipo_amostra = g.id_tipo_amostra
	) AS alocacao_existente
FROM (
	-- g: agrupa por visita e tipo:
	-- - linha -> a linha da primeira amostra do grupo, de onde vêm a imagem e a observação da alocação (linha e tipo identificam a amostra)
	-- - amostras -> número de amostras (linhas) do grupo
	SELECT
		a.id_visita_veterinaria,
		a.id_tipo_amostra,
		min(a.linha) AS linha,
		count(*) AS amostras
	FROM aux_amostra a
	WHERE a.id_visita_veterinaria IS NOT NULL AND a.id_tipo_amostra IS NOT NULL
	GROUP BY a.id_visita_veterinaria, a.id_tipo_amostra
) g;

-- =====================================================================================
-- Validação
-- =====================================================================================

-- 1) Amostras sem ID_Animal e sem Nome_Animal
-- Essas amostras não são migradas
SELECT a.linha, a.Data_Coleta, a.Amostra
FROM aux_amostra a
WHERE a.ID_Animal IS NULL AND a.Nome_Animal IS NULL;

-- 2) Animais não encontrados em animal_vivo
-- Busca pelo ID_Animal quando preenchido; senão pelo Nome_Animal (nome sem correspondência ou com mais de um animal)
-- Essas amostras não são migradas
SELECT
	a.ID_Animal,
	a.Nome_Animal,
	CASE WHEN a.ID_Animal IS NOT NULL THEN 'ID_Animal' ELSE 'Nome_Animal' END AS Busca,
	count(*) AS Amostras
FROM aux_amostra a
WHERE (a.ID_Animal IS NOT NULL OR a.Nome_Animal IS NOT NULL) AND a.id_animal_vivo IS NULL
GROUP BY a.ID_Animal, a.Nome_Animal;

-- 3) Data Coleta vazia ou fora do padrão AAAA-MM-DD
-- Essas amostras não são migradas
SELECT a.linha, a.ID_Animal, a.Nome_Animal, a.Data_Coleta, a.Amostra
FROM aux_amostra a
WHERE a.data_valida = 0;

-- 4) Amostras sem visita veterinária do animal na Data Coleta
-- Essas amostras não são migradas
SELECT a.ID_Animal, a.Nome_Animal, a.Data_Coleta, a.Tipo AS Amostra, a.Armazenamento
FROM aux_amostra a
WHERE a.id_animal_vivo IS NOT NULL AND a.data_valida = 1 AND a.id_visita_veterinaria IS NULL
ORDER BY a.linha, a.parte;

-- 5) Tipos de amostra não cadastrados em tipo_amostra_veterinaria
-- Essas amostras não são migradas
SELECT a.Tipo AS Amostra, count(*) AS Amostras
FROM aux_amostra a
WHERE a.id_tipo_amostra IS NULL
GROUP BY a.Tipo;

-- 6) Data envio fora do padrão AAAA-MM-DD
-- Essas amostras são migradas sem envio
SELECT a.linha, a.ID_Animal, a.Nome_Animal, a.Data_Coleta, a.Tipo AS Amostra, a.Data_Envio
FROM aux_amostra a
WHERE a.Data_Envio IS NOT NULL AND a.envio_valido = 0;

-- 7) Amostras enviadas com Armazenamento vazio ou não cadastrado em armazem
-- O envio dessas amostras não é migrado (a alocação é)
SELECT a.ID_Animal, a.Nome_Animal, a.Data_Coleta, a.Tipo AS Amostra, a.Data_Envio, a.Armazenamento
FROM aux_amostra a
WHERE a.envio_valido = 1 AND a.id_armazenamento IS NULL
ORDER BY a.linha, a.parte;

-- 8) Amostras enviadas com Status vazio ou não cadastrado em enum_status_alocacao_amostra_veterinario
-- O envio dessas amostras não é migrado (a alocação é)
SELECT a.ID_Animal, a.Nome_Animal, a.Data_Coleta, a.Tipo AS Amostra, a.Data_Envio, a.Status
FROM aux_amostra a
WHERE a.envio_valido = 1 AND a.id_status IS NULL
ORDER BY a.linha, a.parte;

-- 9) Amostras sem Data envio com Armazenamento ou Status preenchidos
-- Só a alocação é migrada; armazenamento e status pertencem ao envio e ficam de fora
SELECT a.ID_Animal, a.Nome_Animal, a.Data_Coleta, a.Tipo AS Amostra, a.Armazenamento, a.Status
FROM aux_amostra a
WHERE a.Data_Envio IS NULL AND (a.Armazenamento IS NOT NULL OR a.Status IS NOT NULL)
ORDER BY a.linha, a.parte;

-- 10) Amostras agrupadas (mesmo animal, visita e tipo em mais de uma linha)
-- Viram uma única alocação, com a imagem e a observação da primeira linha; cada linha enviada gera um envio
SELECT a.ID_Animal, a.Nome_Animal, a.Data_Coleta, a.Tipo AS Amostra, g.amostras AS Linhas
FROM aux_alocacao g
INNER JOIN aux_amostra a
	ON a.linha = g.linha AND a.id_tipo_amostra = g.id_tipo_amostra
WHERE g.amostras > 1;

-- 11) Alocações já cadastradas (mesma visita e tipo de amostra)
-- Essas alocações e seus envios não são inseridos novamente
SELECT a.ID_Animal, a.Nome_Animal, a.Data_Coleta, a.Tipo AS Amostra, al.id AS ID_Alocacao_Banco
FROM aux_alocacao g
INNER JOIN aux_amostra a
	ON a.linha = g.linha AND a.id_tipo_amostra = g.id_tipo_amostra
INNER JOIN NOME_DO_BANCO.alocacao_amostra_veterinario al
	ON al.id_visita_veterinaria = g.id_visita_veterinaria AND al.id_tipo_amostra = g.id_tipo_amostra;
