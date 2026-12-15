-- Este script insere as perguntas e as respostas possíveis da entrevista no banco de dados.
-- Perguntas: cabeçalhos da planilha_entrevistas/Planilha1 (colunas B a DE), na ordem da planilha.
-- Respostas possíveis: script antigo seed-questions.ts, com os textos ajustados às respostas da planilha.
-- Executar este script não afetará os dados já existentes.

USE `NOME_DO_BANCO`;

SET NAMES utf8mb4;

-- pergunta_tutor (tutorQuestion)
INSERT INTO `pergunta_tutor` (`pergunta`, `multipla_escolha`)
SELECT v.`pergunta`, v.`multipla_escolha`
FROM (
  SELECT 1 AS `ordem`, '1) Respondente:' AS `pergunta`, 0 AS `multipla_escolha`
  UNION ALL
  SELECT 2, '2) Idade:', 0
  UNION ALL
  SELECT 3, '3) Faz quantos anos que você mora aqui:', 0
  UNION ALL
  SELECT 4, '4) Qual é o tipo de vínculo da sua família com a propriedade em que reside?', 0
  UNION ALL
  SELECT 5, '5a) Quantas televisões há na sua casa?', 0
  UNION ALL
  SELECT 6, '5b) Quantos freezers há na sua casa?', 0
  UNION ALL
  SELECT 7, '5c) Quantas geladeiras há na sua casa?', 0
  UNION ALL
  SELECT 8, '6) Você tem algum meio de transporte? Se sim, quais?', 0
  UNION ALL
  SELECT 9, '7) Nível de escolaridade:', 0
  UNION ALL
  SELECT 10, '8a) Número de adultos que moram na casa (+18 anos):', 0
  UNION ALL
  SELECT 11, '8b) Número de adolescentes que moram na casa (12 a 18 anos):', 0
  UNION ALL
  SELECT 12, '8c) Número de crianças que moram na casa (0 a 12 anos):', 0
  UNION ALL
  SELECT 13, '9) Nível de escolaridade dos demais residentes:', 0
  UNION ALL
  SELECT 14, '10) Com o que trabalham os adultos da casa?', 0
  UNION ALL
  SELECT 15, '11) Quantas atividades vocês têm/realizam na propriedade?', 0
  UNION ALL
  SELECT 16, '12) Em caso de produção agrícola, a produção é voltada para subsistência ou você trabalha como funcionário de outra pessoa?', 0
  UNION ALL
  SELECT 17, '13) Você possui tratores ou algum outro tipo de maquinário agrícola?', 0
  UNION ALL
  SELECT 18, '13a) Se sim, quantos?', 0
  UNION ALL
  SELECT 19, '14) Quais e quantos animais de estimação ou criação vocês têm na propriedade?', 0
  UNION ALL
  SELECT 20, '14a) Gatos — quantos?', 0
  UNION ALL
  SELECT 21, '14b) Gatos — são castrados?', 0
  UNION ALL
  SELECT 22, '14c) Porcos — quantos?', 0
  UNION ALL
  SELECT 23, '14d) Galinhas — quantas?', 0
  UNION ALL
  SELECT 24, '14e) Vacas — quantas?', 0
  UNION ALL
  SELECT 25, '14f) Cavalos — quantos?', 0
  UNION ALL
  SELECT 26, '14g) Outras aves — quais e quantas?', 0
  UNION ALL
  SELECT 27, '15) Número de cachorros em casa:', 0
  UNION ALL
  SELECT 28, '16) Por que vocês têm cachorro(a)?', 1
  UNION ALL
  SELECT 29, '17) Cachorro/cadela:', 1
  UNION ALL
  SELECT 30, '17a) Quantos machos?', 0
  UNION ALL
  SELECT 31, '17b) Quantas fêmeas', 0
  UNION ALL
  SELECT 32, '17c) Caso seja fêmea, já teve alguma cria?', 0
  UNION ALL
  SELECT 33, '17d) Se sim, quantas crias?', 0
  UNION ALL
  SELECT 34, '17e) Ela deu cria no último ano?', 0
  UNION ALL
  SELECT 35, '17f) Se sim, quantos filhotes?', 0
  UNION ALL
  SELECT 36, '17g) Se sim, o que fizeram com os filhotes?', 0
  UNION ALL
  SELECT 37, '18) Raça(s):', 0
  UNION ALL
  SELECT 38, '19) Idade(s):', 0
  UNION ALL
  SELECT 39, '20) Origem(s):', 0
  UNION ALL
  SELECT 40, '21) Tem alguém que é o principal responsável pelo(a) cachorro/cadela?', 0
  UNION ALL
  SELECT 41, '21a) Se sim, quem?', 0
  UNION ALL
  SELECT 42, '21b) Sexo do principal responsável:', 0
  UNION ALL
  SELECT 43, '21c) Idade do principal responsável:', 0
  UNION ALL
  SELECT 44, '21d) Nível de escolaridade do principal responsável:', 0
  UNION ALL
  SELECT 45, '22) O seu cão te acompanha ou tenta te acompanhar quando você sai da sua casa e/ou vai a algum lugar além da sua casa?', 0
  UNION ALL
  SELECT 46, '23) Caso algum adulto trabalhe na área rural (cafezal, gado, etc.), o cachorro o acompanha nas atividades diárias?', 0
  UNION ALL
  SELECT 47, '23a) Quais cachorros?', 0
  UNION ALL
  SELECT 48, '24) Você já passeou ou passeia com seu(s) cão(es)?', 0
  UNION ALL
  SELECT 49, '24a) Se sim, por qual região?', 0
  UNION ALL
  SELECT 50, '25) Seu cão é arisco ou medroso?', 0
  UNION ALL
  SELECT 51, '25a) Se sim, de quem ele mais tem medo?', 0
  UNION ALL
  SELECT 52, '26) Você percebe que seu cachorro tem medo de alguém?', 0
  UNION ALL
  SELECT 53, '26a) Se sim, por quê?', 0
  UNION ALL
  SELECT 54, '27) O seu cão “faz festa” quando te vê?', 0
  UNION ALL
  SELECT 55, '28) Com que frequência você faz carinho no seu cachorro?', 0
  UNION ALL
  SELECT 56, '29) Alguém na casa brinca com o cão?', 0
  UNION ALL
  SELECT 57, '29a) Se sim, quem brinca?', 0
  UNION ALL
  SELECT 58, '29b) Que tipo de brincadeira?', 0
  UNION ALL
  SELECT 59, '30) O que você faz quando o seu cão faz algo de errado ou não te obedece?', 0
  UNION ALL
  SELECT 60, '30a) Se castiga, que tipo de castigo?', 0
  UNION ALL
  SELECT 61, '31) Você oferece petisco ao seu cachorro?', 0
  UNION ALL
  SELECT 62, '32) Você sai de carro com o seu cachorro?', 0
  UNION ALL
  SELECT 63, '33) Você dá banho ou tosa o seu cachorro?', 0
  UNION ALL
  SELECT 64, '34) Na sua opinião, quanto trabalho seu cachorro dá no dia a dia?', 0
  UNION ALL
  SELECT 65, '35) Seu(s) cão(es) fica(m) animado(s) e agitado(s) quando você dá um petisco ou um brinquedo para ele(s)?', 0
  UNION ALL
  SELECT 66, '36) Você gosta de ter seu cachorro por perto?', 0
  UNION ALL
  SELECT 67, '37) Você acha que vai sofrer quando seu cão morrer?', 0
  UNION ALL
  SELECT 68, '38) Quanto você acha que seu cachorro custa para você?', 0
  UNION ALL
  SELECT 69, '39) Considerando todo o trabalho, você acha que vale a pena ter cães?', 0
  UNION ALL
  SELECT 70, '39a) Por quê?', 0
  UNION ALL
  SELECT 71, '40) Como é a alimentação do(a) seu(sua) cachorro/cadela?', 0
  UNION ALL
  SELECT 72, '40a) Se alimenta somente com ração, qual?', 0
  UNION ALL
  SELECT 73, '41) Qual o tipo de ração ofertada?', 0
  UNION ALL
  SELECT 74, '41a) Marca e tipo, se houver:', 0
  UNION ALL
  SELECT 75, '42) Quais os tipos de alimentos caseiros ofertados?', 1
  UNION ALL
  SELECT 76, '43) Seu cão ingere carcaças ou restos de animais mortos?', 0
  UNION ALL
  SELECT 77, '43a) Se sim, quais animais e qual a origem da carcaça (abatido em casa, encontrada na propriedade, etc.)?', 0
  UNION ALL
  SELECT 78, '44) O que o seu cão come com mais frequência?', 0
  UNION ALL
  SELECT 79, '45) Com qual frequência seu/sua cachorro/cachorra é alimentado(a)?', 0
  UNION ALL
  SELECT 80, '46) A água oferecida ao cachorro/cadela é trocada/reposta com qual frequência?', 0
  UNION ALL
  SELECT 81, '47) Mais alguém de fora oferece alimentos ao/à seu/sua cachorro/cadela?', 0
  UNION ALL
  SELECT 82, '47a) Se sim, quem?', 0
  UNION ALL
  SELECT 83, '47b) Se sim, o que oferece?', 0
  UNION ALL
  SELECT 84, '48) Seu cachorro fica solto?', 0
  UNION ALL
  SELECT 85, '48a) Se fica solto apenas à noite, quais cães?', 0
  UNION ALL
  SELECT 86, '48b) Se fica solto durante o dia e a noite, quais cães?', 0
  UNION ALL
  SELECT 87, '49) Onde dorme seu/sua cachorro/cadela?', 0
  UNION ALL
  SELECT 88, '50) De vez em quando seu/sua cachorro/cadela passa muito tempo fora de casa?', 0
  UNION ALL
  SELECT 89, '50a) Se sim, quais saem mais e com que frequência?', 0
  UNION ALL
  SELECT 90, '50b) Se sim, onde acha que ele(a) fica?', 0
  UNION ALL
  SELECT 91, '51) Em caso de matilhas, você percebe se algum dos cães é o líder da matilha?', 0
  UNION ALL
  SELECT 92, '51a) Se sim, qual?', 0
  UNION ALL
  SELECT 93, '51b) Que tipo de comportamento ele tem que te faz achar que ele é o líder?', 0
  UNION ALL
  SELECT 94, '52) Seu/sua cachorro/cadela corre atrás de bichos?', 0
  UNION ALL
  SELECT 95, '52a) Se sim, o que você faz quando vê?', 0
  UNION ALL
  SELECT 96, '53) De quais animais o(s) seu(s) cachorro(s) corre(m) atrás?', 0
  UNION ALL
  SELECT 97, '54) No último ano, quantas vezes você viu o seu cachorro correr atrás de animais selvagens?', 0
  UNION ALL
  SELECT 98, '55) Eles já conseguiram matar algum?', 0
  UNION ALL
  SELECT 99, '55a) Se sim, quais?', 0
  UNION ALL
  SELECT 100, '56) Seu/sua cachorro/cadela traz para casa bichos que caçou na rua?', 0
  UNION ALL
  SELECT 101, '56a) Se sim, quais bichos?', 0
  UNION ALL
  SELECT 102, '57) Quais bichos eles evitam ou têm medo?', 0
  UNION ALL
  SELECT 103, '58) Quais bichos você vê com frequência na sua propriedade?', 0
  UNION ALL
  SELECT 104, '59) Você vacina seu/sua cachorro/cadela?', 0
  UNION ALL
  SELECT 105, '60) Se sim, quais cães e qual vacina já deu?', 0
  UNION ALL
  SELECT 106, '60a) Quais vacinas já foram dadas?', 1
  UNION ALL
  SELECT 107, '61) Você sabe se aqui na cidade tem gente que caça com cachorros?', 0
  UNION ALL
  SELECT 108, '61a) Se sim, o que você já viu ou ouviu?', 0
) v
WHERE NOT EXISTS (
  SELECT 1 FROM `pergunta_tutor` t
  WHERE t.`pergunta` = v.`pergunta`
)
ORDER BY v.`ordem`;

