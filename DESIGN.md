# ExpenseMate Design System

## 1. Design direction

Adapt the supplied Bevel reference: clean, airy, quiet confidence; soft pastel surfaces; strong typography; generous spacing; high-quality data presentation. Do not reproduce Bevel branding, layouts, copy, or proprietary assets. ExpenseMate is a finance utility, so prioritize legibility, numerical clarity, trust, and fast task completion over decorative hero visuals.

### Experience principles
- Calm, not playful; premium, not flashy.
- One clear primary action per screen.
- Financial numbers align consistently and use tabular numerals.
- Use color as meaning, never as the only signal.
- Keep charts simple and label values directly where possible.
- Avoid excessive gradients, glassmorphism, shadows, and animated counters.

## 2. Color tokens

Reference colors are starting points, not mandatory literal values. Validate contrast in implementation.

### Light theme
| Token | Hex | Usage |
|---|---|---|
| `canvas` | `#F7F8FA` | App background |
| `surface` | `#FFFFFF` | Cards and sheets |
| `surfaceRaised` | `#DCECFC` | Soft raised surface, sparingly |
| `ink` | `#222326` | Primary text |
| `inkMuted` | `#646B75` | Secondary text |
| `border` | `#E6E9EE` | Dividers and outlines |
| `accent` | `#7C3224` | Primary brand action |
| `accentSoft` | `#F3E8E5` | Accent container |
| `positive` | `#287A61` | Income / success |
| `positiveSoft` | `#E5F3EE` | Positive container |
| `negative` | `#B64B43` | Expense / error |
| `negativeSoft` | `#F9EAE8` | Negative container |
| `supportYellow` | `#F7CF2D` | Highlights, never body text |
| `mutedMint` | `#96C9BE` | Secondary chart series |

### Dark theme
| Token | Hex | Usage |
|---|---|---|
| `canvas` | `#111316` | App background |
| `surface` | `#1A1E23` | Cards |
| `surfaceRaised` | `#242B33` | Elevated cards/sheets |
| `ink` | `#F3F5F7` | Primary text |
| `inkMuted` | `#A6AFBA` | Secondary text |
| `border` | `#303842` | Dividers and outlines |
| `accent` | `#D69A8D` | Primary action tint |
| `accentSoft` | `#402D2B` | Accent container |
| `positive` | `#77C8A8` | Income / success |
| `positiveSoft` | `#203A32` | Positive container |
| `negative` | `#F08D83` | Expense / error |
| `negativeSoft` | `#432927` | Negative container |
| `supportYellow` | `#E8C94F` | Highlights |
| `mutedMint` | `#79B9AC` | Secondary chart series |

Use semantic theme extensions rather than hard-coded colors in widgets. Check WCAG AA contrast for text and controls; adjust tokens if measured contrast fails.

## 3. Typography

Use system font (`.SF Pro` on Apple platforms and Roboto on Android) for low app size and native feel. Prefer `Theme.of(context).textTheme`.

| Style | Size | Weight | Line height |
|---|---:|---:|---:|
| Display | 32 | 600 | 1.08 |
| Headline | 24 | 600 | 1.15 |
| Title | 18 | 600 | 1.25 |
| Body | 15 | 400/500 | 1.45 |
| Label | 13 | 500 | 1.3 |
| Caption | 12 | 400 | 1.35 |
| Button | 15 | 600 | 1.0 |

Use tabular figures for money and dates. Avoid oversized marketing-style 80px headings inside app screens.

## 4. Spacing and geometry
- Base spacing unit: 4px.
- Core spacing: 4, 8, 12, 16, 20, 24, 32.
- Screen horizontal padding: 20px (compact 16px).
- Card padding: 16px.
- Section gap: 24px.
- Input height: 52–56px.
- Minimum touch target: 48×48dp.
- Radius: 12px inputs, 16px cards, 24px sheets, 28–32px large feature panels.
- Borders: 1px subtle; use shadows sparingly.

## 5. Layout rules
- Mobile-first; design for 360dp width before larger screens.
- Use `SafeArea`, scrollable content, and keyboard-aware forms.
- Avoid horizontal overflow at 320dp.
- On tablets, constrain content width to approximately 720–900dp and use two-column layouts where useful.
- Bottom navigation has 4–5 destinations; the add action may be a prominent central action but must remain accessible.
- Do not place critical actions only in swipe gestures.

## 6. Core component styling
- Primary button: filled accent, 52dp height, radius 16dp.
- Secondary button: transparent/surface with border.
- Destructive action: explicit red treatment and confirmation.
- Text field: surface background, 1px border, clear label, visible focus/error states.
- Cards: surface fill, 1px border, radius 16dp; minimal elevation.
- Bottom sheet: surfaceRaised, top radius 24dp, drag handle, clear title and close affordance.
- Chips: pill radius; selected state uses accentSoft and readable foreground.
- Progress: 8dp track, rounded ends, labeled percentage and remaining amount.
- Charts: use restrained semantic palette; provide legend/labels and text alternative.

## 7. Dark mode
- Support system, light, and dark modes.
- Persist the user's selected mode.
- Never simply invert colors.
- Use dark canvas and slightly lighter surfaces; keep borders visible.
- Avoid pure black backgrounds and neon saturation.
- Verify charts, dialogs, date pickers, snackbars, system bars, and illustrations in both modes.

## 8. Motion
- Use 150–220ms for small transitions.
- Use subtle fade/slide for page and sheet transitions.
- Respect reduced-motion preferences where feasible.
- No looping animation on the dashboard.
- Never delay a save action for animation.

## 9. Accessibility
- Dynamic text scaling.
- Semantic labels for icon-only buttons.
- Minimum 48dp targets.
- Do not communicate income/expense by color alone; include labels and +/- signs.
- Support screen readers and keyboard navigation where relevant.
- Error messages must explain how to fix the issue.

## 10. Design QA checklist
- [ ] Light and dark themes both complete.
- [ ] Text contrast checked.
- [ ] 320dp and 360dp widths checked.
- [ ] Large text scaling checked.
- [ ] Loading, empty, error, and offline states designed.
- [ ] Charts have text summaries.
- [ ] Money values use consistent locale/currency formatting.
- [ ] All interactive targets meet 48dp minimum.
