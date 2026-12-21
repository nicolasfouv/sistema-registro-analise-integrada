-- !!! ALTERE QUALQUER OCORRENCIA DE NOME_DO_BANCO PARA O NOME DO BANCO DE DADOS !!!
USE mig_auxiliar;

-- Script de comparação para verificar os pontos de atenção da migração de animais fora da amostragem

-- 1) Campos obrigatórios: ID_Animal, Nome_Animal e Sexo vazios
-- Registros com algum desses campos vazio não são migrados
SELECT
	a.ID_Animal, a.Nome_Animal, a.Tutor, a.Sexo,
	concat_ws(' / ',
		CASE WHEN nullif(trim(a.ID_Animal), '') IS NULL THEN 'ID_Animal vazio' END,
		CASE WHEN nullif(trim(a.Nome_Animal), '') IS NULL THEN 'Nome_Animal vazio' END,
		CASE WHEN nullif(trim(a.Sexo), '') IS NULL THEN 'Sexo vazio' END
	) AS Problema
FROM `dados_registro_digital_de_anamnese-Animais_fora_da_amostragem` a
WHERE nullif(trim(concat_ws('', a.ID_Animal, a.Nome_Animal, a.Tutor, a.Sexo, a.`Idade (anos)`)), '') IS NOT NULL
AND (
	nullif(trim(a.ID_Animal), '') IS NULL
	OR nullif(trim(a.Nome_Animal), '') IS NULL
	OR nullif(trim(a.Sexo), '') IS NULL
);

-- 2) Sexo sem correspondência em enum_genero_animal
-- Registros com sexo sem correspondência não são migrados
SELECT a.ID_Animal, a.Nome_Animal, a.Sexo FROM `dados_registro_digital_de_anamnese-Animais_fora_da_amostragem` a
WHERE nullif(trim(a.Sexo), '') IS NOT NULL
AND NOT EXISTS (
	SELECT 1 FROM NOME_DO_BANCO.enum_genero_animal g
	WHERE lower(trim(g.nome)) COLLATE utf8mb4_unicode_ci = lower(trim(a.Sexo)) COLLATE utf8mb4_unicode_ci
);

-- 3) Tutores citados na planilha que não estão cadastrados em tutor
-- Esses animais são migrados com id_tutor NULL
SELECT a.ID_Animal, a.Nome_Animal, a.Tutor AS Tutor_Nao_Encontrado FROM `dados_registro_digital_de_anamnese-Animais_fora_da_amostragem` a
WHERE nullif(trim(a.Tutor), '') IS NOT NULL
AND NOT EXISTS (
	SELECT 1 FROM NOME_DO_BANCO.tutor t
	WHERE lower(trim(t.nome)) COLLATE utf8mb4_unicode_ci = lower(trim(a.Tutor)) COLLATE utf8mb4_unicode_ci
);

-- 4) Idade preenchida e não numérica
-- Esses animais são migrados com data_nascimento e idade NULL
SELECT a.ID_Animal, a.Nome_Animal, a.`Idade (anos)` AS Idade_Planilha FROM `dados_registro_digital_de_anamnese-Animais_fora_da_amostragem` a
WHERE nullif(trim(a.`Idade (anos)`), '') IS NOT NULL
AND trim(a.`Idade (anos)`) NOT REGEXP '^[0-9]{1,3}$';

-- 5) Animais da planilha que já existem em animal_vivo
-- Esses registros não serão inseridos novamente na migração
SELECT a.ID_Animal, a.Nome_Animal, b.id AS ID_Animal_Banco, b.codigo AS Codigo_Banco, b.nome AS Nome_Banco
FROM `dados_registro_digital_de_anamnese-Animais_fora_da_amostragem` a
INNER JOIN NOME_DO_BANCO.animal_vivo b
	ON trim(LEADING '0' FROM regexp_replace(lower(b.codigo), '[ _]', '')) COLLATE utf8mb4_unicode_ci = trim(LEADING '0' FROM regexp_replace(lower(a.ID_Animal), '[ _]', '')) COLLATE utf8mb4_unicode_ci
WHERE nullif(trim(a.ID_Animal), '') IS NOT NULL;

-- 6) Códigos repetidos na própria planilha
SELECT
	trim(LEADING '0' FROM regexp_replace(lower(a.ID_Animal), '[ _]', '')) AS ID_Normalizado,
	count(*) AS Ocorrencias,
	group_concat(a.Nome_Animal SEPARATOR ', ') AS Nomes
FROM `dados_registro_digital_de_anamnese-Animais_fora_da_amostragem` a
WHERE nullif(trim(a.ID_Animal), '') IS NOT NULL
GROUP BY trim(LEADING '0' FROM regexp_replace(lower(a.ID_Animal), '[ _]', ''))
HAVING count(*) > 1;

-- 7) Espécie padrão: id = 1 deve existir em especie e ser "Canis lupus familiaris"
SELECT 'especie com id = 1 inexistente ou diferente de Canis lupus familiaris' AS Problema
FROM (SELECT 1) x
WHERE NOT EXISTS (
	SELECT 1 FROM NOME_DO_BANCO.especie e
	WHERE e.id = 1
	AND lower(trim(e.nome)) COLLATE utf8mb4_unicode_ci = 'canis lupus familiaris' COLLATE utf8mb4_unicode_ci
);

-- 8) Link da carteirinha
-- Animais sem correspondência em Vacinas ou sem valor na coluna não geram problema
SELECT a.ID_Animal, a.Nome_Animal, trim(v.`Carteiras entregues`) AS Carteira_Vacinas, 'Valor não é um link' AS Problema
FROM `dados_registro_digital_de_anamnese-Animais_fora_da_amostragem` a
INNER JOIN `dados_registro_digital_de_anamnese-Vacinas` v
	ON nullif(trim(v.ID_Animal), '') IS NOT NULL
	AND trim(LEADING '0' FROM regexp_replace(lower(v.ID_Animal), '[ _]', '')) = trim(LEADING '0' FROM regexp_replace(lower(a.ID_Animal), '[ _]', ''))
WHERE nullif(trim(a.ID_Animal), '') IS NOT NULL
AND nullif(trim(v.`Carteiras entregues`), '') IS NOT NULL
AND trim(v.`Carteiras entregues`) NOT REGEXP '^https?://'
UNION ALL
SELECT a.ID_Animal, a.Nome_Animal, NULL, concat('Mais de um link encontrado (', count(DISTINCT trim(v.`Carteiras entregues`)), ')')
FROM `dados_registro_digital_de_anamnese-Animais_fora_da_amostragem` a
INNER JOIN `dados_registro_digital_de_anamnese-Vacinas` v
	ON nullif(trim(v.ID_Animal), '') IS NOT NULL
	AND trim(LEADING '0' FROM regexp_replace(lower(v.ID_Animal), '[ _]', '')) = trim(LEADING '0' FROM regexp_replace(lower(a.ID_Animal), '[ _]', ''))
WHERE nullif(trim(a.ID_Animal), '') IS NOT NULL
AND trim(v.`Carteiras entregues`) REGEXP '^https?://'
GROUP BY a.ID_Animal, a.Nome_Animal
HAVING count(DISTINCT trim(v.`Carteiras entregues`)) > 1;
