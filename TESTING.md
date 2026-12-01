# Testes automatizados

A pasta `PocketBankKidsTests` contém testes unitários XCTest para os modelos de domínio, persistência SwiftData, regras de negócio dos view models, autenticação e carregamento/paginação de missões.

## Ativar no Xcode

O projeto ainda não possui um target de testes. Para executar os arquivos desta pasta:

1. Abra `PocketBankKids.xcodeproj` no Xcode.
2. Escolha **File > New > Target… > Unit Testing Bundle** e nomeie o target `PocketBankKidsTests`.
3. Configure o **Host Application** como `PocketBankKids` e o **Product Module Name** como `PocketBankKidsTests`.
4. Adicione os arquivos de `PocketBankKidsTests/` ao target recém-criado (marque **Copy items if needed** se necessário).
5. Confirme que o target de testes tem `PocketBankKids` como Target Dependency e que `@testable import PocketBankKids` compila.
6. Selecione o scheme `PocketBankKids` e execute **Product > Test** (⌘U).

Os testes de persistência usam `ModelContainer` em memória e os testes de missões usam um serviço falso; não dependem de rede nem de dados persistidos no dispositivo.

A cobertura é focada em regras de domínio e fluxos de estado. Views SwiftUI visuais normalmente exigem testes de UI adicionais com `XCUITest` e um target de UI Testing separado.
