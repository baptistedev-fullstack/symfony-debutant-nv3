# Versions

Les versions de ce niveau. [tests/Docs/DocsConsistencyTest.php](../tests/Docs/DocsConsistencyTest.php) compare ce document à [composer.lock](../composer.lock), [composer.json](../composer.json), au [Dockerfile](../Dockerfile) et à [compose.yaml](../compose.yaml) : le test échoue si une version ne correspond plus.

Pour lire une contrainte comme `8.2.*` ou `^3.7`, voir [la fiche sur Composer](https://github.com/baptistedev-fullstack/symfony-debutant-nv1/blob/main/docs/formations/02-composer-et-flex.md).

## Socle

| Élément | Version | Rôle |
|---|---|---|
| PHP | 8.5.14 | Le langage. Version de l'image Docker. `composer.json` exige `>=8.5.12` : la 8.5.11 a des failles activement exploitées |
| Symfony | `8.2.*` | Le framework. Tous les paquets Symfony sont limités à cette branche |
| FrankenPHP | 1.14.3 | Le serveur web et PHP, voir [docker.md](docker.md) |
| PostgreSQL | 16 | La base de données, image `postgres:16-alpine` lancée par [compose.yaml](../compose.yaml) |

L'image Docker `dunglas/frankenphp:1.14.3-php8.5.14-trixie` repose sur Debian 13, dite `trixie`, et embarque Caddy 2.11.9.

La CI demande PHP `8.5` : elle reçoit la dernière version disponible de cette branche, qui doit rester au moins égale à 8.5.12.

**Un paquet du système n'a pas de version figée : `linux-libc-dev`.** Il vient de l'image de base et contient des fichiers du noyau Linux, utiles à la compilation. Des failles y ont été corrigées après la construction de cette image. Le `Dockerfile` installe donc la version la plus récente, celle du jour de la construction. La ligne est à retirer quand une image de base plus récente contient la correction.

**Des failles connues restent dans l'image de PostgreSQL.** Relevé du 2 janvier 2027, avec Trivy : des failles graves y sont signalées, alors que c'est la version la plus récente de cette image. Pour PostgreSQL, presque toutes viennent de `gosu`, un petit outil qui ne sert qu'au démarrage. Il faut attendre que leurs auteurs publient une image corrigée, puis la mettre à jour ici.

### PostgreSQL : un numéro majeur seulement

L'image s'écrit `postgres:${POSTGRES_VERSION:-16}-alpine` : la version **16**, sauf si la variable `POSTGRES_VERSION` en donne une autre. Le tag `16-alpine` désigne la dernière version corrective de la branche 16 au moment du téléchargement, `16.13` lors de l'écriture de ce document. Contrairement à PHP, on ne fige pas le correctif : la recette Flex de Doctrine écrit l'image ainsi, et un correctif de PostgreSQL ne change pas le SQL accepté.

Le numéro `16` apparaît à trois endroits, qui doivent rester d'accord :

| Endroit | Valeur |
|---|---|
| [compose.yaml](../compose.yaml), service `database` | `image: postgres:${POSTGRES_VERSION:-16}-alpine` |
| [compose.yaml](../compose.yaml), service `app` | `serverVersion=${POSTGRES_VERSION:-16}` dans `DATABASE_URL` |
| [.env](../.env) | `serverVersion=16` dans `DATABASE_URL` |

[tests/Config/DatabaseConfigTest.php](../tests/Config/DatabaseConfigTest.php) vérifie que `.env` et l'image donnent le même numéro, et le test de la documentation vérifie la ligne PostgreSQL du tableau ci-dessus. La [fiche sur la connexion](formations/02-connexion-et-postgresql.md) explique à quoi sert `serverVersion`.

Les paquets Symfony n'ont pas tous le même numéro de correctif, par exemple `symfony/runtime` et `symfony/console` ci-dessous. C'est normal : un composant sans changement ne reçoit pas de nouvelle version. La commande `php bin/console about` donne la version du framework.

## Paquets de production (`require`)

| Paquet | Version | Rôle |
|---|---|---|
| `doctrine/doctrine-bundle` | 3.4.2 | L'intégration de Doctrine dans Symfony : connexion, configuration, commandes `doctrine:*` |
| `doctrine/doctrine-migrations-bundle` | 4.0.1 | Les migrations et les commandes `doctrine:migrations:*` |
| `doctrine/orm` | 3.8.0 | L'ORM : entités, `EntityManager`, dépôts, QueryBuilder |
| `symfony/asset` | v8.2.3 | La fonction `asset()`, qui donne l'URL de la feuille de style |
| `symfony/console` | v8.2.3 | Les commandes `bin/console` |
| `symfony/dotenv` | v8.2.3 | La lecture des fichiers `.env` |
| `symfony/flex` | v2.12.0 | Le plugin Composer qui applique les recettes |
| `symfony/form` | v8.2.3 | Le composant Form, utilisé par le formulaire généré `NoteType` |
| `symfony/framework-bundle` | v8.2.3 | Le cœur de Symfony : Kernel, contrôleurs, configuration |
| `symfony/runtime` | v8.2.1 | Le démarrage de l'application depuis `public/index.php` |
| `symfony/security-csrf` | v8.2.0 | Les jetons CSRF du formulaire et de la suppression |
| `symfony/twig-bundle` | v8.2.3 | L'intégration de Twig |
| `symfony/validator` | v8.2.3 | Les contraintes `#[Assert\...]` de l'entité |
| `symfony/yaml` | v8.2.3 | La lecture des fichiers YAML et `lint:yaml` |

`composer.json` exige aussi deux extensions de PHP, `ext-ctype` et `ext-iconv`, présentes dans l'image Docker.

### D'où viennent les nouveaux paquets

Par rapport à Debutant-Nv2, ce niveau ajoute six paquets directs : les trois de Doctrine, `symfony/form`, `symfony/security-csrf` et `symfony/validator`. Ils viennent de deux commandes :

```bash
composer require symfony/twig-bundle symfony/asset symfony/orm-pack symfony/validator
composer require form security-csrf
```

Twig et Asset figurent dans la première parce que le squelette créé par `symfony new` ne les contient pas : ils étaient déjà là au niveau précédent.

`symfony/orm-pack` est un **pack** : un paquet vide qui ne sert qu'à en installer d'autres. Flex le remplace dans `composer.json` par ce qu'il contient, c'est pourquoi vous voyez `doctrine/doctrine-bundle`, `doctrine/doctrine-migrations-bundle` et `doctrine/orm`, mais pas `symfony/orm-pack`.

La seconde commande n'était pas prévue au départ : `make:crud` refuse de tourner sans Form et sans la protection CSRF, et affiche la commande à lancer. La [fiche sur le CRUD généré](formations/05-crud-genere.md) le raconte.

## Paquets de développement (`require-dev`)

| Paquet | Version | Rôle |
|---|---|---|
| `phpunit/phpunit` | 13.5.7 | Le lancement des tests |
| `symfony/browser-kit` | v8.2.3 | Le navigateur simulé des tests fonctionnels |
| `symfony/css-selector` | v8.2.3 | Les sélecteurs CSS dans les assertions |
| `symfony/maker-bundle` | 1.68.0 | Les commandes `make:*` qui génèrent du code |

Les trois premiers viennent de `symfony/test-pack`, un autre pack, installé avec `composer require --dev symfony/test-pack symfony/maker-bundle`.

## Dépendances indirectes

Les paquets ci-dessus en installent d'autres. Quelques-uns comptent pour ce niveau :

| Paquet | Pourquoi il compte ici |
|---|---|
| `doctrine/dbal` | La couche qui parle à la base : connexion, plateformes SQL, types. Installé par `doctrine/orm` |
| `doctrine/migrations` | Le moteur des migrations, que le bundle intègre à Symfony |
| `symfony/doctrine-bridge` | Le pont entre Symfony et Doctrine, dont la conversion de `{id}` en `Note` |
| `twig/twig` | Le moteur de templates |

Ils sont tous dans [composer.lock](../composer.lock), mais ce projet ne choisit directement que les paquets listés plus haut.

```bash
composer show --direct
composer show --tree
composer show doctrine/dbal
```

La première commande liste les paquets directs et leur version installée, la deuxième montre qui dépend de quoi, la troisième donne la version installée d'un paquet indirect.

## Durée de vie

Le parcours suit la version stable du moment, aujourd'hui Symfony 8.2. La commande `php bin/console about` indique sa fin de maintenance, en juillet 2027 : ce n'est pas une version à support long. Ce projet passera donc à la 8.3, prévue en mai 2027, puis à la 8.4 LTS, prévue en novembre 2027.

PostgreSQL 16 est maintenu par le projet PostgreSQL jusqu'en novembre 2028.

### De la 8.1 à la 8.2

Ce projet a été créé avec Symfony 8.1, puis mis à jour. [La fiche sur Composer](https://github.com/baptistedev-fullstack/symfony-debutant-nv1/blob/main/docs/formations/02-composer-et-flex.md#mettre-à-jour-symfony) décrit les commandes. Ce que la mise à jour a changé ici :

| Changement | Pourquoi |
|---|---|
| `router:` et `cache:` remplacent `framework.router:` et `framework.cache:` | En 8.2, chaque composant a son propre bundle et sa propre clé. Les anciennes clés marchent encore |
| `when@prod` a disparu de `routing.yaml` | `strict_requirements` prend maintenant la bonne valeur tout seul selon le mode debug |
| `session.isolate_attributes: true` | Modifier un objet lu en session sans rappeler `set()` n'a plus d'effet caché |
| `storage_factory_id` a disparu de `when@test` | La session simulée est devenue la valeur par défaut des tests |
| `config/schema.json` et l'en-tête `yaml-language-server` | L'autocomplétion de la configuration dans l'éditeur |
| `csrf.yaml` est devenu `form.yaml`, et `csrf_protection.yaml` est apparu | Le jeton des formulaires appartient à Form, ceux de la connexion à `security-csrf` |
| `property_info.yaml` et le bloc `when@test` de `validator.yaml` ont disparu | Ces réglages sont devenus des valeurs par défaut |
| `type: attribute` et `is_bundle: false` ont disparu de `doctrine.yaml` | Ce sont les valeurs par défaut |
| Les migrations sont passées de `migrations/` à `src/Migrations/` | Elles sont maintenant des services, voir [la fiche 3](formations/03-migrations.md) |
