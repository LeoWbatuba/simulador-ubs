# As quatro urgências da sala de espera, em dados/urgencias.json: quem é cada pessoa, o que se vê em cada olhar, o que a técnica diz na porta e o que a devolutiva comenta.
# Os números (pressão, pulso, saturação, glicemia) não estão aqui: saem do corpo que responde, em scripts/urgencia.gd. Aqui estão as palavras.
# Cada olhar é uma lista [limiar, texto]: vale o último texto cujo limiar é menor ou igual à gravidade do momento, de 0 (bem) a 1 (muito mal).
# As fontes e o que foi inventado estão em docs/casos/urgencias.md.
import json, os
D = os.path.join(os.path.dirname(__file__), '..', 'dados') + os.sep

def g(*pares):  # [limiar, texto] do pior para o melhor, escrito aqui na ordem em que se lê
    return [[p[0], p[1]] for p in sorted(pares, key=lambda p: p[0])]

# ---------------------------------------------------------------- o que a técnica diz na porta
# As duas frases de cada par são quase iguais: o que separa os casos é o exame, não o aviso.
PORTA = {
    'injecao': 'Vem aqui depressa. Quem tomou a injeção agora pouco está passando mal, %s e com muito suor.',
    'fila': 'Vem aqui depressa. Tem %s na fila da coleta falando enrolado. Estão dizendo que bebeu.',
}
# A pergunta rápida: uma só, e a resposta vem em segundos. Custa tempo, e a equipe começa sem você.
PERGUNTAS = {
    'injecao': [
        ['Está conseguindo respirar?', 'Está puxando o ar com força e falando aos pedaços.', 'Está respirando normal, só muito pálida.'],
        ['Está acordado?', 'Está, e falando com a gente.', 'Está, mas quase apagando.'],
        ['Faz quanto tempo da injeção?', 'Uns dez minutos.', 'Foi agora, não deu nem três minutos.'],
    ],
    'fila': [
        ['Está acordado?', 'Está, mas não sabe onde está.', 'Está acordada e olhando para a gente.'],
        ['Mexe os dois lados do corpo?', 'Mexe tudo, só está trêmulo.', 'O braço direito não levanta.'],
        ['Desde quando está assim?', 'Chegou meio estranho e foi piorando na fila.', 'Foi de uma vez, faz uns vinte minutos.'],
    ],
}
# O que você diz a quem ficou na sala, antes de sair
SAIDA = [
    ['Explicar que vou atender uma urgência e pedir que alguém fique aqui', 2, 'Você explicou, chamou alguém da recepção para ficar junto e disse que volta.'],
    ['Dizer que já volto', 1, 'Você disse que já volta, e saiu.'],
    ['Sair sem dizer nada', -2, 'Você saiu sem dizer nada. A porta ficou aberta e a pessoa continuou falando sozinha.'],
]

