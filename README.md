# Scametal

Aplicativo Flutter para consultar os metais da Alomancia e da Feruquemia. O sistema apresenta informações sobre cada metal, permite visualizar comentários e oferece uma área para consultar e enviar sugestões de ligas.

## Funcionalidades

- Catálogo de metais em uma grade responsiva.
- Acesso a detalhes de cada metal.
- Leitura e escrita de comentários associados aos metais.
- Área com sugestões de ligas da comunidade.
- Curtidas nos metais.
- Sistema de login mockado.

## Tecnologias

- Flutter
- Dart
- Python e Flask
- MySQL
- Docker 
- `google_fonts`
- `flutter_svg`

## Requisitos

- Flutter instalado.
- Uma versão do Dart compatível com a restrição `^3.13.2` definida em `pubspec.yaml`.
- Docker e Docker Compose para executar o back-end.

## Como executar

Na pasta `servicos`, inicie os serviços do back-end:

```bash
docker compose up --build -d
```

Em seguida, instale as dependências e inicie o aplicativo:

```bash
flutter pub get
flutter run
```

Para parar os serviços:

```bash
docker compose down
```

`Observação` - Caso deseje gerar o APK para teste em um dispositivo móvel, execute:

```bash
flutter build apk --release
```

## Estrutura do projeto

```text
scametal/
├── app/
│   ├── lib/
│   │   ├── main.dart
│   │   ├── autenticador.dart
│   │   ├── gerenciador_estado.dart
│   │   ├── usuario.dart
│   │   ├── api/
│   │   │   └── servicos.dart
│   │   └── componentes/
│   │       ├── area_sugestoes.dart
│   │       ├── cartao_comentario.dart
│   │       ├── cartao_metal.dart
│   │       └── detalhes_metal.dart
│   └── pubspec.yaml
├── servicos/
│   ├── comentarios/
│   ├── likes/
│   ├── metais/
│   ├── sugestoes/
│   ├── imagens/
│   ├── dockerfiles/
│   ├── mysql-init/
│   └── docker-compose.yml
└── README.md