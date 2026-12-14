CREATE DATABASE IF NOT EXISTS ecommerce_desafio;
USE ecommerce_desafio;

-- 1. Clientes (Base + Especializações PF e PJ)
CREATE TABLE cliente (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    tipo_cliente ENUM('PF', 'PJ') NOT NULL,
    endereco VARCHAR(255) NOT NULL,
    data_cadastro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE cliente_pf (
    id_cliente INT PRIMARY KEY,
    cpf CHAR(11) NOT NULL UNIQUE,
    nome_completo VARCHAR(150) NOT NULL,
    data_nascimento DATE NOT NULL,
    CONSTRAINT fk_pf_cliente FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente)
);

CREATE TABLE cliente_pj (
    id_cliente INT PRIMARY KEY,
    cnpj CHAR(14) NOT NULL UNIQUE,
    razao_social VARCHAR(150) NOT NULL,
    nome_fantasia VARCHAR(150),
    CONSTRAINT fk_pj_cliente FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente)
);

-- 2. Produtos, Fornecedores, Estoques e Vendedores
CREATE TABLE produto (
    id_produto INT AUTO_INCREMENT PRIMARY KEY,
    nome_produto VARCHAR(120) NOT NULL,
    categoria ENUM('Eletronicos', 'Vestuario', 'Casa', 'Livros', 'Outros') NOT NULL,
    valor_unitario DECIMAL(10,2) NOT NULL CHECK (valor_unitario > 0),
    avaliacao DECIMAL(2,1) DEFAULT 0.0
);

CREATE TABLE fornecedor (
    id_fornecedor INT AUTO_INCREMENT PRIMARY KEY,
    razao_social VARCHAR(150) NOT NULL,
    cnpj CHAR(14) NOT NULL UNIQUE,
    contato VARCHAR(45) NOT NULL
);

CREATE TABLE estoque (
    id_estoque INT AUTO_INCREMENT PRIMARY KEY,
    local_estoque VARCHAR(100) NOT NULL,
    quantidade INT NOT NULL DEFAULT 0 CHECK (quantidade >= 0)
);

CREATE TABLE produto_fornecedor (
    id_fornecedor INT NOT NULL,
    id_produto INT NOT NULL,
    quantidade_fornecida INT NOT NULL CHECK (quantidade_fornecida > 0),
    PRIMARY KEY (id_fornecedor, id_produto),
    CONSTRAINT fk_pf_fornecedor FOREIGN KEY (id_fornecedor) REFERENCES fornecedor(id_fornecedor),
    CONSTRAINT fk_pf_produto FOREIGN KEY (id_produto) REFERENCES produto(id_produto)
);

CREATE TABLE produto_estoque (
    id_produto INT NOT NULL,
    id_estoque INT NOT NULL,
    quantidade_em_estoque INT NOT NULL CHECK (quantidade_em_estoque >= 0),
    PRIMARY KEY (id_produto, id_estoque),
    CONSTRAINT fk_pe_produto FOREIGN KEY (id_produto) REFERENCES produto(id_produto),
    CONSTRAINT fk_pe_estoque FOREIGN KEY (id_estoque) REFERENCES estoque(id_estoque)
);

CREATE TABLE vendedor_terceiro (
    id_vendedor INT AUTO_INCREMENT PRIMARY KEY,
    nome_razao VARCHAR(150) NOT NULL,
    documento VARCHAR(14) NOT NULL UNIQUE,
    tipo_documento ENUM('CPF', 'CNPJ') NOT NULL,
    localidade VARCHAR(100)
);

CREATE TABLE produto_vendedor (
    id_vendedor INT NOT NULL,
    id_produto INT NOT NULL,
    quantidade_vendida INT NOT NULL DEFAULT 1 CHECK (quantidade_vendida > 0),
    PRIMARY KEY (id_vendedor, id_produto),
    CONSTRAINT fk_pv_vendedor FOREIGN KEY (id_vendedor) REFERENCES vendedor_terceiro(id_vendedor),
    CONSTRAINT fk_pv_produto FOREIGN KEY (id_produto) REFERENCES produto(id_produto)
);

-- 3. Pedidos, Itens, Pagamentos e Entregas
CREATE TABLE pedido (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    status_pedido ENUM('Em processamento', 'Confirmado', 'Enviado', 'Entregue', 'Cancelado') NOT NULL DEFAULT 'Em processamento',
    descricao VARCHAR(255),
    frete DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    data_pedido DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_pedido_cliente FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente)
);