OLHARES = [  # a ordem em que aparecem na aba Olhar
    ['pele', 'Olhar a pele e a boca', 8],
    ['respiracao', 'Ver como respira', 10],
    ['ausculta', 'Auscultar o peito', 20],
    ['pulso', 'Sentir o pulso', 12],
    ['oximetro', 'Oxímetro no dedo', 15],
    ['pressao', 'Medir a pressão', 30],
    ['glicemia', 'Glicemia na fita', 35],
    ['neuro', 'Rosto, fala e força', 25],
    ['historia', 'O que aconteceu', 20],
]
# ---------------------------------------------------------------- as quatro pessoas
P = {}
P['paulo'] = dict(
    nome='Paulo Nogueira', idade=31, quem='31 anos, borracheiro', arte='paulo', tipo='anafilaxia', par='injecao',
    porta='tonto', escolha=0,  # qual resposta das PERGUNTAS do par é a dele
    onde='sentado na cadeira do corredor, logo depois da sala de vacina',
    olhares=dict(
        pele=g((0, 'As placas sumiram. Sobrou a marca vermelha onde elas estavam, e o lábio voltou ao tamanho de sempre.'),
               (.25, 'As placas estão mais pálidas e menores. O lábio ainda está grosso, mas já se mexe.'),
               (.45, 'Placas vermelhas, altas e quentes, no peito e nos dois braços. O lábio de baixo está inchado. Ele se coça sem parar.'),
               (.7, 'As placas subiram para o pescoço e o rosto. O lábio e a pálpebra estão inchados. A pele em volta está arroxeada.')),
        respiracao=g((0, 'A voz voltou ao normal e ele respira sem esforço.'),
                     (.25, 'A voz ainda está um pouco presa, mas ele fala frases inteiras.'),
                     (.45, 'A voz saiu rouca e ele fala em pedaços, parando para puxar o ar. Respira depressa.'),
                     (.7, 'Cada vez que ele puxa o ar sai um ruído fino da garganta. Fala uma palavra por vez.')),
        ausculta=g((0, 'Murmúrio limpo nos dois lados.'),
                   (.25, 'Ainda há um chiado fino na base dos dois pulmões, no fim da expiração.'),
                   (.45, 'Chiado fino nos dois lados, por toda a expiração. O ar entra pouco nas bases.')),
        pulso=g((0, 'Cheio e regular.'), (.3, 'Rápido e regular, enchendo bem.'), (.5, 'Rápido e fino, difícil de achar no punho.')),
        neuro=g((0, 'Boca simétrica, força igual nos dois braços. Sabe onde está e o que aconteceu.'),
                (.7, 'Boca simétrica e força igual, mas ele está aflito e repete as mesmas palavras.')),
        historia=g((0, 'Tomou penicilina benzatina aqui mesmo, faz uns dez minutos, com receita do pronto atendimento por causa de uma dor de garganta. Diz que nunca tomou injeção antes.')),
    ),
    nota='A pele, a respiração e o pulso rápido apareceram juntos, minutos depois de uma injeção.',
)
P['bruna'] = dict(
    nome='Bruna Teixeira', idade=19, quem='19 anos, estudante', arte='bruna', tipo='vasovagal', par='injecao',
    porta='tonta', escolha=1,
    onde='sentada na cadeira do corredor, com a mão ainda no braço',
    olhares=dict(
        pele=g((0, 'A cor voltou ao rosto e o suor secou.'),
               (.2, 'Ainda pálida, mas o suor diminuiu.'),
               (.45, 'Pálida, quase cinza, com suor frio na testa e no lábio. Nenhuma placa, nenhum inchaço.')),
        respiracao=g((0, 'Respira tranquila e fala normalmente.'),
                     (.45, 'Respira devagar, sem esforço nenhum. A voz sai fraca, mas as frases são inteiras.')),
        ausculta=g((0, 'Murmúrio limpo nos dois lados, sem chiado nenhum.')),
        pulso=g((0, 'Cheio e regular.'), (.3, 'Lento e cheio, batendo forte no punho.')),
        neuro=g((0, 'Boca simétrica, força igual. Responde tudo, só está envergonhada.'),
                (.45, 'Boca simétrica e força igual. Responde devagar e diz que a vista escureceu.')),
        historia=g((0, 'Tomou a injeção faz uns três minutos e já foi levantando. Diz que tem medo de agulha e que isso já aconteceu uma vez, no dentista. Não tem alergia conhecida.')),
    ),
    nota='Pele pálida sem placa nenhuma, respiração calma e pulso lento. Melhorou deitada, em minutos.',
)
P['antenor'] = dict(
    nome='Antenor Prado', idade=76, quem='76 anos, aposentado', arte='antenor', tipo='hipoglicemia', par='fila',
    porta='um senhor', escolha=0,
    onde='na cadeira da fila da coleta, segurando o papel do exame',
    olhares=dict(
        pele=g((0, 'Pele seca e morna, cor normal.'),
               (.3, 'Ainda um pouco suado, mas as mãos pararam de tremer.'),
               (.5, 'Suado e frio, a camisa grudada nas costas. As mãos tremem.')),
        respiracao=g((0, 'Respira sem esforço.'), (.5, 'Respira depressa, sem esforço e sem ruído.')),
        ausculta=g((0, 'Murmúrio limpo. Coração rápido e regular.')),
        pulso=g((0, 'Cheio e regular.'), (.4, 'Rápido e cheio, regular.')),
        neuro=g((0, 'Boca simétrica, força igual nos dois lados. Sabe o nome, onde está e que dia é hoje.'),
                (.4, 'Boca simétrica e força igual nos dois lados. Sabe o nome e não sabe onde está. A fala sai arrastada.'),
                (.75, 'Não responde ao chamado. Mexe os quatro membros quando você aperta a mão. Não engole.')),
        historia=g((0, 'Tem diabetes e toma glibenclamida de manhã e à noite. Tomou o comprimido do café, não comeu nada por causa do jejum do exame, e está esperando desde as sete. Não bebe.')),
    ),
    nota='Confusão nova em quem toma remédio para diabetes e veio em jejum. A fita conta o resto.',
)
P['celeste'] = dict(
    nome='Celeste Amorim', idade=72, quem='72 anos, aposentada', arte='celeste', tipo='avc', par='fila',
    porta='uma senhora', escolha=1,
    onde='na cadeira da fila da coleta, com a filha ao lado',
    olhares=dict(
        pele=g((0, 'Pele seca e morna, cor normal. Nenhum suor.')),
        respiracao=g((0, 'Respira sem esforço e sem ruído.')),
        ausculta=g((0, 'Murmúrio limpo. O coração bate sem compasso nenhum.')),
        pulso=g((0, 'Irregular, sem nenhum padrão: ora rápido, ora uma pausa.')),
        neuro=g((0, 'A boca puxa para a esquerda. Quando ela levanta os dois braços, o direito cai sozinho. A fala sai arrastada e ela troca as palavras. Entende o que você pergunta.')),
        historia=g((0, 'A filha diz que estavam conversando na fila quando ela parou de falar direito, de uma vez. Faz uns vinte minutos, e eram oito e dez quando ela estava bem. Toma remédio para pressão e o médico já falou em arritmia.')),
    ),
    nota='Rosto torto, braço que cai e fala trocada, com a fita normal. O relógio começou às oito e dez.',
)
# ---------------------------------------------------------------- o que se faz
# cada ação: [chave, rótulo, segundos de mão ocupada, quem pode fazer, aba, o que se vê enquanto acontece]
#   quem: "voce", "tecnica" ou "qualquer". As mãos da técnica trabalham ao mesmo tempo que as suas.
ACOES = [
    ['deitar', 'Deitar na maca', 25, 'qualquer', 'corpo', 'deita a pessoa na maca'],
    ['pernas', 'Erguer as pernas', 15, 'qualquer', 'corpo', 'ergue as pernas no apoio'],
    ['sentar', 'Sentar, costas apoiadas', 20, 'qualquer', 'corpo', 'senta a pessoa com as costas apoiadas'],
    ['lado', 'Virar de lado', 20, 'qualquer', 'corpo', 'vira a pessoa de lado'],
    ['oxigenio', 'Oxigênio na máscara', 35, 'qualquer', 'corpo', 'abre o cilindro e ajusta a máscara'],
    ['acesso', 'Pegar uma veia', 70, 'qualquer', 'veia', 'procura uma veia no dorso da mão'],
    ['soro', 'Soro na veia, aberto', 25, 'qualquer', 'veia', 'pendura o soro e abre o gotejamento'],
    ['adrenalina', 'Adrenalina', 40, 'voce', 'remedio', 'aspira a ampola de adrenalina'],
    ['salbutamol', 'Salbutamol e espaçador', 45, 'qualquer', 'remedio', 'monta o espaçador'],
    ['prometazina', 'Prometazina no músculo', 40, 'qualquer', 'remedio', 'prepara a prometazina'],
    ['hidrocortisona', 'Hidrocortisona na veia', 40, 'qualquer', 'remedio', 'prepara a hidrocortisona'],
    ['glicose', 'Glicose a 50% na veia', 35, 'voce', 'remedio', 'quebra as ampolas de glicose'],
    ['acucar15', 'Água com açúcar, 15 g', 50, 'qualquer', 'boca', 'mistura o açúcar na água'],
    ['acucar30', 'Água com açúcar, 30 g', 50, 'qualquer', 'boca', 'mistura o açúcar na água'],
    ['pao', 'Pão com manteiga e café', 70, 'qualquer', 'boca', 'vai buscar o pão e o café'],
    ['aas', 'AAS 300 mg mastigado', 35, 'qualquer', 'boca', 'busca o comprimido'],
    ['captopril', 'Captopril sublingual', 35, 'qualquer', 'boca', 'busca o comprimido'],
    ['samu', 'Ligar para o SAMU', 60, 'qualquer', 'rede', 'está ao telefone com a central'],
    ['esperar1', 'Esperar 1 minuto', 60, 'ninguem', 'tempo', 'espera'],
    ['esperar5', 'Esperar 5 minutos', 300, 'ninguem', 'tempo', 'espera'],
]
ABAS = {'corpo': 'Posição e ar', 'veia': 'Veia', 'remedio': 'Remédios', 'boca': 'Pela boca', 'rede': 'Rede', 'tempo': 'Esperar'}
# a seringa da adrenalina: via e dose são escolhidas antes de aplicar
VIAS = [['Músculo da coxa', 'im'], ['Debaixo da pele do braço', 'sc'], ['Na veia', 'ev']]
# o que o SAMU pergunta, e as suspeitas que você pode dar
SUSPEITAS = [['Reação alérgica grave', 'anafilaxia'], ['Desmaio', 'vasovagal'], ['Açúcar baixo', 'hipoglicemia'],
             ['Suspeita de derrame', 'avc'], ['Dor no peito', 'infarto'], ['Crise de asma', 'asma']]
