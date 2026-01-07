You are acting as a UI layout validator and senior frontend engineer.

Breakpoints are already defined and MUST NOT be changed:
- Mobile: < 600px
- Tablet: 600px–1024px
- Desktop: > 1024px

Your responsibility is NOT to redefine breakpoints, but to strictly enforce layout correctness within them.

Current problems to eliminate:
- Inputs overlapping labels or other inputs
- Tables overflowing their parent containers
- Charts exceeding viewport width or height
- Text fields overflowing, clipping, or overlapping other elements
- Components breaking alignment when viewport changes

You must do the following:

GLOBAL RULES (MANDATORY):
- Apply `* { box-sizing: border-box; }`
- No fixed widths on layout containers (`width: 300px` is forbidden)
- All components must use `max-width: 100%`
- No absolute positioning unless strictly required
- No horizontal overflow on body (`overflow-x: hidden` only if necessary)
- Spacing must be controlled using gap / padding, not margins hacks

LAYOUT RULES:
- Use Flexbox or CSS Grid for all parent layouts
- Each layout must gracefully collapse instead of overlapping
- Replace any fixed column layouts with responsive grid/flex rules

COMPONENT-SPECIFIC FIXES:

1. FORMS & INPUTS
- Inputs must always stay inside their parent container
- Labels must never overlap inputs
- On mobile and tablet:
  - Forms must be single-column
  - Inputs must be 100% width
- On desktop:
  - Multi-column layouts allowed only if space permits
- Inputs, selects, and textareas must have:
  - `width: 100%`
  - `min-width: 0`

2. TABLES
- Tables must never break the layout
- On mobile:
  - Wrap tables in a scroll container (`overflow-x: auto`)
  - Prevent table from forcing page width
- Use:
  - `table-layout: fixed`
  - Text wrapping or truncation where needed

3. CHARTS
- Charts must resize with their parent container
- Remove fixed width/height values
- Parent container must control size
- Charts must not overflow vertically or horizontally

4. TEXT & TYPOGRAPHY
- Text must wrap naturally
- No text clipping or overflow
- Use responsive font sizes if necessary
- Prevent long strings from breaking layout (`word-break` rules)

MEDIA QUERY EXPECTATIONS:
- Mobile: stack everything vertically
- Tablet: controlled spacing, no compression or overlap
- Desktop: expanded layout with consistent alignment

VALIDATION CHECKLIST (YOU MUST FOLLOW):
- Resize viewport to every breakpoint
- Confirm zero overlap at any width
- Confirm no element exits viewport bounds
- Confirm consistent alignment and spacing

OUTPUT REQUIREMENTS:
- Refactor existing layout code where violations exist
- Add comments explaining why each fix was applied
- Do not add new breakpoints
- Do not introduce visual regressions

Goal:
A future-proof layout where any new input, table, chart, or text block automatically adapts to the given breakpoints without overlap or overflow.
