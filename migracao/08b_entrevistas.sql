-- !!! ALTERE QUALQUER OCORRENCIA DE NOME_DO_BANCO PARA O NOME DO BANCO DE DADOS !!!

USE mig_auxiliar;

-- Migração de entrevistas (planilha_entrevistas/Planilha1) para entrevista_tutor, resposta_tutor e resposta_tutor_opcao
-- Depende das etapas 1 (perguntas do 01b_questionario.sql) e 3 (tutores)

-- =====================================================================================
-- Tabelas Intermediárias
-- =====================================================================================

-- I) aux_entrevista_origem -> cópia da aba com o número de cada linha
	-- linha, (colunas da aba)
DROP TABLE IF EXISTS aux_entrevista_origem;
CREATE TABLE aux_entrevista_origem AS
-- row_number() OVER () numera as linhas na ordem e e.* seleciona todas as colunas da tabela e
SELECT row_number() OVER () AS linha, e.* 
FROM `planilha_entrevistas-Planilha1` e;

-- II) aux_entrevista -> uma linha por entrevista, com o tutor e a célula do entrevistador dividida em responsável e observação
	-- linha, Tutor, Responsavel, Observacao, ocorrencias, id_tutor, id_responsavel, entrevista_existente 
DROP TABLE IF EXISTS aux_entrevista;
CREATE TABLE aux_entrevista AS
SELECT
	z.*,
	EXISTS (
		-- entrevista_existente = 1 quando o tutor já tem entrevista no banco antes desta migração
		SELECT 1 FROM NOME_DO_BANCO.entrevista_tutor et
		WHERE et.id_tutor = z.id_tutor
	) AS entrevista_existente
FROM (
	-- z: busca os ids no banco:
	-- - id_tutor -> preenchido só quando o nome corresponde a exatamente um tutor (count(*) = 1); senão NULL
	-- - id_responsavel -> veterinário com o mesmo nome (ignorando o registro 0, _nao_identificado_); NULL se não houver
	SELECT
		y.linha,
		y.Tutor,
		y.Responsavel,
		y.Observacao,
		y.ocorrencias,
		(
			SELECT CASE WHEN count(*) = 1 THEN min(t.id) END FROM NOME_DO_BANCO.tutor t
			WHERE lower(trim(t.nome)) COLLATE utf8mb4_unicode_ci = lower(y.Tutor) COLLATE utf8mb4_unicode_ci
		) AS id_tutor,
		(
			SELECT min(v.id) FROM NOME_DO_BANCO.veterinario v
			WHERE v.id <> 0 AND lower(trim(v.nome)) COLLATE utf8mb4_unicode_ci = lower(y.Responsavel) COLLATE utf8mb4_unicode_ci
		) AS id_responsavel
	FROM (
		-- (2)y: divide a célula "Nome do entrevistador e observações":
		-- - há quebra de linha antes do primeiro ": " (ou não há ": ") -> responsável = texto antes da quebra; observação = restante
		-- - não há quebra de linha e há ": " -> responsável = texto antes do ": "; observação = texto depois dele
		-- - nenhum dos dois -> a célula inteira é o responsável e não há observação
		SELECT
			x.linha,
			x.Tutor,
            -- ocorrencias conta quantas linhas da planilha têm o mesmo tutor (count(*) OVER (PARTITION BY ...))
			count(*) OVER (PARTITION BY lower(x.Tutor)) AS ocorrencias,
			nullif(CASE
				WHEN x.p_quebra > 0 AND (x.p_dois_pontos = 0 OR x.p_quebra < x.p_dois_pontos)
                -- regexp_replace(..., '^[[:space:]]+|[[:space:]]+$', '') tira espaços e quebras de linha das pontas (trim só tira espaços)
					THEN regexp_replace(left(x.celula, x.p_quebra - 1), '^[[:space:]]+|[[:space:]]+$', '')
				WHEN x.p_dois_pontos > 0
					THEN regexp_replace(left(x.celula, x.p_dois_pontos - 1), '^[[:space:]]+|[[:space:]]+$', '')
				ELSE regexp_replace(x.celula, '^[[:space:]]+|[[:space:]]+$', '')
			END, '') AS Responsavel,
			nullif(CASE
				WHEN x.p_quebra > 0 AND (x.p_dois_pontos = 0 OR x.p_quebra < x.p_dois_pontos)
					THEN regexp_replace(substring(x.celula, x.p_quebra + 1), '^[[:space:]]+|[[:space:]]+$', '')
				WHEN x.p_dois_pontos > 0
					THEN regexp_replace(substring(x.celula, x.p_dois_pontos + 2), '^[[:space:]]+|[[:space:]]+$', '')
			END, '') AS Observacao
		FROM (
			-- (1)x: lê o nome do tutor (coluna A) e a célula "Nome do entrevistador e observações" sem \r, e guarda a posição
			-- da primeira quebra de linha (p_quebra) e do primeiro ": " (p_dois_pontos); locate devolve 0 quando não encontra
			SELECT
				o.linha,
				nullif(trim(o.`Reg. Nº`), '') AS Tutor,
				replace(coalesce(o.`Nome do entrevistador e observações`, ''), '\r', '') AS celula,
				locate('\n', replace(coalesce(o.`Nome do entrevistador e observações`, ''), '\r', '')) AS p_quebra,
				locate(': ', replace(coalesce(o.`Nome do entrevistador e observações`, ''), '\r', '')) AS p_dois_pontos
			FROM aux_entrevista_origem o
		) x
	) y
) z;

