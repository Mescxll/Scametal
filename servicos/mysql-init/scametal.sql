CREATE DATABASE IF NOT EXISTS scametal
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
  SET NAMES utf8mb4;

USE scametal;

CREATE TABLE IF NOT EXISTS metais (
    id INT PRIMARY KEY,
    nome VARCHAR(150) NOT NULL UNIQUE,
    poder_alomantico TEXT NOT NULL,
    poder_feruquemico TEXT NOT NULL,
    tipo_alomantico VARCHAR(150) NOT NULL,
    categoria VARCHAR(100) NOT NULL,
    possui_liga JSON NOT NULL,
    liga JSON,
    imagem JSON NOT NULL,
    curtidas_iniciais INT NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS comentarios (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    metal_id INT NOT NULL,
    user_id VARCHAR(255),
    email VARCHAR(255) NOT NULL,
    nome VARCHAR(150) NOT NULL,
    data_hora DATETIME NOT NULL,
    conteudo TEXT NOT NULL,
    INDEX idx_comentarios_metal_id_id (metal_id, id)
);

CREATE TABLE IF NOT EXISTS likes_usuario (
    metal_id INT NOT NULL,
    user_id VARCHAR(255) NOT NULL,
    criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (metal_id, user_id)
);

CREATE TABLE IF NOT EXISTS sugestoes (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    metal1 VARCHAR(150) NOT NULL,
    percentual1 TINYINT NOT NULL,
    metal2 VARCHAR(150) NOT NULL,
    percentual2 TINYINT NOT NULL,
    usuario VARCHAR(150) NOT NULL
);

INSERT IGNORE INTO metais
(id, nome, poder_alomantico, poder_feruquemico, tipo_alomantico, categoria, possui_liga, liga, imagem, curtidas_iniciais)
VALUES
(1, 'Ferro', 'Atrai fontes de metais próximas', 'Armazena peso físico', 'Atraidor', 'Externo', 'false', 'null', '{"tipo":"image","arquivo":"ferro.jpeg"}', 289),
(2, 'Aço', 'Empurra fontes de metais próximas', 'Armazena velocidade física', 'Lançamoedas', 'Interno', 'true', '["Ferro","Carbono"]', '{"tipo":"image","arquivo":"aco.jpeg"}', 301),
(3, 'Estanho', 'Amplia sentidos', 'Armazena sentidos', 'Olho de estanho', 'Externo', 'false', 'null', '{"tipo":"image","arquivo":"estanho.jpeg"}', 261),
(4, 'Peltre', 'Amplia habilidades físicas', 'Armazena força física', 'Braço de peltre ou Brutamontes', 'Interno', 'true', '["91% Estanho","9% Chumbo"]', '{"tipo":"image","arquivo":"peltre.jpeg"}', 354),
(5, 'Zinco', 'Inflama emoções', 'Armazena velocidade mental', 'Tumultuador', 'Externo', 'false', 'null', '{"tipo":"image","arquivo":"zinco.jpeg"}', 521),
(6, 'Latão', 'Atenua emoções', 'Armazena calor', 'Abrandador', 'Interno', 'true', '["Cobre","Zinco"]', '{"tipo":"image","arquivo":"latao.jpeg"}', 403),
(7, 'Cobre', 'Esconde pulsos alomânticos', 'Armazena memórias', 'Esfumaçador', 'Externo', 'false', 'null', '{"tipo":"image","arquivo":"cobre.jpeg"}', 351),
(8, 'Bronze', 'Permite ouvir pulsos alomânticos', 'Armazena prontidão', 'Buscador', 'Interno', 'true', '["Cobre","Estanho"]', '{"tipo":"image","arquivo":"bronze.jpeg"}', 197),
(9, 'Atium', 'Ver o futuro próximo de outra pessoa', 'Armazena idade', 'Desconhecido', 'Externo', 'false', 'null', '{"tipo":"image","arquivo":"atium.jpeg"}', 857),
(10, 'Malatium', 'Ver o passado de outra pessoa', 'Desconhecido', 'Desconhecido', 'Interno', 'false', '["Ouro","Atium"]', '{"tipo":"image","arquivo":"malatium.jpeg"}', 98),
(11, 'Ouro', 'Ver fragmentos reais ou não do próprio passado', 'Armazena saúde', 'Desconhecido', 'Externo', 'false', 'null', '{"tipo":"image","arquivo":"ouro.jpeg"}', 102),
(12, 'Electrum', 'Ver fragmentos do próprio futuro, contrapõe os efeitos do atium', 'Desconhecido', 'Desconhecido', 'Interno', JSON_QUOTE('Desconhecido'), JSON_QUOTE('Desconhecido'), '{"tipo":"image","arquivo":"misterio.jpeg"}', 11),
(13, 'Alumínio', 'Esgota reservas de metal alomântico', 'Armazena identidade', 'Desconhecido', 'Externo', JSON_QUOTE('Desconhecido'), JSON_QUOTE('Desconhecido'), '{"tipo":"image","arquivo":"aluminio.jpeg"}', 47),
(14, 'Duralumínio', 'Esgota reservas de metal alomântico, impulsionando os poderes brevemente', 'Armazena conexão', 'Desconhecido', 'Interno', 'true', '["96% Alumínio","4% Cobre"]', '{"tipo":"image","arquivo":"duraluminio.jpeg"}', 98);

INSERT IGNORE INTO comentarios
(id, metal_id, user_id, email, nome, data_hora, conteudo)
VALUES
(1, 9, '1', 'lordelunario@scadrial.com', 'O Lorde Governante', '2026-10-12 17:00:00', 'Atium concede uma vantagem intransponível em qualquer combate ao permitir enxergar o futuro próximo.'),
(2, 9, '2', 'kandra@canonicato.com', 'TenSoon', '2026-10-12 17:15:00', 'Um metal extremamente raro e poderoso que mudou os rumos de impérios inteiros.'),
(3, 9, '3', 'vin@scadrial.com', 'Vin', '2026-10-12 17:30:00', 'Encarar alguém queimando Atium exige reflexos rápidos e uma estratégia impecável.'),
(4, 5, '4', 'breeze@ministry.com', 'Breeze', '2026-10-12 15:00:00', 'Com Zinco, você consegue manipular sutilmente as emoções de uma multidão inteira sem que percebam.'),
(5, 5, '5', 'tumulto@nobre.com', 'Tumultuador Anônimo', '2026-10-12 15:15:00', 'Inflamar a raiva ou a esperança das pessoas é uma arte fascinante e perigosa.'),
(6, 5, '6', 'allrianne@nobres.com', 'Allrianne Cett', '2026-10-12 15:30:00', 'Saber o momento exato de inflamar as emoções certas garante qualquer negociação na alta sociedade.'),
(7, 6, '7', 'allrianne@nobres.com', 'Allrianne Cett', '2026-10-12 15:30:00', 'O Latão é perfeito para acalmar os ânimos exaltados ao nosso redor.'),
(8, 6, '8', 'abrandador@luthadel.com', 'Abrandador', '2026-10-12 15:45:00', 'Ótimo para apaziguar guardas irritados antes que eles causem problemas desnecessários.'),
(9, 6, '9', 'breeze@ministry.com', 'Breeze', '2026-10-12 16:00:00', 'Atenuar a apatia ou o medo alheio é uma especialidade que exige sutileza.'),
(10, 4, '10', 'ham@brutamontes.com', 'Ham', '2026-10-12 14:30:00', 'Peltre é o metal definitivo para o combate corpo a corpo. A força física que ele proporciona é incomparável.'),
(11, 4, '11', 'soldado@mando.com', 'Brutamontes', '2026-10-12 14:45:00', 'Armazenar força ferroquimicamente exige paciência, mas vale a pena quando você precisa erguer algo pesado.'),
(12, 4, '12', 'luthadel@soldados.com', 'Soldado Sork', '2026-10-12 15:00:00', 'Um bom queimador de peltre aguenta pancadas que derrubariam qualquer um.'),
(13, 2, '13', 'dockson@luthadel.com', 'Dockson', '2026-10-12 13:30:00', 'Nada como um bom estoque de Aço para conseguir empurrar moedas e voar pelos telhados de Luthadel!'),
(14, 2, '14', 'kelsier@survivors.com', 'Kelsier', '2026-10-12 13:45:00', 'Armazenar velocidade em um metal de aço salva a sua vida quando você precisa correr mais do que o normal.'),
(15, 2, '15', 'vin@scadrial.com', 'Vin', '2026-10-12 14:00:00', 'O empuxo de aço é a base para a mobilidade de qualquer Alomântico na cidade.'),
(16, 7, '16', 'elend@imperio.com', 'Elend Venture', '2026-10-12 16:00:00', 'O Cobre salva vidas ao esconder nossos pulsos alomânticos de qualquer Buscador curioso.'),
(17, 7, '17', 'esfumacador@scadrial.com', 'Esfumaçador', '2026-10-12 16:15:00', 'As memórias armazenadas nos metalmindes de cobre são um tesouro inestimável para os Guarda-Fios.'),
(18, 7, '18', 'sazed@terris.org', 'Sazed', '2026-10-12 16:30:00', 'Guardar o conhecimento do passado garante que nossa história não seja esquecida.'),
(19, 1, '19', 'vin@scadrial.com', 'Vin', '2026-10-12 13:00:00', 'Ferro é essencial para controlar o peso durante uma luta ou para saltar de grandes alturas sem se machucar.'),
(20, 1, '20', 'kelsier@survivors.com', 'Kelsier', '2026-10-12 13:15:00', 'Como ferroquímico, guardar peso em um bracelete de ferro faz uma diferença absurda.'),
(21, 1, '21', 'sazed@terris.org', 'Sazed', '2026-10-12 13:30:00', 'Ficar extremamente pesado impede que você seja derrubado por ventos fortes ou golpes diretos.'),
(31, 3, '31', 'sazed@terris.org', 'Sazed', '2026-10-12 14:00:00', 'O Estanho é maravilhoso para ampliar os sentidos, embora exija cuidado para não ser oprimido.'),
(32, 3, '32', 'tinye@scadrial.com', 'Olho de Estanho', '2026-10-12 14:15:00', 'Perfeito para vigia noturno ou para enxergar mínimos detalhes na penumbra.'),
(33, 8, '33', 'tpain@buscadores.com', 'Tebor', '2026-10-12 16:30:00', 'O Bronze nunca falha em detectar quando alguém está queimando metal por perto.'),
(34, 8, '34', 'buscador@ministerio.com', 'Buscador Pro', '2026-10-12 16:45:00', 'Saber a direção e a intensidade do pulso alomântico é essencial em investigações.'),
(35, 14, '35', 'kelsier@survivors.com', 'Kelsier', '2026-10-12 17:00:00', 'Duralumínio combinado com peltre ou estanho cria um pico de poder absurdo, mas esgota tudo de uma vez.'),
(36, 14, '36', 'vin@scadrial.com', 'Vin', '2026-10-12 17:15:00', 'Um recurso extremo para virar o jogo em segundos quando não há mais reservas.'),
(37, 11, '37', 'sazed@terris.org', 'Sazed', '2026-10-12 17:30:00', 'O ouro na ferroquimia permite armazenar saúde, o que é uma bênção na recuperação de ferimentos.'),
(38, 11, '38', 'historias@scadrial.com', 'Erudição', '2026-10-12 17:45:00', 'Alomânticamente, encarar o próprio passado pode trazer reflexões profundas ou tormento.'),
(39, 10, '39', 'historias@scadrial.com', 'Erudição', '2026-10-12 18:00:00', 'O Malatium revela visões fascinantes sobre a linhagem e o passado das pessoas.'),
(40, 10, '40', 'vin@scadrial.com', 'Vin', '2026-10-12 18:15:00', 'Foi fundamental para descobrir a verdade por trás do Lorde Governante.'),
(41, 13, '41', 'civvie@scadrial.com', 'Civvie', '2026-10-12 18:30:00', 'O Alumínio é ótimo para se proteger de ataques mentais e limpar reservas indesejadas.'),
(42, 13, '42', 'aluminio@scadrial.com', 'Especialista', '2026-10-12 18:45:00', 'Ferroquimicamente, armazena a identidade, permitindo que você se torne uma pessoa completamente anônima.'),
(43, 12, '43', 'misterio@scadrial.com', 'Desconhecido', '2026-10-12 19:00:00', 'O Electrum mostra visões do próprio futuro imediato, servindo de contraponto direto ao Atium.'),
(44, 12, '44', 'erudito@scadrial.com', 'Pesquisador', '2026-10-12 19:15:00', 'Um metal misterioso cujas propriedades exatas ainda geram muitas dúvidas nos estudos.');

INSERT IGNORE INTO sugestoes
(id, metal1, percentual1, metal2, percentual2, usuario)
VALUES
(1, 'Atium', 5, 'Estanho', 95, 'Vin'),
(2, 'Ouro', 20, 'Cobre', 80, 'Sazed'),
(3, 'Aço', 70, 'Bronze', 30, 'Kelsier'),
(4, 'Zinco', 40, 'Latão', 60, 'Breeze'),
(5, 'Alumínio', 10, 'Duralumínio', 90, 'Dockson'),
(6, 'Peltre', 80, 'Estanho', 20, 'Ham');