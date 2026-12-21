-- !!! ALTERE QUALQUER OCORRENCIA DE NOME_DO_BANCO PARA O NOME DO BANCO DE DADOS !!!

USE mig_auxiliar;

-- Tabela intermediária com uma linha por dose aplicada
-- transforma cada célula com data válida (utilizando regexp) nas colunas de vacinação em uma linha própria
DROP TABLE IF EXISTS aux_aplicacao_vacina;
CREATE TABLE aux_aplicacao_vacina AS
-- 1ª dose da V8
SELECT a.ID_Animal, a.Nome_Animal, 'V8' AS vacina, a.`Protocolo V8` AS protocolo, trim(a.`Data 1° V8`) AS data_aplicacao FROM `dados_registro_digital_de_anamnese-Vacinas` a
WHERE trim(a.`Data 1° V8`) REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
UNION ALL
-- 2ª dose da V8
SELECT a.ID_Animal, a.Nome_Animal, 'V8', a.`Protocolo V8`, trim(a.`Data 2° V8`) FROM `dados_registro_digital_de_anamnese-Vacinas` a
WHERE trim(a.`Data 2° V8`) REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
UNION ALL
-- 3ª dose da V8
SELECT a.ID_Animal, a.Nome_Animal, 'V8', a.`Protocolo V8`, trim(a.`Data 3° V8`) FROM `dados_registro_digital_de_anamnese-Vacinas` a
WHERE trim(a.`Data 3° V8`) REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
UNION ALL
-- Dose de Raiva 2025
SELECT a.ID_Animal, a.Nome_Animal, 'Raiva', NULL, trim(a.`Data RAIVA 2025`) FROM `dados_registro_digital_de_anamnese-Vacinas` a
WHERE trim(a.`Data RAIVA 2025`) REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
UNION ALL
-- Dose de Raiva 2026
SELECT a.ID_Animal, a.Nome_Animal, 'Raiva', NULL, trim(a.`Data RAIVA 2026`) FROM `dados_registro_digital_de_anamnese-Vacinas` a
WHERE trim(a.`Data RAIVA 2026`) REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$';


START TRANSACTION;

-- Quantidade de registros que devem ser inseridos: aplicações de aux_aplicacao_vacina 
-- cujo animal está cadastrado em animal_vivo
SET @registros_esperados = (
	SELECT count(*) FROM aux_aplicacao_vacina r
	WHERE (
		(
			nullif(trim(r.ID_Animal), '') IS NOT NULL
			AND EXISTS (
				SELECT 1 FROM NOME_DO_BANCO.animal_vivo av
				WHERE trim(LEADING '0' FROM regexp_replace(lower(av.codigo), '[ _]', '')) COLLATE utf8mb4_unicode_ci = trim(LEADING '0' FROM regexp_replace(lower(r.ID_Animal), '[ _]', '')) COLLATE utf8mb4_unicode_ci
			)
		)
		OR (
			nullif(trim(r.ID_Animal), '') IS NULL
			AND EXISTS (
				SELECT 1 FROM NOME_DO_BANCO.animal_vivo av
				WHERE lower(trim(av.nome)) COLLATE utf8mb4_unicode_ci = lower(trim(r.Nome_Animal)) COLLATE utf8mb4_unicode_ci
			)
		)
	)
	-- Aplicação já cadastrada (mesmo animal, mesma vacina e mesma data) não conta como esperada
	AND NOT EXISTS (
		SELECT 1 FROM NOME_DO_BANCO.aplicacao_vacina x
		INNER JOIN NOME_DO_BANCO.animal_vivo av ON av.id = x.id_animal_vivo
		INNER JOIN NOME_DO_BANCO.vacina vv ON vv.id = x.id_vacina
		WHERE lower(trim(vv.nome)) COLLATE utf8mb4_unicode_ci = lower(r.vacina) COLLATE utf8mb4_unicode_ci
		AND date(x.data) = r.data_aplicacao
		AND (
			(
				nullif(trim(r.ID_Animal), '') IS NOT NULL
				AND trim(LEADING '0' FROM regexp_replace(lower(av.codigo), '[ _]', '')) COLLATE utf8mb4_unicode_ci = trim(LEADING '0' FROM regexp_replace(lower(r.ID_Animal), '[ _]', '')) COLLATE utf8mb4_unicode_ci
			)
			OR (
				nullif(trim(r.ID_Animal), '') IS NULL
				AND lower(trim(av.nome)) COLLATE utf8mb4_unicode_ci = lower(trim(r.Nome_Animal)) COLLATE utf8mb4_unicode_ci
			)
		)
	)
);

