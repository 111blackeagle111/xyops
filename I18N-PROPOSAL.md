# xyOps i18n — Internationalization proposal

## What this is

I translated the entire xyOps interface into Italian — about 1600 strings across JS files, ui.json, email templates, sidebar, and docs. It runs as a Docker overlay on top of the official image so you can try it right away.

But more than a translation, this is a proof of concept for adding i18n support to xyOps. The translation work is done; what's missing is a way to wire it into the core.

## What was translated

| Component | Count | Notes |
|-----------|-------|-------|
| UI strings (JS) | ~800 across ~25 files | labels, captions, placeholders, dialogs, messages |
| ui.json | ~800 across ~54 sections | privileges, menus, triggers, actions, errors, tooltips |
| Email templates | 17 files | subject, title, body, button text |
| Sidebar HTML | 1 file | full nav menu |
| Docs | welcome + pages | help pages |

## xyOps already has most of the plumbing

Turns out xyOps is closer to i18n-ready than it looks:

- `conf/locale/en-US.json` exists (nearly empty right now, just one Monitors string, but the file is there)
- `internal/intl.json` has full localization data — 219 languages, 249 regions, 451 timezones
- Users can already pick their language, region, timezone and number format in preferences
- The frontend already uses `Intl.DateTimeFormat` and `Intl.NumberFormat`

The only missing piece: nothing reads from the locale file and feeds it to the UI.

## How it could work

### Locale files per language

Put all UI strings in `conf/locale/{lang}.json`, organized by page:

```json
{
  "locale": "it-IT",
  "label": "Italiano (Italia)",
  "Strings": {
    "UI": {
      "MyAccount": {
        "page_title": "Il mio account",
        "header_title": "Gestione utente",
        "username_label": "Nome utente:",
        "username_caption": "Il nome utente non può essere modificato."
      }
    },
    "Email": {
      "job_fail": {
        "subject": "Job fallito: {{event.title}}",
        "title": "Job fallito"
      }
    }
  }
}
```

I've included a full `locale/it-IT.json` in this repo with all translations.

### A getString() function

Something like this in `app.js` or `utils.js`:

```javascript
app.getString = function(key, fallback) {
    var parts = key.split('.');
    var obj = app.locale_strings;
    for (var i = 0; i < parts.length; i++) {
        if (obj && obj[parts[i]]) obj = obj[parts[i]];
        else return fallback || key;
    }
    return (typeof obj === 'string') ? obj : (fallback || key);
};
```

The server would load the right locale file based on user preferences and include it in `/api/app/config`.

### Migrate strings gradually

No need to touch all 1600 strings at once. Page by page works fine:

```javascript
// before
caption: 'Your username cannot be changed.'

// after
caption: app.getString('MyAccount.username_caption', 'Your username cannot be changed.')
```

The English fallback means nothing breaks while migration is in progress.

### Email templates per language

Move `conf/emails/` to `conf/emails/en/`, add `conf/emails/it/`. Pick the right folder at send time based on the recipient's language preference.

## What's in this repo

```
xyops-i18n/
├── Dockerfile                  # Docker overlay for testing
├── docker-compose.yml          # Local test compose
├── index.html                  # Translated sidebar
├── ui.json                     # Translated UI config
├── htdocs/js/                  # JS files with Italian strings
├── emails/                     # 17 translated email templates
├── locale/
│   └── it-IT.json              # Structured locale file
├── docs/                       # Translated docs
└── I18N-PROPOSAL.md            # This file
```

## Try it

```bash
docker compose up -d
# Open http://localhost:5522
```

## A few notes

- Technical terms (job, plugin, webhook, trigger, server, conductor, etc.) stay in English — that's intentional, they're domain-specific
- All template placeholders (`{{...}}`) are untouched
- JS syntax verified with `node -c`, JSON validated
