# Repository Guidelines

## Project Structure

The root file `foodwise-spec.pdf` defines FoodWise's screens, navigation, and interactions in Armenian. Use Section 1 for screen sketches, Section 2 for navigation, and Section 3 for numbered interaction rules. Cite the relevant section and rule when describing a change.

The project currently has no application source, test suite, or separate asset directory. When introducing the application, document where contributors can find screen components, food inventory logic, tests, and assets.

## Local Development

From the repository root, run `Invoke-Item .\foodwise-spec.pdf` in PowerShell to open the specification in your default PDF viewer.

No build, run, lint, or test commands are configured. When adding the first runnable implementation, include prerequisites and verified commands in the same pull request. Check that a contributor can follow them from a clean checkout.

## Coding Style and Naming

Use the chosen language's standard formatter and commit its configuration so indentation stays consistent. Keep Armenian interface labels consistent with the specification. Use distinct names for marking food as used, marking it as discarded, and deleting it. These actions have different effects on inventory and statistics.

## Testing Guidelines

No testing framework or coverage threshold is configured. Name future tests after the action and expected result, such as `marking_food_as_used_increments_used_count`.

Use Section 3 to check these behaviors manually or with automated tests.

- Open the add form and verify it starts empty. Open an existing item for editing and verify its values appear.
- Try saving without a name, quantity, or expiration date. Verify that validation prevents saving.
- Mark an item as discarded. Verify it leaves the active list and only the discarded count increases.
- Cancel a deletion and verify the item remains unchanged.

## Commits and Pull Requests

No Git history is available to establish a commit convention. Prefer short, imperative subjects such as `Validate required food fields before saving`.

Describe the affected screen, cite the specification rule, and list verification steps and results. Link related issues when available. Include screenshots for visible changes so reviewers can compare the layout and Armenian text with the sketches.
