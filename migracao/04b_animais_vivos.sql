-- !!! ALTERE QUALQUER OCORRENCIA DE NOME_DO_BANCO PARA O NOME DO BANCO DE DADOS !!!

USE mig_auxiliar;

-- Tabelas intermediárias
DROP TABLE IF EXISTS aux_origem_animal;
CREATE TABLE aux_origem_animal AS
SELECT 1 AS prioridade, row_number() OVER () AS linha, e.ID_Animal, e.Nome_Animal, e.Tutor, e.Sexo, e.`Idade (anos)` AS Idade
FROM `dados_registro_digital_de_anamnese-exame_físico` e
UNION ALL
SELECT 2, row_number() OVER (), v.ID_Animal, v.Nome_Animal, NULL, v.Sexo, NULL
FROM `dados_registro_digital_de_anamnese-Vacinas` v;


-- Exame físico (prioridade 1) é a fonte primária; Vacinas (prioridade 2) só é usada quando o animal não consta em Exame físico
DROP TABLE IF EXISTS aux_animal_vivo;
CREATE TABLE aux_animal_vivo AS
SELECT
	k.chave,
	CASE k.prioridade WHEN 1 THEN 'Exame físico' ELSE 'Vacinas' END AS origem,
    -- Cada campo recebe o primeiro valor preenchido nas linhas do animal
	(SELECT trim(o.ID_Animal) FROM aux_origem_animal o
		WHERE o.prioridade = k.prioridade AND trim(LEADING '0' FROM regexp_replace(lower(o.ID_Animal), '[ _]', '')) = k.chave
		AND nullif(trim(o.ID_Animal), '') IS NOT NULL ORDER BY o.linha LIMIT 1) AS ID_Animal,
	(SELECT trim(o.Nome_Animal) FROM aux_origem_animal o
		WHERE o.prioridade = k.prioridade AND trim(LEADING '0' FROM regexp_replace(lower(o.ID_Animal), '[ _]', '')) = k.chave
		AND nullif(trim(o.Nome_Animal), '') IS NOT NULL ORDER BY o.linha LIMIT 1) AS Nome_Animal,
	(SELECT trim(o.Tutor) FROM aux_origem_animal o
		WHERE o.prioridade = k.prioridade AND trim(LEADING '0' FROM regexp_replace(lower(o.ID_Animal), '[ _]', '')) = k.chave
		AND nullif(trim(o.Tutor), '') IS NOT NULL ORDER BY o.linha LIMIT 1) AS Tutor,
	(SELECT trim(o.Sexo) FROM aux_origem_animal o
		WHERE o.prioridade = k.prioridade AND trim(LEADING '0' FROM regexp_replace(lower(o.ID_Animal), '[ _]', '')) = k.chave
		AND nullif(trim(o.Sexo), '') IS NOT NULL ORDER BY o.linha LIMIT 1) AS Sexo,
	(SELECT trim(o.Idade) FROM aux_origem_animal o
		WHERE o.prioridade = k.prioridade AND trim(LEADING '0' FROM regexp_replace(lower(o.ID_Animal), '[ _]', '')) = k.chave
		AND nullif(trim(o.Idade), '') IS NOT NULL ORDER BY o.linha LIMIT 1) AS Idade,
    -- Nome_Vacinas e Sexo_Vacinas guardam os valores de Vacinas apenas para a verificação de divergências
	(SELECT trim(o.Nome_Animal) FROM aux_origem_animal o
		WHERE o.prioridade = 2 AND trim(LEADING '0' FROM regexp_replace(lower(o.ID_Animal), '[ _]', '')) = k.chave
		AND nullif(trim(o.Nome_Animal), '') IS NOT NULL ORDER BY o.linha LIMIT 1) AS Nome_Vacinas,
	(SELECT trim(o.Sexo) FROM aux_origem_animal o
		WHERE o.prioridade = 2 AND trim(LEADING '0' FROM regexp_replace(lower(o.ID_Animal), '[ _]', '')) = k.chave
		AND nullif(trim(o.Sexo), '') IS NOT NULL ORDER BY o.linha LIMIT 1) AS Sexo_Vacinas
