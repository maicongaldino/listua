## 📋 Resumo
<!-- Descreva de forma clara e objetiva O QUE mudou e POR QUÊ essa mudança é necessária. -->

## 🏷️ Tipo de mudança
- [ ] ✨ `feat` — Nova funcionalidade
- [ ] 🐛 `fix` — Correção de bug
- [ ] ♻️ `refactor` — Refatoração sem mudança de comportamento
- [ ] 🎨 `style` — Formatação ou ajuste visual (Atlântico Dark/Light)
- [ ] ✅ `test` — Testes (unitários, integração ou E2E)
- [ ] 📝 `docs` — Documentação / Project Brain / ADR
- [ ] 🚀 `ci` / 🔧 `chore` — Infraestrutura, deploy ou configuração
- [ ] 🔒 `security` / ♿ `a11y` — Segurança, LGPD ou acessibilidade

## 🧠 Referência na Brain
- Tarefa / ADR relacionada: `LISTUA-XXXX` / `ADR-XXXX` *(se aplicável)*

## 🔍 Principais alterações técnicas
-
-

## 🧪 Como testar
<!-- Passo a passo reproduzível para quem vai revisar este PR. -->
1.
2.

### Comandos executados
- [ ] `dotnet test backend/Listua.sln`
- [ ] `flutter analyze --no-fatal-infos && flutter test`
- [ ] `node tools/brain/validate.mjs && node --test tests/brain.test.mjs`

## 📸 Evidências visuais *(obrigatório para mudanças de UI)*
<!-- Anexe capturas de tela ou vídeos nos temas Dark (Atlântico) e Light (cinza suave), em Mobile e Desktop Web quando aplicável. -->

## ✅ Checklist de Qualidade & Gate Obrigatório
- [ ] Formatação aderente ao `.editorconfig` (`dotnet format` / `dart format`)
- [ ] Backend respeita estritamente **1 tipo por arquivo** e `Program.cs` enxuto via extensões
- [ ] Commits seguem o padrão **Gitmoji + Conventional Commits** com body claro quando necessário
- [ ] Acessibilidade preservada (contraste WCAG, foco visível, `Semantics`, `prefers-reduced-motion`)
- [ ] Conformidade LGPD preservada (minimização de dados, sem trackers ocultos, sem avaliações ou promessas fictícias)