-- Perguntas de múltipla escolha (também ajusta as que já estavam cadastradas)
UPDATE `pergunta_tutor`
SET `multipla_escolha` = 1
WHERE `pergunta` IN (
  '16) Por que vocês têm cachorro(a)?',
  '17) Cachorro/cadela:',
  '42) Quais os tipos de alimentos caseiros ofertados?',
  '60a) Quais vacinas já foram dadas?'
);

-- opcao_resposta_tutor (tutorAnswerOption)
INSERT INTO `opcao_resposta_tutor` (`id_pergunta_tutor`, `resposta_possivel`)
SELECT p.`id`, v.`resposta_possivel`
FROM (
  SELECT 1 AS `ordem`, '1) Respondente:' AS `pergunta`, 'Masculino' AS `resposta_possivel`
  UNION ALL
  SELECT 2, '1) Respondente:', 'Feminino'
  UNION ALL
  SELECT 3, '4) Qual é o tipo de vínculo da sua família com a propriedade em que reside?', 'Propriedade própria (quitada)'
  UNION ALL
  SELECT 4, '4) Qual é o tipo de vínculo da sua família com a propriedade em que reside?', 'Propriedade própria (financiada)'
  UNION ALL
  SELECT 5, '4) Qual é o tipo de vínculo da sua família com a propriedade em que reside?', 'Alugada'
  UNION ALL
  SELECT 6, '4) Qual é o tipo de vínculo da sua família com a propriedade em que reside?', 'Residência em troca de trabalho (ex.: caseiros, cuidadores)'
  UNION ALL
  SELECT 7, '4) Qual é o tipo de vínculo da sua família com a propriedade em que reside?', 'Propriedade comunitária (ex.: ocupações de terras, áreas coletivas)'
  UNION ALL
  SELECT 8, '4) Qual é o tipo de vínculo da sua família com a propriedade em que reside?', 'Propriedade em situação de posse (sem regularização formal)'
  UNION ALL
  SELECT 9, '4) Qual é o tipo de vínculo da sua família com a propriedade em que reside?', 'Outro'
  UNION ALL
  SELECT 10, '7) Nível de escolaridade:', 'Não frequentou escola'
  UNION ALL
  SELECT 11, '7) Nível de escolaridade:', 'Ensino fundamental incompleto'
  UNION ALL
  SELECT 12, '7) Nível de escolaridade:', 'Ensino fundamental completo'
  UNION ALL
  SELECT 13, '7) Nível de escolaridade:', 'Ensino médio incompleto'
  UNION ALL
  SELECT 14, '7) Nível de escolaridade:', 'Ensino médio completo'
  UNION ALL
  SELECT 15, '7) Nível de escolaridade:', 'Ensino superior incompleto'
  UNION ALL
  SELECT 16, '7) Nível de escolaridade:', 'Ensino superior completo'
  UNION ALL
  SELECT 17, '7) Nível de escolaridade:', 'Pós graduação latu sensu'
  UNION ALL
  SELECT 18, '7) Nível de escolaridade:', 'Pós graduação strictu sensu'
  UNION ALL
  SELECT 19, '16) Por que vocês têm cachorro(a)?', 'Gosto de animais domésticos'
  UNION ALL
  SELECT 20, '16) Por que vocês têm cachorro(a)?', 'Para tomar conta da casa'
  UNION ALL
  SELECT 21, '16) Por que vocês têm cachorro(a)?', 'Caçar'
  UNION ALL
  SELECT 22, '16) Por que vocês têm cachorro(a)?', 'Outro'
  UNION ALL
  SELECT 23, '17) Cachorro/cadela:', 'Macho'
  UNION ALL
  SELECT 24, '17) Cachorro/cadela:', 'Fêmea'
  UNION ALL
  SELECT 25, '17c) Caso seja fêmea, já teve alguma cria?', 'Não'
  UNION ALL
  SELECT 26, '17c) Caso seja fêmea, já teve alguma cria?', 'Sim'
  UNION ALL
  SELECT 27, '17e) Ela deu cria no último ano?', 'Não'
  UNION ALL
  SELECT 28, '17e) Ela deu cria no último ano?', 'Sim'
  UNION ALL
  SELECT 29, '21) Tem alguém que é o principal responsável pelo(a) cachorro/cadela?', 'Não, todos cuidam do cachorro'
  UNION ALL
  SELECT 30, '21) Tem alguém que é o principal responsável pelo(a) cachorro/cadela?', 'Sim'
  UNION ALL
  SELECT 31, '22) O seu cão te acompanha ou tenta te acompanhar quando você sai da sua casa e/ou vai a algum lugar além da sua casa?', 'Com frequência'
  UNION ALL
  SELECT 32, '22) O seu cão te acompanha ou tenta te acompanhar quando você sai da sua casa e/ou vai a algum lugar além da sua casa?', 'De vez em quando'
  UNION ALL
  SELECT 33, '22) O seu cão te acompanha ou tenta te acompanhar quando você sai da sua casa e/ou vai a algum lugar além da sua casa?', 'Raramente'
  UNION ALL
  SELECT 34, '22) O seu cão te acompanha ou tenta te acompanhar quando você sai da sua casa e/ou vai a algum lugar além da sua casa?', 'Nunca'
  UNION ALL
  SELECT 35, '23) Caso algum adulto trabalhe na área rural (cafezal, gado, etc.), o cachorro o acompanha nas atividades diárias?', 'Com frequência'
  UNION ALL
  SELECT 36, '23) Caso algum adulto trabalhe na área rural (cafezal, gado, etc.), o cachorro o acompanha nas atividades diárias?', 'De vez em quando'
  UNION ALL
  SELECT 37, '23) Caso algum adulto trabalhe na área rural (cafezal, gado, etc.), o cachorro o acompanha nas atividades diárias?', 'Raramente'
  UNION ALL
  SELECT 38, '23) Caso algum adulto trabalhe na área rural (cafezal, gado, etc.), o cachorro o acompanha nas atividades diárias?', 'Nunca'
  UNION ALL
  SELECT 39, '24) Você já passeou ou passeia com seu(s) cão(es)?', 'Todos os dias'
  UNION ALL
  SELECT 40, '24) Você já passeou ou passeia com seu(s) cão(es)?', 'Algumas vezes por semana'
  UNION ALL
  SELECT 41, '24) Você já passeou ou passeia com seu(s) cão(es)?', 'Raramente'
  UNION ALL
  SELECT 42, '24) Você já passeou ou passeia com seu(s) cão(es)?', 'Nunca'
  UNION ALL
  SELECT 43, '25) Seu cão é arisco ou medroso?', 'Não'
  UNION ALL
  SELECT 44, '25) Seu cão é arisco ou medroso?', 'Sim'
  UNION ALL
  SELECT 45, '26) Você percebe que seu cachorro tem medo de alguém?', 'Não, ele não tem medo'
  UNION ALL
  SELECT 46, '26) Você percebe que seu cachorro tem medo de alguém?', 'Sim, tem medo de mim'
  UNION ALL
  SELECT 47, '26) Você percebe que seu cachorro tem medo de alguém?', 'Sim, tem medo de outras pessoas'
  UNION ALL
  SELECT 48, '26) Você percebe que seu cachorro tem medo de alguém?', 'Sim, tem medo de ambos'
  UNION ALL
  SELECT 49, '27) O seu cão “faz festa” quando te vê?', 'Com frequência'
  UNION ALL
  SELECT 50, '27) O seu cão “faz festa” quando te vê?', 'De vez em quando'
  UNION ALL
  SELECT 51, '27) O seu cão “faz festa” quando te vê?', 'Raramente'
  UNION ALL
  SELECT 52, '27) O seu cão “faz festa” quando te vê?', 'Nunca'
  UNION ALL
  SELECT 53, '28) Com que frequência você faz carinho no seu cachorro?', 'Com frequência'
  UNION ALL
  SELECT 54, '28) Com que frequência você faz carinho no seu cachorro?', 'De vez em quando'
  UNION ALL
  SELECT 55, '28) Com que frequência você faz carinho no seu cachorro?', 'Raramente'
  UNION ALL
  SELECT 56, '28) Com que frequência você faz carinho no seu cachorro?', 'Nunca'
  UNION ALL
  SELECT 57, '29) Alguém na casa brinca com o cão?', 'Sim'
  UNION ALL
  SELECT 58, '29) Alguém na casa brinca com o cão?', 'Não'
  UNION ALL
  SELECT 59, '30) O que você faz quando o seu cão faz algo de errado ou não te obedece?', 'Castiga'
  UNION ALL
  SELECT 60, '30) O que você faz quando o seu cão faz algo de errado ou não te obedece?', 'Briga'
  UNION ALL
  SELECT 61, '30) O que você faz quando o seu cão faz algo de errado ou não te obedece?', 'Outro'
  UNION ALL
  SELECT 62, '31) Você oferece petisco ao seu cachorro?', 'Com frequência'
  UNION ALL
  SELECT 63, '31) Você oferece petisco ao seu cachorro?', 'De vez em quando'
  UNION ALL
  SELECT 64, '31) Você oferece petisco ao seu cachorro?', 'Raramente'
  UNION ALL
  SELECT 65, '31) Você oferece petisco ao seu cachorro?', 'Nunca'
  UNION ALL
  SELECT 66, '32) Você sai de carro com o seu cachorro?', 'Com frequência'
  UNION ALL
  SELECT 67, '32) Você sai de carro com o seu cachorro?', 'De vez em quando'
  UNION ALL
  SELECT 68, '32) Você sai de carro com o seu cachorro?', 'Raramente'
  UNION ALL
  SELECT 69, '32) Você sai de carro com o seu cachorro?', 'Nunca'
  UNION ALL
  SELECT 70, '33) Você dá banho ou tosa o seu cachorro?', 'Com frequência'
  UNION ALL
  SELECT 71, '33) Você dá banho ou tosa o seu cachorro?', 'De vez em quando'
  UNION ALL
  SELECT 72, '33) Você dá banho ou tosa o seu cachorro?', 'Raramente'
  UNION ALL
  SELECT 73, '33) Você dá banho ou tosa o seu cachorro?', 'Nunca'
  UNION ALL
  SELECT 74, '34) Na sua opinião, quanto trabalho seu cachorro dá no dia a dia?', 'Quase nenhum trabalho'
  UNION ALL
  SELECT 75, '34) Na sua opinião, quanto trabalho seu cachorro dá no dia a dia?', 'Pouco trabalho'
  UNION ALL
  SELECT 76, '34) Na sua opinião, quanto trabalho seu cachorro dá no dia a dia?', 'Trabalho moderado'
  UNION ALL
  SELECT 77, '34) Na sua opinião, quanto trabalho seu cachorro dá no dia a dia?', 'Muito trabalho'
  UNION ALL
  SELECT 78, '35) Seu(s) cão(es) fica(m) animado(s) e agitado(s) quando você dá um petisco ou um brinquedo para ele(s)?', 'Sim'
  UNION ALL
  SELECT 79, '35) Seu(s) cão(es) fica(m) animado(s) e agitado(s) quando você dá um petisco ou um brinquedo para ele(s)?', 'Não'
  UNION ALL
  SELECT 80, '36) Você gosta de ter seu cachorro por perto?', 'Nunca'
  UNION ALL
  SELECT 81, '36) Você gosta de ter seu cachorro por perto?', 'Às vezes'
  UNION ALL
  SELECT 82, '36) Você gosta de ter seu cachorro por perto?', 'Sempre'
  UNION ALL
  SELECT 83, '37) Você acha que vai sofrer quando seu cão morrer?', 'Não'
  UNION ALL
  SELECT 84, '37) Você acha que vai sofrer quando seu cão morrer?', 'Muito pouco'
  UNION ALL
  SELECT 85, '37) Você acha que vai sofrer quando seu cão morrer?', 'Pouco'
  UNION ALL
  SELECT 86, '37) Você acha que vai sofrer quando seu cão morrer?', 'Bastante'
  UNION ALL
  SELECT 87, '37) Você acha que vai sofrer quando seu cão morrer?', 'Demais'
  UNION ALL
  SELECT 88, '38) Quanto você acha que seu cachorro custa para você?', 'Nada ou muito pouco'
  UNION ALL
  SELECT 89, '38) Quanto você acha que seu cachorro custa para você?', 'Pouco'
  UNION ALL
  SELECT 90, '38) Quanto você acha que seu cachorro custa para você?', 'Razoável'
  UNION ALL
  SELECT 91, '38) Quanto você acha que seu cachorro custa para você?', 'Muito'
  UNION ALL
  SELECT 92, '39) Considerando todo o trabalho, você acha que vale a pena ter cães?', 'Não'
  UNION ALL
  SELECT 93, '39) Considerando todo o trabalho, você acha que vale a pena ter cães?', 'Mais ou menos'
  UNION ALL
  SELECT 94, '39) Considerando todo o trabalho, você acha que vale a pena ter cães?', 'Com certeza'
  UNION ALL
  SELECT 95, '40) Como é a alimentação do(a) seu(sua) cachorro/cadela?', 'Alimenta-se somente com ração'
  UNION ALL
  SELECT 96, '40) Como é a alimentação do(a) seu(sua) cachorro/cadela?', 'Alimenta-se com ração e comida de casa'
  UNION ALL
  SELECT 97, '40) Como é a alimentação do(a) seu(sua) cachorro/cadela?', 'Alimenta-se somente com comida de casa'
  UNION ALL
  SELECT 98, '40) Como é a alimentação do(a) seu(sua) cachorro/cadela?', 'Outra'
  UNION ALL
  SELECT 99, '41) Qual o tipo de ração ofertada?', 'À granel'
  UNION ALL
  SELECT 100, '41) Qual o tipo de ração ofertada?', 'Pacote fechado'
  UNION ALL
  SELECT 101, '42) Quais os tipos de alimentos caseiros ofertados?', 'Resto de refeição'
  UNION ALL
  SELECT 102, '42) Quais os tipos de alimentos caseiros ofertados?', 'Frango/carne/porco cozido ou frito'
  UNION ALL
  SELECT 103, '42) Quais os tipos de alimentos caseiros ofertados?', 'Farelo de milho'
  UNION ALL
  SELECT 104, '42) Quais os tipos de alimentos caseiros ofertados?', 'Outro'
  UNION ALL
  SELECT 105, '43) Seu cão ingere carcaças ou restos de animais mortos?', 'Sim'
  UNION ALL
  SELECT 106, '43) Seu cão ingere carcaças ou restos de animais mortos?', 'Não'
  UNION ALL
  SELECT 107, '43) Seu cão ingere carcaças ou restos de animais mortos?', 'Não sei'
  UNION ALL
  SELECT 108, '44) O que o seu cão come com mais frequência?', 'Ração'
  UNION ALL
  SELECT 109, '44) O que o seu cão come com mais frequência?', 'Resto de comida'
  UNION ALL
  SELECT 110, '44) O que o seu cão come com mais frequência?', 'Animais de captura'
  UNION ALL
  SELECT 111, '44) O que o seu cão come com mais frequência?', 'Restos de animais de criação que lhes são fornecidos'
  UNION ALL
  SELECT 112, '44) O que o seu cão come com mais frequência?', 'Não sei'
  UNION ALL
  SELECT 113, '45) Com qual frequência seu/sua cachorro/cachorra é alimentado(a)?', 'Oferecemos alimento uma vez ao dia'
  UNION ALL
  SELECT 114, '45) Com qual frequência seu/sua cachorro/cachorra é alimentado(a)?', 'Oferecemos alimento duas vezes ao dia'
  UNION ALL
  SELECT 115, '45) Com qual frequência seu/sua cachorro/cachorra é alimentado(a)?', 'Oferecemos alimento três ou mais vezes ao dia'
  UNION ALL
  SELECT 116, '45) Com qual frequência seu/sua cachorro/cachorra é alimentado(a)?', 'Outros'
  UNION ALL
  SELECT 117, '46) A água oferecida ao cachorro/cadela é trocada/reposta com qual frequência?', 'Colocamos água nova quando ele bebe toda a água'
  UNION ALL
  SELECT 118, '46) A água oferecida ao cachorro/cadela é trocada/reposta com qual frequência?', 'Duas vezes ao dia, mesmo que ainda tenha água'
  UNION ALL
  SELECT 119, '46) A água oferecida ao cachorro/cadela é trocada/reposta com qual frequência?', 'No mínimo três vezes ao dia'
  UNION ALL
  SELECT 120, '47) Mais alguém de fora oferece alimentos ao/à seu/sua cachorro/cadela?', 'Não'
  UNION ALL
  SELECT 121, '47) Mais alguém de fora oferece alimentos ao/à seu/sua cachorro/cadela?', 'Não sei'
  UNION ALL
  SELECT 122, '47) Mais alguém de fora oferece alimentos ao/à seu/sua cachorro/cadela?', 'Sim'
  UNION ALL
  SELECT 123, '48) Seu cachorro fica solto?', 'Não, nunca'
  UNION ALL
  SELECT 124, '48) Seu cachorro fica solto?', 'Sim, apenas à noite'
  UNION ALL
  SELECT 125, '48) Seu cachorro fica solto?', 'Sim, durante o dia e a noite'
  UNION ALL
  SELECT 126, '49) Onde dorme seu/sua cachorro/cadela?', 'Dentro de casa'
  UNION ALL
  SELECT 127, '49) Onde dorme seu/sua cachorro/cadela?', 'Em uma casinha do lado de fora da casa'
  UNION ALL
  SELECT 128, '49) Onde dorme seu/sua cachorro/cadela?', 'Em um pano/acolchoado em local coberto'
  UNION ALL
  SELECT 129, '49) Onde dorme seu/sua cachorro/cadela?', 'Outro'
  UNION ALL
  SELECT 130, '50) De vez em quando seu/sua cachorro/cadela passa muito tempo fora de casa?', 'Não'
  UNION ALL
  SELECT 131, '50) De vez em quando seu/sua cachorro/cadela passa muito tempo fora de casa?', 'Sim'
  UNION ALL
  SELECT 132, '51) Em caso de matilhas, você percebe se algum dos cães é o líder da matilha?', 'Não'
  UNION ALL
  SELECT 133, '51) Em caso de matilhas, você percebe se algum dos cães é o líder da matilha?', 'Sim'
  UNION ALL
  SELECT 134, '52) Seu/sua cachorro/cadela corre atrás de bichos?', 'Não'
  UNION ALL
  SELECT 135, '52) Seu/sua cachorro/cadela corre atrás de bichos?', 'Nunca vi'
  UNION ALL
  SELECT 136, '52) Seu/sua cachorro/cadela corre atrás de bichos?', 'Sim'
  UNION ALL
  SELECT 137, '55) Eles já conseguiram matar algum?', 'Sim'
  UNION ALL
  SELECT 138, '55) Eles já conseguiram matar algum?', 'Não'
  UNION ALL
  SELECT 139, '56) Seu/sua cachorro/cadela traz para casa bichos que caçou na rua?', 'Não'
  UNION ALL
  SELECT 140, '56) Seu/sua cachorro/cadela traz para casa bichos que caçou na rua?', 'Sim'
  UNION ALL
  SELECT 141, '59) Você vacina seu/sua cachorro/cadela?', 'Sim'
  UNION ALL
  SELECT 142, '59) Você vacina seu/sua cachorro/cadela?', 'Não'
  UNION ALL
  SELECT 143, '59) Você vacina seu/sua cachorro/cadela?', 'Outro'
  UNION ALL
  SELECT 144, '60a) Quais vacinas já foram dadas?', 'Raiva'
  UNION ALL
  SELECT 145, '60a) Quais vacinas já foram dadas?', 'Múltipla (parvovirose, cinomose etc.)'
  UNION ALL
  SELECT 146, '61) Você sabe se aqui na cidade tem gente que caça com cachorros?', 'Não'
  UNION ALL
  SELECT 147, '61) Você sabe se aqui na cidade tem gente que caça com cachorros?', 'Sim'
) v
INNER JOIN `pergunta_tutor` p
  ON p.`pergunta` = v.`pergunta`
WHERE NOT EXISTS (
  SELECT 1 FROM `opcao_resposta_tutor` t
  WHERE t.`id_pergunta_tutor` = p.`id`
    AND t.`resposta_possivel` = v.`resposta_possivel`
)
ORDER BY v.`ordem`;

-- Conferência: valores acima dos esperados indicam perguntas ou opções que não vieram deste script (ex.: do script antigo)
SELECT
  (SELECT count(*) FROM `pergunta_tutor`) AS `perguntas`, 108 AS `perguntas_esperadas`,
  (SELECT count(*) FROM `pergunta_tutor` WHERE `multipla_escolha` = 1) AS `multipla_escolha`, 4 AS `multipla_escolha_esperadas`,
  (SELECT count(*) FROM `opcao_resposta_tutor`) AS `opcoes`, 147 AS `opcoes_esperadas`;
