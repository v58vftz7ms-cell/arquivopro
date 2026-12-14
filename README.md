# Arquivo Pro

Gerenciador de arquivos nativo para iOS 18.1+, em SwiftUI. Inclui integração com o Files app via UIDocumentPicker, abertura/preview com Quick Look (incluindo texto e arquivos como `.lua` quando suportados pelo sistema), importação, busca por palavra-chave, favoritos, recentes, ordenação por nome/data/tamanho, modo lista/grade, criar pasta, apagar e compartilhar.

## Compilação

Instale Xcode 16 ou superior e XcodeGen, execute `xcodegen generate` e abra `ArquivoPro.xcodeproj`. No Xcode, selecione o seu Team e confirme o Bundle ID `com.everyhouur.arquivopro`.

## IPA no GitHub Actions

O workflow `.github/workflows/ios.yml` usa `macos-14`, gera o projeto com XcodeGen e cria um archive. Para exportar IPA assinado, configure no repositório: `IOS_CERTIFICATE_BASE64` (certificado `.p12` em base64), `IOS_CERTIFICATE_PASSWORD`, `IOS_PROVISIONING_PROFILE_BASE64`, `KEYCHAIN_PASSWORD`, `APPLE_TEAM_ID` e opcionalmente `IOS_EXPORT_METHOD` (`ad-hoc`, `development` ou `enterprise`).

Sem certificado e provisioning profile, o workflow gera apenas o archive sem assinatura; isso é esperado e não é instalável até a assinatura. O App ID e o provisioning profile precisam usar exatamente `com.everyhouur.arquivopro` ou o Bundle ID deve ser alterado nos dois lugares.
