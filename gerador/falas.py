# O que varia na sua parte da conversa.
# OUTRAS: outras redações da mesma pergunta. Pedem a mesma informação, na mesma direção, para a resposta continuar servindo.
# PROPRIAS: perguntas que nascem do que cada pessoa disse. Algumas não levam a nada, e isso também custa tempo.
# Uma pergunta própria pode trazer um oitavo item, com campos a mais: reacoes (o que você responde ao que ouviu) é o que a família de Dona Lourdes usa.
# COMBINADOS: no retorno, o que ficou acertado na última consulta.
# {s}: a senhora/o senhor; {o}: a/o.
F, N, B, C = "sorriso", "neutro", "baixo", "choro"
LONGAS = {
 "raca": [("Cor ou raça", "Para o cadastro: qual é a sua cor ou raça?")], "civil": [("Estado civil", "E o estado civil, qual é?")], "natural": [("De onde é", "{S} é de onde?")],
 "religiao": [("Fé", "Segue alguma religião? Qual?")], "instrucao": [("Estudo", "Estudou até quando?")],
 "tempo": [("Quando começou", "Quando foi que isso começou?"), ("Desde quando", "Desde quando não se sente a mesma pessoa?")],
 "sono": [("Uma noite comum", "Me conte uma noite comum, da hora de deitar até levantar."), ("As noites", "E as noites, como são?")],
 "ronco": [("Reclamam do ronco?", "Alguém já disse que {s} ronca?")], "noite": [("De madrugada", "De madrugada, levanta para ir ao banheiro? E de manhã, a cabeça dói?")],
 "apetite": [("Comida e roupa", "E a comida? A roupa ficou larga ou apertada?")], "tireoide": [("Frio, intestino e pele", "Anda com frio, intestino preso ou pele seca?")],
 "ar": [("O cansaço e o peito", "Esse cansaço vem com falta de ar? E dor no peito?")],
 "humor": [("Por dentro", "E por dentro, como tem se sentido?"), ("Na maior parte dos dias", "Como tem se sentido na maior parte dos dias?")],
 "prazer": [("Horas livres", "Nas horas livres, o que dava gosto de fazer? Ainda faz?")], "energia": [("O oposto disso", "Já teve uma época oposta a essa, com energia demais e quase sem dormir?")],
 "vozes": [("Ouvir ou ver coisas", "Às vezes a mente prega peças. Ouviu ou viu algo que não estava lá?")],
 "plano": [("Quando o pensamento vem", "Quando esse pensamento vem, chega a imaginar como faria? Já tentou alguma vez?")], "estoque": [("O que há em casa", "Que remédios ficam guardados em casa? E quanto?")],
 "remedio": [("A gaveta de remédios", "Se eu abrisse a sua gaveta de remédios, o que veria? O que tem tomado?")], "boca": [("Boca, intestino e urina", "Boca seca, intestino preso, dificuldade para urinar: tem algum desses?")],
 "tontura": [("Ao levantar", "A vista escurece quando levanta? Já caiu?")], "doencas": [("Outros diagnósticos", "Algum médico já disse que tem uma doença, como pressão alta ou diabetes?")],
 "alergia": [("Reação a remédio", "Algum remédio já deu reação?")], "cirurgia": [("Operações", "Já passou por cirurgia? De quê?")], "antes": [("Já aconteceu?", "Isso já tinha acontecido antes?")],
 "s_geral": [("Febre e suor", "Febre, calafrio, suor à noite: teve algum?")], "s_pele": [("Pele, cabelo e unhas", "A pele coça ou manchou? O cabelo e as unhas mudaram?")], "s_olhos": [("Vista", "A vista mudou?")],
 "s_ouvidos": [("Audição", "O ouvido dói, zumbe ou falha?")], "s_nariz": [("Nariz", "O nariz entope ou sangra?")], "s_boca": [("Engolir", "A boca ou a garganta incomodam? Engolir dói?")],
 "s_resp": [("Tosse", "Tosse ou chiado no peito, tem?")], "s_cardio": [("Coração e pernas", "O coração dispara? As pernas incham?")], "s_digest": [("Estômago", "O estômago queima ou dói? As fezes escureceram?")],
 "s_urina": [("Urina", "Arde para urinar, ou mudou alguma coisa?")], "s_osteo": [("Juntas e músculos", "Alguma junta ou músculo dói?")], "s_neuro": [("Cabeça e nervos", "Dor de cabeça, tontura, desmaio ou dormência: sente algum?")],
 "casa": [("Com quem mora", "Com quem divide a casa?")], "seguranca": [("Paz em casa", "Pergunto a todos: em casa, se sente em segurança? Alguém machuca ou ameaça?")],
 "perda": [("Luto", "Morreu alguém próximo nos últimos tempos?")], "fumo": [("Cigarro e drogas", "Fuma ou já fumou? E outra droga?")], "viagem": [("Saiu da cidade?", "Esteve fora da cidade nos últimos meses?")],
 "morte": [("Quando pesa demais", None)], "alcool": [("Bebida", None)], "cochilo": [("Cochilos", None)], "toma": [("O dia a dia dos remédios", None)],
}
CURTAS = {
 "tempo": [("Desde quando", "Desde quando toma? E desde quando se sente melhor?"), ("O começo", "Quanto tempo faz que começou? E de lá para cá, há quanto tempo está bem?")],
 "doses": [("A última semana", "Na correria sempre escapa um dia. Na última semana, tomou em quantos?"), ("De segunda a domingo", "Pensando de segunda a domingo: em quantos dias tomou?")],
 "humor": [("Fora a receita", "Fora a receita, como está o humor? E a vontade?"), ("Ânimo", "Como anda o ânimo no dia a dia?")],
 "incomoda": [("Conviver com o remédio", "E conviver com o remédio, incomoda em alguma coisa?"), ("Algo atrapalha?", "Tem alguma coisa nesse remédio que incomoda?")],
 "sexual": [("Desejo", "É comum esse remédio mexer com o desejo. Mudou alguma coisa aí?"), ("Uma pergunta íntima", "Vou fazer uma pergunta íntima, porque é comum: a vida sexual mudou com o remédio?")],
 "novo": [("Mais algum remédio", "Está tomando mais alguma coisa, mesmo que outro médico tenha passado?"), ("Outra receita", "Às vezes alguém receita outra coisa no caminho. Entrou algo novo?")],
 "energia": [("Dormir pouco", "Tem tido dias de dormir bem menos e acordar com disposição de sobra?"), ("Ritmo", "Anda em ritmo acelerado, dormindo pouco e sem cansar?")],
 "morte": [("Ideias de morte", "Pergunto a todos que usam esse remédio: tem pensado em morrer?"), ("Quando pesa demais", "Tem vindo algum pensamento de morte?")],
 "onde": [("Mostre a dor", "Me mostre onde dói. Desde quando?"), ("Que dor é essa", "Que dor é essa? Onde fica, e começou como?")],
 "tomou": [("O que já tentou", "O que já usou para aliviar? Por quantos dias?"), ("Antes de vir", "Antes de vir aqui, tomou o quê? E quanto?")],
 "outros": [("Remédio de todo dia", "Toma algum remédio todo dia ou de vez em quando? Qual?"), ("Fora a dor", "Fora para a dor, que remédios usa em casa?")],
 "doencas": [("Coração e rim", "Já teve algum problema no coração, no rim ou de pressão?"), ("Outras doenças", "Alguém já disse que a pressão, o coração ou o rim não iam bem?")],
 "estomago": [("Digestão", "E o estômago? As fezes estão de que cor?"), ("Estômago e banheiro", "Remédio para dor mexe com o estômago. Como está o seu? E a cor das fezes?")],
 "febre": [("Temperatura", "Sentiu febre nesses dias?")], "asma": [("Antes de receitar", "Antes de receitar: tem asma, ou já teve reação a remédio para dor?"), ("Chiado e alergia", "Algum remédio para dor já fez mal? Tem asma?")],
 "gravida": [("Chance de gravidez", "Existe chance de gravidez?"), ("Antes de receitar", "Pergunto a todas antes de receitar: pode estar grávida?")],
}
RETORNO = {
 "r_humor": [("Ânimo", "E o ânimo? Tem feito as coisas de que gostava?")], "r_efeitos": [("O corpo e o remédio", "Apareceu algum efeito ruim desde que nos vimos?")],
 "r_energia": [("Dormir pouco", "Teve noite de dormir quase nada e acordar com disposição de sobra?")], "r_morte": [("Quando pesa demais", "E os pensamentos de morte, têm aparecido?")],
 "r_sono": [("As noites", "E as noites, como estão?")], "r_dor": [("Aquela dor", "E aquela dor, como ficou?")], "r_tomou": [("De lá para cá", "De lá para cá, tomou o quê?")],
 "r_novo": [("Sintoma novo", "Algum sintoma novo, como tontura, sangramento, inchaço ou falta de ar?")],
}
# paciente: [(depois de qual pergunta, id, nome no prontuário, no botão, pergunta, resposta, rosto)]
PROPRIAS = {
"marlene": [
 ("tempo", "p_gatilho", "O que havia no começo", "Há dois meses...", "Aconteceu alguma coisa há dois meses?", "Nada. É isso que me assusta.", B),
 ("vitamina", "p_colega", "A colega das vitaminas", "Essa colega...", "E o que essa colega tinha?", "Cansaço também. Mas ela tem três filhos e dois empregos.", N),
 ("sono", "p_tres", "Pensamentos da madrugada", "Às três da manhã...", "No que pensa às três da manhã?", "Nas contas. Na minha filha. Em tudo que eu deixei de fazer.", B),
 ("prazer", "p_coral", "O coral", "E o coral?", "O pessoal do coral procurou?", "Ligaram duas vezes. Não atendi.", B),
 ("cabeca", "p_arroz", "Cobrança no trabalho", "O arroz...", "Alguém no trabalho reclamou do arroz?", "Ninguém. Eu é que fico me cobrando.", B),
 ("remedio", "p_costas", "Dor nas costas", "Essas costas...", "E essa dor nas costas, de onde vem?", "Panela pesada. Trinta litros de feijão por dia.", N),
 ("perda", "p_saudade", "Diferença para o luto", "Diferente como?", "Diferente como?", "A saudade vem e vai. Isso aqui não vai embora.", B),
 ("casa", "p_filha", "O que a filha percebe", "Ela sabe?", "A sua filha sabe como a senhora está?", "Ela finge que não vê. Eu finjo que estou bem.", B)],
"valdir": [
 ("tempo", "p_peso", "Quando engordou", "Quando engordou...", "O que mudou quando engordou?", "Parei a bola e comecei a jantar tarde.", N),
 ("vitamina", "p_cunhado", "O cunhado", "E o cunhado?", "Como estava o seu cunhado antes do remédio?", "Chorava no almoço. Eu não choro.", N),
 ("sono", "p_pulos", "Sono agitado", "Como se apanhasse?", "Acorda no meio da noite?", "Minha mulher diz que eu dou uns pulos. Não lembro.", B),
 ("prazer", "p_peixe", "A pescaria", "Pega muito peixe?", "Pega muito peixe?", "Quando acordo, já levaram a isca.", F),
 ("humor", "p_paciencia", "Falta de paciência", "Com quem?", "Com quem perde a paciência?", "Com passageiro. Com o meu neto, nunca.", N),
 ("cabeca", "p_empresa", "O que a empresa sabe", "A empresa sabe?", "A empresa sabe disso?", "Se souber, me tira da linha.", B),
 ("remedio", "p_gotas", "As gotas da esposa", "E ela, dorme?", "E a sua esposa, dorme bem com as gotas?", "Dorme na sala, por minha causa.", B)],
"lourdes": [
 ("tempo", "p_cuidava", "Do que cuidava", "Cuidava de tudo?", "Do que a senhora cuidava?", "Da casa, da igreja, das costuras do bairro inteiro.", B),
 ("vitamina", "p_mae", "A doença da mãe", "A sua mãe...", "Como foi com a sua mãe?", "Primeiro esqueceu a panela no fogo. Depois, o meu nome.", B),
 ("prazer", "p_maquina", "A máquina coberta", "A máquina...", "O que falta para descobrir a máquina?", "Vontade. Só isso.", B),
 ("toma", "p_dois", "Quem orientou a dose", "Dois por conta?", "Alguém orientou a tomar dois?", "Ninguém. Não conte pra minha filha.", B),
 ("tontura", "p_pia", "O dia da pia", "O dia da pia...", "Como foi esse dia da pia?", "Levantei rápido e escureceu tudo.", N),
 ("casa", "p_visita", "As visitas da filha", "Quando ela vem...", "O que fazem quando a sua filha vem?", "Ela arruma, eu olho. Antes era o contrário.", B)],
"rosa": [
 ("humor", "p_danca", "A dança", "A dança...", "Que dança é essa? Como foi voltar?", "Forró, toda quinta. Na primeira noite chorei no banheiro, de alegria.", F),
 ("incomoda", "p_parar", "Por que quer parar", "Por que parar?", "O que faz querer parar agora?", "Minha mãe diz que remédio de cabeça vicia. E eu já estou boa.", N),
 ("tempo", "p_antes", "Como estava antes", "Antes do remédio...", "Como estava antes do remédio?", "Não saía da cama. Perdi dez dias de serviço.", B),
 ("doses", "p_lembra", "Como lembra", "Sete, sem falhar?", "O que ajuda a lembrar?", "Deixo do lado do café. Cozinheira não esquece do café.", F)],
"ivone": [
 ("incomoda", "p_sempre", "Medo de ser para sempre", "Para sempre...", "O que seria tomar para sempre?", "Que eu nunca mais vou saber quem sou sem ele.", B),
 ("tempo", "p_unica", "Episódios anteriores", "Foi a única vez?", "Foi a única vez na vida que ficou assim?", "Foi. Nunca tinha tido nada parecido.", N),
 ("humor", "p_enjoou", "Do que enjoou", "Enjoou de falar?", "Enjoou de falar de quê?", "De todo mundo perguntar se eu estou bem. Estou.", N),
 ("doses", "p_caixinha", "A caixinha", "A caixinha...", "Quem arruma a caixinha?", "Eu, no domingo, depois de corrigir prova.", F)],
"edson": [
 ("doses", "p_faltas", "Os dias sem tomar", "E os outros dias?", "O que acontece nos outros dias?", "Eu pulo. Esqueço, sei lá.", B),
 ("sexual", "p_mulher", "Conversa com a esposa", "E em casa?", "Conseguiu falar disso em casa?", "Com a minha mulher? Não. Ela acha que é com ela.", B),
 ("humor", "p_caiu", "O que mudou", "Caiu como?", "Caiu como? O que mudou?", "Voltei a ficar quieto. E vendo menos.", B),
 ("tempo", "p_melhor", "Quando esteve melhor", "Já esteve melhor?", "Quando foi que esteve melhor?", "Lá pelo terceiro mês. Até jogava bola.", N)],
"claudia": [
 ("humor", "p_plantas", "O que dava vontade", "Vontade de quê?", "Antes, o que dava vontade?", "Cuidar das plantas. Morreram quase todas.", B),
 ("energia", "p_teto", "Como é o sono", "Dorme mal como?", "Como é esse sono ruim?", "Acordo às quatro e fico olhando o teto.", B),
 ("morte", "p_comeco", "O que mudou desde o começo", "E agora?", "O que mudou do começo para cá?", "Passou a vontade de sumir. Ficou o peso.", B),
 ("incomoda", "p_bala", "A boca seca", "A boca seca...", "O que faz com a boca seca?", "Chupo bala no caixa. A gerente briga.", N)],
"marcio": [
 ("humor", "p_cimento", "Como a dor começou", "Essa coluna...", "Como começou essa dor na coluna?", "Carregando saco de cimento, na semana passada. Travou.", B),
 ("novo", "p_contou", "O que contou no pronto-socorro", "Contou lá?", "Contou no pronto-socorro que toma fluoxetina?", "Ninguém perguntou. Precisava?", N),
 ("novo", "p_tremor", "Tremor e suor", "Tremeu ou suou?", "Desde então, teve tremor, suor ou agitação?", "Não. Por quê?", N),
 ("humor", "p_obra", "Trabalho", "E a obra?", "Está conseguindo trabalhar?", "Parado. Sem obra não entra dinheiro.", B)],
"tais": [
 ("humor", "p_negocios", "Os negócios", "Três negócios?", "Que negócios são esses?", "Brigadeiro, roupa e um aplicativo! Encomendei tudo no cartão.", F),
 ("energia", "p_madrugada", "O que faz de madrugada", "E de madrugada?", "O que faz enquanto os outros dormem?", "Limpo a casa e mando mensagem pra todo mundo. Ninguém responde, acredita?", F),
 ("tempo", "p_irma", "O que a irmã diz", "Alguém estranhou?", "Alguém comentou que está diferente?", "Minha irmã. Inveja!", N),
 ("novo", "p_energetico", "O energético", "O energético...", "Desde quando toma energético?", "Sempre tomei um. Agora são dois, porque rende!", F)],
"renato": [
 ("onde", "p_lance", "Como torceu", "Como foi o lance?", "Como foi? Conseguiu andar na hora?", "Pisei no pé do zagueiro. Saí mancando, mas saí andando.", N),
 ("onde", "p_bicicleta", "Trabalho", "E o trabalho?", "Como fica o trabalho?", "Faço entrega de bicicleta. Parado, não ganho.", B),
 ("tomou", "p_gelo", "Efeito do gelo", "O gelo ajudou?", "O gelo ajudou?", "Ajuda na hora. Depois volta.", N),
 ("onde", "p_placar", "O placar", "Pelo menos ganhou?", "Pelo menos ganhou o jogo?", "Três a dois. Valeu a pena.", F)],
"osvaldo": [
 ("onde", "p_onibus", "O que o joelho impede", "O que não faz mais?", "O que o joelho não deixa mais fazer?", "Subir no ônibus. E ajoelhar pra rezar.", B),
 ("doencas", "p_mediu", "Pressão medida fora", "Mediu fora daqui?", "Alguém mediu a pressão nos últimos dias?", "A farmácia, semana passada. Disseram que estava alta.", N),
 ("tomou", "p_balcao", "Quem indicou", "Quem indicou?", "Quem indicou o diclofenaco?", "O balconista. Disse que era fraquinho.", N),
 ("outros", "p_cafe", "Uso dos remédios da pressão", "Falha algum dia?", "Falha algum dia nos remédios da pressão?", "Nunca. Minha mulher põe do lado do café.", N)],
"neide": [
 ("estomago", "p_feijao", "Desde quando escuras", "Desde quando?", "Desde quando as fezes estão pretas?", "Uns quatro dias. Achei que era do feijão.", B),
 ("estomago", "p_levanta", "Quando dá tontura", "Essa tontura...", "Quando dá essa tontura?", "Quando levanto. Hoje quase caí no ônibus.", B),
 ("onde", "p_casas", "Trabalho", "O serviço...", "Que serviço pega nessa coluna?", "Cinco casas por semana. Quem paga se eu paro?", B),
 ("outros", "p_perguntam", "O que contou na farmácia", "Contou na farmácia?", "Contou na farmácia que toma fluoxetina?", "Eles nem perguntam.", N)],
"fabio": [
 ("febre", "p_repente", "Como a febre começou", "Como começou?", "Como começou essa febre?", "De repente, no meio do serviço. Nunca tremi tanto.", B),
 ("febre", "p_vizinho", "Alguém mais com isso", "Mais alguém assim?", "Tem mais alguém assim em casa ou na rua?", "Meu vizinho. Disseram que era virose.", N),
 ("estomago", "p_agua", "Quanto bebe", "Está bebendo água?", "Está conseguindo beber água?", "Pouco. Enjoo só de ver.", B),
 ("tomou", "p_ajudou", "Efeito do remédio", "E ajudou?", "O diclofenaco ajudou?", "Um pouco. Por isso eu queria a receita.", N)],
"camila": [
 ("outros", "p_vitaminas", "Que vitaminas", "Que vitaminas?", "Que vitaminas são essas?", "Ácido fólico e ferro.", N),
 ("onde", "p_pe", "Trabalho em pé", "E no balcão?", "Fica muito tempo em pé?", "O dia inteiro. Balconista não senta.", N),
 ("gravida", "p_prenatal", "Pré-natal", "E o pré-natal?", "Já começou o pré-natal?", "Fui uma vez, noutro posto. Perdi o cartão.", B),
 ("gravida", "p_alarme", "Sinais de alarme na gestação", "Perdeu líquido?", "Perdeu líquido ou sangue? A barriga endurece?", "Não. A dor é só nas costas.", N),
 ("gravida", "p_sabem", "Quem já sabe", "Quem já sabe?", "Quem já sabe da gravidez?", "Minha irmã. No trabalho eu não contei.", B)],
"leandro": [
 ("tomou", "p_medo", "Medo de remédio", "Medo de quê?", "Medo de quê?", "De passar mal de novo.", B),
 ("outros", "p_bombinha", "Uso da bombinha", "Com que frequência?", "Quantas vezes usou a bombinha nesta semana?", "Umas quatro. É normal, não é?", N),
 ("onde", "p_noite", "Noite com dor", "E dormir?", "Conseguiu dormir com essa dor?", "Nada. Passei a noite programando.", N),
 ("asma", "p_anotado", "Se a reação está registrada", "Está anotado?", "Essa reação está anotada em algum lugar?", "Acho que não. Ninguém perguntou.", N)],
}
# A mesma pergunta para os seis de cada família, com a resposta de cada um. Pega a primeira frase da pessoa.
PRESSA = ("p_pressa", "Por que a pressa", "Por que rapidinho?", "Por que rapidinho? Tem alguém esperando?", {
 "rosa": ("Tenho ensaio às seis. Não perco por nada.", F), "ivone": ("Deixei a turma com a diretora. São trinta e cinco crianças.", N), "edson": ("É que... não tem muito o que falar.", B),
 "claudia": ("Troquei de horário com uma colega. Ela está me esperando.", N), "marcio": ("Sentado eu não aguento muito tempo.", B), "tais": ("Tenho reunião com investidor! Quer entrar também?", F)})
