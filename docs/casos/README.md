# Casos clínicos do simulador de UBS

Aqui estão os casos escritos para o jogo, com o raciocínio, as condutas, as fontes e o que falta conferir. **Todos os arquivos revelam as respostas.** Quem quiser jogar às cegas não deve abri-los antes.

## Três avisos

- **Os pacientes são fictícios.** Falas, medidas, exames e desfechos foram inventados. Nenhum dado veio de pessoa real, e nenhum deve vir.
- **É material de estudo, sem revisão médica ou docente.** Não serve para decidir a conduta de ninguém.
- **As fontes foram lidas por trechos em 28/12/2026.** Cada arquivo termina com o que ficou sem conferir. “Sem fonte aberta” quer dizer exatamente isso: pode estar certo, mas ninguém verificou aqui.

## Por onde começar

Leia [Formato e regras dos casos](formato-e-regras.md) antes de escrever ou programar qualquer paciente.

| Arquivo | Conteúdo | No jogo em 28/12/2026 |
| --- | --- | --- |
| [Formato e regras](formato-e-regras.md) | Como escrever um caso, o formato dos dados, os nomes já usados e os 11 moldes que faltam | Referência |
| [Moldes](moldes.md) | O que é um molde e os nove de saúde mental | Referência |
| [Moldes de clínica geral](moldes-clinica-geral.md) | Os doze de antibióticos, anti-inflamatórios, gastrointestinal e cardiologia | Referência |
| [Caso 1](caso-01-marlene.md) | Marlene, consulta longa | Sim |
| [Casos 2 e 3](casos-02-e-03.md) | Valdir e Lourdes, consultas longas | Sim |
| [Lote 1](lote-01-renovar-receita.md) | Renovar a fluoxetina: Rosa, Ivone, Edson, Cláudia, Márcio, Taís | Sim |
| [Lote 2](lote-02-diclofenaco.md) | Pedido de diclofenaco: Renato, Osvaldo, Neide, Fábio, Camila, Leandro | Sim |
| [Lote 3](lote-03-garganta.md) | Garganta: Priscila, Caio, Júlia, Wesley, Rita, Diego | Sim |
| [Lote 4](lote-04-omeprazol.md) | Queimação e omeprazol: Lúcia, Jorge, Dalva, Nilton, Hélio, Tereza | Sim |
| [Lote 5](lote-05-inchaco.md) | Inchaço: Sônia, Geraldo, Vera, Luana, Igor, Fátima | Sim |
| [Lote 6](lote-06-pressao-alta.md) | Pressão que não baixa: Cida, Roberto, Iracema, Sandra, Joel, Marta | Sim |
| [Lote 7](lote-07-falta-de-ar.md) | Falta de ar: Zilda, Otávio, Elza, Gilberto, Patrícia, Bete | Sim |
| [Lote 8](lote-08-inicio-da-fluoxetina.md) | Primeiras semanas de fluoxetina: Helena, Sérgio, Odete, Wagner, Nádia, Murilo | Cinco. Nádia, não |
| [Lote 9](lote-09-ardencia.md) | Ardência para urinar: Larissa, Simone, Débora, Rafael, Conceição, Tânia | Sim |
| [Lote 10](lote-10-clonazepam.md) | Clonazepam: Marilene, Dirce, Ademir, Rogério, Kelly, Nelson | Sim |
| [Lote 11](lote-11-marcha.md) | Alterações da marcha: Amélia, Benedito, Everaldo, Armando, Judite, Olavo | Sim |
| [Lote 12](lote-12-sopro.md) | Sopro no coração: Lívia, Thiago, Seu Arlindo, Norma, Ivanilda, Regina | Sim |
| [Lote 13](lote-13-tosse.md) | Tosse: Breno, Célio, Janete, Ismael, Sueli, Davi | Sim |
| [Ausculta cardíaca](ausculta-cardiaca.md) | O que cada paciente tem no coração, focos, manobras e avaliação | Sim |
| [Tórax e abdome](torax-e-abdome.md) | O que cada paciente tem no pulmão, no abdome e nas pernas | O pulmão, sim |
| [Pernas e pescoço](pernas-e-pescoco.md) | O que cada paciente tem nas pernas e no pescoço, e de onde vieram os cortes | Sim |
| [Garganta e nariz](garganta-e-nariz.md) | O que cada paciente tem na boca, na garganta e no nariz | Sim |
| [Reflexos](reflexos.md) | O que o martelo encontra em cada paciente | Sim |
| [Mãos](maos.md) | O tremor de cada paciente, parado, estendido e no uso | Sim |
| [Marcha](marcha.md) | Como cada jeito de andar é desenhado, descrito e corrigido | Sim |
| [Receitas, urgências, família e ausculta](receitas-urgencias-familia-ausculta.md) | Visão geral e lista de fontes dos quatro arquivos abaixo | Referência |
| [A receita escrita](receita-escrita.md) | Como a folha é lida, as doses aceitas e o que acontece com cada erro | Sim |
| [Os exames que demoram](exames.md) | O que chega à bandeja, o que se devia fazer com cada resultado e as faixas de referência | Sim |
| [Quem volta meses depois](voltas-tardias.md) | Quinze voltas tardias: dez por algo que se fez ou faltou, cinco não | Sim |
| [Receitas](receitas.md) | O rascunho: a folha esperada de 15 pacientes | Em parte |
| [Urgências](urgencias.md) | Anafilaxia e hipoglicemia, cada uma com um caso parecido | Sim, em `dados/urgencias.json` |
| [Família](familia.md) | Lourdes, Cláudia, Taís e Vinícius: o parentesco, os três momentos e o sigilo | Sim |
| [Ausculta](ausculta.md) | Quem tem achado, quem é normal e como avaliar | Sim, pelos arquivos próprios |

“Sim” quer dizer que existe um arquivo do paciente em `dados/`. Não quer dizer que tudo do texto foi programado. A ordem do que falta está em [FILA.md](../FILA.md).

## O caso que pede mais cuidado

**Nádia, do lote 8, fala de pensamentos de suicídio.** Ela deve ser a última do lote a entrar, e só depois da leitura de um docente ou profissional de saúde mental. O jogo nunca usa suicídio nem acidente com vítimas como castigo por um erro.