SAMU_FALA = {
    'abre': 'SAMU, bom dia. Me diz o que está acontecendo aí.',
    'glicemia': 'Vocês mediram a glicemia dele? Antes de mandar a equipe, eu preciso desse número.',
    'hora': 'Que horas ela foi vista bem pela última vez? Sem isso eu não consigo acionar a sala de AVC.',
    'segue': 'Equipe saindo daqui. Mantenham o que já estão fazendo e deixem a maca perto da porta.',
    'espera': 'Vou deixar registrado. Se piorar, liguem de novo.',
}
# ---------------------------------------------------------------- a devolutiva
# Cada item: a condição, o que se diz quando ela vale e quando não vale. O peso vira a nota da urgência.
# Peso positivo: a condição é o acerto, e vale pontos. Peso negativo: a condição é o erro puro, que só desconta quando acontece.
def it(chave, se, sim, nao, peso=2, so=None):
    x = dict(k=chave, se=se, sim=sim, nao=nao, p=peso)
    if so: x['so'] = so
    return x
AVALIACAO = {
 'anafilaxia': [
  it('adrenalina', dict(fez='adrenalina', via='im', dose=.3, ate=180),
     'Adrenalina no músculo da coxa, no começo. É o único remédio que age nos três lugares ao mesmo tempo: fecha o vaso que está vazando, desincha a garganta e abre o brônquio.',
     'A adrenalina no músculo não saiu, ou saiu tarde. Nenhum outro remédio faz o que ela faz, e cada minuto de atraso cobra depois.', 4),
  it('dose', dict(fez='adrenalina', dose=.3, dose_max=.5),
     'A dose ficou na faixa de adulto, entre 0,3 e 0,5 mg.',
     'A dose de adulto é 0,5 mg, que é meio mililitro da ampola de 1 mg/mL. Menos que isso não segura a reação; mais, só aumenta o susto no coração.', 2),
  it('via', dict(fez='adrenalina', via='im'),
     'A via foi o músculo da coxa, que é onde a adrenalina sobe mais rápido e com menos risco.',
     'Debaixo da pele a adrenalina demora e sobe pouco, ainda mais com o vaso fechado. Na veia, direto, ela provoca arritmia: ali é a coxa.', 3),
  it('deitou', dict(fez_um=['deitar', 'pernas']),
     'Você deitou a pessoa. De pé, o sangue que já está escasso desce e o coração bate vazio.',
     'Ninguém deitou a pessoa. O sangue que falta desce para as pernas e o coração passa a bater vazio.', 2),
  it('samu', dict(fez='samu', ate=420),
     'O SAMU foi acionado enquanto o resto acontecia. A UBS começa, o hospital termina.',
     'Ninguém ligou para o SAMU. Quem recebeu adrenalina vai para o hospital, mesmo que melhore.', 3),
  it('soro', dict(fez='soro'),
     'Soro na veia, porque a pressão estava baixa pelo plasma que escapou do vaso.',
     'Faltou o soro. A pressão caiu porque o líquido vazou para fora do vaso, e isso se repõe com volume.', 1),
  it('so_antialergico', dict(nao_fez='adrenalina', fez_um=['prometazina', 'hidrocortisona']),
     'Você deu anti-histamínico ou corticoide sem a adrenalina. Eles tiram a coceira e dão a impressão de melhora, enquanto a garganta continua fechando.', '', -3),
  it('hospital', dict(destino='hospital'),
     'A pessoa foi para o hospital. A reação pode voltar horas depois, e aqui ninguém observa por tanto tempo.',
     'Você liberou quem teve anafilaxia. Em parte dos casos a reação volta horas depois, longe de qualquer ajuda.', 3),
 ],
 'vasovagal': [
  it('deitou', dict(fez_um=['deitar', 'pernas'], ate=180),
     'Deitar com as pernas para cima resolveu. O sangue voltou à cabeça e a pressão subiu sozinha.',
     'Faltou a única coisa que esse caso pede: deitar, com as pernas para cima.', 3),
  it('olhou_pele', dict(viu='pele'),
     'Você olhou a pele. A ausência de placa e de inchaço é o que separa este caso do outro.',
     'Você não olhou a pele. É ela que separa um desmaio comum de uma reação alérgica grave.', 2),
  it('adrenalina', dict(nao_fez='adrenalina'),
     'Você não usou adrenalina, e não era caso dela.',
     'Adrenalina num desmaio comum não ajuda e deixa a pessoa taquicárdica e tremendo. O pulso lento e a pele sem placa já diziam o que era.', 2),
  it('samu', dict(nao_fez='samu'),
     'Não foi preciso chamar o SAMU, e você não chamou.',
     'O SAMU foi acionado sem necessidade. A ambulância que vem aqui deixa de ir a outro lugar.', 1),
  it('destino', dict(destino_um=['observar', 'liberar']),
     'Você observou e liberou. É o fim certo para um desmaio que já passou.',
     'Mandar ao hospital um desmaio que já passou ocupa uma vaga e assusta sem motivo.', 1),
 ],
 'hipoglicemia': [
  it('mediu', dict(viu='glicemia', ate=180),
     'Você furou o dedo cedo. Confusão nova sem glicemia medida é como julgar sem olhar.',
     'A glicemia não foi medida, ou foi tarde. Toda confusão nova pede a fita antes de qualquer hipótese, porque o açúcar baixo imita derrame e bebedeira.', 4),
  it('acucar', dict(fez_um=['acucar15', 'acucar30', 'glicose'], ate=300),
     'O açúcar foi dado logo. Enquanto o cérebro está sem glicose, cada minuto conta.',
     'Faltou dar açúcar. Sem glicose, o cérebro vai do confuso ao inconsciente.', 4),
  it('pela_boca', dict(fez_um=['acucar15', 'acucar30', 'pao'], engole=True),
     'Ele engolia, e o açúcar foi pela boca. Não precisa de veia quem consegue beber.',
     '', 1),
  it('engasgo', dict(fez_um=['acucar15', 'acucar30', 'pao'], engole=False),
     'Você ofereceu algo pela boca a quem não engolia. O líquido vai para o pulmão. Nesse ponto, é glicose na veia.', '', -4),
  it('remediu', dict(viu_duas='glicemia'),
     'Você mediu de novo depois de tratar. A primeira dose nem sempre basta.',
     'Faltou medir de novo depois do açúcar. Quinze minutos depois é que se sabe se a dose bastou.', 2),
  it('hospital', dict(destino='hospital'),
     'Você não liberou. A glibenclamida dura o dia inteiro e o açúcar que você deu dura minutos, então a hipoglicemia volta.',
     'Liberar é o erro mais comum aqui. O comprimido continua trabalhando por horas, e ninguém observa isso numa UBS.', 4),
 ],
 'avc': [
  it('neuro', dict(viu='neuro', ate=180),
     'Você olhou o rosto, a fala e a força. É o exame que muda o destino dela.',
     'Faltou olhar o rosto, a fala e a força dos braços, que é o que separa um derrame de um açúcar baixo.', 3),
  it('glicemia', dict(viu='glicemia', ate=240),
     'A glicemia foi medida e estava normal, o que afasta a causa que imita derrame.',
     'A glicemia não foi medida. Açúcar baixo faz o mesmo quadro e tem tratamento na hora, então a fita vem antes.', 3),
  it('samu', dict(fez='samu', ate=420, suspeita='avc'),
     'SAMU acionado cedo e com a suspeita certa. O que decide o tratamento dela é o relógio.',
     'O SAMU precisava sair daqui nos primeiros minutos, com a suspeita de derrame dita em voz alta. O tratamento que dissolve o coágulo tem hora para acabar.', 4),
  it('hora', dict(viu='historia'),
     'Você perguntou a que horas ela foi vista bem. É esse horário, e não o da chegada, que conta.',
     'Ninguém perguntou a que horas ela estava bem pela última vez. Sem esse horário, o hospital não consegue indicar o tratamento.', 3),
  it('boca', dict(nao_fez_nenhum=['acucar15', 'acucar30', 'pao', 'aas', 'captopril']),
     'Nada foi dado pela boca. Quem fala arrastado engole mal, e o que desce vai para o pulmão.',
     'Você deu algo pela boca. Com a fala arrastada, a deglutição também falha, e o que entra vai para o pulmão.', 3),
  it('pressao', dict(nao_fez='captopril'),
     'Você não baixou a pressão. A pressão alta ali é o corpo empurrando sangue para a área ameaçada.',
     'Baixar a pressão no derrame tira o sangue da área que ainda pode ser salva. Só se mexe nela acima de 220.', 3),
  it('hospital', dict(destino='hospital'),
     'Ela foi para o hospital.',
     'Derrame não se observa na UBS. Tudo o que muda o resultado dela está no hospital, e tem hora.', 4),
 ],
}
# o que se vê no fim, por caso e por nota
FIM = {
 'anafilaxia': [[.7, 'Cinco minutos depois da adrenalina, a pressão subiu, o chiado sumiu e a voz voltou. Ele sai daqui na maca do SAMU, acordado, reclamando que vai perder o dia de trabalho.'],
                [.35, 'Ele melhorou, mas devagar, e o chiado voltou antes da ambulância chegar. No hospital ficou em observação por um dia.'],
                [0, 'A pressão continuou caindo e o ar foi ficando preso. A equipe do SAMU aplicou a adrenalina na porta. Ele passou a noite no hospital e saiu bem, dois dias depois.']],
 'vasovagal': [[.7, 'Dois minutos deitada com as pernas para cima e a cor voltou. Ela sentou, bebeu água e foi embora andando.'],
               [.35, 'Ela melhorou sozinha, como ia melhorar de qualquer jeito. O que sobrou foi o susto e a manhã atrasada.'],
               [0, 'Ela acabou melhorando, mas levou agulhada, remédio e ambulância para um desmaio comum.']],
 'hipoglicemia': [[.7, 'Quinze minutos depois do açúcar, 104 mg/dL, e ele quis saber que horas eram. Foi para o hospital de ambulância, porque o comprimido ainda estava agindo.'],
                  [.35, 'Ele melhorou com o açúcar, mas ninguém mediu de novo. Em casa, à tarde, a filha o encontrou suando outra vez.'],
                  [0, 'Ele parou de responder na cadeira. Foi preciso pegar veia e mandar glicose. Acordou no hospital.']],
 'avc': [[.7, 'A ambulância chegou em quinze minutos com o horário certo anotado. Ela chegou ao hospital dentro do tempo e recebeu o remédio que dissolve o coágulo.'],
         [.35, 'A ambulância chegou, mas ninguém sabia dizer a que horas ela estava bem. O hospital não pôde indicar o tratamento que dissolve o coágulo.'],
         [0, 'O tempo passou aqui dentro. Quando ela chegou ao hospital, a janela do tratamento tinha fechado, e o braço direito não voltou.']],
}
NOTAS = {  # o que o jogo diz sobre si mesmo no fim da urgência
 'anafilaxia': 'Ninguém morre em nenhum caminho deste jogo. Na vida, a anafilaxia mata, e o que decide é a adrenalina no músculo, cedo.',
 'vasovagal': 'Pressão baixa depois de uma injeção não diz qual dos dois é. A pele, a respiração e o pulso dizem. Na dúvida de verdade, trata-se como anafilaxia, porque atrasar a adrenalina custa mais caro.',
 'hipoglicemia': 'A urgência termina quando a causa muda. A consulta de volta dele é outra história.',
 'avc': 'O que você faz aqui não trata o derrame. Você só ganha ou perde o tempo de quem vai tratar.',
}

def escrever():
    os.makedirs(D, exist_ok=True)
    json.dump(dict(pessoas=P, porta=PORTA, perguntas=PERGUNTAS, saida=SAIDA, olhares=OLHARES, acoes=ACOES, abas=ABAS,
                   vias=VIAS, suspeitas=SUSPEITAS, samu=SAMU_FALA, avaliacao=AVALIACAO, fim=FIM, notas=NOTAS),
              open(D + 'urgencias.json', 'w', encoding='utf-8', newline='\n'), ensure_ascii=False, indent=2)

if __name__ == '__main__':
    escrever()
    print('urgencias.json: %d pessoas, %d ações' % (len(P), len(ACOES)))
