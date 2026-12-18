/*
-- 1) concluído
alter table NOME_DO_BANCO.animal_vivo
modify column data_nascimento datetime null;

alter table NOME_DO_BANCO.animal_vivo
add idade boolean null;

create table destino_amostra (
	id int primary key auto_increment,
    nome varchar(255) unique
);

INSERT INTO NOME_DO_BANCO.destino_amostra(nome)
VALUES ('Teste sorológico'), ('Leishmania'), ('Rosangela'), ('Reserva'), ('Teste sorológico + Reserva');

alter table NOME_DO_BANCO.envio_amostra_veterinario
add id_destino_amostra int not null;

alter table NOME_DO_BANCO.envio_amostra_veterinario
add constraint envio_amostra_veterinario_id_destino_fkey
foreign key (id_destino_amostra) references NOME_DO_BANCO.destino_amostra(id);

alter table NOME_DO_BANCO.envio_amostra_veterinario
drop foreign  key envio_amostra_veterinario_id_armazenamento_fkey,
drop column id_armazenamento;

CREATE TABLE destino_amostra_necropsia (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(255) NOT NULL UNIQUE
);

INSERT INTO destino_amostra_necropsia (nome)
VALUES
    ('Teste sorológico'),
    ('Leishmania'),
    ('Rosangela'),
    ('Reserva'),
    ('Teste sorológico + Reserva');

ALTER TABLE envio_amostra_necropsia
    ADD id_destino_amostra INT NOT NULL;

ALTER TABLE envio_amostra_necropsia
    ADD CONSTRAINT envio_amostra_necropsia_id_destino_fkey
    FOREIGN KEY (id_destino_amostra)
    REFERENCES destino_amostra_necropsia(id);

ALTER TABLE envio_amostra_necropsia
    DROP FOREIGN KEY envio_amostra_necropsia_id_armazenamento_fkey,
    DROP COLUMN id_armazenamento;

-- 2) concluído
SET SQL_SAFE_UPDATES = 0;
update NOME_DO_BANCO.tipo_amostra_veterinaria
set descricao = 'Medula'
where descricao = 'Mêdulo';
SET SQL_SAFE_UPDATES = 1;

-- 3) concluído
alter table NOME_DO_BANCO.visita_veterinaria
drop index visita_veterinaria_id_animal_vivo_id_veterinario_data_key,
add unique key visita_veterinaria_id_animal_vivo_data_key (id_animal_vivo, data);

CREATE TABLE NOME_DO_BANCO.`alocacao_helminto` (
    `id` int NOT NULL AUTO_INCREMENT,
    `id_analise_helminto` int NOT NULL,
    `id_localizacao` int NOT NULL,

    PRIMARY KEY (`id`),

    UNIQUE KEY `alocacao_helminto_id_analise_helminto_id_localizacao_key`
        (`id_analise_helminto`, `id_localizacao`),

    KEY `alocacao_helminto_id_localizacao_fkey`
        (`id_localizacao`),

    CONSTRAINT `alocacao_helminto_id_analise_helminto_fkey`
        FOREIGN KEY (`id_analise_helminto`)
        REFERENCES `analise_helminto` (`id`)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT `alocacao_helminto_id_localizacao_fkey`
        FOREIGN KEY (`id_localizacao`)
        REFERENCES `localizacao_helminto` (`id`)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

ALTER TABLE NOME_DO_BANCO.`analise_helminto`
DROP FOREIGN KEY `analise_helminto_id_localizacao_fkey`;

ALTER TABLE NOME_DO_BANCO.`analise_helminto`
DROP INDEX `analise_helminto_id_necropsia_id_especie_helminto_id_localiz_key`;

ALTER TABLE NOME_DO_BANCO.`analise_helminto`
ADD UNIQUE KEY `analise_helminto_id_necropsia_id_especie_helminto_key`
(
    `id_necropsia`,
    `id_especie_helminto`
);

ALTER TABLE NOME_DO_BANCO.`analise_helminto`
DROP COLUMN `id_localizacao`;

-- 4) concluído
alter table NOME_DO_BANCO.analise_fezes
add index analise_fezes_id_visita_veterinaria_idx (id_visita_veterinaria);

alter table NOME_DO_BANCO.analise_fezes
drop index analise_fezes_id_visita_veterinaria_key;

-- 5) concluído

-- 6) concluído

-- 7) a fazer => formulário de vermifugação
INSERT INTO NOME_DO_BANCO.formulario (`id`, `nome`, `id_sub_categoria`)
VALUES ('vermifugacao', 'Vermifugação', 'animais');

CREATE TABLE IF NOT EXISTS NOME_DO_BANCO.`medicamento` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `nome` VARCHAR(191) NOT NULL,
    PRIMARY KEY (`id`)
);

CREATE TABLE IF NOT EXISTS `vermifugacao` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `id_animal_vivo` INT NOT NULL,
    `id_responsavel` INT NOT NULL,
    `data_inicio` DATETIME(0) NOT NULL,
    `data_fim` DATETIME(0) NULL,
    `id_medicamento` INT NOT NULL,
    `observacao` VARCHAR(191) NULL,
    UNIQUE INDEX `vermifugacao_id_animal_vivo_key` (`id_animal_vivo`),
    INDEX `vermifugacao_id_responsavel_fkey` (`id_responsavel`),
    INDEX `vermifugacao_id_medicamento_fkey` (`id_medicamento`),
    PRIMARY KEY (`id`),
    CONSTRAINT `vermifugacao_id_animal_vivo_fkey`
        FOREIGN KEY (`id_animal_vivo`) REFERENCES `animal_vivo` (`id`)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT `vermifugacao_id_responsavel_fkey`
        FOREIGN KEY (`id_responsavel`) REFERENCES `veterinario` (`id`)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT `vermifugacao_id_medicamento_fkey`
        FOREIGN KEY (`id_medicamento`) REFERENCES `medicamento` (`id`)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

ALTER TABLE NOME_DO_BANCO.`vermifugacao`
    ADD COLUMN `id_visita_veterinaria` INT NULL,
    ADD UNIQUE INDEX `vermifugacao_id_visita_veterinaria_key` (`id_visita_veterinaria`);

ALTER TABLE NOME_DO_BANCO.`vermifugacao`
    ADD CONSTRAINT `vermifugacao_id_visita_veterinaria_fkey`
    FOREIGN KEY (`id_visita_veterinaria`) REFERENCES `visita_veterinaria` (`id`)
    ON DELETE RESTRICT ON UPDATE CASCADE;
    
ALTER TABLE NOME_DO_BANCO.vermifugacao 
ADD UNIQUE INDEX vermifugacao_id_animal_vivo_key (id_animal_vivo)


-- 8) concluído
alter table NOME_DO_BANCO.entrevista_tutor
add observacao varchar(191) null;

-- 9) concluído

-- 10) concluído

-- 11) concluído
ALTER TABLE NOME_DO_BANCO.rastreio_gps
    ADD COLUMN id_responsavel INT NOT NULL;

ALTER TABLE NOME_DO_BANCO.entrevista_tutor
    ADD COLUMN id_responsavel INT NOT NULL;

ALTER TABLE NOME_DO_BANCO.castracao
    ADD COLUMN id_responsavel INT NULL;
    
ALTER TABLE NOME_DO_BANCO.aplicacao_vacina
    ADD COLUMN id_responsavel INT NOT NULL;

ALTER TABLE NOME_DO_BANCO.analise_fezes
    ADD COLUMN id_responsavel INT NOT NULL;

ALTER TABLE NOME_DO_BANCO.analise_ovo_cisto
    ADD COLUMN id_responsavel INT NOT NULL;

ALTER TABLE NOME_DO_BANCO.analise_molecular
    ADD COLUMN id_responsavel INT NOT NULL;

ALTER TABLE NOME_DO_BANCO.exame_fisico
    ADD COLUMN id_responsavel INT NOT NULL;

ALTER TABLE NOME_DO_BANCO.analise_ectoparasito_veterinario
    ADD COLUMN id_responsavel INT NOT NULL;

ALTER TABLE NOME_DO_BANCO.resultado_exame
    ADD COLUMN id_responsavel INT NOT NULL;

ALTER TABLE NOME_DO_BANCO.analise_sorologica
    ADD COLUMN id_responsavel INT NOT NULL;

ALTER TABLE NOME_DO_BANCO.necropsia
    ADD COLUMN id_responsavel INT NOT NULL;

ALTER TABLE NOME_DO_BANCO.analise_helminto
    ADD COLUMN id_responsavel INT NOT NULL;

ALTER TABLE NOME_DO_BANCO.resultado_cpcr
    ADD COLUMN id_responsavel INT NOT NULL;

ALTER TABLE NOME_DO_BANCO.resultado_qpcr
    ADD COLUMN id_responsavel INT NOT NULL;
    
ALTER TABLE NOME_DO_BANCO.rastreio_gps
    ADD INDEX `rastreio_gps_id_responsavel_fkey` (`id_responsavel`);

ALTER TABLE NOME_DO_BANCO.entrevista_tutor
    ADD INDEX `entrevista_tutor_id_responsavel_fkey` (`id_responsavel`),
    ADD INDEX `entrevista_tutor_id_tutor_fkey` (`id_tutor`);

ALTER TABLE NOME_DO_BANCO.castracao
    ADD INDEX `castracao_id_responsavel_fkey` (`id_responsavel`);

ALTER TABLE NOME_DO_BANCO.aplicacao_vacina
    ADD INDEX `aplicacao_vacina_id_responsavel_fkey` (`id_responsavel`);

ALTER TABLE NOME_DO_BANCO.analise_fezes
    ADD INDEX `analise_fezes_id_responsavel_fkey` (`id_responsavel`);

ALTER TABLE NOME_DO_BANCO.analise_ovo_cisto
    ADD INDEX `analise_ovo_cisto_id_responsavel_fkey` (`id_responsavel`);

ALTER TABLE NOME_DO_BANCO.analise_molecular
    ADD INDEX `analise_molecular_id_responsavel_fkey` (`id_responsavel`);

ALTER TABLE NOME_DO_BANCO.exame_fisico
    ADD INDEX `exame_fisico_id_responsavel_fkey` (`id_responsavel`);

ALTER TABLE NOME_DO_BANCO.analise_ectoparasito_veterinario
    ADD INDEX `analise_ectoparasito_veterinario_id_responsavel_fkey` (`id_responsavel`);

ALTER TABLE NOME_DO_BANCO.resultado_exame
    ADD INDEX `resultado_exame_id_responsavel_fkey` (`id_responsavel`);

ALTER TABLE NOME_DO_BANCO.analise_sorologica
    ADD INDEX `analise_sorologica_id_responsavel_fkey` (`id_responsavel`);

ALTER TABLE NOME_DO_BANCO.necropsia
    ADD INDEX `necropsia_id_responsavel_fkey` (`id_responsavel`);

ALTER TABLE NOME_DO_BANCO.analise_helminto
    ADD INDEX `analise_helminto_id_responsavel_fkey` (`id_responsavel`);

ALTER TABLE NOME_DO_BANCO.resultado_cpcr
    ADD INDEX `resultado_cpcr_id_responsavel_fkey` (`id_responsavel`);

ALTER TABLE NOME_DO_BANCO.resultado_qpcr
    ADD INDEX `resultado_qpcr_id_responsavel_fkey` (`id_responsavel`);
    
ALTER TABLE NOME_DO_BANCO.rastreio_gps
    ADD CONSTRAINT `fk_rastreio_gps_responsavel`
    FOREIGN KEY (`id_responsavel`) REFERENCES `veterinario` (`id`);

ALTER TABLE NOME_DO_BANCO.entrevista_tutor
    ADD CONSTRAINT `fk_entrevista_tutor_responsavel`
    FOREIGN KEY (`id_responsavel`) REFERENCES `veterinario` (`id`);

ALTER TABLE NOME_DO_BANCO.castracao
    ADD CONSTRAINT `fk_castracao_responsavel`
    FOREIGN KEY (`id_responsavel`) REFERENCES `veterinario` (`id`);

ALTER TABLE NOME_DO_BANCO.aplicacao_vacina
    ADD CONSTRAINT `fk_aplicacao_vacina_responsavel`
    FOREIGN KEY (`id_responsavel`) REFERENCES `veterinario` (`id`);

ALTER TABLE NOME_DO_BANCO.analise_fezes
    ADD CONSTRAINT `fk_analise_fezes_responsavel`
    FOREIGN KEY (`id_responsavel`) REFERENCES `veterinario` (`id`);

ALTER TABLE NOME_DO_BANCO.analise_ovo_cisto
    ADD CONSTRAINT `fk_analise_ovo_cisto_responsavel`
    FOREIGN KEY (`id_responsavel`) REFERENCES `veterinario` (`id`);

ALTER TABLE NOME_DO_BANCO.analise_molecular
    ADD CONSTRAINT `fk_analise_molecular_responsavel`
    FOREIGN KEY (`id_responsavel`) REFERENCES `veterinario` (`id`);

ALTER TABLE NOME_DO_BANCO.exame_fisico
    ADD CONSTRAINT `fk_exame_fisico_responsavel`
    FOREIGN KEY (`id_responsavel`) REFERENCES `veterinario` (`id`);

ALTER TABLE NOME_DO_BANCO.analise_ectoparasito_veterinario
    ADD CONSTRAINT `fk_analise_ectoparasito_vet_responsavel`
    FOREIGN KEY (`id_responsavel`) REFERENCES `veterinario` (`id`);

ALTER TABLE NOME_DO_BANCO.resultado_exame
    ADD CONSTRAINT `fk_resultado_exame_responsavel`
    FOREIGN KEY (`id_responsavel`) REFERENCES `veterinario` (`id`);

ALTER TABLE NOME_DO_BANCO.analise_sorologica
    ADD CONSTRAINT `fk_analise_sorologica_responsavel`
    FOREIGN KEY (`id_responsavel`) REFERENCES `veterinario` (`id`);

ALTER TABLE NOME_DO_BANCO.necropsia
    ADD CONSTRAINT `fk_necropsia_responsavel`
    FOREIGN KEY (`id_responsavel`) REFERENCES `veterinario` (`id`);

ALTER TABLE NOME_DO_BANCO.analise_helminto
    ADD CONSTRAINT `fk_analise_helminto_responsavel`
    FOREIGN KEY (`id_responsavel`) REFERENCES `veterinario` (`id`);

ALTER TABLE NOME_DO_BANCO.resultado_cpcr
    ADD CONSTRAINT `fk_resultado_cpcr_responsavel`
    FOREIGN KEY (`id_responsavel`) REFERENCES `veterinario` (`id`);

ALTER TABLE NOME_DO_BANCO.resultado_qpcr
    ADD CONSTRAINT `fk_resultado_qpcr_responsavel`
    FOREIGN KEY (`id_responsavel`) REFERENCES `veterinario` (`id`);
    
ALTER TABLE NOME_DO_BANCO.visita_veterinaria
    DROP FOREIGN KEY `visita_veterinaria_id_veterinario_fkey`;

ALTER TABLE NOME_DO_BANCO.visita_veterinaria
    DROP INDEX `visita_veterinaria_id_veterinario_fkey`;

ALTER TABLE NOME_DO_BANCO.visita_veterinaria
    CHANGE COLUMN `id_veterinario`
                  `id_responsavel`
                  INT NOT NULL;

ALTER TABLE NOME_DO_BANCO.visita_veterinaria
    ADD INDEX `visita_veterinaria_id_responsavel_fkey`
    (`id_responsavel`);

ALTER TABLE NOME_DO_BANCO.visita_veterinaria
    ADD CONSTRAINT `visita_veterinaria_id_responsavel_fkey`
    FOREIGN KEY (`id_responsavel`)
    REFERENCES `veterinario` (`id`);
    
ALTER TABLE NOME_DO_BANCO.analise_ectoparasito_necropsia
	ADD COLUMN id_responsavel INT NOT NULL;
    
ALTER TABLE NOME_DO_BANCO.analise_ectoparasito_necropsia
	ADD INDEX `analise_ectoparasito_necropsia_id_responsavel_fkey` (`id_responsavel`);

ALTER TABLE NOME_DO_BANCO.analise_ectoparasito_necropsia
	ADD CONSTRAINT `fk_analise_ectoparasito_necropsia_responsavel`
    FOREIGN KEY (`id_responsavel`) REFERENCES `veterinario` (`id`);

-- 12) concluído

-- 13) concluído
alter table NOME_DO_BANCO.resultado_exame
drop column linfocitos,
drop column segmentados,
drop column monocitos,
drop column eosinofilos,
drop column basofilos;

-- 14 & 18) concluído
alter table NOME_DO_BANCO.tutor
add endereco varchar(255) null,
add latitude double null,
add longitude double null;

alter table NOME_DO_BANCO.animal_vivo
add latitude double null,
add longitude double null,
add fora_da_amostragem boolean default(false);

alter table NOME_DO_BANCO.animal_vivo
modify column ativo boolean not null default(false);;

-- 15) concluído

-- 16) concluido

-- 17) a fazer, verificar quais campos incluir - esperar a planinha com dados

-- 19) concluído

-- atualizar a parte de gps, separar pos fases: controle, castrado, vermifugado, castrado + vermifugado (não necessáriamente nessa ordem)

create table NOME_DO_BANCO.enum_etapa (
	id int primary key auto_increment,
    nome varchar(255) unique not null
);

insert into NOME_DO_BANCO.enum_etapa (nome) 
values ('Controle'), ('Castrado'), ('Vermifugado'), ('Castrado + Vermifugado');

alter table NOME_DO_BANCO.rastreio_gps
add column id_etapa int not null;

alter table NOME_DO_BANCO.rastreio_gps
add index `rastreio_gps_id_etapa_fkey` (id_etapa);

alter table NOME_DO_BANCO.rastreio_gps
add constraint `fk_rastreio_gps_etapa`
foreign key (id_etapa) references NOME_DO_BANCO.enum_etapa (id);

ALTER TABLE NOME_DO_BANCO.`aplicacao_vacina`
MODIFY COLUMN `id_tipo_vacina` INT NULL;

-- pensar sobre como vai funcionar a diferenciação de projetos no sistema


*/




