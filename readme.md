# SiRAI - Sistema de Registro e Análise Integrada

[Objetivo](#objetivo) | [Tecnologias](#tecnologias) | [Visão geral do sistema](#visão-geral-do-sistema) | [Rodando localmente](#rodando-localmente) | [Migração](#migração-das-planilhas)

---
 
Repositório central do SiRAI, sistema web feito para o LEIMa (UNESP) guardar e consultar os dados do monitoramento de animais domésticos e silvestres. Aqui estão o backend, o frontend, os tipos compartilhados entre os dois e os scripts do banco de dados.
 
## Objetivo
 
O sistema visa estruturar e consolidar meios para que pesquisadores armazenem e visualizem dados do monitoramento de animais domésticos e selvagens. Antes, esses dados ficavam em várias planilhas, uma para cada tipo de coleta.
 
Do lado dos animais vivos, o SiRAI registra tutores e entrevistas, visitas veterinárias, exame físico, vacinas, castrações, vermifugações, amostras e os resultados das análises feitas sobre elas. Um dos focos é analisar a movimentação dos animais monitorados via GPS e observar sua relação com as doenças contraídas.
 
O sistema também gerencia os dados de animais atropelados: a necropsia, as amostras coletadas e as análises feitas sobre essas amostras.
 
Ainda falta implementar as ferramentas de dashboard e análise integrada, que são o próximo objetivo do projeto.

## Tecnologias
 
- [TypeScript](https://www.typescriptlang.org/)
- [React](https://react.dev/) com [Vite](https://vite.dev/) e [Tailwind CSS](https://tailwindcss.com/)
- [Axios](https://axios-http.com/ptbr/)
- [Zod](https://zod.dev/)
- [Express](https://expressjs.com/)
- [Prisma](https://www.prisma.io/)
- [MySQL](https://www.mysql.com/)
- JWT para autenticação e Nodemailer para os e-mails de recuperação de senha
 
O backend fica hospedado no Render e o frontend na Vercel.
 
## Visão geral do sistema
 
### Controle de acesso
 
O acesso é feito por solicitação. O pesquisador preenche o formulário de Solicitação de Acesso (nome, e-mail, senha e uma justificativa opcional) e espera um administrador aprovar. Depois disso ele entra pela tela de Login, onde também dá para recuperar a senha por e-mail.
 
<table>
  <tr>
    <td align="center"><strong>Solicitação de Acesso</strong></td>
    <td align="center"><strong>Login</strong></td>
  </tr>
  <tr>
    <td><img src="https://github.com/user-attachments/assets/79081840-afc0-4be3-bf6c-fb1755c1b436" alt="Tela de Solicitação de Acesso" width="480"/></td>
    <td><img src="https://github.com/user-attachments/assets/5992756c-be66-488c-80e2-a36330742e59" alt="Tela de Login" width="480"/></td>
  </tr>
</table>
 
### Formulários
 
São 22 formulários, acessados pelo menu lateral. O que o usuário consegue ver ou fazer em cada um depende do nível de acesso que ele tem naquele formulário. Abrindo um registro, dá para ver e navegar pelos sub-registros ligados a ele.
 
<table>
  <tr>
    <td align="center"><strong>Formulário bloqueado</strong></td>
    <td align="center"><strong>Visualização padrão</strong></td>
    <td align="center"><strong>Sidedrawer</strong></td>
  </tr>
  <tr>
    <td><img src="https://github.com/user-attachments/assets/d6e654f6-1fdf-45d4-8add-82a456a0d66d" alt="Formulário com acesso bloqueado" width="320"/></td>
    <td><img src="https://github.com/user-attachments/assets/d40f4a86-0a66-482d-95aa-0846c262b316" alt="Visualização padrão" width="320"/></td>
    <td><img src="https://github.com/user-attachments/assets/bd1b8fa1-f1cc-4af3-bc14-482f9ba65e4e" alt="Sidedrawer" width="320"/></td>
  </tr>
</table>
 
A listagem tem uma tela de filtros que permite combinar vários critérios de busca.
 
<table>
  <tr>
    <td align="center"><strong>Filtros</strong></td>
    <td align="center"><strong>Novo registro</strong></td>
  </tr>
  <tr>
    <td><img src="https://github.com/user-attachments/assets/919645d8-553f-4e52-badf-e9d39917b2e8" alt="Filtros" width="480"/></td>
    <td><img src="https://github.com/user-attachments/assets/f7bd5592-2ac6-41c8-b6a0-07176262f478" alt="Novo registro" width="480"/></td>
  </tr>
</table>
 
### Permissões
 
Só administradores acessam essa parte, pelo link Gerenciar Permissões no rodapé do menu lateral. A aba Usuários lista as contas com nome, e-mail e papel (Super Admin, Admin ou comum). A aba Solicitações mostra os pedidos de acesso pendentes para aprovar ou rejeitar.
 
Ao editar um usuário, o administrador escolhe o nível de acesso dele em cada formulário: Ler, Editar, Editar sem restrições ou nenhum. Quem tem "Editar" só consegue alterar os registros que ele mesmo criou. O usuário também pode ser colocado em um grupo de permissões, o que evita configurar tudo do zero para cada pessoa.
 
Toda criação, edição ou exclusão fica registrada no banco com o usuário que fez a alteração e os dados de antes e depois.
 
<table>
  <tr>
    <td align="center"><strong>Usuários</strong></td>
    <td align="center"><strong>Editor de permissões</strong></td>
  </tr>
  <tr>
    <td><img src="https://github.com/user-attachments/assets/2884d2b1-2ffe-4aa4-b4ed-04aaf4a32254" alt="Listagem de usuários" width="480"/></td>
    <td><img src="https://github.com/user-attachments/assets/a478e810-ad90-4a16-9cfb-1c176a5f75a8" alt="Editor de permissões" width="480"/></td>
  </tr>
</table>
 
## Rodando localmente
 
Você vai precisar do Node 22 e de um MySQL ou MariaDB.
 
### 1. Instalar as dependências
 
Na raiz do projeto:
 
```
npm i
```
 
Esse comando já instala as dependências do backend, do frontend e do shared-types.
 
### 2. Banco de dados
 
Os scripts ficam em `migracao/`. Troque `NOME_DO_BANCO` pelo nome do seu banco em cada um e rode nesta ordem:
 
1. `00a_banco_de_dados.sql` (tabelas, formulários, papéis, grupos e usuários de exemplo)
2. `01a_cadastros_basicos.sql`
3. `01b_questionario.sql`
4. `02_registros_auxiliares.sql`
 
Cuidado: o `00a` apaga o banco se ele já existir.
 
### 3. .env
 
Crie um `.env` na pasta `backend` e outro na pasta `frontend`.
 
`backend/.env`
 
```
DATABASE_URL="mysql://[usuario]:[senha]@localhost:3306/[nome_do_banco]"
PORT=3333
JWT_SECRET="[string_aleatoria]"
FRONTEND_URL="http://localhost:5173"
 
# Sistema de recuperação de senha (opcional)
EMAIL_HOST="[host do provedor SMTP]"
EMAIL_PORT=[porta do provedor]
SENDER_NAME="no-reply"
SENDER_EMAIL="[email de envio]"
SENDER_PASSWORD="[senha do email de envio]"
```
 
`frontend/.env`
 
```
VITE_API_URL=http://localhost:3333
```
 
### 4. Prisma Client
 
```
cd backend
npx prisma generate
cd ..
```
 
### 5. Rodar
 
```
npm run dev
```
 
O frontend abre em http://localhost:5173 e a API responde em http://localhost:3333.
 
### Usuários de exemplo
 
O `00a` já cria três usuários para testar as diferentes visões do sistema:
 
- Super Admin: superadmin@exemplo.com
- Admin: admin@exemplo.com
- Comum: comum@exemplo.com
 
As senhas não estão aqui. Para usar uma conta, gere o hash de uma senha sua e atualize no banco:
 
```
node -e "console.log(require('bcryptjs').hashSync('sua-senha', 10))"
```
 
```sql
UPDATE usuario SET senha = '[hash gerado]' WHERE email = 'admin@exemplo.com';
```
 
## Migração das planilhas
 
Os dados que já existiam nas planilhas do LEIMa estão sendo passados para o banco aos poucos, uma etapa por vez (tutores, animais vivos, animais fora da amostragem, vacinas, castrações e entrevistas). Cada etapa tem um script `a`, que lista o que precisa ser conferido com a equipe da pesquisa, e um script `b`, que faz a inserção. Para separar as abas das planilhas em CSVs existe o `npm run migracao:split`. O passo a passo de cada etapa está no `plano de migracao.docx`.
 
---
 
Desenvolvido por Nícolas Fagundes Ouverney, com contribuições de Gabrielle Oliveira, em um projeto de Iniciação à Docência da UERJ para apoio à pesquisa do LEIMa.