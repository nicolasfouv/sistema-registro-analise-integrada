-- !!! ALTERE QUALQUER OCORRENCIA DE NOME_DO_BANCO PARA O NOME DO BANCO DE DADOS !!!

USE mig_auxiliar;

START TRANSACTION;

-- Quantidade de registros que devem ser inseridos: linhas com ID_Animal, Nome_Animal e Sexo preenchidos
-- e que ainda não existem em animal_vivo
SET @registros_esperados = (
	SELECT count(*) FROM `dados_registro_digital_de_anamnese-Animais_fora_da_amostragem` a
	WHERE nullif(trim(a.ID_Animal), '') IS NOT NULL
	AND nullif(trim(a.Nome_Animal), '') IS NOT NULL
	AND nullif(trim(a.Sexo), '') IS NOT NULL
	AND NOT EXISTS (
		SELECT 1 FROM NOME_DO_BANCO.animal_vivo b
		WHERE trim(LEADING '0' FROM regexp_replace(lower(b.codigo), '[ _]', '')) COLLATE utf8mb4_unicode_ci = trim(LEADING '0' FROM regexp_replace(lower(a.ID_Animal), '[ _]', '')) COLLATE utf8mb4_unicode_ci
	)
);

-- Insere na tabela animal_vivo
INSERT INTO NOME_DO_BANCO.animal_vivo (codigo, id_especie, nome, id_genero, data_nascimento, idade, ativo, foto_animal, link_carteirinha, id_tutor, fora_da_amostragem, latitude, longitude)
SELECT
	trim(a.ID_Animal),
	-- Espécie
	1,
	trim(a.Nome_Animal),
	g.id,
	-- Data de nascimento recebe 01/01 do ano atual menos a idade
	CASE
		WHEN trim(a.`Idade (anos)`) REGEXP '^[0-9]{1,3}$'
		THEN concat(year(curdate()) - cast(trim(a.`Idade (anos)`) AS UNSIGNED), '-01-01T12:00:00')
	END,
	-- idade recebe false quando a idade da planilha está preenchida e é numérica
	CASE
		WHEN trim(a.`Idade (anos)`) REGEXP '^[0-9]{1,3}$' THEN FALSE
	END,
	FALSE,
	NULL,
	-- Link da carteirinha
	(
		SELECT max(trim(v.`Carteiras entregues`)) FROM `dados_registro_digital_de_anamnese-Vacinas` v
		WHERE nullif(trim(v.ID_Animal), '') IS NOT NULL
		AND trim(LEADING '0' FROM regexp_replace(lower(v.ID_Animal), '[ _]', '')) = trim(LEADING '0' FROM regexp_replace(lower(a.ID_Animal), '[ _]', ''))
		AND trim(v.`Carteiras entregues`) REGEXP '^https?://'
	),
	-- Busca tutor
	(
		SELECT min(t.id) FROM NOME_DO_BANCO.tutor t
		WHERE lower(trim(t.nome)) COLLATE utf8mb4_unicode_ci = lower(nullif(trim(a.Tutor), '')) COLLATE utf8mb4_unicode_ci
	),
	TRUE,
	NULL,
	NULL
FROM `dados_registro_digital_de_anamnese-Animais_fora_da_amostragem` a
-- Obtém o ID do sexo na tabela enum_genero_animal
INNER JOIN NOME_DO_BANCO.enum_genero_animal g
	ON lower(trim(g.nome)) COLLATE utf8mb4_unicode_ci = lower(trim(a.Sexo)) COLLATE utf8mb4_unicode_ci

-- Somente linhas com os campos obrigatórios preenchidos
WHERE nullif(trim(a.ID_Animal), '') IS NOT NULL
AND nullif(trim(a.Nome_Animal), '') IS NOT NULL
AND nullif(trim(a.Sexo), '') IS NOT NULL
-- Animal já cadastrado não é inserido em duplicidade
AND NOT EXISTS (
	SELECT 1 FROM NOME_DO_BANCO.animal_vivo b
	WHERE trim(LEADING '0' FROM regexp_replace(lower(b.codigo), '[ _]', '')) COLLATE utf8mb4_unicode_ci = trim(LEADING '0' FROM regexp_replace(lower(a.ID_Animal), '[ _]', '')) COLLATE utf8mb4_unicode_ci
);

-- Compara a quantidade esperada (@registros_esperados) com a quantidade
-- inserida pelo comando INSERT imediatamente anterior (row_count())
SELECT
	@registros_esperados AS registros_esperados,
	row_count() AS registros_inseridos;

-- Se tudo estiver correto, execute COMMIT; caso contrário, execute ROLLBACK;
