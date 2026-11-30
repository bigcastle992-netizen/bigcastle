// Maps tokens/tokens.css semantic variables to Tailwind utilities (bg-card, text-up, ...).
// Dark mode needs no `dark:` variants: the variables themselves change (see tokens.css).
// Note: plain var() colors do not support opacity modifiers such as bg-card/50.
module.exports = {
  theme: {
    extend: {
      colors: {
        background: "var(--color-background)",
        foreground: "var(--color-foreground)",
        card: { DEFAULT: "var(--color-card)", foreground: "var(--color-foreground)" },
        muted: { DEFAULT: "var(--color-muted)", foreground: "var(--color-muted-foreground)" },
        border: "var(--color-border)",
        primary: { DEFAULT: "var(--color-primary)", foreground: "var(--color-on-primary)" },
        accent: "var(--color-accent)",
        up: "var(--color-up)",
        down: "var(--color-down)",
        flat: "var(--color-flat)",
        ring: "var(--color-ring)",
      },
      fontFamily: { sans: ["var(--font-body)"] },
    },
  },
}
