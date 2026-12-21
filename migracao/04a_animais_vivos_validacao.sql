-- !!! ALTERE QUALQUER OCORRENCIA DE NOME_DO_BANCO PARA O NOME DO BANCO DE DADOS !!!
USE mig_auxiliar;

-- Script de comparação para verificar os pontos de atenção da migração de animais vivos
-- (dados_registro_digital_de_anamnese/Exame físico e Vacinas)

-- Tabelas intermediárias
DROP TABLE IF EXISTS aux_origem_animal;
CREATE TABLE aux_origem_animal AS
SELECT 1 AS prioridade, row_number() OVER () AS linha, e.ID_Animal, e.Nome_Animal, e.Tutor, e.Sexo, e.`Idade (anos)` AS Idade
-- "linha" é o número da linha de cada aba na ordem de importação 
FROM `dados_registro_digital_de_anamnese-exame_físico` e
UNION ALL
SELECT 2, row_number() OVER (), v.ID_Animal, v.Nome_Animal, NULL, v.Sexo, NULL
FROM `dados_registro_digital_de_anamnese-Vacinas` v;

-- Uma linha por animal (ID_Animal em minúsculas, sem espaços, "_" e zeros do início = chave).
-- Exame físico (prioridade 1) é a fonte primária; Vacinas (prioridade 2) só é usada quando o animal não consta em Exame físico
DROP TABLE IF EXISTS aux_animal_vivo;
CREATE TABLE aux_animal_vivo AS
SELECT
	k.chave,
	CASE k.prioridade WHEN 1 THEN 'Exame físico' ELSE 'Vacinas' END AS origem,
    -- ID do animal como está na planilha com maior prioridade (menor valor)
	(SELECT trim(o.ID_Animal) FROM aux_origem_animal o
		WHERE o.prioridade = k.prioridade AND trim(LEADING '0' FROM regexp_replace(lower(o.ID_Animal), '[ _]', '')) = k.chave
		AND nullif(trim(o.ID_Animal), '') IS NOT NULL ORDER BY o.linha LIMIT 1) AS ID_Animal,
	-- Nome do animal como está na planilha com maior prioridade (menor valor)
	(SELECT trim(o.Nome_Animal) FROM aux_origem_animal o
		WHERE o.prioridade = k.prioridade AND trim(LEADING '0' FROM regexp_replace(lower(o.ID_Animal), '[ _]', '')) = k.chave
		AND nullif(trim(o.Nome_Animal), '') IS NOT NULL ORDER BY o.linha LIMIT 1) AS Nome_Animal,
	-- Nome do tutor como está na planilha com maior prioridade (menor valor)
	(SELECT trim(o.Tutor) FROM aux_origem_animal o
		WHERE o.prioridade = k.prioridade AND trim(LEADING '0' FROM regexp_replace(lower(o.ID_Animal), '[ _]', '')) = k.chave
		AND nullif(trim(o.Tutor), '') IS NOT NULL ORDER BY o.linha LIMIT 1) AS Tutor,
	-- Sexo do animal como está na planilha com maior prioridade (menor valor)
	(SELECT trim(o.Sexo) FROM aux_origem_animal o
		WHERE o.prioridade = k.prioridade AND trim(LEADING '0' FROM regexp_replace(lower(o.ID_Animal), '[ _]', '')) = k.chave
		AND nullif(trim(o.Sexo), '') IS NOT NULL ORDER BY o.linha LIMIT 1) AS Sexo,
	-- Idade do animal como está na planilha com maior prioridade (menor valor)
	(SELECT trim(o.Idade) FROM aux_origem_animal o
		WHERE o.prioridade = k.prioridade AND trim(LEADING '0' FROM regexp_replace(lower(o.ID_Animal), '[ _]', '')) = k.chave
		AND nullif(trim(o.Idade), '') IS NOT NULL ORDER BY o.linha LIMIT 1) AS Idade,
	-- Nome do animal como aparece em vacinas
	(SELECT trim(o.Nome_Animal) FROM aux_origem_animal o
		WHERE o.prioridade = 2 AND trim(LEADING '0' FROM regexp_replace(lower(o.ID_Animal), '[ _]', '')) = k.chave
		AND nullif(trim(o.Nome_Animal), '') IS NOT NULL ORDER BY o.linha LIMIT 1) AS Nome_Vacinas,
	-- Sexo do animal como aparece em vacinas
	(SELECT trim(o.Sexo) FROM aux_origem_animal o
		WHERE o.prioridade = 2 AND trim(LEADING '0' FROM regexp_replace(lower(o.ID_Animal), '[ _]', '')) = k.chave
		AND nullif(trim(o.Sexo), '') IS NOT NULL ORDER BY o.linha LIMIT 1) AS Sexo_Vacinas
