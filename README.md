# Padel Stand

Gedeelde score-app voor onze padelpotjes: potjes "tot 2" met vijf spelers en gewone sets met vier.
De stand is een Elo-rating per game, zodat vaker komen niet automatisch tot een hogere score leidt.

- Frontend: deze repository, gehost op GitHub Pages
- Database en logins: Supabase (gratis tier)

## Installatie
1. Voer `setup.sql` uit in Supabase > SQL Editor.
2. Zet in Supabase > Authentication > Sign In / Providers "Allow new users to sign up" uit.
3. Maak per speler een gebruiker aan via Authentication > Users > Add user (met "Auto Confirm User" aan).
4. Vul `config.js` in met de Project URL en de publishable key.
5. Zet GitHub Pages aan via Settings > Pages (branch `main`, map `/`).
