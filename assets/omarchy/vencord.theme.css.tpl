/**
 * @name Match System — Omarchy Vencord Theme
 * @author @bypass_
 * @version 0.1.8
 * @description Dynamic Discord theme matching the active Omarchy theme.
 * @source https://github.com/imbypass/base16-Discord
 */
@import url("https://imbypass.github.io/base16-discord/omarchy-discord.theme.css");

:root {
    /* Base16 slot mapping from Omarchy semantic colors */
    --color00: {{ darker_background }};
    --color01: {{ darker_background }};
    --color02: {{ dark_background }};
    --color03: {{ muted }};
    --color04: {{ muted }};
    --color05: {{ foreground }};
    --color06: {{ light_foreground }};
    --color07: {{ bright_foreground }};

    /* Accent colors */
    --color08: {{ red }};
    --color09: {{ orange }};
    --color10: {{ yellow }};
    --color11: {{ green }};
    --color12: {{ cyan }};
    --color13: {{ blue }};
    --color14: {{ magenta }};
    --color15: {{ brown }};
}

/* Override base16-discord v0.1.8 token mappings to use Omarchy semantic roles
   instead of generic base16 slot semantics. The upstream uses base0F (brown)
   for --text-normal and base04 (muted) for --header-primary, which looks muddy
   against Omarchy palettes. This block restores proper semantic mapping. */
.theme-light,
.theme-dark,
.theme-darker,
.theme-midnight,
.visual-refresh {
    /* Text — Omarchy semantic roles, not base16 slots */
    --text-normal: var(--color05) !important;
    --text-muted: var(--color04) !important;
    --header-primary: var(--color07) !important;
    --header-secondary: var(--color06) !important;
    --channels-default: var(--color05) !important;
    --channel-icon: var(--color05) !important;

    /* Interactive */
    --interactive-normal: var(--color05) !important;
    --interactive-hover: var(--color06) !important;
    --interactive-active: var(--color07) !important;
    --interactive-muted: var(--color03) !important;

    /* Brand/accent — use the Omarchy accent color */
    --brand-500: var(--color13) !important;
    --brand-560: var(--color13) !important;
    --brand-600: var(--color13) !important;
    --control-brand-foreground: var(--color07) !important;
    --control-brand-foreground-new: var(--color07) !important;

    /* Status */
    --green-360: var(--color11) !important;
    --green-500: var(--color11) !important;
    --yellow-300: var(--color10) !important;
    --red-400: var(--color08) !important;
    --red-500: var(--color08) !important;

    /* Backgrounds — use the semantic background ramp */
    --background-primary: var(--color00) !important;
    --background-secondary: var(--color01) !important;
    --background-secondary-alt: var(--color02) !important;
    --background-tertiary: var(--color01) !important;
    --background-floating: var(--color00) !important;
    --background-accent: var(--color02) !important;
    --channeltextarea-background: var(--color01) !important;
    --input-background: var(--color01) !important;
    --background-modifier-hover: rgba(0,0,0,0.16) !important;
    --background-modifier-active: rgba(0,0,0,0.24) !important;
    --background-modifier-selected: var(--base01) !important;
    --background-message-hover: var(--color01) !important;

    /* Scrollbar */
    --scrollbar-thin-thumb: var(--color03) !important;
    --scrollbar-auto-thumb: var(--color03) !important;
    --scrollbar-auto-track: var(--color00) !important;
}
