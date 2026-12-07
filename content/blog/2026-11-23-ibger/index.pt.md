---
slug: "ibger-pt"
title: "Dividindo consultas grandes à API de estatísticas oficiais do Brasil com o ibger"
package_version: 0.2.2
author:
  - André Leite
  - Marcos Wasiliew
  - Hugo Vasconcelos
  - Carlos Amorim
  - Diogo Bezerra
editor:
  - Yanina Bellini Saibene
translator:
  - André Leite
date: 2026-11-23
tags:
  - Software Peer Review
  - packages
  - R
  - community
  - tech notes
  - ibger
  - official statistics
  - Brazil
description: "Como o ibger estima o tamanho do resultado e divide automaticamente as consultas grandes à API do IBGE."
params:
  doi: 10.59350/dgh58-x8m69
socialImg: blog/2026/11/23/ibger/soy-plot-1.png
socialAlt: "Gráficos de linha da produção brasileira de soja e do número de municípios produtores, ambos em alta de 2000 a 2025."
social: "Uma nota técnica sobre como o pacote ibger, em R, divide automaticamente as consultas grandes à API do IBGE, as estatísticas oficiais do Brasil."
---

O Instituto Brasileiro de Geografia e Estatística ([IBGE](https://www.ibge.gov.br/))
produz as estatísticas oficiais do Brasil: o censo demográfico, o índice de
inflação IPCA[^1], o PIB dos municípios e dezenas de pesquisas econômicas,
sociais e agropecuárias periódicas. Os resultados são publicados em milhares de
tabelas agregadas no SIDRA, o sistema de recuperação de dados do IBGE, e
oferecidos pela
[API de dados agregados do IBGE](https://servicodados.ibge.gov.br/api/docs/agregados?versao=3).

O [ibger](https://docs.ropensci.org/ibger/) é um cliente em R para essa API. Com
ele você encontra tabelas, examina os metadados e obtém os dados como tibbles
organizados (*tidy*). O pacote passou recentemente pela
[revisão por pares de software da rOpenSci](https://github.com/ropensci/software-review/issues/787),
e a versão 0.2.2 está no CRAN.

O ibger nasceu do trabalho do dia a dia. Fazemos parte da equipe de ciência
de dados do Monitoramento Estratégico do governo de Pernambuco, no Nordeste do
Brasil, que constrói ferramentas em R para acompanhar as políticas públicas do
estado[^2]. Nossos painéis e relatórios usam indicadores do IBGE e são
atualizados por scripts que baixam as mesmas tabelas repetidas vezes, muitas
vezes para todos os municípios e para muitos anos de uma só vez. Queríamos que
esse acesso fosse feito por script, validado e reprodutível, em vez de uma
série de downloads manuais no site do SIDRA. Menos de uma semana depois da
primeira versão no CRAN, [Daniel Vartanian](https://github.com/danielvartan)
abriu uma [issue](https://github.com/ropensci/ibger/issues/1) contando que
dividia as chamadas em pedaços menores à mão para contornar os limites da API,
e sugeriu submeter o pacote à rOpenSci. As duas ideias ficaram.

Esta nota técnica trata de um problema que todo usuário frequente da API
encontra mais cedo ou mais tarde: o limite de valores que uma única requisição
pode devolver, e como o ibger o contorna.

## O limite de requisição

Cada tabela do SIDRA cruza variáveis, períodos, unidades geográficas e
categorias de classificação, de modo que o resultado cresce de forma
multiplicativa. Uma pergunta modesta como “quanta soja cada um dos 5.570
municípios do Brasil produziu em cada ano desde 2000?” já representa mais de
140.000 valores.

A documentação da API informa um limite de 100.000 valores por requisição. Na
prática, as requisições começam a falhar bem antes disso: durante o
desenvolvimento do ibger, vimos uma requisição de 44.560 valores funcionar e
uma de 50.130 valores falhar. E quando a requisição é grande demais, a API não
avisa. Ela responde com um erro HTTP 500 genérico.

Veja o que acontece se enviarmos a consulta da soja em uma única requisição,
com a divisão automática desligada (`chunk = FALSE`). Usamos a tabela 1612
(produção agrícola municipal), a variável 214 (quantidade produzida), a
categoria 2713 da classificação 81 (soja) e o nível municipal `"N6"`:

``` r
library(ibger)

soy <- ibge_variables(
  1612,
  variable = 214,
  periods = 2000:2025,
  localities = "N6",
  classification = list("81" = 2713),
  chunk = FALSE
)
```

    Error:
    ! Failed to access the IBGE API.
    ✖ HTTP 500 Internal Server Error.
    ℹ The API returned error 500. This usually means the query exceeds the API's
      result-size limit (documented as 100,000 values, in practice around 50,000).
      Try reducing localities, periods or categories, or let `chunk = TRUE` split
      the request automatically.
    ℹ URL:
      <https://servicodados.ibge.gov.br/api/v3/agregados/1612/periodos/2000|2001|2002|2003|2004|2005|2006|2007|2008|2009|2010|2011|2012|2013|2014|2015|2016|2017|2018|2019|2020|2021|2022|2023|2024|2025/variaveis/214>

A saída habitual é dividir a consulta à mão em várias requisições menores,
adivinhar tamanhos que funcionem e juntar os resultados depois. O ibger faz
isso por você.

## Estimar o tamanho antes de pedir

Antes de enviar uma requisição de dados, o ibger estima o tamanho do resultado
como o produto do número de variáveis, períodos, localidades e categorias
envolvidos. A maior parte desses números vem direto dos argumentos. Os que não
vêm, como “todos os municípios” ou “os últimos seis períodos”, são resolvidos
com os metadados da tabela: `ibge_metadata()` lista as variáveis e as
classificações de uma tabela, e os endpoints de períodos e de localidades
listam o que cada tabela cobre. Essas consultas ficam em cache, de modo que
cada uma é feita uma única vez por tabela em cada sessão.

Os mesmos metadados sustentam a validação do ibger: variáveis, períodos,
níveis geográficos ou categorias inválidos são detectados antes de qualquer
requisição de dados, com um erro que lista os valores permitidos.

## Dividir a requisição

Se a estimativa passa do limite, o ibger divide a consulta em blocos: primeiro
por períodos e depois, se um único período ainda for grande demais, por
localidades. Os blocos de localidades também são limitados a 500 códigos por
requisição, para manter as URLs em um comprimento seguro. Cada bloco é
requisitado por vez e os resultados são reunidos em um único tibble.

Com o padrão `chunk = TRUE`, a mesma consulta da soja simplesmente funciona:

``` r
soy <- ibge_variables(
  1612,
  variable = 214,
  periods = 2000:2025,
  localities = "N6",
  classification = list("81" = 2713)
)
```

    ✔ Aggregate 1612: 8 variables,
    1 classification, 45 categories (cached).

    ℹ Fetching N6 localities for aggregate 1612 from IBGE API...

    ✔ Fetching N6 localities for aggregate 1612 from IBGE API... [153ms]

    ℹ Fetching period list for aggregate 1612 from IBGE API...

    ✔ Fetching period list for aggregate 1612 from IBGE API... [359ms]

    ℹ Estimated result exceeds the API limit (50000 values);
    splitting into 4 requests.

    ℹ Fetching chunk 1/4 for aggregate 1612 from IBGE API...

    ✔ Fetching chunk 1/4 for aggregate 1612 from IBGE API... [339ms]

    ℹ Fetching chunk 2/4 for aggregate 1612 from IBGE API...

    ✔ Fetching chunk 2/4 for aggregate 1612 from IBGE API... [348ms]

    ℹ Fetching chunk 3/4 for aggregate 1612 from IBGE API...

    ✔ Fetching chunk 3/4 for aggregate 1612 from IBGE API... [256ms]

    ℹ Fetching chunk 4/4 for aggregate 1612 from IBGE API...

    ✔ Fetching chunk 4/4 for aggregate 1612 from IBGE API... [218ms]

    ✔ 144664 records retrieved.

``` r
soy
```

    # A tibble: 144,664 × 9
       variable_id variable_name        variable_unit classification_81 locality_id
       <chr>       <chr>                <chr>         <chr>             <chr>      
     1 214         Quantidade produzida Toneladas     Soja (em grão)    1100015    
     2 214         Quantidade produzida Toneladas     Soja (em grão)    1100015    
     3 214         Quantidade produzida Toneladas     Soja (em grão)    1100015    
     4 214         Quantidade produzida Toneladas     Soja (em grão)    1100015    
     5 214         Quantidade produzida Toneladas     Soja (em grão)    1100015    
     6 214         Quantidade produzida Toneladas     Soja (em grão)    1100015    
     7 214         Quantidade produzida Toneladas     Soja (em grão)    1100015    
     8 214         Quantidade produzida Toneladas     Soja (em grão)    1100015    
     9 214         Quantidade produzida Toneladas     Soja (em grão)    1100023    
    10 214         Quantidade produzida Toneladas     Soja (em grão)    1100023    
    # ℹ 144,654 more rows
    # ℹ 4 more variables: locality_name <chr>, locality_level <chr>, period <chr>,
    #   value <chr>

A estimativa foi de 26 períodos × 5.564 municípios, cerca de 145.000 valores,
então o ibger buscou até oito anos por requisição, quatro requisições no total.

Se você precisar de requisições menores, por exemplo em uma conexão instável,
informe o seu próprio limite, como em `chunk = 20000`. Com `chunk = FALSE` a
consulta é enviada como está.

## Dos valores a uma figura

A coluna `value` é de texto, porque o IBGE usa códigos especiais para valores
que são zero depois do arredondamento (`-`), que não se aplicam (`..`), que
não estão disponíveis (`...`) ou que foram omitidos por sigilo (`X`).
`parse_ibge_value()` converte esses códigos em números ou `NA`. Com isso, os
145.000 valores se resumem em um retrato de duas décadas de expansão da soja
no Brasil:

``` r
library(dplyr)
library(ggplot2)

by_year <- soy |>
  mutate(
    year = as.integer(period),
    tonnes = parse_ibge_value(value)
  ) |>
  group_by(year) |>
  summarise(
    `Número de municípios produtores` = sum(tonnes > 0, na.rm = TRUE),
    `Produção (milhões de toneladas)` = sum(tonnes, na.rm = TRUE) / 1e6
  ) |>
  tidyr::pivot_longer(-year)

# primeiro e último ano de cada série, para rotular as pontas
ends <- by_year |>
  filter(year %in% range(year)) |>
  mutate(first = year == min(year))

ggplot(by_year, aes(year, value)) +
  geom_line(linewidth = 1, colour = "#2a7f62") +
  geom_point(data = ends, size = 2.5, colour = "#2a7f62") +
  geom_text(
    aes(
      label = scales::number(value, accuracy = 1, big.mark = "."),
      hjust = ifelse(first, -0.3, 1),
      vjust = ifelse(first, 1, -1)
    ),
    data = ends
  ) +
  facet_wrap(~name, scales = "free_y") +
  scale_y_continuous(expand = expansion(mult = c(0.1, 0.2))) +
  labs(
    title = "Crescimento da produção de soja e expansão geográfica (2000–2025)",
    x = NULL, y = NULL
  ) +
  theme_minimal(base_size = 13) +
  theme(plot.title.position = "plot")
```

    Warning in prettyNum(.Internal(format(x, trim, digits, nsmall, width, 3L, :
    'big.mark' e 'decimal.mark' são ambos '.', o que pode ser confuso

{{< figure src="soy-plot-pt-1.png" alt="Dois gráficos de linha de 2000 a 2025. À esquerda: o número de municípios produtores de soja cresce de cerca de 1.450 para cerca de 2.640. À direita: a produção brasileira de soja cresce de cerca de 33 para cerca de 165 milhões de toneladas. O primeiro e o último valor de cada linha estão rotulados." caption="Produção de soja e municípios produtores no Brasil, de 2000 a 2025 (IBGE, Produção Agrícola Municipal, tabela 1612).">}}

A produção cresceu cerca de cinco vezes no período, enquanto o número de
municípios produtores quase dobrou, de cerca de 1.450 para mais de 2.600.

## Para saber mais

O ibger também traduz URLs da API antiga do SIDRA, como as geradas pelo
montador de consultas do SIDRA ou usadas em scripts existentes, em chamadas
equivalentes com `parse_sidra_url()` e `fetch_sidra_url()`, e traz um
explorador interativo em Shiny para navegar pelo catálogo de tabelas
(`ibge_explorer()`). A
[vinheta de primeiros passos](https://docs.ropensci.org/ibger/articles/getting-started.html)
e a vinheta sobre
[os conceitos por trás da API do IBGE](https://docs.ropensci.org/ibger/articles/api-concepts.html),
ambas em inglês, são bons pontos de partida. Se você trabalha com Python, o
pacote irmão [ibgepy](https://strategicprojects.github.io/ibgepy/) oferece as
mesmas funções.

Agradecemos à editora [Beatriz Milz](https://github.com/beatrizmilz) e aos
revisores [Allan Quadros](https://github.com/allanvc) e
[Diana García-Cortés](https://github.com/ddiannae), que, durante a revisão,
testaram o pacote com consultas reais à API do IBGE e tornaram o ibger muito
melhor. Relatos de erros, perguntas e ideias
são bem-vindos no [rastreador de issues](https://github.com/ropensci/ibger/issues).

[^1]: IPCA é a sigla de Índice Nacional de Preços ao Consumidor Amplo, a medida oficial de inflação do Brasil e a referência para a meta de inflação do Banco Central.

[^2]: Medeiros, H. A. V., Wanderley, A. L., Bezerra, D. de C., Amorim Filho, C. A. G. de, Nóbrega, R. Z. da, & Ferreira, F. G. de M. (2025). Government Data Science Teams: A Framework for Implementing Strategic Monitoring Solutions. dg.o 2025: 26th Annual International Conference on Digital Government Research. <https://doi.org/10.59490/dgo.2025.925>