FROM (
	SELECT trim(LEADING '0' FROM regexp_replace(lower(o.ID_Animal), '[ _]', '')) AS chave, min(o.prioridade) AS prioridade
	FROM aux_origem_animal o
	WHERE nullif(trim(o.ID_Animal), '') IS NOT NULL
	GROUP BY trim(LEADING '0' FROM regexp_replace(lower(o.ID_Animal), '[ _]', ''))
) k;

-- 1) Exame físico: linhas sem ID_Animal
SELECT e.Nome_Animal, e.Tutor, e.`Data coleta`, e.Sexo, e.`Idade (anos)` AS Idade
FROM `dados_registro_digital_de_anamnese-exame_físico` e
WHERE nullif(trim(concat_ws('', e.ID_Animal, e.Nome_Animal, e.Tutor, e.`Data coleta`, e.Sexo, e.`Idade (anos)`)), '') IS NOT NULL
AND nullif(trim(e.ID_Animal), '') IS NULL;

-- 2) Exame físico: animais sem Nome_Animal ou Sexo em todas as suas linhas
SELECT
	a.ID_Animal, a.Nome_Animal, a.Sexo,
	concat_ws(' / ',
		CASE WHEN nullif(trim(a.Nome_Animal), '') IS NULL THEN 'Nome_Animal vazio' END,
		CASE WHEN nullif(trim(a.Sexo), '') IS NULL THEN 'Sexo vazio' END
	) AS Problema
FROM aux_animal_vivo a
WHERE a.origem = 'Exame físico'
AND (nullif(trim(a.Nome_Animal), '') IS NULL OR nullif(trim(a.Sexo), '') IS NULL);

-- 3) Vacinas: linhas com ID_Animal, Nome_Animal ou Sexo vazios
SELECT
	v.ID_Animal, v.Nome_Animal, v.Sexo,
	concat_ws(' / ',
		CASE WHEN nullif(trim(v.ID_Animal), '') IS NULL THEN 'ID_Animal vazio' END,
		CASE WHEN nullif(trim(v.Nome_Animal), '') IS NULL THEN 'Nome_Animal vazio' END,
		CASE WHEN nullif(trim(v.Sexo), '') IS NULL THEN 'Sexo vazio' END
	) AS Problema
FROM `dados_registro_digital_de_anamnese-Vacinas` v
WHERE nullif(trim(concat_ws('', v.ID_Animal, v.Nome_Animal, v.Sexo, v.`Carteiras entregues`)), '') IS NOT NULL
AND (
	nullif(trim(v.ID_Animal), '') IS NULL
	OR nullif(trim(v.Nome_Animal), '') IS NULL
	OR nullif(trim(v.Sexo), '') IS NULL
);

