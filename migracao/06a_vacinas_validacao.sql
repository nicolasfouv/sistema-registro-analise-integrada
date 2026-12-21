-- !!! ALTERE QUALQUER OCORRENCIA DE NOME_DO_BANCO PARA O NOME DO BANCO DE DADOS !!!
USE mig_auxiliar;

-- Script de comparação para verificar se os animais do registro de vacinação existem no banco de dados
SELECT replace(a.ID_Animal, ' ', '') AS ID_Animal, a.Nome_Animal FROM `dados_registro_digital_de_anamnese-Vacinas` a
WHERE (
    -- Animal com ID: a busca é feita somente pelo código
	nullif(trim(a.ID_Animal), '') IS NOT NULL 
	AND NOT EXISTS (
		SELECT 1 FROM NOME_DO_BANCO.animal_vivo b
		WHERE trim(LEADING '0' FROM regexp_replace(lower(b.codigo), '[ _]', '')) = trim(LEADING '0' FROM regexp_replace(lower(a.ID_Animal), '[ _]', ''))
	)
)
OR (
    -- Animal sem ID: a busca é feita somente pelo nome.
	nullif(trim(a.ID_Animal), '') IS NULL
	AND NOT EXISTS (
		SELECT 1 FROM NOME_DO_BANCO.animal_vivo b
		WHERE lower(trim(b.nome)) = lower(trim(a.Nome_Animal))
	)
);
