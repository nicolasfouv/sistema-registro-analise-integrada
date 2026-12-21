-- !!! ALTERE QUALQUER OCORRENCIA DE NOME_DO_BANCO PARA O NOME DO BANCO DE DADOS !!!

USE mig_auxiliar;

-- Tabelas intermediárias
-- Uma linha por célula preenchida da coluna Castração. "linha" é a posição da linha na aba, na ordem de importação
DROP TABLE IF EXISTS aux_castracao;
CREATE TABLE aux_castracao AS
SELECT
	x.linha, x.ID_Animal, x.chave, x.Nome_Animal, x.Texto, x.Data_Texto,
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

-- Uma linha por animal com ID_Animal e data válida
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

START TRANSACTION;

-- Quantidade de registros que devem ser inseridos: animais de aux_castracao_animal (com ID_Animal e data válida)
-- cadastrados em animal_vivo e que ainda não possuem castração em castracao
SET @registros_esperados = (
	SELECT count(*) FROM aux_castracao_animal a
	WHERE EXISTS (
		SELECT 1 FROM NOME_DO_BANCO.animal_vivo av
		WHERE trim(LEADING '0' FROM regexp_replace(lower(av.codigo), '[ _]', '')) COLLATE utf8mb4_unicode_ci = a.chave COLLATE utf8mb4_unicode_ci
	)
	AND NOT EXISTS (
		SELECT 1 FROM NOME_DO_BANCO.castracao x
		INNER JOIN NOME_DO_BANCO.animal_vivo b ON b.id = x.id_animal_vivo
		WHERE trim(LEADING '0' FROM regexp_replace(lower(b.codigo), '[ _]', '')) COLLATE utf8mb4_unicode_ci = a.chave COLLATE utf8mb4_unicode_ci
	)
);

-- Insere na tabela castracao
INSERT INTO NOME_DO_BANCO.castracao (id_animal_vivo, id_visita_veterinaria, id_responsavel, data, observacao)
SELECT
	-- Animal buscado
	b.id,
	NULL,
	NULL,
	-- Data extraída do texto da célula
	concat(date_format(a.Data, '%Y-%m-%d'), 'T12:00:00'),
	-- Texto completo da célula Castração (da linha da data escolhida)
	a.Texto
FROM aux_castracao_animal a
INNER JOIN NOME_DO_BANCO.animal_vivo b
	ON trim(LEADING '0' FROM regexp_replace(lower(b.codigo), '[ _]', '')) COLLATE utf8mb4_unicode_ci = a.chave COLLATE utf8mb4_unicode_ci
-- Animal que já possui castração não recebe outra
WHERE NOT EXISTS (
	SELECT 1 FROM NOME_DO_BANCO.castracao x
	WHERE x.id_animal_vivo = b.id
);

-- Compara a quantidade esperada (@registros_esperados) com a quantidade
-- inserida pelo comando INSERT imediatamente anterior (row_count()).
SELECT
	@registros_esperados AS registros_esperados,
	row_count() AS registros_inseridos;

-- Se tudo estiver correto, execute COMMIT; caso contrário, execute ROLLBACK;
