# Agenda de Cultos — Igreja Promessas

Página criada em `/agenda/`, preservando a identidade visual preta e dourada e a logo já usada pelo site.

## Recursos previstos nesta primeira entrega
- Calendário mensal, visão dos 12 meses e lista cronológica.
- Cultos e eventos com data, hora, local, descrição e status (rascunho/publicado).
- Escalas por pessoa e função (louvor, mensagem, oração, abertura, recepção, mídia etc.).
- Área do participante com suas próprias escalas.
- Área administrativa para pastores e administradores.
- Login por telefone e senha via Supabase Auth.

## Configuração necessária para ativar dados reais
O site atual é estático/GitHub Pages. Não existe backend seguro identificado no repositório para autenticação, cadastro de participantes e sincronização. Por isso, não use localStorage nem credenciais administrativas no navegador.

1. Crie um projeto no Supabase.
2. Abra o SQL Editor e execute `agenda/supabase-schema.sql`.
3. Em Authentication, habilite Phone e Password e configure o provedor/SMS conforme a política escolhida.
4. Crie o primeiro usuário administrador em Authentication > Users e insira seu perfil usando o SQL comentado no fim do schema.
5. Configure a URL do projeto e a chave anon/public no início do script em `agenda/index.html`. A chave anon só é segura com RLS ativa.
6. Crie uma Supabase Edge Function protegida para criar contas de participantes (Auth Admin API). A service_role key deve existir somente como secret da Edge Function. O formulário de cadastro de pessoas fica desativado até essa função ser conectada.
7. Configure notificações (e-mail/WhatsApp/push) por serviço autorizado ou Edge Function. A tabela notifications já reserva a estrutura para avisos dentro do sistema.

## Segurança e limites
- RLS separa leitura pública de eventos publicados, dados pessoais e escalas individuais.
- Visitantes veem a programação publicada; cada participante autenticado vê suas escalas; somente pastor/admin gerenciam eventos e escalas.
- O HTML não contém chave service_role nem senha mestra.
- Sem Supabase configurado, a interface mostra aviso de configuração e não simula salvamento ou login.

## Publicação
Arquivos nesta branch: `agenda/index.html`, `agenda/supabase-schema.sql`, `agenda/README.md`.