PORQUE = ("p_porque", "Por que diclofenaco", "Por que esse remédio?", "Por que diclofenaco?", {
 "renato": ("Um amigo do futebol toma. Diz que é tiro e queda.", N), "osvaldo": ("Foi o que me indicaram na farmácia. Tira a dor.", N), "neide": ("É o que estou tomando. Só queria parar de pagar.", N),
 "fabio": ("Era o que tinha em casa.", N), "camila": ("Minha irmã toma pra coluna.", N), "leandro": ("Um colega falou. Mas eu tenho medo de remédio.", B)})
REVELA = {"osvaldo": ["Diclofenaco"], "neide": ["Diclofenaco"]}
# cuidado combinado: (no botão, pergunta, resposta de quem cumpriu, de quem não cumpriu)
COMBINADOS = {
 "Exercício ou fisioterapia": ("E o exercício?", "E o exercício, saiu do papel?", "Três vezes na semana. Reclamando, mas fui.", "Comecei na segunda. Parei na quarta."),
 "Peso, sono e atividade física": ("E a caminhada?", "E a caminhada que combinamos?", "Ando no fim da tarde, quando não chove.", "Não deu. Chego em casa e só quero sentar."),
 "Combinar sinais para voltar antes": ("Os sinais de alerta", "Lembra em que caso devia voltar antes?", "Lembro. Anotei e pus na geladeira.", "Ih, o papel sumiu."),
 "Explicar a hipótese e o plano": ("Ficou dúvida?", "Ficou alguma dúvida do que conversamos?", "Não. Até expliquei lá em casa.", "Na hora entendi. Em casa, já não sabia explicar."),
 "Envolver alguém da família": ("E em casa?", "Conseguiu contar a alguém em casa?", "Contei. Agora tem gente me ajudando.", "Ainda não. Não achei a hora."),
 "Plano de segurança": ("O plano dos dias ruins", "E o plano que fizemos para os dias ruins?", "Está na carteira.", "Guardei numa gaveta. Não sei qual."),
 "Familiar guarda os remédios": ("Os remédios guardados", "Quem está com os remédios guardados?", "Está tudo com a minha família.", "Continuam comigo. Não falei com ninguém."),
 "Calor local e postura": ("O calor e a postura", "O calor e a postura ajudaram?", "A bolsa de água quente virou companheira.", "Fiz dois dias e esqueci."),
 "Repetir a pressão em outro dia": ("A pressão fora daqui", "Mediu a pressão em outro dia?", "Medi na farmácia. Anotei num papel e deixei em casa.", "Ih, passou. Não medi."),
 "Orientar sobre o álcool": ("E a bebida?", "E a bebida, mudou alguma coisa?", "Diminuí. Fez menos falta do que eu pensava.", "Continuou igual, para falar a verdade."),
 "Visita do agente de saúde": ("A visita em casa", "O agente de saúde passou em casa?", "Passou na terça. Tomou café e tudo.", "Ninguém apareceu ainda."),
 "Apoiar a parada do cigarro": ("E o cigarro?", "E o cigarro, como ficou?", "Três dias sem. Estou insuportável.", "Diminuí. Parar, ainda não."),
 "Examinar quem mora junto": ("Quem mora junto", "Quem mora com você veio ser examinado?", "Vieram todos. Um reclamou, mas veio.", "Dizem que vêm na semana que vem."),
 "Avisar e tratar as parcerias": ("As parcerias", "Conseguiu avisar as parcerias?", "Avisei todo mundo. Uma conversa pior que a outra.", "Escrevi a mensagem. Está no rascunho."),
 "Tratar a insônia sem remédio": ("Os combinados do sono", "E o que combinamos para o sono?", "Levanto na mesma hora, até no domingo. Que castigo.", "Fiquei na cama, esperando o sono. Ele não veio."),
 "Mudar a hora do remédio": ("A hora do remédio", "Conseguiu mudar a hora do remédio?", "Consegui. Agora vai junto com o café.", "Esqueci dois dias, e aí voltei ao que era."),
 "Combinar o prazo do tratamento": ("O prazo do remédio", "Lembra até quando combinamos o remédio?", "Lembro. Marquei no calendário.", "Não lembro mais. Me explica de novo?"),
}
# Quem não cumpriu, e o quê. O padrão é ter cumprido: há quem siga tudo e piore, porque a conduta não bastou, e quem melhore mesmo tendo falhado.
FALHOU = {("marlene", "parou"): "*", ("helena", "oitavo_dia"): "*", ("helena", "parou_cedo"): "*", ("rosa", "parou_sozinha"): "*", ("edson", "largou"): "*", ("edson", "igual"): "*",
 ("ivone", "reduziu_sem_plano"): ["Explicar a hipótese e o plano", "Combinar o prazo do tratamento"], ("lourdes", "sem_tratamento"): ["Peso, sono e atividade física", "Exercício ou fisioterapia"],
 ("marlene", "isrs_boa"): ["Peso, sono e atividade física"], ("valdir", "cpap"): ["Peso, sono e atividade física", "Orientar sobre o álcool"], ("osvaldo", "recuperou"): ["Exercício ou fisioterapia"],
 ("claudia", "respondeu"): ["Combinar o prazo do tratamento"], ("rosa", "manteve"): ["Combinar sinais para voltar antes"], ("renato", "bem"): ["Combinar sinais para voltar antes"], ("camila", "aliviou"): ["Exercício ou fisioterapia"]}