CREATE TABLE item_pedido (
    id_pedido INT NOT NULL,
    id_produto INT NOT NULL,
    quantidade INT NOT NULL CHECK (quantidade > 0),
    preco_unitario_momento DECIMAL(10,2) NOT NULL CHECK (preco_unitario_momento > 0),
    PRIMARY KEY (id_pedido, id_produto),
    CONSTRAINT fk_ip_pedido FOREIGN KEY (id_pedido) REFERENCES pedido(id_pedido),
    CONSTRAINT fk_ip_produto FOREIGN KEY (id_produto) REFERENCES produto(id_produto)
);

CREATE TABLE pagamento (
    id_pagamento INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    forma_pagamento ENUM('Cartao Credito', 'Cartao Debito', 'Pix', 'Boleto', 'Voucher') NOT NULL,
    valor_pago DECIMAL(10,2) NOT NULL CHECK (valor_pago > 0),
    status_pagamento ENUM('Aprovado', 'Pendente', 'Estornado') NOT NULL DEFAULT 'Pendente',
    CONSTRAINT fk_pag_pedido FOREIGN KEY (id_pedido) REFERENCES pedido(id_pedido)
);

CREATE TABLE entrega (
    id_entrega INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL UNIQUE,
    codigo_rastreio VARCHAR(40) NOT NULL UNIQUE,
    transportadora VARCHAR(100) NOT NULL,
    status_entrega ENUM('Aguardando despacho', 'Em transito', 'Saiu para entrega', 'Entregue', 'Devolvido') NOT NULL DEFAULT 'Aguardando despacho',
    data_atualizacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_ent_pedido FOREIGN KEY (id_pedido) REFERENCES pedido(id_pedido)
);

-- Dados de teste
INSERT INTO cliente (tipo_cliente, endereco) VALUES
('PF', 'Rua das Flores, 120 - Centro'),
('PF', 'Av. Paulista, 1000 - Bela Vista'),
('PJ', 'Rua Industrial, 500 - Distrito');

INSERT INTO cliente_pf (id_cliente, cpf, nome_completo, data_nascimento) VALUES
(1, '12345678901', 'Ana Souza', '1992-05-14'),
(2, '98765432100', 'Carlos Lima', '1988-11-22');

INSERT INTO cliente_pj (id_cliente, cnpj, razao_social, nome_fantasia) VALUES
(3, '11222333000181', 'Comercio Horizonte LTDA', 'Horizonte Suprimentos');

INSERT INTO produto (nome_produto, categoria, valor_unitario, avaliacao) VALUES
('Teclado Mecanico', 'Eletronicos', 350.00, 4.8),
('Camisa Algodao', 'Vestuario', 80.00, 4.5),
('Cafeteira Eletrica', 'Casa', 220.00, 4.7),
('Livro SQL Pratico', 'Livros', 95.00, 4.9);

INSERT INTO fornecedor (razao_social, cnpj, contato) VALUES
('Tech Distribuidora SA', '22333444000192', '11999990001'),
('Moda Brasil LTDA', '33444555000103', '11999990002'),
('Comercio Horizonte LTDA', '11222333000181', '11999990003');

INSERT INTO estoque (local_estoque, quantidade) VALUES
('CD Sudeste - SP', 500),
('CD Sul - PR', 250);

INSERT INTO produto_fornecedor (id_fornecedor, id_produto, quantidade_fornecida) VALUES
(1, 1, 120),
(2, 2, 300),
(3, 3, 90),
(1, 4, 150);

INSERT INTO produto_estoque (id_produto, id_estoque, quantidade_em_estoque) VALUES
(1, 1, 80),
(2, 1, 150),
(2, 2, 90),
(3, 1, 40),
(4, 2, 65);

INSERT INTO vendedor_terceiro (nome_razao, documento, tipo_documento, localidade) VALUES
('Comercio Horizonte LTDA', '11222333000181', 'CNPJ', 'Sao Paulo - SP'),
('Loja do Leitor ME', '44555666000114', 'CNPJ', 'Curitiba - PR');

INSERT INTO produto_vendedor (id_vendedor, id_produto, quantidade_vendida) VALUES
(1, 3, 25),
(2, 4, 40);

INSERT INTO pedido (id_cliente, status_pedido, descricao, frete) VALUES
(1, 'Confirmado', 'Compra setup e leitura', 25.00),
(1, 'Enviado', 'Reposicao itens', 15.00),
(2, 'Entregue', 'Presente', 20.00);

