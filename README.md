# Simulando um ataque de Brute Force de senhas com Medusa e Kali Linux

**Autor:** Jonatas Faria dos Santos  
**Trilha:** DIO — Cibersegurança  
**Tema:** Brute Force com Medusa e Kali Linux

## 1. Apresentação

Neste projeto, estudo como funciona uma tentativa de descoberta de senhas por força bruta (*Brute Force*) e como a ferramenta Medusa pode ser utilizada em uma auditoria controlada. O laboratório considera o Kali Linux como estação de testes e o Metasploitable 2 como máquina de laboratório, utilizando o serviço SSH.

O objetivo é compreender o processo, interpretar as verificações e reconhecer medidas de proteção. Todos os testes descritos devem ser realizados somente em máquinas próprias, em rede virtual isolada e com autorização.

> **Aviso de segurança:** não execute os comandos contra endereços, serviços, contas ou redes de terceiros. Mantenha o Metasploitable em rede Host-only ou Internal Network, sem exposição à internet ou à rede de produção.

## 2. Objetivos

- Compreender o conceito de ataque de força bruta.
- Conhecer a ferramenta Medusa e seu módulo SSH.
- Preparar um laboratório com Kali Linux e Metasploitable 2.
- Verificar endereço IP, conectividade e disponibilidade do SSH.
- Utilizar uma wordlist pequena, composta somente por senhas fictícias.
- Observar como tentativas de autenticação podem ser identificadas e mitigadas.

## 3. Ferramentas e ambiente

| Ferramenta | Função no projeto |
|---|---|
| Kali Linux | Estação utilizada para as verificações e para executar a Medusa |
| Medusa | Ferramenta modular de auditoria de autenticação |
| Metasploitable 2 | Máquina virtual vulnerável destinada a laboratório |
| SSH | Serviço de autenticação remota utilizado no exercício |
| Nmap | Ferramenta de descoberta e verificação de serviços |
| Wordlist | Arquivo local com candidatos fictícios de senha |

### Topologia prevista

```text
+------------------------+       Rede virtual isolada       +-------------------------+
| Kali Linux             |  ------------------------------> | Metasploitable 2        |
| Medusa / Nmap / script |                                  | Serviço SSH (TCP/22)    |
| Origem do teste        |                                  | Alvo autorizado         |
+------------------------+                                  +-------------------------+
```

As duas máquinas devem estar conectadas à mesma rede virtual isolada. Os endereços IP devem ser consultados no momento do teste; não utilize IPs de exemplo como se fossem os endereços reais do seu ambiente.

## 4. Preparação do laboratório

1. Inicie as máquinas virtuais Kali Linux e Metasploitable 2.
2. Configure ambas em uma rede Host-only ou Internal Network.
3. Confirme que a máquina vulnerável não está exposta à internet.
4. Identifique o endereço IP de cada máquina.

No Kali Linux:

```bash
ip addr
```

No Metasploitable 2:

```bash
ifconfig
```

No Kali, confirme a conectividade com o IP real da máquina Metasploitable:

```bash
ping -c 4 IP_DA_METASPLOITABLE
```

O ping verifica conectividade ICMP. Uma resposta positiva não comprova, sozinha, que o serviço SSH esteja ativo.

## 5. Verificação da Medusa

Verifique se a ferramenta está disponível:

```bash
medusa -h
```

Se não estiver instalada no Kali, a instalação pelo repositório da distribuição pode ser feita com:

```bash
sudo apt update
sudo apt install medusa -y
```

A Medusa é modular. Consulte os módulos disponíveis na instalação:

```bash
medusa -d
```

Confirme que o módulo SSH está disponível antes de realizar o exercício.

## 6. Verificação do serviço SSH

No Metasploitable 2, consulte o serviço:

```bash
sudo service ssh status
```

O Metasploitable 2 é uma distribuição antiga e pode não possuir o comando `systemctl`. Por isso, a consulta com `service` é apropriada nesse ambiente.

Se o serviço estiver parado, inicie-o somente dentro do laboratório:

```bash
sudo service ssh start
```

No Kali, identifique o serviço na porta 22 com o Nmap:

```bash
nmap -sV -p 22 IP_DA_METASPLOITABLE
```

Como verificação complementar, também é possível testar a conexão TCP com:

```bash
nc -vz -w 3 IP_DA_METASPLOITABLE 22
```

Uma porta indicada como `open` pelo Nmap ou uma conexão bem-sucedida pelo `nc` indica que o SSH está acessível a partir do Kali. Se `nc` não estiver disponível, instale `netcat-openbsd` pelo repositório do Kali.

## 7. Configuração do projeto

O arquivo `config/laboratorio.conf.example` é um modelo. Para utilizá-lo, faça uma cópia com o nome `laboratorio.conf` dentro da mesma pasta:

```bash
cp config/laboratorio.conf.example config/laboratorio.conf
```

Edite a cópia e informe o IP real da máquina de laboratório. O arquivo local `laboratorio.conf` está no `.gitignore` e não deve ser publicado.

Modelo de preenchimento:

```bash
TARGET_IP="IP_REAL_DA_METASPLOITABLE"
SSH_PORT="22"
TEST_USER="usuario_lab"
WORDLIST_PATH="wordlist/senhas-lab.txt"
NETWORK_MODE="Host-only"
```

Não coloque senhas reais, tokens, chaves privadas ou credenciais pessoais nesse arquivo.

## 8. Wordlist de laboratório

