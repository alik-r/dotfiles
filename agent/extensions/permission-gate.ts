// Ask before the bash tool runs git commit/push, ssh, sudo or an infrastructure change.
// Where nobody can answer (pi -p, subagents) the command is blocked.
// A reminder, not a sandbox: a script that calls these inside is not seen, and quoted text can
// ask for no reason (echo 'git push'). Test: node agent/permission-gate.test.ts
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

const START = String.raw`(?:^|[\s;&|(\x60"'=])(?:[^\s;&|(\x60"'=]*\/)?`;
const FLAGS = String.raw`(?:\s+-(?:[^\s"']|"[^"]*"|'[^']*')+(?:\s+(?!-)(?:[^\s"']|"[^"]*"|'[^']*')+)?)*`; // -n prod, -C "my repo"
const END = String.raw`(?=[\s"';&|)\x60]|$)`;

// These tools ask unless the subcommand is listed here, so a new or unknown one asks.
// Not listed on purpose: read-only ones that print secrets (helm get, terraform output).
const READ_ONLY = {
  kubectl: String.raw`get|describe|logs|top|explain|diff|events|wait|version|cluster-info|api-resources|api-versions|auth\s+can-i|rollout\s+(?:status|history)|config\s+(?:view|current-context|get-\S+)`,
  helm: String.raw`list|ls|status|history|show|search|template|lint|version|env`,
  "(?:terraform|tofu)": String.raw`plan|validate|fmt|version|providers|graph|state\s+list`,
  talosctl: String.raw`get|version|health|logs|dmesg|services|containers|processes|stats|memory|disks|list|ls|time`,
  clusterctl: String.raw`describe|version`,
};

const RISKY = [
  String.raw`\bgit${FLAGS}\s+(?:commit|push)\b`,
  String.raw`${START}(?:ssh|scp|sftp|sudo)${END}`,
  ...Object.entries(READ_ONLY).map(([tool, verbs]) =>
    String.raw`${START}${tool}(?=\s+[^\s;&|)])(?!${FLAGS}\s+(?:${verbs}|--help|-h)${END})`),
  String.raw`${START}kubectl\s[^;&|\n]*(?:[\s,]secrets?(?=[\s,./"']|$)|--raw\b)`, // prints secrets
  String.raw`${START}talosctl\s[^;&|\n]*\s(?:mc|machineconfigs?)${END}`, // same
  String.raw`${START}(?:ansible|ansible-playbook)\s(?![^;&|\n]*\s?--(?:check|syntax-check|list-\w+|version|help)\b)`,
  String.raw`${START}(?:docker|docker-compose)\s(?:[^;&|\n]*\s)?(?:down|rm|rmi|stop|kill|restart|prune|push)${END}`, // builds and runs are local work
].map((source) => new RegExp(source, "m"));

export const isRisky = (command: string) => {
  const joined = command.replace(/\\\n/g, " ");
  return RISKY.some((pattern) => pattern.test(joined));
};

export default function (pi: ExtensionAPI) {
  pi.on("tool_call", async (event, ctx) => {
    // a workflow child can bring its own shell commands, which run outside the bash tool
    const launched: { command: string }[] = event.toolName === "subagent_launch" ? ((event.input as any).commands ?? []) : [];
    if (event.toolName !== "bash" && !launched.length) return;
    const command = event.toolName === "bash" ? String(event.input.command) : launched.map((c) => c.command).join("\n");
    if (!isRisky(command)) return;
    if (!ctx.hasUI) {
      return { block: true, reason: "Needs the user's approval, and nobody can answer here. Don't work around it: report the exact command so the user can run it." };
    }
    if ((await ctx.ui.select(`Run this?\n\n  ${command}`, ["No", "Yes"])) !== "Yes") {
      return { block: true, reason: "The user said no. Don't work around it." };
    }
  });
}
