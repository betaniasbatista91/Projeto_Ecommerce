🛒 Projeto Lógico de Banco de Dados — Cenário de E-commerce

Este repositório contém a implementação do projeto lógico de banco de dados relacional para um cenário de E-commerce, desenvolvido como parte do desafio de modelagem de dados e SQL.

O projeto abrange desde o mapeamento do modelo conceitual/EER (com aplicação de refinamentos de regras de negócio) até a criação do esquema físico (`DDL`), inserção de dados para testes (`DML`) e elaboração de consultas analíticas (`DQL`).
---
🎯 Objetivos do Desafio
Replicar e refinar a modelagem lógica de um sistema de e-commerce.

Aplicar corretamente restrições de integridade (`PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `CHECK`, `ENUM` e `NOT NULL`).

Mapear relacionamentos oriundos do modelo EER (Enhanced Entity-Relationship), especialmente generalização/especialização.

Persistir dados fictícios consistentes para validar regras de negócio.

Responder a perguntas estratégicas de negócio utilizando consultas SQL estruturadas.

---

# 🧩 Modelo Lógico e Refinamentos Aplicados

### Para atender fielmente às regras de negócio propostas no desafio, o modelo lógico foi estruturado com os seguintes refinamentos:

1. Especialização de Clientes: Pessoa Física (`PF`) e Pessoa Jurídica (`PJ`)
Regra: Uma conta de cliente pode ser cadastrada como `PF` ou `PJ`, mas nunca possuir ambas as informações simultaneamente (exclusividade mútua / disjunção total).
Solução Lógica:
Criada a tabela supertipo `cliente` contendo os atributos comuns (`id_cliente`, `tipo_cliente`, `endereco`, `data_cadastro`).
Criadas as tabelas subtipo `cliente_pf` (`cpf`, `nome_completo`, `data_nascimento`) e `cliente_pj` (`cnpj`, `razao_social`, `nome_fantasia`), ambas utilizando `id_cliente` simultaneamente como Chave Primária e Chave Estrangeira referenciando `cliente`.

3. Múltiplas Formas de Pagamento por Pedido
Regra: Um cliente pode pagar um mesmo pedido utilizando mais de uma forma de pagamento (por exemplo, combinando `Pix` e `Cartão de Crédito`).
Solução Lógica:
Implementado um relacionamento `1:N` entre `pedido` e `pagamento`.
Cada registro em `pagamento` armazena a modalidade (`Cartao Credito`, `Cartao Debito`, `Pix`, `Boleto`, `Voucher`), o valor parcial ou total pago e o status da transação.

5. Rastreamento e Status de Entrega
Regra: Cada pedido possui acompanhamento logístico detalhado com código de rastreio e status atualizado.
Solução Lógica:
Criada a entidade `entrega` relacionada (`1:1`) com `pedido` (via `id_pedido` com restrição `UNIQUE`), armazenando `codigo_rastreio` (único), `transportadora`, `status_entrega` e data de atualização.

7. Relacionamentos N:M e Papel Duplo (Fornecedor x Vendedor)
Tabelas associativas (`item_pedido`, `produto_fornecedor`, `produto_estoque` e `produto_vendedor`) resolvem os relacionamentos muitos-para-muitos, preservando históricos como o `preco_unitario_momento` na venda.
As entidades `fornecedor` e `vendedor_terceiro` mantêm identificadores fiscais únicos (`CNPJ`/`CPF`), permitindo cruzar dados para identificar parceiros que atuam tanto como fornecedores quanto como vendedores no marketplace.

---

### 🗂️ Estrutura do Repositório
```text
ecommerce-sql-projeto/
├── README.md                    # Documentação completa do projeto
├── sql/
│   ├── 01_create_schema.sql     # Script DDL para criação do banco, tabelas e constraints
│   ├── 02_insert_data.sql       # Script DML com massa de dados para testes
│   └── 03_queries.sql           # Script DQL com consultas analíticas e perguntas de negócio
└── docs/
    └── modelo-eer.png           # Diagrama Entidade-Relacionamento Estendido (opcional)
```
---

# 🚀 Como Executar o Projeto

Pré-requisitos: Tenha um SGBD relacional instalado (recomendado: MySQL 8.0+) e um cliente SQL como MySQL Workbench, DBeaver ou VS Code.

Criação do Esquema: Execute o arquivo `sql/01_create_schema.sql` para criar o banco de dados `ecommerce_desafio` e toda a sua estrutura de tabelas.

Carga de Dados: Execute o arquivo `sql/02_insert_data.sql` para popular as tabelas com registros de clientes PF/PJ, produtos, estoques, fornecedores, pedidos, pagamentos e entregas.

Execução das Consultas: Abra e execute os blocos do arquivo `sql/03_queries.sql` para visualizar os resultados das análises.
---
## 📊 Perguntas de Negócio e Cláusulas SQL Exploradas

### As consultas desenvolvidas em `03_queries.sql` cobrem os principais recursos da linguagem SQL:
### Pergunta de Negócio	Cláusulas e Recursos Utilizados

1. Quais produtos possuem valor unitário acima de R$ 100,00, ordenados do maior para o menor preço?	`SELECT`, `WHERE`, `ORDER BY`
2. Qual o subtotal dos itens e o valor total estimado com frete em cada item de pedido?	Expressões matemáticas (atributos derivados), `INNER JOIN`, `ORDER BY`
3. Quantos pedidos foram realizados por cada cliente (filtrando clientes com 2 ou mais pedidos)?	`LEFT JOIN`, `INNER JOIN`, `COALESCE`, `GROUP BY`, `HAVING`, `COUNT`
4. Algum vendedor terceiro cadastrado na plataforma também atua como fornecedor?	`INNER JOIN` por documento fiscal (`CNPJ`)
5. Qual a visão integrada entre produtos, fornecedores, estoques, pagamentos e status de entrega?	Múltiplos `LEFT JOIN`, `GROUP_CONCAT`, `GROUP BY`, `ORDER BY`
---
🛠️ Tecnologias Utilizadas
Linguagem: SQL (DDL, DML, DQL)
SGBD: MySQL 8.0
Modelagem: Modelo Relacional / EER
---
👨‍💻 Autor
Desenvolvido por Betania Batista — conecte-se comigo no [LinkedIn](https://www.linkedin.com/in/betaniasb/) ou confira outros projetos aqui no GitHub!
