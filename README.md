# SSH Key Tester

Script Bash para descobrir qual chave privada de uma pasta consegue autenticar em um servidor SSH. Ele testa os arquivos um a um e encerra assim que encontra uma chave valida.

> Use somente em servidores e com chaves que voce tem autorizacao para acessar.

## O que o script faz

- percorre apenas os arquivos da pasta informada, sem entrar em subpastas;
- tenta autenticar sem solicitar senha ou interacao no terminal;
- usa cada identidade isoladamente, evitando chaves carregadas no `ssh-agent`;
- apenas executa o comando remoto `true` e encerra a conexao;
- informa o caminho da primeira chave que funcionar.

O script nao envia a chave para nenhum servico adicional. O cliente SSH local utiliza a chave diretamente para autenticar no servidor informado.

## Requisitos

- Bash 4 ou superior;
- cliente OpenSSH (`ssh`);
- acesso de rede ao servidor, diretamente ou por VPN;
- permissao de leitura nos arquivos de chave.

No macOS e Linux, Bash e OpenSSH normalmente ja estao disponiveis. No Windows, use WSL ou Git Bash.

## Instalacao

Clone o repositorio e torne o arquivo executavel:

```bash
git clone https://github.com/lisanogueira/ssh-key-tester.git
cd ssh-key-tester
chmod +x test-ssh-keys.sh
```

## Uso

```bash
./test-ssh-keys.sh \
  --host 192.0.2.10 \
  --user ec2-user \
  --key-dir "$HOME/KEYS_AWS"
```

Tambem e possivel definir a porta e o tempo limite:

```bash
./test-ssh-keys.sh \
  -h servidor.exemplo.com \
  -u ubuntu \
  -d "$HOME/.ssh/chaves" \
  -p 2222 \
  -t 10
```

Para ver todas as opcoes:

```bash
./test-ssh-keys.sh --help
```

## Verificacao da identidade do servidor

Por seguranca, o comportamento padrao preserva `StrictHostKeyChecking=yes`. Isso significa que o servidor precisa constar no arquivo `~/.ssh/known_hosts`, e uma mudanca inesperada da identidade sera recusada.

Na primeira conexao com um servidor confiavel, voce pode aceitar apenas uma chave de host ainda desconhecida:

```bash
./test-ssh-keys.sh -h HOST -u USUARIO -d PASTA --accept-new
```

Antes de aceitar, confirme a impressao digital da chave do servidor com o administrador. O script deliberadamente nao usa `StrictHostKeyChecking=no`, pois essa opcao pode esconder uma conexao com o servidor errado.

## Codigos de saida

| Codigo | Significado |
|---:|---|
| `0` | Uma chave funcionou |
| `1` | Nenhuma chave funcionou ou ocorreu um problema de ambiente |
| `2` | Parametros invalidos |

## Cuidados com as chaves

- nunca envie chaves privadas ao GitHub;
- no macOS/Linux, prefira permissao `chmod 600 arquivo.pem`;
- mantenha as chaves fora desta pasta do projeto;
- evite registrar o conteudo das chaves em logs;
- apague ou rotacione imediatamente qualquer chave exposta.

Extensoes como `.pem` e `.key` estao ignoradas pelo Git para reduzir o risco de publicacao acidental. Isso e uma camada de protecao, nao um substituto para revisar o commit.

## Limitacoes

- todos os arquivos comuns da pasta sao testados; arquivos que nao forem chaves apenas produzirao uma falha do SSH;
- IPs privados, como os da faixa `10.0.0.0/8`, geralmente exigem rede corporativa ou VPN;
- chaves protegidas por senha nao podem pedir a senha porque o teste usa modo nao interativo.

## Licenca

Distribuido sob a licenca MIT. Consulte [LICENSE](LICENSE).
