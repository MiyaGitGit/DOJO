-- Projet DOJO v2 : bibliothèque de modèles anonymisés (ODS et réponses aux AO)
--
-- Contient les modèles anonymisés (Markdown) que DOJO lit pour rédiger des ébauches.
-- Alimentée par dépôt contrôlé avec la clé service_role (script local de Julien) :
-- aucun compte de l'application ne peut ajouter, modifier ou supprimer un modèle.
-- Lecture permise à tout compte authentifié (même règle que la migration 0003).
-- Décision du 2026-12-17 (Julien) : écriture réservée à service_role, qui contourne la RLS.

create table public.modeles_bibliotheque (
  id            uuid primary key default gen_random_uuid(),
  reference     text not null unique,          -- ex. modele_01 (aucun lien avec le nom d'origine)
  titre         text not null,
  type          text not null
                check (type in ('ods', 'reponse_ao', 'autre')),
  langue        text not null
                check (langue in ('fr', 'en')),
  contenu_md    text not null,                 -- texte anonymisé, relu par échantillon
  actif         boolean not null default true, -- permet de retirer un modèle sans le supprimer
  ajoute_le     timestamptz not null default now(),
  revu_le       timestamptz                    -- revue annuelle des modèles (décision du 2026-11-17)
);

comment on table public.modeles_bibliotheque is
  'Modèles d''ODS et de réponses aux AO anonymisés, lus par DOJO v2. Écriture : service_role seulement.';

alter table public.modeles_bibliotheque enable row level security;

create policy "Compte authentifié peut lire les modèles"
  on public.modeles_bibliotheque
  for select
  to authenticated
  using (true);

-- Volontairement aucune policy insert / update / delete : seul service_role (qui contourne
-- la RLS) peut modifier la bibliothèque.