-- 4) Exame físico: animais com mais de um valor preenchido para o mesmo campo
SELECT trim(LEADING '0' FROM regexp_replace(lower(o.ID_Animal), '[ _]', '')) AS ID_Normalizado, 'ID_Animal' AS Campo, group_concat(DISTINCT trim(o.ID_Animal) SEPARATOR ' | ') AS Valores
FROM aux_origem_animal o
WHERE o.prioridade = 1 AND nullif(trim(o.ID_Animal), '') IS NOT NULL
GROUP BY trim(LEADING '0' FROM regexp_replace(lower(o.ID_Animal), '[ _]', ''))
HAVING count(DISTINCT trim(o.ID_Animal)) > 1
UNION ALL
SELECT trim(LEADING '0' FROM regexp_replace(lower(o.ID_Animal), '[ _]', '')), 'Nome_Animal', group_concat(DISTINCT trim(o.Nome_Animal) SEPARATOR ' | ')
FROM aux_origem_animal o
WHERE o.prioridade = 1 AND nullif(trim(o.ID_Animal), '') IS NOT NULL AND nullif(trim(o.Nome_Animal), '') IS NOT NULL
GROUP BY trim(LEADING '0' FROM regexp_replace(lower(o.ID_Animal), '[ _]', ''))
HAVING count(DISTINCT trim(o.Nome_Animal)) > 1
UNION ALL
SELECT trim(LEADING '0' FROM regexp_replace(lower(o.ID_Animal), '[ _]', '')), 'Tutor', group_concat(DISTINCT trim(o.Tutor) SEPARATOR ' | ')
FROM aux_origem_animal o
WHERE o.prioridade = 1 AND nullif(trim(o.ID_Animal), '') IS NOT NULL AND nullif(trim(o.Tutor), '') IS NOT NULL
GROUP BY trim(LEADING '0' FROM regexp_replace(lower(o.ID_Animal), '[ _]', ''))
HAVING count(DISTINCT trim(o.Tutor)) > 1
UNION ALL
SELECT trim(LEADING '0' FROM regexp_replace(lower(o.ID_Animal), '[ _]', '')), 'Sexo', group_concat(DISTINCT trim(o.Sexo) SEPARATOR ' | ')
FROM aux_origem_animal o
WHERE o.prioridade = 1 AND nullif(trim(o.ID_Animal), '') IS NOT NULL AND nullif(trim(o.Sexo), '') IS NOT NULL
GROUP BY trim(LEADING '0' FROM regexp_replace(lower(o.ID_Animal), '[ _]', ''))
HAVING count(DISTINCT trim(o.Sexo)) > 1
UNION ALL
SELECT trim(LEADING '0' FROM regexp_replace(lower(o.ID_Animal), '[ _]', '')), 'Idade', group_concat(DISTINCT trim(o.Idade) SEPARATOR ' | ')
FROM aux_origem_animal o
WHERE o.prioridade = 1 AND nullif(trim(o.ID_Animal), '') IS NOT NULL AND nullif(trim(o.Idade), '') IS NOT NULL
GROUP BY trim(LEADING '0' FROM regexp_replace(lower(o.ID_Animal), '[ _]', ''))
HAVING count(DISTINCT trim(o.Idade)) > 1;

-- 5) Animais com o mesmo ID_Animal em Exame físico e Vacinas e nome ou sexo diferentes
SELECT
	a.ID_Animal,
	a.Nome_Animal AS Nome_Exame_Fisico, a.Nome_Vacinas,
	a.Sexo AS Sexo_Exame_Fisico, a.Sexo_Vacinas,
	concat_ws(' / ',
		CASE WHEN a.Nome_Vacinas IS NOT NULL AND coalesce(lower(trim(a.Nome_Animal)), '') <> lower(a.Nome_Vacinas) THEN 'Nome' END,
		CASE WHEN a.Sexo_Vacinas IS NOT NULL AND coalesce(lower(trim(a.Sexo)), '') <> lower(a.Sexo_Vacinas) THEN 'Sexo' END
	) AS Divergencia
FROM aux_animal_vivo a
WHERE a.origem = 'Exame físico'
AND (
	(a.Nome_Vacinas IS NOT NULL AND coalesce(lower(trim(a.Nome_Animal)), '') <> lower(a.Nome_Vacinas))
	OR (a.Sexo_Vacinas IS NOT NULL AND coalesce(lower(trim(a.Sexo)), '') <> lower(a.Sexo_Vacinas))
);