INSERT INTO item_pedido (id_pedido, id_produto, quantidade, preco_unitario_momento) VALUES
(1, 1, 1, 350.00),
(1, 4, 2, 95.00),
(2, 2, 3, 80.00),
(3, 3, 1, 220.00);

INSERT INTO pagamento (id_pedido, forma_pagamento, valor_pago, status_pagamento) VALUES
(1, 'Pix', 300.00, 'Aprovado'),
(1, 'Cartao Credito', 265.00, 'Aprovado'),
(2, 'Cartao Debito', 255.00, 'Aprovado'),
(3, 'Boleto', 240.00, 'Aprovado');

INSERT INTO entrega (id_pedido, codigo_rastreio, transportadora, status_entrega) VALUES
(1, 'BR123456789SP', 'Loggi', 'Em transito'),
(2, 'BR987654321SP', 'Jadlog', 'Saiu para entrega'),
(3, 'BR555666777PR', 'Correios', 'Entregue');

-- Pergunta 1: Quais produtos têm preço unitário acima de R$ 100,00, ordenados do mais caro para o mais barato?

SELECT
    id_produto,
    nome_produto,
    categoria,
    valor_unitario
FROM produto
WHERE valor_unitario > 100.00
ORDER BY valor_unitario DESC, nome_produto ASC;

-- Pergunta 2: Qual o valor bruto dos itens e o valor total estimado (itens + frete) por item de pedido?
SELECT
    p.id_pedido,
    pr.nome_produto,
    ip.quantidade,
    ip.preco_unitario_momento,
    p.frete,
    (ip.quantidade * ip.preco_unitario_momento) AS subtotal_itens,
    (ip.quantidade * ip.preco_unitario_momento) + p.frete AS total_com_frete
FROM item_pedido ip
INNER JOIN pedido p ON ip.id_pedido = p.id_pedido
INNER JOIN produto pr ON ip.id_produto = pr.id_produto
ORDER BY total_com_frete DESC;

-- Pergunta 3: Quantos pedidos foram feitos por cada cliente, considerando apenas clientes com pelo menos 2 pedidos?
SELECT
    c.id_cliente,
    c.tipo_cliente,
    COALESCE(pf.nome_completo, pj.razao_social) AS nome_cliente,
    COUNT(p.id_pedido) AS total_pedidos
FROM cliente c
LEFT JOIN cliente_pf pf ON c.id_cliente = pf.id_cliente
LEFT JOIN cliente_pj pj ON c.id_cliente = pj.id_cliente
INNER JOIN pedido p ON c.id_cliente = p.id_cliente
GROUP BY c.id_cliente, c.tipo_cliente, nome_cliente
HAVING COUNT(p.id_pedido) >= 2
ORDER BY total_pedidos DESC;

-- Pergunta 4: Algum vendedor também é fornecedor? (Cobre: INNER JOIN entre fornecedor e vendedor por documento)
SELECT
    f.id_fornecedor,
    v.id_vendedor,
    f.razao_social AS nome_empresa,
    f.cnpj AS documento_comum,
    v.localidade
FROM fornecedor f
INNER JOIN vendedor_terceiro v ON f.cnpj = v.documento;

-- Pergunta 5: Qual a relação de produtos, fornecedores, estoques, pagamentos e status de entrega?
SELECT
    pr.nome_produto,
    f.razao_social AS fornecedor,
    e.local_estoque,
    pe.quantidade_em_estoque,
    p.id_pedido,
    p.status_pedido,
    ent.codigo_rastreio,
    ent.status_entrega,
    GROUP_CONCAT(DISTINCT pag.forma_pagamento ORDER BY pag.forma_pagamento SEPARATOR ' + ') AS formas_pagamento
FROM produto pr
LEFT JOIN produto_fornecedor pf ON pr.id_produto = pf.id_produto
LEFT JOIN fornecedor f ON pf.id_fornecedor = f.id_fornecedor
LEFT JOIN produto_estoque pe ON pr.id_produto = pe.id_produto
LEFT JOIN estoque e ON pe.id_estoque = e.id_estoque
LEFT JOIN item_pedido ip ON pr.id_produto = ip.id_produto
LEFT JOIN pedido p ON ip.id_pedido = p.id_pedido
LEFT JOIN entrega ent ON p.id_pedido = ent.id_pedido
LEFT JOIN pagamento pag ON p.id_pedido = pag.id_pedido
GROUP BY
    pr.id_produto, pr.nome_produto, f.razao_social,
    e.local_estoque, pe.quantidade_em_estoque,
    p.id_pedido, p.status_pedido, ent.codigo_rastreio, ent.status_entrega
ORDER BY pr.nome_produto;
