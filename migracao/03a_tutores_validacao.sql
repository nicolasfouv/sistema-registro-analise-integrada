-- !!! ALTERE QUALQUER OCORRENCIA DE NOME_DO_BANCO PARA O NOME DO BANCO DE DADOS !!!
USE mig_auxiliar;

-- Script de comparação para verificar os pontos de atenção da migração de tutores (planilha_entrevistas/Planilha1)
-- Retorna 3 tabelas de resultado, uma para cada ponto a ser validado junto aos colaboradores do projeto.

-- 1) Gêneros da planilha sem mapeamento direto para enum_genero
-- Mapeamento automático: "Feminino" -> "Mulher" e "Masculino" -> "Homem".
SELECT	a.`Reg. Nº` AS Nome_Tutor,	a.`1) Respondente:` AS Genero_Planilha
FROM `planilha_entrevistas-Planilha1` a
WHERE nullif(trim(a.`Reg. Nº`), '') IS NOT NULL
AND coalesce(lower(trim(a.`1) Respondente:`)), '') NOT IN ('feminino', 'masculino');

-- 2) Tutores da planilha que já existem no banco (busca pelo nome)
-- Esses registros não serão inseridos novamente na migração.
SELECT
	a.`Reg. Nº` AS Nome_Tutor_Planilha,	b.id AS ID_Tutor_Banco,	b.nome AS Nome_Tutor_Banco,	b.data_nascimento AS Data_Nascimento_Banco
FROM `planilha_entrevistas-Planilha1` a
INNER JOIN NOME_DO_BANCO.tutor b
	ON lower(trim(b.nome)) COLLATE utf8mb4_unicode_ci = lower(trim(a.`Reg. Nº`)) COLLATE utf8mb4_unicode_ci
WHERE nullif(trim(a.`Reg. Nº`), '') IS NOT NULL;

-- 3) Campos obrigatórios: nome vazio ou idade ausente/não numérica
-- Registros sem nome não geram tutor; registros sem idade válida não podem ser inseridos (data_nascimento é obrigatória).
SELECT	a.`Reg. Nº` AS Nome_Tutor,	a.`1) Respondente:` AS Genero_Planilha,	a.`2) Idade:` AS Idade_Planilha
FROM `planilha_entrevistas-Planilha1` a
WHERE nullif(trim(a.`Reg. Nº`), '') IS NULL
OR coalesce(trim(a.`2) Idade:`), '') NOT REGEXP '^[0-9]{1,3}$';
