# Levar o ViSah para outra máquina

## Chaves e configurações encontradas

O backend guarda estes valores em **.NET User Secrets** (armazenados por usuário do Windows, fora do projeto):

- `Cloudinary:CloudName`
- `Cloudinary:ApiKey`
- `Cloudinary:ApiSecret`
- `Jwt:Key`
- `ConnectionStrings:DefaultConnection`

Os valores não acompanham o código nem são copiados automaticamente para outro computador. Para consultar no computador atual, abra PowerShell na pasta do projeto e execute:

```powershell
dotnet user-secrets list --project .\ViSah.WebAPI\ViSah\ViSah.csproj
```

Essa saída contém credenciais. Copie os valores diretamente para o computador novo e não os publique, não os envie em capturas de tela e não os coloque no Git.

## Banco de dados

O backend usa SQL Server e, no computador atual, a configuração de desenvolvimento aponta para `ViSahDB`, na instância `localhost\MSSQLSERVER2`. As migrações do Entity Framework criam as tabelas; um backup/restauração leva também os dados atuais.

Principais tabelas:

- `Users`: contas, perfis e papéis (a senha é armazenada como hash).
- `Artists`, `Albums`, `Tracks`: catálogo musical.
- `Genres`, `Moods`: classificação musical.
- `Favorites`: músicas e artistas curtidos.
- `Playlists`, `PlaylistTracks`: playlists e sua ordem de faixas.
- `__EFMigrationsHistory`: controle das migrações aplicadas.

As imagens e os áudios são armazenados no Cloudinary. O banco contém URLs e identificadores desses arquivos. Use a mesma conta Cloudinary para manter os links existentes.

### Opção recomendada: copiar o banco com os dados

No SSMS do computador atual:

1. Clique com o botão direito em `ViSahDB` → **Tarefas** → **Fazer Backup...**.
2. Selecione backup **Completo**, escolha um caminho e salve o arquivo `.bak`.
3. Copie o `.bak` para o computador novo.
4. No SSMS novo, restaure o backup em **Bancos de Dados** → **Restaurar Banco de Dados...**. Selecione **Dispositivo**, escolha o `.bak` e confirme. Se o SQL Server pedir, ajuste os caminhos dos arquivos na página **Arquivos**.
5. A conta do backend na outra máquina precisa de acesso ao banco restaurado. No SSMS, crie/autentique um login para a conta Windows local usada para executar a API e conceda leitura e escrita em `ViSahDB`.

Essa opção leva usuários, álbuns, músicas, curtidas e playlists. Não restaura os arquivos do Cloudinary; eles continuam na conta Cloudinary.

### Opção para criar um banco vazio

Instale o SQL Server e configure a conexão para a instância da outra máquina. No PowerShell, a partir da pasta do projeto:

```powershell
dotnet tool install --global dotnet-ef
dotnet ef database update --project .\ViSah.WebAPI\ViSah\ViSah.csproj
```

Isso cria o esquema, mas não copia os dados do catálogo nem contas existentes. Os arquivos `*-import.sql` na pasta do projeto contêm parte do catálogo e podem ser executados pelo SSMS depois de ajustarem o `USE [ViSahDB]` para o banco desejado.

## Configurar a API na máquina nova

O `UserSecretsId` já está no `.csproj`, mas os segredos precisam ser cadastrados novamente para o usuário do Windows novo. Abra PowerShell na pasta do projeto e execute os comandos, substituindo os exemplos pelos valores do computador atual:

```powershell
$project = '.\ViSah.WebAPI\ViSah\ViSah.csproj'
dotnet user-secrets set 'ConnectionStrings:DefaultConnection' 'Server=localhost\SQLEXPRESS;Database=ViSahDB;Trusted_Connection=True;TrustServerCertificate=True;MultipleActiveResultSets=true' --project $project
dotnet user-secrets set 'Cloudinary:CloudName' 'VALOR_DO_CLOUD_NAME' --project $project
dotnet user-secrets set 'Cloudinary:ApiKey' 'VALOR_DA_API_KEY' --project $project
dotnet user-secrets set 'Cloudinary:ApiSecret' 'VALOR_DA_API_SECRET' --project $project
dotnet user-secrets set 'Jwt:Key' 'CHAVE_JWT_COM_PELO_MENOS_32_BYTES' --project $project
```

Troque `SQLEXPRESS` pelo nome da instância instalada. Também pode reutilizar a chave JWT atual; se gerar uma nova, sessões/tokens já emitidos deixarão de valer. A API já define `Jwt:Issuer`, `Jwt:Audience` e `Jwt:TokenLifetimeHours` em `appsettings.json`.

As chaves Cloudinary atuais também podem ser vistas no painel Cloudinary em **Settings → API Keys**. Se não tiver mais o `ApiSecret`, gere/roteie uma nova chave no painel e atualize o User Secret.

## Iniciar os projetos

Em dois terminais separados:

```powershell
dotnet run --project .\ViSah.WebAPI\ViSah\ViSah.csproj
```

```powershell
cd .\visah-frontend-web
npm install
npm run dev
```

A API local usa `http://localhost:5291`; o frontend usa Vite, normalmente na porta `5173` ou `5174`.