-- Insere na tabela aplicacao_vacina
INSERT INTO NOME_DO_BANCO.aplicacao_vacina (id_animal_vivo, id_vacina, id_visita_veterinaria, id_responsavel, data, id_tipo_vacina)
SELECT b.id, v.id, NULL, 0, concat(r.data_aplicacao, 'T12:00:00'), t.id FROM aux_aplicacao_vacina r
-- Vincula ao cadastro do animal vivo
INNER JOIN NOME_DO_BANCO.animal_vivo b
	ON (
		nullif(trim(r.ID_Animal), '') IS NOT NULL
		AND trim(LEADING '0' FROM regexp_replace(lower(b.codigo), '[ _]', '')) COLLATE utf8mb4_unicode_ci = trim(LEADING '0' FROM regexp_replace(lower(r.ID_Animal), '[ _]', '')) COLLATE utf8mb4_unicode_ci
	)
	OR (
		nullif(trim(r.ID_Animal), '') IS NULL
		AND lower(trim(b.nome)) COLLATE utf8mb4_unicode_ci = lower(trim(r.Nome_Animal)) COLLATE utf8mb4_unicode_ci
	)
-- Obtém o ID da vacina
INNER JOIN NOME_DO_BANCO.vacina v
	ON lower(trim(v.nome)) COLLATE utf8mb4_unicode_ci = lower(r.vacina) COLLATE utf8mb4_unicode_ci
-- Busca opcional do tipo/protocolo da vacina em enum_tipo_vacina
LEFT JOIN NOME_DO_BANCO.enum_tipo_vacina t
	ON lower(trim(t.nome)) COLLATE utf8mb4_unicode_ci = lower(trim(r.protocolo)) COLLATE utf8mb4_unicode_ci

-- Verificação para garantir que só sejam inseridos animais que possuam correspondência em animal_vivo
WHERE (
	(
		-- Animal com ID só insere se houver correspondência pelo código
		nullif(trim(r.ID_Animal), '') IS NOT NULL
		AND EXISTS (
			SELECT 1 FROM NOME_DO_BANCO.animal_vivo av
			WHERE trim(LEADING '0' FROM regexp_replace(lower(av.codigo), '[ _]', '')) COLLATE utf8mb4_unicode_ci = trim(LEADING '0' FROM regexp_replace(lower(r.ID_Animal), '[ _]', '')) COLLATE utf8mb4_unicode_ci
		)
	)
	OR (
		-- Animal sem ID só insere se houver correspondência pelo nome
		nullif(trim(r.ID_Animal), '') IS NULL
		AND EXISTS (
			SELECT 1 FROM NOME_DO_BANCO.animal_vivo av
			WHERE lower(trim(av.nome)) COLLATE utf8mb4_unicode_ci = lower(trim(r.Nome_Animal)) COLLATE utf8mb4_unicode_ci
		)
	)
)
-- Aplicação já cadastrada não é inserida em duplicidade
AND NOT EXISTS (
	SELECT 1 FROM NOME_DO_BANCO.aplicacao_vacina x
	WHERE x.id_animal_vivo = b.id
	AND x.id_vacina = v.id
	AND date(x.data) = r.data_aplicacao
);

-- Compara a quantidade esperada (@registros_esperados) com a quantidade
-- inserida pelo comando INSERT imediatamente anterior (row_count())
SELECT
	@registros_esperados AS registros_esperados,
	row_count() AS registros_inseridos;

-- Se tudo estiver correto, execute COMMIT; caso contrário, execute ROLLBACK;