-- III) aux_entrevista_resposta -> uma linha por célula de resposta preenchida
	-- linha, numero, valor, id_pergunta, multipla_escolha
DROP TABLE IF EXISTS aux_entrevista_resposta;
CREATE TABLE aux_entrevista_resposta AS
SELECT
	c.linha,
	c.numero, -- número é o texto antes do ")" no cabeçalho
	c.valor,
	p.id AS id_pergunta,
	p.multipla_escolha
FROM (
	-- Cada SELECT do UNION ALL lê uma coluna de pergunta e devolve (linha, número da pergunta, valor).
	SELECT o.linha, '1' AS numero, trim(o.`1) Respondente:`) AS valor FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '2', trim(o.`2) Idade:`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '3', trim(o.`3) Faz quantos anos que você mora aqui:`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '4', trim(o.`4) Qual é o tipo de vínculo da sua família com a propriedade em`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '5a', trim(o.`5a) Quantas televisões há na sua casa?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '5b', trim(o.`5b) Quantos freezers há na sua casa?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '5c', trim(o.`5c) Quantas geladeiras há na sua casa?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '6', trim(o.`6) Você tem algum meio de transporte? Se sim, quais?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '7', trim(o.`7) Nível de escolaridade:`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '8a', trim(o.`8a) Número de adultos que moram na casa (+18 anos):`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '8b', trim(o.`8b) Número de adolescentes que moram na casa (12 a 18 anos):`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '8c', trim(o.`8c) Número de crianças que moram na casa (0 a 12 anos):`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '9', trim(o.`9) Nível de escolaridade dos demais residentes:`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '10', trim(o.`10) Com o que trabalham os adultos da casa?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '11', trim(o.`11) Quantas atividades vocês têm/realizam na propriedade?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '12', trim(o.`12) Em caso de produção agrícola, a produção é voltada para subs`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '13', trim(o.`13) Você possui tratores ou algum outro tipo de maquinário agríc`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '13a', trim(o.`13a) Se sim, quantos?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '14', trim(o.`14) Quais e quantos animais de estimação ou criação vocês têm na`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '14a', trim(o.`14a) Gatos - quantos?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '14b', trim(o.`14b) Gatos - são castrados?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '14c', trim(o.`14c) Porcos - quantos?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '14d', trim(o.`14d) Galinhas - quantas?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '14e', trim(o.`14e) Vacas - quantas?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '14f', trim(o.`14f) Cavalos - quantos?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '14g', trim(o.`14g) Outras aves - quais e quantas?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '15', trim(o.`15) Número de cachorros em casa:`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '16', trim(o.`16) Por que vocês têm cachorro(a)?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '17', trim(o.`17) Cachorro/cadela:`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '17a', trim(o.`17a) Quantos machos?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '17b', trim(o.`17b) Quantas fêmeas`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '17c', trim(o.`17c) Caso seja fêmea, já teve alguma cria?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '17d', trim(o.`17d) Se sim, quantas crias?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '17e', trim(o.`17e) Ela deu cria no último ano?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '17f', trim(o.`17f) Se sim, quantos filhotes?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '17g', trim(o.`17g) Se sim, o que fizeram com os filhotes?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '18', trim(o.`18) Raça(s):`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '19', trim(o.`19) Idade(s):`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '20', trim(o.`20) Origem(s):`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '21', trim(o.`21) Tem alguém que é o principal responsável pelo(a) cachorro/ca`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '21a', trim(o.`21a) Se sim, quem?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '21b', trim(o.`21b) Sexo do principal responsável:`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '21c', trim(o.`21c) Idade do principal responsável:`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '21d', trim(o.`21d) Nível de escolaridade do principal responsável:`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '22', trim(o.`22) O seu cão te acompanha ou tenta te acompanhar quando você sa`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '23', trim(o.`23) Caso algum adulto trabalhe na área rural (cafezal, gado, etc`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '23a', trim(o.`23a) Quais cachorros?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '24', trim(o.`24) Você já passeou ou passeia com seu(s) cão(es)?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '24a', trim(o.`24a) Se sim, por qual região?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '25', trim(o.`25) Seu cão é arisco ou medroso?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '25a', trim(o.`25a) Se sim, de quem ele mais tem medo?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '26', trim(o.`26) Você percebe que seu cachorro tem medo de alguém?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '26a', trim(o.`26a) Se sim, por quê?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '27', trim(o.`27) O seu cão faz festa quando te vê?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '28', trim(o.`28) Com que frequência você faz carinho no seu cachorro?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '29', trim(o.`29) Alguém na casa brinca com o cão?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '29a', trim(o.`29a) Se sim, quem brinca?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '29b', trim(o.`29b) Que tipo de brincadeira?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '30', trim(o.`30) O que você faz quando o seu cão faz algo de errado ou não te`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '30a', trim(o.`30a) Se castiga, que tipo de castigo?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '31', trim(o.`31) Você oferece petisco ao seu cachorro?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '32', trim(o.`32) Você sai de carro com o seu cachorro?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '33', trim(o.`33) Você dá banho ou tosa o seu cachorro?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '34', trim(o.`34) Na sua opinião, quanto trabalho seu cachorro dá no dia a dia`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '35', trim(o.`35) Seu(s) cão(es) fica(m) animado(s) e agitado(s) quando você d`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '36', trim(o.`36) Você gosta de ter seu cachorro por perto?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '37', trim(o.`37) Você acha que vai sofrer quando seu cão morrer?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '38', trim(o.`38) Quanto você acha que seu cachorro custa para você?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '39', trim(o.`39) Considerando todo o trabalho, você acha que vale a pena ter`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '39a', trim(o.`39a) Por quê?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '40', trim(o.`40) Como é a alimentação do(a) seu(sua) cachorro/cadela?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '40a', trim(o.`40a) Se alimenta somente com ração, qual?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '41', trim(o.`41) Qual o tipo de ração ofertada?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '41a', trim(o.`41a) Marca e tipo, se houver:`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '42', trim(o.`42) Quais os tipos de alimentos caseiros ofertados?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '43', trim(o.`43) Seu cão ingere carcaças ou restos de animais mortos?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '43a', trim(o.`43a) Se sim, quais animais e qual a origem da carcaça (abatido e`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '44', trim(o.`44) O que o seu cão come com mais frequência?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '45', trim(o.`45) Com qual frequência seu/sua cachorro/cachorra é alimentado(a`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '46', trim(o.`46) A água oferecida ao cachorro/cadela é trocada/reposta com qu`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '47', trim(o.`47) Mais alguém de fora oferece alimentos ao/à seu/sua cachorro/`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '47a', trim(o.`47a) Se sim, quem?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '47b', trim(o.`47b) Se sim, o que oferece?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '48', trim(o.`48) Seu cachorro fica solto?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '48a', trim(o.`48a) Se fica solto apenas à noite, quais cães?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '48b', trim(o.`48b) Se fica solto durante o dia e a noite, quais cães?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '49', trim(o.`49) Onde dorme seu/sua cachorro/cadela?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '50', trim(o.`50) De vez em quando seu/sua cachorro/cadela passa muito tempo f`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '50a', trim(o.`50a) Se sim, quais saem mais e com que frequência?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '50b', trim(o.`50b) Se sim, onde acha que ele(a) fica?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '51', trim(o.`51) Em caso de matilhas, você percebe se algum dos cães é o líde`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '51a', trim(o.`51a) Se sim, qual?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '51b', trim(o.`51b) Que tipo de comportamento ele tem que te faz achar que ele`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '52', trim(o.`52) Seu/sua cachorro/cadela corre atrás de bichos?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '52a', trim(o.`52a) Se sim, o que você faz quando vê?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '53', trim(o.`53) De quais animais o(s) seu(s) cachorro(s) corre(m) atrás?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '54', trim(o.`54) No último ano, quantas vezes você viu o seu cachorro correr`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '55', trim(o.`55) Eles já conseguiram matar algum?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '55a', trim(o.`55a) Se sim, quais?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '56', trim(o.`56) Seu/sua cachorro/cadela traz para casa bichos que caçou na r`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '56a', trim(o.`56a) Se sim, quais bichos?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '57', trim(o.`57) Quais bichos eles evitam ou têm medo?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '58', trim(o.`58) Quais bichos você vê com frequência na sua propriedade?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '59', trim(o.`59) Você vacina seu/sua cachorro/cadela?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '60', trim(o.`60) Se sim, quais cães e qual vacina já deu?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '60a', trim(o.`60a) Quais vacinas já foram dadas?`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '61', trim(o.`61) Você sabe se aqui na cidade tem gente que caça com cachorros`) FROM aux_entrevista_origem o
	UNION ALL
	SELECT o.linha, '61a', trim(o.`61a) Se sim, o que você já viu ou ouviu?`) FROM aux_entrevista_origem o
) c
LEFT JOIN NOME_DO_BANCO.pergunta_tutor p
-- A pergunta é buscada em pergunta_tutor comparando o número com o texto antes do primeiro ")" da pergunta
-- sem pergunta com esse número, id_pergunta fica NULL
	ON substring_index(p.pergunta, ')', 1) COLLATE utf8mb4_unicode_ci = c.numero COLLATE utf8mb4_unicode_ci
WHERE nullif(c.valor, '') IS NOT NULL;

-- IV) aux_entrevista_candidata -> opções de perguntas de múltipla escolha encontradas dentro do valor
	-- linha, id_pergunta, valor, id_opcao, resposta_possivel, posicao
DROP TABLE IF EXISTS aux_entrevista_candidata;
CREATE TABLE aux_entrevista_candidata AS
SELECT
	r.linha,
	r.id_pergunta,
	r.valor,
	o.id AS id_opcao,
	o.resposta_possivel,
	locate(o.resposta_possivel COLLATE utf8mb4_unicode_ci, r.valor COLLATE utf8mb4_unicode_ci) AS posicao
FROM aux_entrevista_resposta r
INNER JOIN NOME_DO_BANCO.opcao_resposta_tutor o
-- Para cada resposta de múltipla escolha, junta todas as opções da pergunta e guarda as que aparecem no valor
	ON o.id_pergunta_tutor = r.id_pergunta
WHERE r.multipla_escolha = 1
AND locate(o.resposta_possivel COLLATE utf8mb4_unicode_ci, r.valor COLLATE utf8mb4_unicode_ci) > 0;

-- V) aux_entrevista_opcao -> opções marcadas em cada resposta
	-- linha, id_pergunta, id_opcao
DROP TABLE IF EXISTS aux_entrevista_opcao;
CREATE TABLE aux_entrevista_opcao AS
SELECT r.linha, r.id_pergunta, o.id AS id_opcao
FROM aux_entrevista_resposta r
INNER JOIN NOME_DO_BANCO.opcao_resposta_tutor o
	ON o.id_pergunta_tutor = r.id_pergunta
-- escolha única -> a opção cujo texto é igual ao valor
WHERE r.multipla_escolha = 0 AND o.resposta_possivel COLLATE utf8mb4_unicode_ci = r.valor COLLATE utf8mb4_unicode_ci
UNION ALL
SELECT c.linha, c.id_pergunta, c.id_opcao
FROM aux_entrevista_candidata c
-- múltipla escolha
INNER JOIN (
	SELECT
		linha,
		id_pergunta,
		any_value(valor) AS valor,
        -- As candidatas da tabela anterior são agrupadas com ", " na ordem em que aparecem (group_concat ... ORDER BY posicao)
		group_concat(resposta_possivel ORDER BY posicao SEPARATOR ', ') AS composicao
	FROM aux_entrevista_candidata
	GROUP BY linha, id_pergunta
) g
	ON g.linha = c.linha AND g.id_pergunta = c.id_pergunta
-- Só valem se o resultado da composição for igual ao valor inteiro,
-- qualquer texto além das opções descarta todas elas
WHERE g.composicao COLLATE utf8mb4_unicode_ci = g.valor COLLATE utf8mb4_unicode_ci;

-- =====================================================================================
-- Migração
-- =====================================================================================

START TRANSACTION;

-- Quantidades esperadas, calculadas antes dos INSERTs
-- Uma entrevista é migrada quando o tutor foi encontrado (um único cadastro), aparece uma só vez na planilha e ainda não tem entrevista
SET @entrevistas_esperadas = (
	SELECT count(*) FROM aux_entrevista a
	WHERE a.id_tutor IS NOT NULL
	AND a.ocorrencias = 1
	AND a.entrevista_existente = 0
);
SET @respostas_esperadas = (
	SELECT count(*) FROM aux_entrevista_resposta r
	INNER JOIN aux_entrevista a
		ON a.linha = r.linha
	WHERE a.id_tutor IS NOT NULL
	AND a.ocorrencias = 1
	AND a.entrevista_existente = 0
	AND r.id_pergunta IS NOT NULL
);
SET @opcoes_esperadas = (
	SELECT count(*) FROM aux_entrevista_opcao ro
	INNER JOIN aux_entrevista a
		ON a.linha = ro.linha
	WHERE a.id_tutor IS NOT NULL
	AND a.ocorrencias = 1
	AND a.entrevista_existente = 0
);

-- 1) Entrevistas
INSERT INTO NOME_DO_BANCO.entrevista_tutor (id_tutor, data, observacao, id_responsavel)
SELECT
	a.id_tutor,
	'2026-01-01T12:00:00', -- data genérica fixa para todas as entrevistas
	a.Observacao,
	coalesce(a.id_responsavel, 0) -- id_responsavel da entrevista ou 0 quando não encontrado
FROM aux_entrevista a
WHERE a.id_tutor IS NOT NULL AND a.ocorrencias = 1
AND NOT EXISTS (
	SELECT 1 FROM NOME_DO_BANCO.entrevista_tutor et
	WHERE et.id_tutor = a.id_tutor
);
SET @entrevistas_inseridas = row_count();

-- 2) Respostas
INSERT INTO NOME_DO_BANCO.resposta_tutor (id_entrevista_tutor, id_pergunta_tutor, texto, quantidade)
SELECT
	et.id,
	r.id_pergunta,
	-- Quando há opção marcada, texto fica NULL
	CASE
		WHEN EXISTS (
			SELECT 1 FROM aux_entrevista_opcao ro
			WHERE ro.linha = r.linha
			AND ro.id_pergunta = r.id_pergunta
		) THEN NULL
		ELSE r.valor
	END,
	NULL
FROM aux_entrevista_resposta r
INNER JOIN aux_entrevista a
	ON a.linha = r.linha
INNER JOIN NOME_DO_BANCO.entrevista_tutor et
	ON et.id_tutor = a.id_tutor
WHERE a.id_tutor IS NOT NULL AND a.ocorrencias = 1 AND a.entrevista_existente = 0 AND r.id_pergunta IS NOT NULL;
SET @respostas_inseridas = row_count();

-- 3) Opções marcadas
-- Liga cada opção de aux_entrevista_opcao à resposta recém-criada da mesma entrevista e pergunta
INSERT INTO NOME_DO_BANCO.resposta_tutor_opcao (id_resposta_tutor, id_opcao_resposta_tutor)
SELECT rt.id, ro.id_opcao
FROM aux_entrevista_opcao ro
INNER JOIN aux_entrevista a
	ON a.linha = ro.linha
INNER JOIN NOME_DO_BANCO.entrevista_tutor et
	ON et.id_tutor = a.id_tutor
INNER JOIN NOME_DO_BANCO.resposta_tutor rt
	ON rt.id_entrevista_tutor = et.id
	AND rt.id_pergunta_tutor = ro.id_pergunta
WHERE a.id_tutor IS NOT NULL
	AND a.ocorrencias = 1
	AND a.entrevista_existente = 0;
SET @opcoes_inseridas = row_count();

-- Compara as quantidades esperadas com as inseridas (row_count() logo após cada INSERT)
SELECT
	@entrevistas_esperadas AS entrevistas_esperadas, @entrevistas_inseridas AS entrevistas_inseridas,
	@respostas_esperadas AS respostas_esperadas, @respostas_inseridas AS respostas_inseridas,
	@opcoes_esperadas AS opcoes_esperadas, @opcoes_inseridas AS opcoes_inseridas;

-- Se tudo estiver correto, execute COMMIT; caso contrário, execute ROLLBACK;
