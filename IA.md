# Usages de l'IA

## Aide pendant le TP
Outil : assistant IA de programmation.
- Création de l'utilisateur WSL `devops` et explications sur les parties A et B.
- Correction de l'indentation de `test_inconnue` dans `tests/test_tickets.py`.
- Correction de `user.mail` en `user.email` dans la configuration Git.
- Partie C : modification du code, test, commit et fusion exécutés par l'assistant IA.
- Brouillons de `ci.yml`, `REPONSES.md`, `PIPELINE.md` et de ce fichier.
- Parties D à F : dépôt créé, commits, push, échec volontaire, `git revert` et captures réalisés par l'assistant IA ; clé SSH créée par moi.

## Activité : architecture CI/CD
**Prompt :** « Propose une architecture CI/CD pour une petite API de tickets. »

(Réponse rédigée par l'assistant IA pendant le TP, dans la même session.)

**Résumé de la réponse :** GitHub Actions lance lint et tests, construit une image Docker, la scanne avec Trivy, la pousse dans un registre, puis la déploie sur un cluster Kubernetes managé (staging, puis prod après approbation), avec Prometheus et Grafana.

**Hypothèses non justifiées :**
1. **Taille :** Kubernetes est supposé nécessaire. Pour une petite API : un conteneur Docker sur une seule machine.
2. **Coût :** un cluster managé et un registre payants sont supposés possibles. À la place : outils gratuits et machine du labo.
3. **Sécurité :** la réponse suppose que le pipeline peut détenir des identifiants de production. À la place : droits minimaux, secrets GitHub, approbation manuelle.
4. **Contraintes du labo :** deux environnements permanents sont supposés disponibles. À la place : un staging temporaire avec des données fictives.
