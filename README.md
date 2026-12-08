# 📦 WMS Almoxarifado

> 🚧 **Projeto em desenvolvimento**

Sistema de gestão de almoxarifado (WMS) com leitura de QR Code pelo celular. O celular funciona como um coletor de dados: o operador bipa o endereço ou a UC e o sistema mostra o produto e o saldo.

## 💡 Por que criei este projeto

Trabalho em um almoxarifado e vejo estes problemas no dia a dia:

- Saldo errado: o sistema mostra saldo, mas o item não está na prateleira (ou o contrário)
- Prateleira difícil de achar
- Falta de produto para a produção quando o material atrasa

Este sistema foi planejado para resolver esses problemas.

## ✨ Funcionalidades planejadas

- Cadastro de produtos, endereços e UCs com QR Code
- Leitura de QR Code com a câmera do celular (PWA)
- **OD** (Ordem de Depósito): guardar o material recebido
- **OP** (Ordem de Produção): separar itens para a produção
- Transferência de saldo entre locais
- Ressuprimento automático quando o estoque fica abaixo do mínimo
- Inventário com ajuste de saldo e código de motivo
- Histórico de todas as movimentações

## 🗂️ Documentação

- 📄 [Requisitos funcionais e regras de negócio](docs/requisitos.md)

### Modelo do banco de dados (MER)

![MER do banco de dados](docs/mer-wms-almoxarifado.png)

## 🛠️ Tecnologias

- React (PWA)
- Back-end com API
- PostgreSQL

## 👤 Autor

**Luan Vinicius**
Estudante de Desenvolvimento de Sistemas no SENAI São José/SC
