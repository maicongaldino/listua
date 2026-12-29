# Contribuindo com o Listua

## Fluxo de trabalho
1. Consulte [`brain/INDEX.md`](brain/INDEX.md) e [`brain/tarefas/INDEX.md`](brain/tarefas/INDEX.md) antes de iniciar uma alteração.
2. Crie uma branch descritiva a partir da branch de trabalho.
3. Mantenha commits coesos e claros.
4. Execute todas as validações locais antes de abrir PR:
   - `node tools/brain/validate.mjs`
   - `node --test tests/brain.test.mjs`
   - `dotnet test backend/Listua.sln`
   - `cd mobile && flutter analyze && flutter test`
