# BYD Brasil — Site Institucional · Deploy em Container na Azure

Projeto Integrador 2026 · Curso Técnico de Redes de Computadores · SESI / SEDUC

Site institucional estático (HTML/CSS/JS) servido por **Nginx** dentro de um
**container Docker**, publicado na **Microsoft Azure** com URL pública (FQDN).

Estrutura:

```
.
├── index.html      # o site (design liquid glass, self-contained)
├── Dockerfile      # imagem Nginx que serve o site
└── README.md       # este guia
```

---

## Pré-requisitos

- Docker Desktop instalado e funcionando
- Git Bash instalado
- Conta ativa na Microsoft Azure (conta estudante)
- Azure CLI (`az`) instalada → https://learn.microsoft.com/cli/azure/install-azure-cli

> Dica: rode `docker --version` e `az --version` para confirmar que está tudo ok.

---

## 1. Testar o container localmente

No Git Bash, dentro da pasta do projeto:

```bash
# Construir a imagem
docker build -t byd-site .

# Rodar o container (porta 8080 da sua máquina → porta 80 do container)
docker run -d -p 8080:80 --name byd byd-site
```

Abra no navegador: **http://localhost:8080**

Para parar e remover o container de teste:

```bash
docker rm -f byd
```

---

## 2. Login na Azure

```bash
az login
```

(Abre o navegador para autenticação. Depois, opcionalmente, defina sua assinatura:
`az account set --subscription "NOME_DA_SUA_ASSINATURA"`.)

---

## 3. Criar o Grupo de Recursos

Usar a região **Brazil South** garante menor latência no Brasil.

```bash
az group create --name MeuGrupoDeRecursos --location brazilsouth
```

---

## 4. Criar o Azure Container Registry (ACR)

> O nome do ACR é único no mundo todo, só letras minúsculas e números.
> Troque `bydsiteacr123` por algo seu (ex.: `bydsiteSEUNOME`).

```bash
az acr create \
  --resource-group MeuGrupoDeRecursos \
  --name bydsiteacr123 \
  --sku Basic \
  --admin-enabled true
```

---

## 5. Enviar a imagem para o ACR

```bash
# Autentica o Docker no seu registry
az acr login --name bydsiteacr123

# Marca a imagem com o endereço do registry
docker tag byd-site bydsiteacr123.azurecr.io/byd-site:v1

# Envia para a nuvem
docker push bydsiteacr123.azurecr.io/byd-site:v1
```

---

## 6. Pegar as credenciais do ACR

```bash
az acr credential show --name bydsiteacr123
```

Anote o `username` e uma das `passwords` — serão usados no próximo passo.

---

## 7. Publicar com Azure Container Instances (ACI)

> `--dns-name-label` precisa ser único na região. Troque `byd-site-seunome`.

```bash
az container create \
  --resource-group MeuGrupoDeRecursos \
  --name byd-site \
  --image bydsiteacr123.azurecr.io/byd-site:v1 \
  --registry-login-server bydsiteacr123.azurecr.io \
  --registry-username SEU_USERNAME_DO_ACR \
  --registry-password SUA_PASSWORD_DO_ACR \
  --dns-name-label byd-site-seunome \
  --ports 80 \
  --os-type Linux \
  --cpu 1 --memory 1
```

---

## 8. Obter a URL pública (FQDN)

```bash
az container show \
  --resource-group MeuGrupoDeRecursos \
  --name byd-site \
  --query ipAddress.fqdn \
  --output tsv
```

O resultado será algo como:

```
byd-site-seunome.brazilsouth.azurecontainer.io
```

➡️ **Esse é o link para enviar ao professor:**
`http://byd-site-seunome.brazilsouth.azurecontainer.io`

(Pode levar 1–2 minutos para ficar no ar após a criação.)

---

## 9. ⚠️ Apagar tudo depois da avaliação (evita cobrança!)

Assim que receber a validação/nota do professor:

```bash
az group delete --name MeuGrupoDeRecursos --yes --no-wait
```

Isso remove o Grupo de Recursos inteiro (ACR + ACI), zerando os custos.

---

## Solução de problemas

| Problema | Causa provável / solução |
|---|---|
| `denied: requested access to the resource is denied` no push | Rode `az acr login --name SEU_ACR` de novo |
| Nome do ACR/DNS rejeitado | Já está em uso — escolha outro nome único |
| Site não abre na URL | Aguarde alguns minutos; confira o estado com `az container show ... --query instanceView.state` |
| `docker build` falha | Confirme que está na pasta que contém o `Dockerfile` e o `index.html` |

---

## Usar fotos reais dos carros (opcional)

O `index.html` usa silhuetas em SVG como placeholders. Para usar fotos reais:

1. Crie uma pasta `assets/` ao lado do `index.html` e coloque as imagens (ex.: `seal.jpg`).
2. No `index.html`, dentro de cada `<div class="car-viewport">`, substitua o bloco
   `<svg class="car">…</svg>` por:
   `<img src="assets/seal.jpg" alt="BYD Seal" class="car-photo">`
3. No `Dockerfile`, descomente a linha `COPY assets/ /usr/share/nginx/html/assets/`.
4. Reconstrua e reenvie a imagem (use uma nova tag, ex.: `:v2`).
