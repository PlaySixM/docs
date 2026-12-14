# Package and share a resource

A resource is shared as its folder: the manifest, scripts, config, tests and README, plus its page
when it has one. Server owners copy the folder into `resources/`, read which permissions it asks
for, and grant them. This page covers what makes a resource easy and safe to install.

## Version it

`version` in `resource.toml` is a semantic version, `MAJOR.MINOR.PATCH`:

- **PATCH** (1.2.3 → 1.2.4): fixes; nothing a server owner or another resource sees changes.
- **MINOR** (1.2 → 1.3): new exports, events, commands or config keys; the old ones keep working.
- **MAJOR** (1.x → 2.0): a removed or changed export, event payload, command or config key.

Other resources depend on your version ranges (`"acme.core" = "^1.2"` accepts 1.2.0 up to, not
including, 2.0.0), so a breaking change without a new MAJOR breaks their servers.

## Declare dependencies

```toml
[dependencies]
"gameplay.characters" = "^2.0"
"acme.core" = "^1.2"
```

What the server does with them:

- **Start order.** `resource start` and `resource ensure` start dependencies first. A server start
  brings everything up in dependency order.
- **Stop order.** `resource stop` stops the resources that depend on it first; `resource restart`
  restarts them after it.
- **Refusals.** A missing dependency, an unsuitable version or a cycle stops the resource from
  starting, with a message that names it: `'acme.taxi' requires 'acme.core' ^1.2, but version 1.1.0 is installed`.
- **Exports.** A resource can call the exports of its declared dependencies only.

Depend on the smallest range you tested. Do not depend on a resource just to start after it.

## Ask only for the permissions you use

Each entry in `permissions` is something the owner must decide to grant. Fewer is better:

- `economy.admin` and `inventory.admin` create money and items. Prefer the services that keep
  things balanced (`shops.purchase`, `economy.transfer`) when they do the job.
- `sessions.manage` can kick players and switch characters. Most resources need `sessions.read`.
- A command, a store or a page method each need their own permission: `commands.register`,
  `store`, `ui.methods`, `ui.events`.

Put the `[grants]` line in your README, ready to copy. `--new-resource` writes it for you.

## Make it configurable

Settings go in `config.toml`, read as `msix.config`. Server owners override them without editing
your files:

```toml
# gameplay.toml
[resource_config."acme.taxi"]
fare_per_km = 250
```

Give every key a default in your code (`msix.config.fare_per_km or 200`), so an older config file
keeps working after an update.

## Check it

```text
sixm-server --test-resource resources/acme.taxi
sixm-server --check-resources resources
sixm-server --check-resources resources path/to/its/dependencies --config path/to/gameplay.toml
```

`--check-resources` reads every manifest, checks dependencies and the Lua syntax of every `.lua`
file (with file and line), and compares the permissions each resource requests with the grants in
`gameplay.toml` (by default the one next to the resources folder). It exits with code 1 on errors.

In a GitHub repository, a workflow can run the tests on every push with Lua 5.4 and the SDK's
`sixm_test.lua`:

```yaml
- run: sudo apt-get install -y lua5.4
- run: curl -fsSLO https://raw.githubusercontent.com/PlaySixM/sdk/<commit>/lua/sixm_test.lua
- run: lua5.4 sixm_test.lua resources/acme.taxi
```

## Publish it

- A repository per resource, or one for a set of resources, with the folder at a clear path.
- The README: what it does, the `[grants]` line, the `[player_commands]` entries, the config keys,
  the dependencies, and the page folder if it has one.
- Releases tagged with the version (`v1.2.0`).
- A license.

Players and owners trust what they can read. Keep the code readable and the permissions small.