FROM (
	SELECT trim(LEADING '0' FROM regexp_replace(lower(o.ID_Animal), '[ _]', '')) AS chave, min(o.prioridade) AS prioridade
	FROM aux_origem_animal o
	WHERE nullif(trim(o.ID_Animal), '') IS NOT NULL
	GROUP BY trim(LEADING '0' FROM regexp_replace(lower(o.ID_Animal), '[ _]', ''))
) k;

START TRANSACTION;

-- Quantidade de registros que devem ser inseridos: animais consolidados com Nome_Animal e Sexo preenchidos, o existencia do ID já é verificada em aux_animal_vivo
SET @registros_esperados = (
	SELECT count(*) FROM aux_animal_vivo a
	WHERE nullif(trim(a.Nome_Animal), '') IS NOT NULL
	AND nullif(trim(a.Sexo), '') IS NOT NULL
	AND NOT EXISTS (
		SELECT 1 FROM NOME_DO_BANCO.animal_vivo b
		WHERE trim(LEADING '0' FROM regexp_replace(lower(b.codigo), '[ _]', '')) COLLATE utf8mb4_unicode_ci = a.chave COLLATE utf8mb4_unicode_ci
	)
);

-- Insere na tabela animal_vivo (uma linha de aux_animal_vivo = um animal)
INSERT INTO NOME_DO_BANCO.animal_vivo (codigo, id_especie, nome, id_genero, data_nascimento, idade, ativo, foto_animal, link_carteirinha, id_tutor, fora_da_amostragem, latitude, longitude)
SELECT
	a.ID_Animal,
	-- Espécie
	1,
	a.Nome_Animal,
	g.id,
	-- Idade válida recebe ano atual menos a idade, arredondado para baixo, em 01/01
	CASE
		WHEN a.Idade REGEXP '^[0-9]{1,3}([.,][0-9]+)?$'
		THEN concat(cast(floor(year(curdate()) - cast(replace(a.Idade, ',', '.') AS DECIMAL(8,3))) AS SIGNED), '-01-01T12:00:00')
	END,
	-- idade recebe false quando a idade da planilha está preenchida e é valida
	CASE
		WHEN a.Idade REGEXP '^[0-9]{1,3}([.,][0-9]+)?$' THEN FALSE
	END,
	FALSE,
	NULL,
	-- Link da carteirinha
	(
		SELECT max(trim(v.`Carteiras entregues`)) FROM `dados_registro_digital_de_anamnese-Vacinas` v
		WHERE nullif(trim(v.ID_Animal), '') IS NOT NULL
		AND trim(LEADING '0' FROM regexp_replace(lower(v.ID_Animal), '[ _]', '')) = a.chave
		AND trim(v.`Carteiras entregues`) REGEXP '^https?://'
	),
	-- Busca tutor
	(
		SELECT min(t.id) FROM NOME_DO_BANCO.tutor t
		WHERE lower(trim(t.nome)) COLLATE utf8mb4_unicode_ci = lower(nullif(trim(a.Tutor), '')) COLLATE utf8mb4_unicode_ci
	),
	-- Animais desta etapa estão dentro da amostragem
	FALSE,
	NULL,
	NULL
FROM aux_animal_vivo a
-- Obtém o ID do sexo na tabela enum_genero_animal
INNER JOIN NOME_DO_BANCO.enum_genero_animal g
	ON lower(trim(g.nome)) COLLATE utf8mb4_unicode_ci = lower(trim(a.Sexo)) COLLATE utf8mb4_unicode_ci

-- Somente animais com os campos obrigatórios preenchidos
WHERE nullif(trim(a.Nome_Animal), '') IS NOT NULL
AND nullif(trim(a.Sexo), '') IS NOT NULL
-- Animal já cadastrado não é inserido em duplicidade
AND NOT EXISTS (
	SELECT 1 FROM NOME_DO_BANCO.animal_vivo b
	WHERE trim(LEADING '0' FROM regexp_replace(lower(b.codigo), '[ _]', '')) COLLATE utf8mb4_unicode_ci = a.chave COLLATE utf8mb4_unicode_ci
);

-- Compara a quantidade esperada (@registros_esperados) com a quantidade
-- inserida pelo comando INSERT imediatamente anterior (row_count())
SELECT
	@registros_esperados AS registros_esperados,
	row_count() AS registros_inseridos;

-- Se tudo estiver correto, execute COMMIT; caso contrário, execute ROLLBACK;
