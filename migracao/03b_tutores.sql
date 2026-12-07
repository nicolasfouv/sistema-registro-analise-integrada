-- !!! ALTERE QUALQUER OCORRENCIA DE NOME_DO_BANCO PARA O NOME DO BANCO DE DADOS !!!

USE mig_auxiliar;

START TRANSACTION;

-- Quantidade de registros que devem ser inseridos: linhas com nome preenchido e que ainda não existem em tutor
SET @registros_esperados = (
	SELECT count(*) FROM `planilha_entrevistas-Planilha1` a
	WHERE nullif(trim(a.`Reg. Nº`), '') IS NOT NULL
	AND NOT EXISTS (
		SELECT 1 FROM NOME_DO_BANCO.tutor t
		WHERE lower(trim(t.nome)) COLLATE utf8mb4_unicode_ci = lower(trim(a.`Reg. Nº`)) COLLATE utf8mb4_unicode_ci
	)
);

-- Insere na tabela tutor
INSERT INTO NOME_DO_BANCO.tutor (nome, id_genero, data_nascimento, endereco, latitude, longitude)
SELECT	trim(a.`Reg. Nº`),	g.id,
	-- Ano de nascimento = ano atual - idade, fixando 01/01
	concat(year(curdate()) - cast(trim(a.`2) Idade:`) AS UNSIGNED), '-01-01T12:00:00'),
	NULL, NULL, NULL
FROM `planilha_entrevistas-Planilha1` a
-- Obtém o ID do gênero na tabela enum_genero
INNER JOIN NOME_DO_BANCO.enum_genero g
	ON lower(trim(g.nome)) COLLATE utf8mb4_unicode_ci = (
		CASE lower(trim(a.`1) Respondente:`))
			WHEN 'feminino' THEN 'mulher'
			WHEN 'masculino' THEN 'homem'
			ELSE 'outro'
		END
	) COLLATE utf8mb4_unicode_ci

-- Somente linhas com nome, gênero e idade numérica
WHERE nullif(trim(a.`Reg. Nº`), '') IS NOT NULL
AND nullif(trim(a.`1) Respondente:`), '') IS NOT NULL
AND trim(a.`2) Idade:`) REGEXP '^[0-9]{1,3}$'
-- Tutor já cadastrado não é inserido em duplicidade
AND NOT EXISTS (
	SELECT 1 FROM NOME_DO_BANCO.tutor t
	WHERE lower(trim(t.nome)) COLLATE utf8mb4_unicode_ci = lower(trim(a.`Reg. Nº`)) COLLATE utf8mb4_unicode_ci
);

-- Compara a quantidade esperada (@registros_esperados) com a quantidade
-- inserida pelo comando INSERT imediatamente anterior (row_count())
SELECT
	@registros_esperados AS registros_esperados,
	row_count() AS registros_inseridos;

-- Se tudo estiver correto, execute COMMIT; caso contrário, execute ROLLBACK;