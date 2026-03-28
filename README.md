# HeyGestor Mobile Tracker

Aplicativo Flutter offline-first para Android e iOS focado em apontamento profissional de horas com integração direta à API HeyGestor.

## Arquitetura

O projeto segue uma separação consistente em camadas:

- `presentation`: telas, navegação, widgets reutilizáveis e controllers de UI.
- `application`: casos de uso, orquestração de sincronização e providers.
- `domain`: entidades, contratos de repositório e regras de negócio.
- `infrastructure`: cliente HTTP, datasources remotos e locais, DTOs, mapeadores e serviços de exportação.

Também existem módulos transversais em `lib/src/core` para:

- tema e design system
- rede e interceptação de token bearer
- tratamento de erros
- SQLite
- secure storage
- utilitários

## Stack

- Flutter
- Riverpod
- Dio
- SQLite (`sqflite`)
- `flutter_secure_storage`
- `go_router`
- `excel` e `share_plus`

## Configuração da API

Defina a base URL no arquivo [`app_constants.dart`](./lib/src/core/constants/app_constants.dart).

Valor padrão:

```dart
static const defaultBaseUrl = 'https://api.heygestor.com';
```

Se preferir, altere para o ambiente correto antes de compilar.

## Como rodar

Pré-requisitos:

1. Flutter SDK instalado e no `PATH`
2. Android Studio e/ou Xcode configurados
3. Dispositivo ou emulador ativo

Comandos:

```bash
flutter create .
flutter pub get
flutter run
```

## Gerar build

Android APK:

```bash
flutter build apk --release
```

Android App Bundle:

```bash
flutter build appbundle --release
```

iOS:

```bash
flutter build ios --release
```

## Executar testes

```bash
flutter test
```

## Estrutura principal

```text
lib/
  main.dart
  src/
    app/
    core/
    features/
      auth/
      projects/
      tasks/
      work_logs/
      dashboard/
      settings/
    shared/
```

## Fluxo offline-first

- o login salva apenas o token no secure storage
- projetos e atividades são persistidos localmente
- criação e edição de atividades gravam primeiro no SQLite
- a sincronização tenta enviar para a API HeyGestor
- falhas mantêm o item como `pending` ou `error`
- exportações usam os dados locais como fonte

## Observação deste workspace

Este projeto foi montado manualmente porque `flutter` e `dart` não estão instalados no ambiente atual. Antes de rodar, gere as pastas nativas do Flutter se necessário e valide com o SDK local.
