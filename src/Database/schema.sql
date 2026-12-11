CREATE TABLE `socios` (
  `id` integer PRIMARY KEY AUTO_INCREMENT,
  `nome_completo` varchar(255),
  `telefone` varchar(255),
  `cpf` varchar(14) UNIQUE,
  `email` varchar(255),
  `foto` LONGTEXT,
  `endereco` text,
  `data_nascimento` date,
  `data_entrada` date,
  `data_desligamento` date NULL DEFAULT NULL,
  `categoria_id` integer,
  `status` ENUM ('Ativo', 'Inativo') DEFAULT 'Ativo',
  `dancarino` boolean DEFAULT false,
  `paga_instrutor` boolean DEFAULT false,
  `cartao_trad_id` integer
);

CREATE TABLE `dependentes` (
  `id` integer PRIMARY KEY AUTO_INCREMENT,
  `socio_titular_id` integer NOT NULL,
  `parentesco` ENUM ('conjuge','filho','outro') NOT NULL DEFAULT 'filho' COMMENT 'filho = filho(a)/enteado(a)',
  `status` ENUM ('Ativo','Inativo') NOT NULL DEFAULT 'Ativo',
  `nome_completo` varchar(255),
  `cpf` varchar(255),
  `telefone` varchar(255),
  `foto` LONGTEXT,
  `data_nascimento` date,
  `data_maioridade` DATE GENERATED ALWAYS AS (
    DATE_ADD(data_nascimento, INTERVAL 18 YEAR)
  ) STORED,
  `dancarino` boolean DEFAULT false
);

CREATE TABLE `categorias` (
  `id` integer PRIMARY KEY AUTO_INCREMENT,
  `nome` varchar(255) COMMENT 'Ex: Mirim, Juvenil, Adulta',
  `valor_sociedade` decimal(10,2),
  `valor_instrutor` decimal(10,2)
);

CREATE TABLE `mensalidades` (
  `id` integer PRIMARY KEY AUTO_INCREMENT,
  `socio_id` integer NOT NULL,
  `dependente_id` integer,
  `mes` integer,
  `ano` integer,
  `valor` decimal(10,2),
  `status` ENUM ('Pendente', 'Pago', 'Atrasado') DEFAULT 'Pendente',
  `data_vencimento` date
);

CREATE TABLE `pagamentos` (
  `id` integer PRIMARY KEY AUTO_INCREMENT,
  `mensalidade_id` integer,
  `data_pagamento` date,
  `forma_pagamento` varchar(255),
  `valor_pago` decimal(10,2),
  `multa_juros_aplicados` decimal(10,2)
);

CREATE TABLE `cartao_tradicionalista` (
  `id` integer PRIMARY KEY AUTO_INCREMENT,
  `socio_id` integer,
  `dependente_id` integer,
  `data_solicitacao` date,
  `matricula` varchar(20),
  `data_validade` date,
  `pago` boolean,
  `valor` decimal(10,2)
);

ALTER TABLE `socios` ADD FOREIGN KEY (`categoria_id`) REFERENCES `categorias` (`id`);

ALTER TABLE `dependentes` ADD FOREIGN KEY (`socio_titular_id`) REFERENCES `socios` (`id`) ON DELETE CASCADE;

ALTER TABLE `mensalidades` ADD FOREIGN KEY (`socio_id`) REFERENCES `socios` (`id`);

ALTER TABLE `mensalidades` ADD FOREIGN KEY (`dependente_id`) REFERENCES `dependentes` (`id`);

ALTER TABLE `pagamentos` ADD FOREIGN KEY (`mensalidade_id`) REFERENCES `mensalidades` (`id`);

ALTER TABLE `cartao_tradicionalista` ADD FOREIGN KEY (`socio_id`) REFERENCES `socios` (`id`);

ALTER TABLE `cartao_tradicionalista` ADD FOREIGN KEY (`dependente_id`) REFERENCES `dependentes` (`id`);

-- ============================================================
-- Autenticação e níveis de permissão
-- (mesmas tabelas de src/Database/migrations/001_auth.sql,
--  aqui para instalações do zero)
-- ============================================================

CREATE TABLE `usuarios` (
  `id` integer PRIMARY KEY AUTO_INCREMENT,
  `nome` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL UNIQUE,
  `senha_hash` varchar(255) NOT NULL,
  `role` ENUM('admin','financeiro','socios','consulta') NOT NULL DEFAULT 'consulta',
  `ativo` boolean NOT NULL DEFAULT true,
  `criado_em` timestamp DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE `refresh_tokens` (
  `id` integer PRIMARY KEY AUTO_INCREMENT,
  `usuario_id` integer NOT NULL,
  `token_hash` char(64) NOT NULL,
  `expira_em` datetime NOT NULL,
  `revogado` boolean NOT NULL DEFAULT false,
  `criado_em` timestamp DEFAULT CURRENT_TIMESTAMP,
  KEY `idx_refresh_token_hash` (`token_hash`)
);

ALTER TABLE `refresh_tokens` ADD FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`) ON DELETE CASCADE;


-- ============================================================
-- Rate limit da verificação pública de adimplência
-- (mesma tabela de src/Database/migrations/007_verificacao_tentativas.sql,
--  aqui para instalações do zero)
-- ============================================================

CREATE TABLE `verificacao_tentativas` (
  `id` bigint PRIMARY KEY AUTO_INCREMENT,
  `ip_hash` char(64) NOT NULL,
  `tentativa_em` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY `idx_verificacao_ip_data` (`ip_hash`, `tentativa_em`)
);


-- ============================================================
-- Vendas da Copa e Gestão de Recursos
-- (mesmas tabelas de src/Database/migrations/002_vendas_copa.sql e
--  006_gestao_recursos.sql, aqui para instalações do zero.
--  O deploy aplica todas as migrations; o ambiente local, não.
--  Sem estas tabelas, /api/copa e /api/gestao-recursos dão erro 500.)
-- ============================================================

CREATE TABLE IF NOT EXISTS `vendas_copa` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `produto` VARCHAR(150) NOT NULL,
    `valor` DECIMAL(10,2) NOT NULL,
    `forma_pagamento` ENUM(
        'Dinheiro',
        'Pix',
        'Cartão'
    ) NOT NULL,
    `data_venda` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    INDEX `idx_vendas_copa_data` (`data_venda`),
    INDEX `idx_vendas_copa_pagamento` (`forma_pagamento`)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `gestao_recursos` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `descricao` VARCHAR(255) NOT NULL,
    `valor` DECIMAL(10,2) NOT NULL,
    `forma_pagamento` ENUM(
        'Dinheiro',
        'Pix',
        'Cartão'
    ) NOT NULL,
    `data` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    INDEX `idx_gestao_recursos_data` (`data`),
    INDEX `idx_gestao_recursos_pagamento` (`forma_pagamento`)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;