-- 6) Sexo sem correspondência em enum_genero_animal ("Macho" e "Fêmea")
SELECT a.ID_Animal, a.Nome_Animal, a.origem AS Origem, a.Sexo AS Sexo_Planilha FROM aux_animal_vivo a
WHERE nullif(trim(a.Sexo), '') IS NOT NULL
AND NOT EXISTS (
	SELECT 1 FROM NOME_DO_BANCO.enum_genero_animal g
	WHERE lower(trim(g.nome)) COLLATE utf8mb4_unicode_ci = lower(trim(a.Sexo)) COLLATE utf8mb4_unicode_ci
);

-- 7) Tutores citados na planilha que não estão cadastrados em tutor
SELECT a.ID_Animal, a.Nome_Animal, a.Tutor AS Tutor_Nao_Encontrado FROM aux_animal_vivo a
WHERE nullif(trim(a.Tutor), '') IS NOT NULL
AND NOT EXISTS (
	SELECT 1 FROM NOME_DO_BANCO.tutor t
	WHERE lower(trim(t.nome)) COLLATE utf8mb4_unicode_ci = lower(trim(a.Tutor)) COLLATE utf8mb4_unicode_ci
);

-- 8) Idade preenchida e não numérica
SELECT a.ID_Animal, a.Nome_Animal, a.Idade AS Idade_Planilha FROM aux_animal_vivo a
WHERE nullif(trim(a.Idade), '') IS NOT NULL
AND trim(a.Idade) NOT REGEXP '^[0-9]{1,3}([.,][0-9]+)?$';

-- 9) Animais da planilha que já existem em animal_vivo
SELECT a.ID_Animal, a.Nome_Animal, a.origem AS Origem, b.id AS ID_Animal_Banco, b.codigo AS Codigo_Banco, b.nome AS Nome_Banco
FROM aux_animal_vivo a
INNER JOIN NOME_DO_BANCO.animal_vivo b
	ON trim(LEADING '0' FROM regexp_replace(lower(b.codigo), '[ _]', '')) COLLATE utf8mb4_unicode_ci = a.chave COLLATE utf8mb4_unicode_ci;

-- 10) Espécie padrão: id = 1 deve existir em especie e ser "Canis lupus familiaris"
SELECT 'especie com id = 1 não existe ou é diferente de Canis lupus familiaris' AS Problema
FROM (SELECT 1) x
WHERE NOT EXISTS (
	SELECT 1 FROM NOME_DO_BANCO.especie e
	WHERE e.id = 1
	AND lower(trim(e.nome)) COLLATE utf8mb4_unicode_ci = 'canis lupus familiaris' COLLATE utf8mb4_unicode_ci
);

-- 11) Link da carteirinha
SELECT a.ID_Animal, a.Nome_Animal, trim(v.`Carteiras entregues`) AS Carteira_Vacinas, 'Valor não é um link' AS Problema
FROM aux_animal_vivo a
INNER JOIN `dados_registro_digital_de_anamnese-Vacinas` v
	ON nullif(trim(v.ID_Animal), '') IS NOT NULL
	AND trim(LEADING '0' FROM regexp_replace(lower(v.ID_Animal), '[ _]', '')) = a.chave
WHERE nullif(trim(v.`Carteiras entregues`), '') IS NOT NULL
AND trim(v.`Carteiras entregues`) NOT REGEXP '^https?://'
UNION ALL
SELECT a.ID_Animal, a.Nome_Animal, NULL, concat('Mais de um link encontrado (', count(DISTINCT trim(v.`Carteiras entregues`)), ')')
FROM aux_animal_vivo a
INNER JOIN `dados_registro_digital_de_anamnese-Vacinas` v
	ON nullif(trim(v.ID_Animal), '') IS NOT NULL
	AND trim(LEADING '0' FROM regexp_replace(lower(v.ID_Animal), '[ _]', '')) = a.chave
WHERE trim(v.`Carteiras entregues`) REGEXP '^https?://'
GROUP BY a.ID_Animal, a.Nome_Animal
HAVING count(DISTINCT trim(v.`Carteiras entregues`)) > 1;