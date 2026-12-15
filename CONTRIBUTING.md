# Contributing to the SixM docs

Corrections are the most welcome contribution: a wrong command, a step that no longer works, a
missing error. For a small fix, edit the page on GitHub and open a pull request. For a new page or
a bigger change, open an issue or a [discussion](https://github.com/PlaySixM/docs/discussions)
first. The [general guidelines](https://github.com/PlaySixM/.github/blob/main/CONTRIBUTING.md)
apply.

## What lives where

- `getting-started/`, `hosting/` and `developers/`: written by hand.
- `reference/`: generated from the [SDK](https://github.com/PlaySixM/sdk)'s `api/*.json` by
  `tools/gen-reference.mjs`. Fix the SDK, then regenerate; do not edit these pages directly.
- `cookbook/`: each recipe is a page plus a complete resource in `cookbook/resources/<id>/` with a
  `test.lua`. The page shows the resource's files verbatim, and the tests check that they match.
  Add the recipe's grants to `cookbook/gameplay.toml` and list it in `cookbook/README.md` and the
  front page.

## Check your change

The checks need Node.js 20 or newer. The cookbook tests also need Lua 5.4 and an SDK checkout:

```sh
git clone https://github.com/PlaySixM/sdk .sdk
SIXM_SDK=.sdk node --test test/*.test.mjs
```

They check relative links and anchors, that the reference matches the SDK, and that every cookbook
resource passes its tests. A server can run a recipe's tests too:
`sixm-server --test-resource cookbook/resources/<id>`.

## Style

Short sentences in the present tense. Say what to do, then why. Use made-up names (`acme.taxi`,
`Ada`) and documentation addresses (`203.0.113.10`). Every command shown should work as written on
the current release.

The docs do not have a licence yet (see [LICENSE](LICENSE)). Until they do, pull requests are
reviewed as proposals.
