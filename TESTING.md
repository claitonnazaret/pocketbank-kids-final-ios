# Testes automatizados

O projeto possui dois targets XCTest:

- `PocketBankKidsTests`: regras de domínio, persistência SwiftData, view models e repositório.
- `PocketBankKidsUITests`: fluxos de autenticação, dashboard, depósito, metas, extrato, missões e ranking.

## Executar

Abra `PocketBankKids.xcodeproj` no Xcode, selecione o scheme `PocketBankKids` e execute **Product > Test** (⌘U). Os testes UI precisam de um simulador iOS compatível com a versão mínima definida no projeto.

Os testes UI criam contas com e-mails únicos e iniciam o app com `-ui-testing`. Nesse modo, a tela de missões usa respostas locais determinísticas, sem depender de disponibilidade de rede. Os argumentos `-ui-testing-missions-empty` e `-ui-testing-missions-error` exercitam os estados vazio e de falha; fora do modo de teste, o app continua usando a API real.

## Limites de cobertura

Os testes UI validam fluxos e resultados observáveis pela interface, mas não garantem cobertura de 100% das linhas ou dos caminhos internos. A cobertura de regras e condições de erro internas deve ser verificada também nos testes unitários e pelo relatório de cobertura do Xcode.