def por_familia(c, consulta, retorno, primeira, proprias): # as famílias novas trazem os próprios textos
    por(c, consulta=consulta, retorno=retorno, primeira=primeira, proprias=proprias)
def por(c, secoes_curta=("Subjetivo",), consulta=None, retorno=None, primeira=None, proprias=None):
    """Acrescenta ao caso as outras redações e as perguntas próprias."""
    fem = c["genero"] == "feminino" if "genero" in c else c["id"] != "valdir"
    def troca(t): return t.replace("{S}", "A senhora" if fem else "O senhor").replace("{s}", "a senhora" if fem else "o senhor").replace("{o}", "a" if fem else "o")
    curta = c.get("curta", False)
    def outras(q, tabela):
        if q["id"] in tabela: q["outras"] = [[a, troca(b or q["pergunta"])] for a, b in tabela[q["id"]]]
    onde = {}
    for tema, qs in c["perguntas"].items(): # a Marlene é lida do próprio arquivo, que já pode ter passado por aqui
        c["perguntas"][tema] = [q for q in qs if not q["id"].startswith("p_")]
    for tema, qs in c["perguntas"].items():
        for q in qs: outras(q, consulta or (CURTAS if curta else LONGAS)); onde[q["id"]] = (tema, q)
    for q in c["retorno"]["perguntas"]: outras(q, retorno or RETORNO)
    for v in c["retorno"]["versoes"]:
        if (c["id"], v["nome"]) in FALHOU: v["falhou"] = FALHOU[(c["id"], v["nome"])]
    for linha in (proprias if proprias is not None else PROPRIAS[c["id"]]):
        pai, id_, rotulo, curto, pergunta, resposta, cara = linha[:7] # o oitavo item, se houver, acrescenta campos (reacoes, jeitos)
        tema, q = onde[pai]
        c["perguntas"][tema].append(dict(id=id_, rotulo=rotulo, curto=curto, pergunta=pergunta, resposta=resposta, expressao=cara, secoes=q["secoes"], depende_de=pai, **(linha[7] if len(linha) > 7 else {})))
    if curta:
        id_, rotulo, curto, pergunta, r = primeira[:4] + ({c["id"]: primeira[4]},) if primeira else PRESSA if c["id"] in PRESSA[4] else PORQUE
        c["perguntas"]["Consulta"].insert(0, dict(id=id_, rotulo=rotulo, curto=curto, pergunta=pergunta, resposta=r[c["id"]][0], expressao=r[c["id"]][1], secoes=list(secoes_curta), **({"revela": REVELA[c["id"]]} if c["id"] in REVELA else {})))
    ids = [q["id"] for qs in c["perguntas"].values() for q in qs]; rot = [q["rotulo"] for qs in c["perguntas"].values() for q in qs]
    assert len(set(ids)) == len(ids) and len(set(rot)) == len(rot), (c["id"], [x for x in rot if rot.count(x) > 1])
def grava(pasta):
    import json
    cuidados = {k: dict(curto=a, pergunta=b, sim=s, nao=n) for k, (a, b, s, n) in COMBINADOS.items()}
    exames = dict(curto="E os exames?", pergunta="Conseguiu fazer o que eu pedi?", sim="Fiz. Disseram que o resultado vinha direto para cá.", nao="Ainda não me chamaram. Estou na fila.")
    json.dump(dict(cuidados=cuidados, exames=exames), open(pasta + "combinados.json",'w',encoding='utf-8',newline='\n'), ensure_ascii=False, indent=2)
if __name__ == "__main__":
    print({k: len(v) for k, v in PROPRIAS.items()})