O repositório contém `wordlist/README.md`, com orientações para criar localmente o arquivo `wordlist/senhas-lab.txt`. Esse arquivo não é versionado: está listado no `.gitignore` para evitar a publicação acidental de listas de credenciais.

Crie nele apenas candidatos totalmente fictícios, destinados a uma conta descartável do laboratório. Não utilize senhas reais ou reutilizadas. Para que o exercício tenha um resultado conhecido, configure a conta de teste `usuario_lab` com uma senha fictícia que você mesmo incluiu no arquivo.

Se a conta ainda não existir e você tiver autorização administrativa no Metasploitable, poderá criá-la com:

```bash
sudo adduser usuario_lab
```

Defina a senha de teste de forma interativa. Se a conta já existir, não a recrie.

## 9. Execução controlada com Medusa

Somente depois de confirmar que o alvo é a sua máquina Metasploitable, que a rede está isolada, que o SSH está disponível e que a conta é descartável, execute no Kali:

```bash
medusa -h IP_DA_METASPLOITABLE -u usuario_lab -P wordlist/senhas-lab.txt -M ssh -t 1 -f
```

Substitua `IP_DA_METASPLOITABLE` pelo endereço real da máquina Metasploitable.

### Significado dos parâmetros

| Parâmetro | Significado |
|---|---|
| `-h` | Define um único host de laboratório |
| `-u` | Define um único usuário de teste |
| `-P` | Informa o arquivo local de senhas fictícias |
| `-M ssh` | Seleciona o módulo SSH |
| `-t 1` | Limita a execução a uma tarefa simultânea por host |
| `-f` | Interrompe as tentativas no host após encontrar uma credencial válida |

O resultado depende da configuração real do serviço, da conta e da wordlist. Este repositório não declara que uma senha foi encontrada sem que a execução tenha sido realizada e verificada.

## 10. Script auxiliar

O arquivo `scripts/verificar-ssh.sh` verifica a conectividade e a porta SSH. Ele não realiza tentativas de senha.

Depois de copiar e preencher `config/laboratorio.conf`, execute a partir da raiz do repositório:

```bash
chmod +x scripts/verificar-ssh.sh
./scripts/verificar-ssh.sh
```

Também é possível informar o IP diretamente:

```bash
./scripts/verificar-ssh.sh IP_DA_METASPLOITABLE
```

## 11. Observações da preparação

Na preparação deste laboratório, foi observado no terminal do Metasploitable um teste `ping -c4 10.0.2.15` com quatro pacotes transmitidos, quatro recebidos e nenhuma perda. Esse resultado comprova resposta ICMP daquele endereço naquele momento, mas não identifica sozinho qual máquina utiliza o endereço nem confirma a disponibilidade do SSH.

Também foi tentado `sudo systemctl status ssh`, que retornou `systemctl: command not found`. Como o Metasploitable 2 é antigo, a verificação indicada para esse ambiente é `sudo service ssh status`.

## 12. Medidas de prevenção

- Utilizar senhas longas, únicas e difíceis de adivinhar.
- Preferir autenticação SSH por chave pública.
- Desabilitar autenticação por senha quando isso for possível e adequado.
- Restringir o acesso SSH por firewall e por rede.
- Monitorar os registros de autenticação.
- Configurar limites de tentativas e bloqueios adequados.
- Manter sistemas e serviços atualizados.
- Utilizar autenticação multifator quando disponível.

## 13. Conclusão

Com este projeto, pude compreender melhor como funciona uma tentativa de Brute Force e conhecer a utilização da Medusa em uma auditoria de autenticação. Durante a preparação, entendi a importância de configurar as máquinas em uma rede isolada, confirmar os endereços IP e verificar se o serviço SSH está disponível antes de iniciar qualquer teste.

Também aprendi que uma resposta positiva ao ping não significa necessariamente que uma porta ou serviço esteja acessível. A mensagem sobre a ausência do `systemctl` me ajudou a perceber que versões antigas do Linux podem utilizar comandos diferentes para administrar serviços.

Concluo que ferramentas de segurança precisam ser utilizadas com conhecimento e responsabilidade. Senhas fortes e únicas, autenticação por chave, restrição de acesso e monitoramento são medidas importantes para dificultar tentativas indevidas de autenticação.

## 14. Documentações e referências

- **Kali Linux — documentação oficial:** https://www.kali.org/docs/
- **DVWA — Damn Vulnerable Web Application:** https://github.com/digininja/DVWA
- **Medusa — repositório e documentação do projeto:** https://github.com/jmk-foofus/medusa
- **Medusa — documentação de uso:** https://jmk-foofus.github.io/medusa/medusa.html
- **Nmap — manual oficial:** https://nmap.org/book/man.html

O DVWA é uma aplicação web deliberadamente vulnerável para estudo de segurança de aplicações. Ele aparece como material de referência indicado no desafio; o cenário prático documentado neste repositório utiliza o SSH da máquina Metasploitable.

## 15. Estrutura do repositório

A estrutura publicada no GitHub é:

```text
Projeto-medusa-DIO/
├── README.md
├── .gitignore
├── Slide-Brute-Force-Medusa-Kali.pptx
├── scripts/
│   └── verificar-ssh.sh
├── config/
│   └── laboratorio.conf.example
└── wordlist/
    └── README.md
```

O arquivo local `config/laboratorio.conf` e a wordlist `wordlist/senhas-lab.txt` são criados pelo usuário para o laboratório e permanecem fora do GitHub por segurança. O slide apresenta o resumo visual do objetivo, ambiente, fluxo do laboratório, comando demonstrativo e medidas de proteção.
