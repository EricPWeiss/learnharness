# LearnHarness on Android (development)

The initial static prototype at port 8787 is independent of the real learning engine. The supported-by-source experiment here runs the original Next.js application, original agent tools and prompts, graph extraction, and provider settings at port 3000. Android compatibility is not yet verified.

## Termux setup

Use a current Termux installation, and update packages first. The OCI-image form of PRoot-Distro is required.

```sh
pkg install proot-distro -y
proot-distro list
# Only if a container named learnharness has not already been installed:
proot-distro install node:26-bookworm --name learnharness
proot-distro login learnharness
```

Inside the container (not in the ordinary Termux shell):

```sh
cd ~
git clone --depth 1 --single-branch -b android-mobile https://github.com/EricPWeiss/learnharness.git learnharness
cd learnharness
bash mobile/android-runtime.sh setup
bash mobile/android-runtime.sh start
```

If the checkout already exists, enter it and use `git pull --ff-only` instead of cloning. Start with `http://127.0.0.1:3000` in Chrome. Keep the server running. This is a local-only development server; do not expose it to the network. The app's browser mode does not provide multi-user authentication.

The dependencies include Linux native packages (SWC, Tailwind, resvg, canvas); installation and execution on Android-hosted PRoot still require a smoke test. The build may consume substantial disk space and RAM. No Electron binary is needed. No native APK is produced by this step.

## Acceptance checks

1. Original LearnHarness teaching and practice interface opens.
2. Settings > Providers supports sign-in using the original browser subscription flow, subject to actual provider availability. Sign in on the phone browser, never paste credentials into the terminal or issue tracker.
3. Select a Strong model, then teach a direct implication; the original prober, plan and teacher tools must work.
4. Import a small Markdown source in the original graph extraction UI; confirm propositions and multi-premise reasoning chains.
5. Restart and confirm sessions/graph persist in the separate profile under the Linux home directory.

Keep the earlier preview's browser storage separate. No automatic migration is attempted.

## AnkiDroid design boundary (not implemented)

Use the original graph's stable node and chain IDs as identities. Preserve chains as a set of premises and a conclusion, not independent edges. Maintain a separate explicit card mapping, rather than writing into the original graph ledgers. AnkiDroid owns review history, FSRS and AnkiWeb sync. The first bridge should be a user-approved export or native add-note operation with duplicate detection; later revisions may update existing notes while retaining scheduling when appropriate. No direct collection database access and no replication of the FSRS scheduler.

Native app packaging, Android document picker integration, and review feedback remain future implementation steps. The original app and its license are preserved.
