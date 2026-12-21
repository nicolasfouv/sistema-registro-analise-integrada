-- !!! ALTERE QUALQUER OCORRENCIA DE NOME_DO_BANCO PARA O NOME DO BANCO DE DADOS !!!
USE mig_auxiliar;

-- Script de comparação para verificar os pontos de atenção da migração de castrações

-- Tabelas intermediárias (consolidação das castrações da aba Exame físico)
DROP TABLE IF EXISTS aux_castracao;
CREATE TABLE aux_castracao AS
SELECT
	x.linha, x.ID_Animal, x.chave, x.Nome_Animal, x.Texto, x.Data_Texto,
	-- Data é Data_Texto convertida, ou NULL quando a data não existe no calendário (ex.: 31/02/2026) ou o ano é anterior a 1900.
	CASE
		WHEN x.Data_Texto IS NULL THEN NULL
		WHEN substr(x.Data_Texto, 7, 4) < '1900' THEN NULL
		WHEN substr(x.Data_Texto, 4, 2) NOT BETWEEN '01' AND '12' THEN NULL
		WHEN substr(x.Data_Texto, 1, 2) = '00' THEN NULL
		WHEN cast(substr(x.Data_Texto, 1, 2) AS UNSIGNED) > day(last_day(concat(substr(x.Data_Texto, 7, 4), '-', substr(x.Data_Texto, 4, 2), '-01'))) THEN NULL
		ELSE str_to_date(x.Data_Texto, '%d/%m/%Y')
	END AS Data
FROM (
	SELECT
		row_number() OVER () AS linha,
		nullif(trim(e.ID_Animal), '') AS ID_Animal,
		trim(LEADING '0' FROM regexp_replace(lower(e.ID_Animal), '[ _]', '')) AS chave,
		nullif(trim(e.Nome_Animal), '') AS Nome_Animal,
		trim(e.`Castração`) AS Texto,
		regexp_substr(e.`Castração`, '[0-9]{2}/[0-9]{2}/[0-9]{4}') AS Data_Texto
	FROM `dados_registro_digital_de_anamnese-exame_físico` e
) x
WHERE nullif(x.Texto, '') IS NOT NULL;

-- Uma linha por animal com ID_Animal e data válida.
-- Quando o animal tem mais de uma data, vale a mais antiga e o texto dessa mesma linha
DROP TABLE IF EXISTS aux_castracao_animal;
CREATE TABLE aux_castracao_animal AS
SELECT c.chave, c.ID_Animal, c.Data, c.Texto
FROM aux_castracao c
WHERE c.ID_Animal IS NOT NULL
AND c.Data IS NOT NULL
AND c.linha = (
	SELECT c2.linha FROM aux_castracao c2
	WHERE c2.chave = c.chave AND c2.Data IS NOT NULL
	ORDER BY c2.Data, c2.linha LIMIT 1
);

-- 1) Castração preenchida em linhas sem ID_Animal
SELECT c.Nome_Animal, c.Texto AS Castracao_Planilha
FROM aux_castracao c
WHERE c.ID_Animal IS NULL;

-- 2) Castração preenchida sem data válida no padrão dd/mm/aaaa
SELECT
	c.ID_Animal, c.Nome_Animal, c.Texto AS Castracao_Planilha,
	CASE
		WHEN c.Data_Texto IS NULL THEN 'Sem data no padrão dd/mm/aaaa'
		ELSE concat('Data inexistente (', c.Data_Texto, ')')
	END AS Problema
FROM aux_castracao c
WHERE c.Data IS NULL
ORDER BY c.linha;

-- 3) Animais da planilha que não estão cadastrados em animal_vivo
SELECT a.ID_Animal, a.Data AS Data_Castracao, a.Texto AS Castracao_Planilha
FROM aux_castracao_animal a
WHERE NOT EXISTS (
	SELECT 1 FROM NOME_DO_BANCO.animal_vivo b
	WHERE trim(LEADING '0' FROM regexp_replace(lower(b.codigo), '[ _]', '')) COLLATE utf8mb4_unicode_ci = a.chave COLLATE utf8mb4_unicode_ci
);

-- 4) Mais de uma data de castração
SELECT c.ID_Animal, c.Texto AS Castracao_Planilha, 'Mais de uma data na célula' AS Problema, c.Data_Texto AS Data_Migrada
FROM aux_castracao c
WHERE c.Data_Texto IS NOT NULL
AND regexp_substr(c.Texto, '[0-9]{2}/[0-9]{2}/[0-9]{4}', 1, 2) IS NOT NULL
UNION ALL
SELECT
	min(c.ID_Animal),
	group_concat(c.Texto ORDER BY c.linha SEPARATOR ' | '),
	'Datas diferentes em linhas do mesmo animal',
	date_format(min(c.Data), '%d/%m/%Y')
FROM aux_castracao c
WHERE c.ID_Animal IS NOT NULL AND c.Data IS NOT NULL
GROUP BY c.chave
HAVING count(DISTINCT c.Data) > 1;

-- 5) Animais que já possuem castração cadastrada em castracao
SELECT a.ID_Animal, b.id AS ID_Animal_Banco, x.id AS ID_Castracao_Banco, x.data AS Data_Banco, a.Data AS Data_Planilha
FROM aux_castracao_animal a
INNER JOIN NOME_DO_BANCO.animal_vivo b
	ON trim(LEADING '0' FROM regexp_replace(lower(b.codigo), '[ _]', '')) COLLATE utf8mb4_unicode_ci = a.chave COLLATE utf8mb4_unicode_ci
INNER JOIN NOME_DO_BANCO.castracao x
	ON x.id_animal_vivo = b.id;
